"""Portable configuration. Environment is read at use time for embedders/tests."""

import os
from pathlib import Path
from .providers.revenuecat import load_env_file

ROOT = Path(__file__).resolve().parent.parent


def load_environment():
    load_env_file(Path(os.getenv("MONETA_ENV_FILE", str(ROOT / ".env"))).expanduser())


def data_dir():
    return Path(os.getenv("MONETA_DATA_DIR", "~/.config/revenue-cockpit")).expanduser()


def admob_csv():
    return Path(
        os.getenv("MONETA_ADMOB_CSV", str(ROOT / "data/admob_monthly.csv"))
    ).expanduser()


def private_dir(path=None):
    path = Path(path or data_dir())
    path.mkdir(parents=True, exist_ok=True, mode=0o700)
    path.chmod(0o700)
    return path


def host():
    return os.getenv("MONETA_HOST", "127.0.0.1")


def port():
    return int(os.getenv("MONETA_PORT", "8791"))


def allowed_hosts():
    return {
        h.strip().lower()
        for h in os.getenv(
            "MONETA_ALLOWED_HOSTS", "localhost,127.0.0.1," + host()
        ).split(",")
        if h.strip()
    }


def trusted_networks():
    return os.getenv("MONETA_TRUSTED_NETWORKS", "127.0.0.0/8,::1/128").split(",")
