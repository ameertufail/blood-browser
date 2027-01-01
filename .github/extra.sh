b="$HOME/.local/bin/blood-browser"; rc=0
t() { n=$1; shift; if "$@" > /tmp/o.txt 2>&1; then echo "ok $n"; else echo "FAIL $n"; tail -25 /tmp/o.txt; rc=1; fi; }
t "service check" timeout 400 python3 tests/service/check.py "$b"
t "agent scripts" timeout 300 python3 tests/agent/scripts.py "$b"
t "flags reference" node tools/docs/reference.mjs --bin "$b"
t "file page" sh -c "'$b' eval file:///etc/hostname --storage-state-out /tmp/f.json --script 'try{localStorage.a=1}catch(e){e.name}' && cat /tmp/f.json && '$b' eval file:///etc/hostname --storage-state-in /tmp/f.json --script 1"
exit $rc
