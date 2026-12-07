"""Compatibility entry point; implementation lives in moneta.transactions."""

import sys
from moneta import transactions as _implementation

sys.modules[__name__] = _implementation
