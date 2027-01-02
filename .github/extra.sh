#!/bin/bash
# The branch's own service test, with the built program.
uname -r; cat /sys/kernel/security/lsm; echo
if python3 -B tests/service/sandbox.py "$HOME/.local/bin/blood-browser" https://example.com/; then echo "ok sandbox.py"; else echo "FAIL sandbox.py"; exit 1; fi
