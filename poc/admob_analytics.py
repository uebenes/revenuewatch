"""Compatibility entry point; implementation lives in moneta.admob."""

import sys
from moneta import admob as _implementation

sys.modules[__name__] = _implementation
