"""Compatibility entry point; implementation lives in moneta.sync."""

import sys
from moneta import sync as _implementation

if __name__ == "__main__":
    raise SystemExit(_implementation.main())
sys.modules[__name__] = _implementation
