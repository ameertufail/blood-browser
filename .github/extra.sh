#!/bin/bash
B="$HOME/.local/bin/blood-browser"; rc=0
if node tests/usecases/run.mjs --bin "$B" --jobs 1 --match '^retries/' > u.txt 2>&1; then echo "ok retries use cases"; else echo "FAIL retries use cases"; rc=1; fi
tail -40 u.txt
if python3 tests/service/check.py "$B" > s.txt 2>&1; then echo "ok service check"; else echo "FAIL service check"; rc=1; fi
tail -25 s.txt
exit $rc
