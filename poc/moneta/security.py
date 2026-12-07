"""Trusted-peer/host policy and private local authentication state."""

import ipaddress
import json
import os
import secrets
from flask import request, session, redirect, jsonify, current_app
from werkzeug.security import generate_password_hash
from . import config


def auth_state():
    private = config.private_dir()
    path = private / "auth.json"
    if not path.exists():
        password = secrets.token_urlsafe(18)
        state = {
            "session_key": secrets.token_hex(32),
            "password_hash": generate_password_hash(password),
        }
        from .transactions import private_write

        private_write(path, state)
        handoff = private / "Zugang.txt"
        fd = os.open(handoff, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
        with os.fdopen(fd, "w") as stream:
            stream.write("RevenueWatch private local access\nPassword: " + password + "\n")
    path.chmod(0o600)
    return json.loads(path.read_text())


def protect():
    from urllib.parse import urlsplit

    hostname = urlsplit("//" + request.host).hostname
    if hostname not in config.allowed_hosts():
        return "Host nicht erlaubt", 400
    if os.getenv("MONETA_LAN_NO_AUTH") == "1":
        try:
            peer = ipaddress.ip_address(request.remote_addr or "")
            trusted = any(
                peer in ipaddress.ip_network(n.strip())
                for n in config.trusted_networks()
                if n.strip()
            )
        except ValueError:
            trusted = False
        if not trusted:
            return "Nur im privaten Heimnetz erreichbar", 403
        if request.endpoint == "login":
            return redirect("/")
        return None
    if request.endpoint == "login":
        return None
    if not session.get("authenticated"):
        if request.path.startswith("/api/"):
            return jsonify(error="Anmeldung erforderlich"), 401
        return redirect("/login")
