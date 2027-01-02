#!/bin/bash
# Instructions of a page before and after, on a machine that can count them.
export PATH="$HOME/.blood/bin:$HOME/.local/bin:$PATH"; unset BLOOD_QUERY_V2_COLD
B="$HOME/.local/bin/blood-browser"; W=$PWD/bins; mkdir -p "$W"; rc=0
grep -m1 'model name' /proc/cpuinfo
sudo apt-get install -y -qq linux-tools-$(uname -r) >/dev/null 2>&1
sudo perf stat -e instructions:u true 2>&1 | grep -qE '[0-9] +instructions:u' || { echo "no instruction counter here"; exit 0; }
cp "$B" "$W/new"
S=pkg/engine/web/window_seed.blood
git checkout -q "$BASE" -- $S; ./install.sh build > b.txt 2>&1 && cp "$B" "$W/old" || { tail -20 b.txt; echo "FAIL build old"; exit 1; }
git checkout -q HEAD -- $S
cmp -s "$W/new" "$W/old" && { echo "FAIL the programs are the same"; exit 1; }
npm ci --prefix tests/cdp >/dev/null 2>&1; npm ci --prefix bench/color-animation >/dev/null 2>&1
for v in old new; do
  sudo mkdir -p /sys/fs/cgroup/b-$v
  printf '#!/bin/bash\necho $$ | sudo tee /sys/fs/cgroup/b-%s/cgroup.procs >/dev/null\nexec "%s" "$@"\n' $v "$W/$v" > "$W/run-$v"; chmod +x "$W/run-$v"
done
bench() { # name pages command...; BIN is replaced
  local name=$1 n=$2 v; shift 2
  for v in $ORDER; do
    sudo perf stat -a -x, -e instructions:u,instructions:k -G b-$v,b-$v -o ins.txt -- sudo -u "$USER" env "PATH=$PATH" "${@/BIN/$W/run-$v}" > out.txt 2>err.txt || { echo "FAIL $name $v"; tail -5 err.txt; rc=1; continue; }
    sudo cat ins.txt | awk -F, -v n=$n -v h="row $name $v" '/instructions:u/{u=$1}/instructions:k/{k=$1}END{printf "%s %.0f %.0f\n",h,u/n,k/n}' | tee -a rows.txt
  done
}
: > rows.txt; USER=$(id -un)
for i in $(seq 1 12); do
  if [ $((i % 2)) = 0 ]; then ORDER="old new"; else ORDER="new old"; fi
  bench pw-1 80 node tests/cdp/session-speed.mjs BIN pw 80 1
  bench pp-1 80 node tests/cdp/session-speed.mjs BIN pp 80 1
  bench pw-4 120 node tests/cdp/session-speed.mjs BIN pw 120 4
  [ $i -gt 5 ] || bench fields-react 40 node tests/cdp/live-speed.mjs fields-react-0-40-4-300 1 BIN
done
python3 - <<'Y'
import collections,statistics as s
d=collections.defaultdict(list)
for l in open('rows.txt'):
    a=l.split(); u,k=float(a[3]),float(a[4]); d[a[1],a[2],'user'].append(u); d[a[1],a[2],'user+kernel'].append(u+k)
for n in dict.fromkeys(x[0] for x in d):
    for m in ('user','user+kernel'):
        o,w=d[n,'old',m],d[n,'new',m]; r=[y/x-1 for x,y in zip(o,w)]
        print(f'RESULT {n} {m}: old {s.median(o)/1e6:.2f}M new {s.median(w)/1e6:.2f}M ({s.median(r)*100:+.2f}%, lower {sum(y<x for x,y in zip(o,w))}/{len(r)})')
Y
[ $rc = 0 ] && echo "ok measured"
exit $rc
