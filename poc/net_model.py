"""Compatibility entry point; implementation lives in moneta.net_model."""

import sys
from moneta import net_model as _implementation

sys.modules[__name__] = _implementation
