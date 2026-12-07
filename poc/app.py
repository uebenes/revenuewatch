"""Source-run entry point and backwards-compatible module alias."""

import sys
from moneta import web as _implementation

if __name__ == "__main__":
    from werkzeug.serving import run_simple
    from moneta.config import host, port

    run_simple(host(), port(), _implementation.app, use_reloader=False, threaded=True)
sys.modules[__name__] = _implementation
