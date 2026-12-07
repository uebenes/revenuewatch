"""Persisted RevenueWatch-only management assumptions; never alters provider amounts."""

import json
import math
import os
from pathlib import Path
import threading

from .config import data_dir

CONFIG_PATH = data_dir() / "net-model.json"
_INITIAL_CONFIG_PATH = CONFIG_PATH


def config_path():
    if CONFIG_PATH != _INITIAL_CONFIG_PATH:
        return CONFIG_PATH
    return (
        Path(os.getenv("MONETA_DATA_DIR", str(CONFIG_PATH.parent))).expanduser()
        / CONFIG_PATH.name
    )


LOCK = threading.RLock()
DEFAULTS = {"vat_percent": 19.0, "store_fee_percent": 15.0}


def validate(values):
    if not isinstance(values, dict) or set(values) != set(DEFAULTS):
        raise ValueError("MwSt. und Store-Gebühr müssen angegeben werden")
    result = {}
    for key in DEFAULTS:
        value = values[key]
        if (
            isinstance(value, bool)
            or not isinstance(value, (int, float))
            or not math.isfinite(value)
            or not 0 <= value <= 100
        ):
            raise ValueError("Prozentsätze müssen zwischen 0 und 100 liegen")
        result[key] = float(value)
    return result


def current_model():
    with LOCK:
        if config_path().exists():
            values = validate(json.loads(config_path().read_text()))
        else:
            values = dict(DEFAULTS)
    return {
        **values,
        "vat": values["vat_percent"] / 100,
        "store_fee": values["store_fee_percent"] / 100,
    }


def save_model(values):
    values = validate(values)
    with LOCK:
        config_path().parent.mkdir(parents=True, exist_ok=True, mode=0o700)
        config_path().parent.chmod(0o700)
        tmp = config_path().with_suffix(".tmp")
        fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(fd, "w") as f:
            json.dump(values, f)
            f.flush()
            os.fsync(f.fileno())
        tmp.chmod(0o600)
        tmp.replace(config_path())
    return current_model()


def modeled_net(gross, model=None):
    if gross is None:
        return None
    model = model or current_model()
    return gross / (1 + model["vat"]) * (1 - model["store_fee"])


def model_description(model=None):
    model = model or current_model()
    return f"Brutto ÷ (1 + {model['vat_percent']:g} % MwSt.) × (1 − {model['store_fee_percent']:g} % Store-Gebühr). Modell, keine Auszahlung."
