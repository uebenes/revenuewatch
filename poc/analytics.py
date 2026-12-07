"""Compatibility entry point; implementation lives in moneta.analytics."""

import sys
from moneta import analytics as _implementation

sys.modules[__name__] = _implementation
