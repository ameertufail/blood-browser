#!/bin/bash
# CPU time, instructions and memory of indirect eval with main's compiler and with the new one.
set -u
F="pkg/engine/js/ast.blood pkg/engine/js/bytecode.blood pkg/engine/js/lexical.blood pkg/engine/js/parser.blood"
W=$(mktemp -d); cp -L "$HOME/.local/bin/blood-browser" $W/new
git checkout -q "$BASE" -- $F && ./install.sh build > $W/b.txt 2>&1 || { tail -5 $W/b.txt; echo "FAIL old build"; exit 1; }
cp -L "$HOME/.local/bin/blood-browser" $W/old; git checkout -q HEAD -- $F
cmp -s $W/old $W/new && { echo "FAIL same program"; exit 1; }
cat $W/old > $W/again; chmod +x $W/again; sync
sudo apt-get install -y -qq valgrind >/dev/null 2>&1
cat > $W/m.py <<'E2'
import sys,os,json,subprocess,statistics as s,re,glob
W=sys.argv[1]; D='<!doctype html><title>-</title><body>'
js=lambda t: json.dumps(t).replace('</','<\\/')
ev=lambda t: '<script>(0,eval)('+js(t)+')</script>'
fib="function fib(n){return n<2?n:fib(n-1)+fib(n-2)};var r=0;for(var i=0;i<6;i++)r+=fib(25);document.body.textContent=r"
K=[open(f,encoding='utf8').read() for f in sorted(glob.glob('bench/js/kernels/*.js'))]
P={'issue-eval':D+ev(fib),'issue-script':D+'<script>'+fib+'</script>',
 'kernels':D+''.join(map(ev,K))+'<script>document.body.textContent="done"</script>',
 'once':D+"<script>var x=1,t=0;for(let i=0;i<3000;i++)t+=(0,eval)('var o=x+'+i+';o*2');document.body.textContent=t</script>",
 'once-kept':D+"<script>var x=1,k=[];for(let i=0;i<3000;i++)k.push((0,eval)('var o=x;(function(){return x+'+i+'})'));document.body.textContent=k.reduce((a,f)=>a+f(),0)</script>"}
for n,t in P.items(): open(W+'/'+n+'.html','w',encoding='utf8').write(t)
def cmd(v,p): return [W+'/'+v,'text','file://'+W+'/'+p+'.html','--timeout','60000']
def run(v,p):
    o=open(W+'/out','wb'); q=subprocess.Popen(cmd(v,p),stdout=o,stderr=subprocess.DEVNULL); _,st,u=os.wait4(q.pid,0); q.returncode=st
    t=(open(W+'/out',encoding='utf8').read(),)
    return st,u.ru_utime*1000,u.ru_maxrss,t
bad=0
V=['old','new','again']
for p in P:
    T={v:[] for v in V}; M={v:[] for v in V}; X=set()
    for r in range(4 if p=='kernels' else 40):
        for j in range(3):
            v=V[(j+r)%3]; st,ms,kb,t=run(v,p); T[v].append(ms); M[v].append(kb); X.add((st,)+t)
    good=len(X)==1 and next(iter(X))[0]==0 and next(iter(X))[1].strip()!=''
    if not good: bad=1
    print('ok' if good else 'FAIL',p,'same text',str(X)[:300])
    print('CPU user ms',p,{v:round(s.median(T[v]),1) for v in V},'peak KB',{v:int(s.median(M[v])) for v in V})
for p in P:
    if p=='kernels': continue
    c=[]
    for v in V[:2]:
        r=subprocess.run(['valgrind','--tool=callgrind','--callgrind-out-file=/dev/null']+cmd(v,p),capture_output=True,text=True,errors='replace')
        m=re.search(r'Collected : (\d+)',r.stderr); c.append(int(m[1]) if m else 0)
    print('INSTRUCTIONS',p,c,'change %.2f%%'%((c[1]-c[0])*100/c[0]) if c[0] else 'none')
sys.stdout.flush(); os._exit(bad)
E2
python3 $W/m.py $W; exit $?
