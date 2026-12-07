#!/usr/bin/env python3
"""Private read-only revenue proof of concept. No provider secrets reach clients."""

import calendar
import csv
import datetime as dt
import functools
import io
import json
import math
import os
from pathlib import Path
import secrets
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from flask import (
    current_app,
    Flask,
    request,
    jsonify,
    session,
    redirect,
    Response,
    send_from_directory,
)
from .net_model import current_model, modeled_net, save_model, model_description
from werkzeug.security import generate_password_hash, check_password_hash

from . import config
from .providers.revenuecat import RevenueCatClient
from .periods import period_range, ad_rows
from .services.overview import (
    rc_data,
    build_dashboard,
    cached_dashboard,
    current_active_customers,
    CACHE,
    LOCK,
)
from .security import protect, auth_state

config.load_environment()
ROOT = config.ROOT
LOGIN_ATTEMPTS = {}


def headers(response):
    response.headers["Cache-Control"] = "no-store"
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Content-Security-Policy"] = (
        "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; font-src 'self'; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'self'"
    )
    return response


def login():
    error = ""
    if request.method == "POST":
        peer = request.remote_addr
        attempts = [t for t in LOGIN_ATTEMPTS.get(peer, []) if time.time() - t < 300]
        if len(attempts) >= 10:
            return "Zu viele Versuche. Bitte in fünf Minuten erneut versuchen.", 429
        if check_password_hash(
            current_app.config["MONETA_AUTH"]["password_hash"],
            request.form.get("password", ""),
        ):
            session.clear()
            session["authenticated"] = True
            session.permanent = True
            LOGIN_ATTEMPTS.pop(peer, None)
            return redirect("/")
        LOGIN_ATTEMPTS[peer] = attempts + [time.time()]
        error = "Passwort stimmt nicht."
    return (
        """<!doctype html><html lang="de"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>RevenueWatch · Anmeldung</title><style>body{margin:0;background:#f5f4ed;color:#173c32;font:16px system-ui;display:grid;place-items:center;min-height:100vh}main{max-width:360px;padding:36px}h1{font-size:clamp(32px,8vw,52px);letter-spacing:-3px;margin:0}p{line-height:1.6;color:#52675f}input,button{box-sizing:border-box;width:100%;padding:15px;margin-top:12px;border:1px solid #b9c9bf;border-radius:9px;font:inherit}button{background:#173c32;color:white;cursor:pointer}label{display:block;margin-top:32px}.mark{color:#d87543}small{color:#697a71}</style><main><span class="mark">●</span><h1>RevenueWatch</h1><p>Deine Apps. Ein Einnahmen-Cockpit.</p><form method="post"><label for="password">Privater PoC-Zugang</label><input id="password" name="password" type="password" autocomplete="current-password" required placeholder="Passwort"><button>Anmelden →</button><p role="alert">"""
        + error
        + """</p></form><small>Nur im Heimnetz oder VPN verwenden.</small></main></html>"""
    )


def index():
    return send_from_directory(ROOT / "static", "index.html")


def logo_options():
    return send_from_directory(ROOT / "static" / "branding" / "revenuewatch", "index.html")


def logo_option_file(filename):
    if Path(filename).suffix.lower() not in {".svg", ".png", ".json", ".md", ".zip"}:
        return "Not found", 404
    return send_from_directory(ROOT / "static" / "branding" / "revenuewatch", filename)


def dark_glass_styles():
    return send_from_directory(ROOT / "static", "dark-glass.css")


def admob_chart_script():
    return send_from_directory(ROOT / "static", "admob-charts.js")


def platform_icon(name):
    if name not in ("apple", "android"):
        return "Not found", 404
    return send_from_directory(ROOT / "static" / "platform", name + ".svg")


def dashboard():
    try:
        return jsonify(cached_dashboard(request.args.get("period", "shared")))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400


def analytics_data(period, aggregation, metric=None):
    start, end, label = period_range(period)
    from .analytics import build_analytics

    if aggregation not in ("d", "w", "m"):
        raise ValueError("Aggregation muss d, w oder m sein")
    if not os.getenv("REVENUECAT_API_KEY"):
        raise ProviderUnavailable("RevenueCat is not configured")
    client = RevenueCatClient(
        os.environ["REVENUECAT_API_KEY"], os.environ.get("REVENUECAT_PROJECT_ID"), "EUR"
    )
    return build_analytics(client, start, end, label, aggregation, metric=metric)


def admob_analytics_endpoint():
    from .admob import build_admob

    try:
        return jsonify(
            build_admob(
                request.args.get("months", "24"), metric=request.args.get("metric")
            )
        )
    except ValueError as exc:
        return jsonify(error=str(exc)), 400


def admob_export_endpoint():
    from .admob import build_admob

    try:
        data = build_admob(request.args.get("months", "24"))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400
    output = io.StringIO()
    rows = data["rows"]
    fields = list(rows[0]) if rows else ["date", "revenue_eur", "impressions"]
    writer = csv.DictWriter(output, fieldnames=fields)
    writer.writeheader()
    writer.writerows(rows)
    return Response(
        "\ufeff" + output.getvalue(),
        mimetype="text/csv",
        headers={
            "Content-Disposition": 'attachment; filename="revenuewatch-admob-monthly.csv"'
        },
    )


def app_script():
    return send_from_directory(ROOT / "static", "app.js")


def revenuecat_overview_endpoint():
    period = request.args.get("period", "last_month")
    try:
        start, end, label = period_range(period)
    except ValueError as exc:
        return jsonify(error=str(exc)), 400
    key = ("rc_overview", period)
    with LOCK:
        cached = CACHE.get(key)
        if cached and time.time() - cached[0] < 300:
            return jsonify(cached[1])
        with ThreadPoolExecutor(max_workers=2) as pool:
            rc_future = pool.submit(rc_data, start, end)
            active_future = pool.submit(current_active_customers)
            rc = rc_future.result()
            active = active_future.result()
        rc.update(
            active_customers=active["value"],
            active_customers_period=active["period"],
            active_customers_status=active["status"],
        )
        rc.pop("daily", None)
        rc.pop("stores", None)
        data = {
            "app": "SmartDeer",
            "currency": "EUR",
            "period": {
                "start": start.isoformat(),
                "end": end.isoformat(),
                "label": label,
            },
            "updated_at": dt.datetime.now(dt.timezone.utc).isoformat(),
            "revenuecat": rc,
            "net_model": current_model(),
        }
        if rc["status"] == "live":
            CACHE[key] = (time.time(), data)
    return jsonify(data)


def settings_endpoint():
    from .transactions import sync_status

    rows = ad_rows()
    end = None
    if rows:
        latest = dt.date.fromisoformat(rows[-1]["date"])
        end = latest.replace(
            day=calendar.monthrange(latest.year, latest.month)[1]
        ).isoformat()
    return jsonify(
        revenuecat={
            "configured": bool(os.environ.get("REVENUECAT_API_KEY")),
            "access": "read_only",
        },
        admob={
            "status": "historical" if rows else "unavailable",
            "coverage": {"start": rows[0]["date"], "end": end} if rows else None,
        },
        transactions=sync_status(),
        security={
            "lan_only": True,
            "password_required": os.getenv("MONETA_LAN_NO_AUTH") != "1",
        },
        currency="EUR",
        net_model=current_model(),
    )


def update_net_model_endpoint():
    # Keep the password-free LAN UI safe from cross-site form/fetch writes.
    origin = request.headers.get("Origin")
    if (origin and origin != request.host_url.rstrip("/")) or request.headers.get(
        "Sec-Fetch-Site"
    ) == "cross-site":
        return jsonify(error="Nur aus der eigenen App erlaubt"), 403
    if not request.is_json:
        return jsonify(error="JSON erforderlich"), 415
    try:
        model = save_model(request.get_json(silent=True))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400
    with LOCK:
        CACHE.clear()
    return jsonify(net_model=model)


def analytics_export_endpoint():
    try:
        data = analytics_data(
            request.args.get("period", "last_month"),
            request.args.get("aggregation", "m"),
            request.args.get("metric", "gross"),
        )
    except ValueError as exc:
        return jsonify(error=str(exc)), 400
    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(["date", "metric", "value", "unit", "aggregation", "basis"])
    for metric in data["metrics"]:
        for point in metric["points"]:
            writer.writerow(
                [
                    point["date"],
                    metric["id"],
                    point["value"],
                    metric["unit"],
                    data["aggregation"],
                    metric["description"],
                ]
            )
    return Response(
        "\ufeff" + output.getvalue(),
        mimetype="text/csv",
        headers={
            "Content-Disposition": 'attachment; filename="revenuewatch-revenuecat-chart.csv"'
        },
    )


def analytics_endpoint():
    try:
        return jsonify(
            analytics_data(
                request.args.get("period", "shared"),
                request.args.get("aggregation", "m"),
                request.args.get("metric"),
            )
        )
    except ValueError as exc:
        return jsonify(error=str(exc)), 400


def transaction_params(args):
    params = args.to_dict()
    today = dt.datetime.now(dt.timezone.utc).date()
    period = params.get("period", "recent")
    if period == "recent":
        start, end = today - dt.timedelta(days=29), today
    elif period == "today":
        start = end = today
    elif period == "month":
        start, end = today.replace(day=1), today
    else:
        start, end, _ = period_range(period)
    params["start"] = start.isoformat()
    params["end"] = end.isoformat()
    for key, default, maximum in (("page", 1, 100000), ("limit", 25, 100)):
        raw = params.get(key, str(default))
        if not str(raw).isdigit() or not 1 <= int(raw) <= maximum:
            raise ValueError("Ungültiger Wert für " + key)
        params[key] = int(raw)
    if len(params.get("q", "")) > 255:
        raise ValueError("Suchbegriff ist zu lang")
    for key in ("store", "type", "country"):
        if len(params.get(key, "")) > 60:
            raise ValueError("Ungültiger Filter")
    return params


def transaction_status_endpoint():
    from .transactions import sync_status

    return jsonify(sync_status())


def transaction_list_endpoint():
    from .transactions import list_transactions

    try:
        return jsonify(list_transactions(transaction_params(request.args)))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400


def transaction_detail_endpoint(public_id):
    from .transactions import get_transaction

    if len(public_id) > 128 or not all(c.isalnum() or c in "-_" for c in public_id):
        return jsonify(error="Ungültige Umsatz-ID"), 400
    detail = get_transaction(public_id)
    if detail is None:
        return jsonify(error="Einzelumsatz nicht im lokalen Index gefunden"), 404
    return jsonify(detail)


def export():
    try:
        data = cached_dashboard(request.args.get("period", "shared"))
    except ValueError as exc:
        return jsonify(error=str(exc)), 400
    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(["source", "start", "end", "metric", "value", "currency", "basis"])
    period = data["period"]
    rc = data["revenuecat"]
    for metric in ("gross", "net", "transactions", "mrr", "active_subscriptions"):
        writer.writerow(
            [
                "RevenueCat",
                period["start"],
                period["end"],
                metric,
                rc.get(metric),
                "EUR" if metric in ("gross", "net", "mrr") else "",
                "model" if metric == "net" else "api",
            ]
        )
    writer.writerow(
        [
            "AdMob",
            period["start"],
            period["end"],
            "revenue",
            data["admob"]["revenue"],
            "EUR",
            "estimated CSV; empty means unavailable",
        ]
    )
    writer.writerow(
        [
            "combined",
            period["start"],
            period["end"],
            "revenue",
            data["combined"]["value"],
            "EUR",
            "gross subscriptions plus estimated ads; not payout",
        ]
    )
    for row in rc["daily"]:
        writer.writerow(
            [
                "RevenueCat",
                row["date"],
                row["date"],
                "revenue",
                row["value"],
                "EUR",
                "api",
            ]
        )
    aggregation = request.args.get("aggregation")
    if aggregation is not None:
        try:
            analytics = analytics_data(
                request.args.get("period", "shared"), aggregation
            )
        except ValueError as exc:
            return jsonify(error=str(exc)), 400
        for metric in analytics["metrics"]:
            for point in metric["points"]:
                writer.writerow(
                    [
                        "RevenueCat",
                        point["date"],
                        point["date"],
                        metric["id"],
                        point["value"],
                        metric["unit"],
                        "aggregation=" + aggregation + "; " + metric["description"],
                    ]
                )
    return Response(
        "\ufeff" + output.getvalue(),
        mimetype="text/csv",
        headers={
            "Content-Disposition": 'attachment; filename="revenuewatch-'
            + period["start"]
            + '.csv"'
        },
    )


class ProviderUnavailable(RuntimeError):
    pass


def asset(path):
    if Path(path).suffix.lower() not in {".js", ".css", ".svg"}:
        return "Not found", 404
    return send_from_directory(ROOT / "static", path)


def create_app(test_config=None):
    config.load_environment()
    application = Flask(__name__, static_folder=None)
    auth = auth_state()
    application.secret_key = auth["session_key"]
    application.config.update(
        MONETA_AUTH=auth,
        SESSION_COOKIE_HTTPONLY=True,
        SESSION_COOKIE_SAMESITE="Strict",
        PERMANENT_SESSION_LIFETIME=dt.timedelta(hours=12),
        MAX_CONTENT_LENGTH=4096,
    )
    if test_config:
        application.config.update(test_config)
    application.before_request(protect)
    application.after_request(headers)

    @application.errorhandler(ProviderUnavailable)
    def unavailable(exc):
        return jsonify(error=str(exc), status="unavailable"), 503

    application.add_url_rule("/login", view_func=login, methods=["GET", "POST"])
    application.add_url_rule("/", view_func=index, methods=["GET"])
    application.add_url_rule("/logo-options/", view_func=logo_options, methods=["GET"])
    application.add_url_rule("/logo-options/<path:filename>", view_func=logo_option_file, methods=["GET"])
    application.add_url_rule(
        "/assets/dark-glass.css", view_func=dark_glass_styles, methods=["GET"]
    )
    application.add_url_rule(
        "/assets/admob-charts.js", view_func=admob_chart_script, methods=["GET"]
    )
    application.add_url_rule(
        "/assets/platform/<name>.svg", view_func=platform_icon, methods=["GET"]
    )
    application.add_url_rule("/api/dashboard", view_func=dashboard, methods=["GET"])
    application.add_url_rule(
        "/api/admob-analytics", view_func=admob_analytics_endpoint, methods=["GET"]
    )
    application.add_url_rule(
        "/api/admob-export.csv", view_func=admob_export_endpoint, methods=["GET"]
    )
    application.add_url_rule("/assets/app.js", view_func=app_script, methods=["GET"])
    application.add_url_rule(
        "/api/revenuecat-overview",
        view_func=revenuecat_overview_endpoint,
        methods=["GET"],
    )
    application.add_url_rule(
        "/api/settings", view_func=settings_endpoint, methods=["GET"]
    )
    application.add_url_rule(
        "/api/settings/net-model", view_func=update_net_model_endpoint, methods=["POST"]
    )
    application.add_url_rule(
        "/api/analytics-export.csv",
        view_func=analytics_export_endpoint,
        methods=["GET"],
    )
    application.add_url_rule(
        "/api/analytics", view_func=analytics_endpoint, methods=["GET"]
    )
    application.add_url_rule(
        "/api/transactions/status",
        view_func=transaction_status_endpoint,
        methods=["GET"],
    )
    application.add_url_rule(
        "/api/transactions", view_func=transaction_list_endpoint, methods=["GET"]
    )
    application.add_url_rule(
        "/api/transactions/<public_id>",
        view_func=transaction_detail_endpoint,
        methods=["GET"],
    )
    application.add_url_rule("/api/export.csv", view_func=export, methods=["GET"])
    application.add_url_rule("/assets/<path:path>", view_func=asset, methods=["GET"])
    return application


app = create_app()
