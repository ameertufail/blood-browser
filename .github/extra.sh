#!/bin/bash
# Review: failing jar and file writes, closed pipes, and peak memory, main against the change.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
B="$HOME/.local/bin/blood-browser"; W=$PWD/bins; mkdir -p "$W"; rc=0
cp "$B" "$W/new"
for s in $SRC; do git checkout -q "$BASE" -- "$s"; done
./install.sh build > b1.txt 2>&1 && cp "$B" "$W/old" || { tail -20 b1.txt; echo "FAIL old build"; exit 1; }
git checkout -q HEAD -- $SRC
cmp -s "$W/new" "$W/old" && { echo "FAIL the programs are the same"; rc=1; }
cat > check.py <<'P'
import os, statistics, subprocess, sys
W = sys.argv[1]; bad = 0
def ok(name, good, more=''):
    global bad
    print(('ok ' if good else 'FAIL ') + name + ('' if good else f' {more}')); bad |= not good
def run(v, *a): return subprocess.run([f'{W}/{v}', *a], stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=60)
rows = 'file://' + os.path.abspath('tests/bench/rows.html')
open('big.html', 'w').write('<title>b</title>' + '<p class=a>some text here</p>' * 60000)
big = 'file://' + os.path.abspath('big.html')
page = 'data:text/html,<p>hello'
for name, args in {'jar in a missing folder': ['text', page, '--cookie-jar', '/nope/jar.json'], 'output in a missing folder': ['text', page, '-o', '/nope/o.txt'],
                   'output to a full device': ['text', page, '-o', '/dev/full'], 'big page, failed jar': ['text', rows, '--cookie-jar', '/nope/jar.json']}.items():
    o, n = run('old', *args), run('new', *args)
    print('INFO', name, n.returncode, n.stdout[:60], n.stderr[-200:])
    ok(f'{name} (exit {n.returncode})', n.returncode != 0 and (o.returncode, o.stdout, o.stderr) == (n.returncode, n.stdout, n.stderr), f'{o} {n}'[:600])
def closed(v):
    r, w = os.pipe(); p = subprocess.Popen([f'{W}/{v}', 'html', big], stdout=w, stderr=subprocess.PIPE); os.close(w); os.read(r, 1); os.close(r)
    e = p.communicate(timeout=60)[1]; return p.returncode, e
o, n = closed('old'), closed('new')
ok(f'reader goes away {n}', o == n, f'{o} {n}')
def peak(v, args):
    with open('out.bin', 'wb') as f:
        p = subprocess.Popen([f'{W}/{v}', *args], stdout=f, stderr=subprocess.DEVNULL); _, st, ru = os.wait4(p.pid, 0); p.returncode = 0
    assert st == 0, args
    return ru.ru_maxrss / 1024
for name, args in {'rows render': ['render', rows, '--json', '--outputs', 'screenshot,markdown,html,text'], 'rows html': ['html', rows], 'big html --json': ['html', '--json', big],
                   'big render': ['render', big, '--json', '--outputs', 'screenshot,markdown,html,text'], 'small text': ['text', page]}.items():
    d = {'old': [], 'new': []}
    for i in range(11):
        for v in d: d[v].append(peak(v, args))
    o, n = (statistics.median(d[v]) for v in ('old', 'new'))
    print(f'RESULT peak memory {name}: old {o:.1f} MiB new {n:.1f} MiB ({(n/o-1)*100:+.1f}%), output {os.path.getsize("out.bin")} bytes')
sys.exit(bad)
P
python3 check.py "$W" || rc=1
exit $rc
