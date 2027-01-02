# Levels for each kind of native on a real Linux build, at 8, 12 and 64 MB and an unlimited stack.
# Every recursion here runs away. At its deepest point it calls what needs the most stack below it (layout of nested
# inline blocks, a regular expression of 50,000 groups). Each has its own process, so a crash names its kind and size.
# (Where not even that call fits, the next level up makes it. Clicks are left out: events nest 64 deep at most.)
# Passes when each ends in a RangeError with the page still answering. kB/level comes from 8 against 12 MB.
B=${B:-$HOME/.local/bin/blood-browser}
kinds='forEach map reduce sort replace reflect getter reflectGet toPrimitive iterator constructor proxy eval generator mixed'
cat > l.js <<'J'
(()=>{var go,g,d=0,low=0,tail='no tail';const box=document.getElementById('box');
const K={forEach:()=>[1].forEach(g),map:()=>[1].map(g),reduce:()=>[1,2].reduce(g),sort:()=>[2,1].sort(g),replace:()=>'ab'.replace(/a/,g),
reflect:()=>Reflect.apply(g,1,[]),getter:()=>({get a(){return g()}}).a,reflectGet:()=>Reflect.get({get a(){return g()}},'a'),
toPrimitive:()=>+{[Symbol.toPrimitive]:()=>g()},iterator:()=>[...{[Symbol.iterator]:()=>g()}],constructor:(()=>{class A{constructor(){g()}}class B extends A{constructor(){super(...[1,2])}}return()=>new B})(),
proxy:()=>new Proxy({},{get:g}).x,eval:()=>{globalThis.gg=g;return (0,eval)('gg()')},generator:()=>[...(function*(){yield g()})()]};
let turn=0;const all=['sort','replace','toPrimitive','proxy','eval','constructor','forEach'];K.mixed=()=>K[all[turn++%all.length]]();
const heavy=()=>{const r=[];for(const h of [()=>{box.innerHTML='<div style="display:inline-block">'.repeat(400);return box.offsetHeight>=0},()=>new RegExp('('.repeat(5e4)+')'.repeat(5e4)).test('a')]){try{h();r.push('ok')}catch(e){r.push(e.name)}}return r.join('+')};
go=K['KIND'];g=()=>{d++;try{return go()}catch(e){if(!low){try{tail=heavy();low=tail==='ok+SyntaxError'}catch(_){}}throw e}};
let end='returned';try{g()}catch(e){end=e.name}
let again=0;try{[1].forEach(()=>again=1)}catch(e){}
return [d,end,tail,again].join(' ')})()
J
rc=0; : > levels.txt
for s in 8192 12288 65536 unlimited; do
  (ulimit -s $s) 2>/dev/null || { echo "$s: not allowed here"; continue; }
  for k in $kinds; do
    sed "s/KIND/$k/" l.js > k.js
    (ulimit -s $s; exec timeout 120 "$B" eval --html '<div id=box></div>' --script "$(cat k.js)") > o 2> err; c=$?
    got=$(tr -d '"\n' < o | head -c 200); set -- $got
    if [ $c = 0 ] && [ "$2" = RangeError ] && [ "$3" = ok+SyntaxError ] && [ "$4" = 1 ]; then ok=ok; else ok=FAIL; rc=1; fi
    echo "$ok $s $k exit $c: $got $(head -c 200 err | tr '\n' ' ')"
    echo "$s $k ${1:-0}" >> levels.txt
  done
done
echo 'kB a level, from 8 to 12 MB (meaningless if the 16,000 script frames were the end):'
awk '$1==8192{a[$2]=$3} $1==12288&&$3>a[$2]{printf "%s %.2f\n",$2,4096/($3-a[$2])}' levels.txt
# The case of the issue, on a stack that has room for it.
cat > i.js <<'J'
(()=>{function f(n){let r=0;[0].forEach(()=>{r=n?f(n-1)+1:0});return r}
let o=[];for(const n of [200,300,400,500,2000]){try{o.push(n+':'+f(n))}catch(e){o.push(n+':'+e.name)}}return o.join(' | ')})()
J
for s in 8192 65536; do (ulimit -s $s 2>/dev/null || exit 0; echo "issue at $s: $(timeout 120 "$B" eval --html '<p>' --script "$(cat i.js)" 2>&1 | head -c 300)"); done
if sh tests/jsjit/check.sh > c.txt 2>&1; then echo "jsjit check passed (Linux, and compiled for Windows)"; else echo "jsjit check FAILED"; tail -15 c.txt; rc=1; fi
# The 500-level check has to notice a program that ends without an answer. This stand-in runs the real program,
# except for that one call, which ends as told. Run after the real thing, with the branch's check and the PR's old one.
cat > fake.sh <<F
#!/bin/bash
for a in "\$@"; do case "\$a" in *"return bad.join()"*) printf '%s' "\$FAKE_OUT"; exit "\$FAKE_CODE";; esac; done
exec "$B" "\$@"
F
chmod +x fake.sh
probe() { FAKE_OUT=$2 FAKE_CODE=$3 node "$1" "$PWD/fake.sh" > p.txt 2>&1; c=$?; others=$(grep '^FAIL' p.txt | grep -vc '500 levels'); line=$(grep '500 levels' p.txt | cut -c1-90); echo "probe $1 out='$2' code=$3: exit $c, other failures $others: $line"; }
want() { if [ "$(echo "$line" | cut -c1-4)" = "$1" ] && [ "$others" = 0 ]; then echo "ok probe"; else echo "FAIL probe wanted $1"; rc=1; fi; }
probe tests/smoke/depth.mjs '' 42; want FAIL
probe tests/smoke/depth.mjs '' 0; want FAIL
probe tests/smoke/depth.mjs '""' 42; want FAIL
probe tests/smoke/depth.mjs '""' 0; want 'ok  '
sed "s/r.code === 0 \&\& got === '\"\"'/got === ''/" tests/smoke/depth.mjs > tests/smoke/depth-old.mjs
cmp -s tests/smoke/depth.mjs tests/smoke/depth-old.mjs && { echo "FAIL old check not rebuilt"; rc=1; }
probe tests/smoke/depth-old.mjs '' 42; want 'ok  '
exit $rc
