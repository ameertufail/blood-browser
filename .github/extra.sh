#!/bin/bash
# Font choice of Chrome and Blood Browser for generic names, with different fonts installed.
set -u
B="$HOME/.local/bin/blood-browser"; W=$(mktemp -d); cd "$W"
sudo apt-get install -y -qq fonts-dejavu-core fonts-dejavu-extra fonts-noto-core fontconfig >/dev/null 2>&1
CH=$(command -v google-chrome || command -v chromium); "$CH" --version
cat > page.html <<'P'
<!doctype html><body><pre id=o></pre><script>
var T='The quick brown fox jumps over the lazy dog while five wizards',out=[];
['DEFAULT','ui-sans-serif','ui-sans-serif, system-ui, sans-serif','ui-sans-serif, sans-serif','"ui-sans-serif", monospace','ui-serif','ui-serif, sans-serif','ui-monospace','ui-monospace, monospace','ui-rounded','Nope','Nope, sans-serif','system-ui','sans-serif','serif','monospace','cursive','fantasy','Arial','Helvetica','"Times New Roman"','Times','"DejaVu Sans"','"DejaVu Serif"','"DejaVu Sans Mono"','"Liberation Sans"','"Liberation Serif"','"Noto Sans"','"Noto Serif"'].forEach(function(f){
 var s=document.createElement('span');s.style.cssText='white-space:pre;position:absolute;font-size:16px';if(f!='DEFAULT')s.style.fontFamily=f;s.textContent=T;document.body.appendChild(s);
 var r=s.getBoundingClientRect();out.push('M '+f.replace(/"/g,"'")+' | '+r.width.toFixed(1)+' '+r.height.toFixed(0));s.remove()});
document.getElementById('o').textContent=out.join('\n')</script></body>
P
conf() { # name dirs...
 n=$1; shift; { echo '<?xml version="1.0"?><!DOCTYPE fontconfig SYSTEM "fonts.dtd"><fontconfig>'; for d; do echo "<dir>$d</dir>"; done; echo "<cachedir>$W/cache-$n</cachedir><include>/etc/fonts/conf.d</include></fontconfig>"; } > $n.conf; }
mkdir -p dj lib ns; cp /usr/share/fonts/truetype/dejavu/DejaVu{Sans,Sans-Bold,SansMono,SansMono-Bold,Serif,Serif-Bold}.ttf dj/
cp /usr/share/fonts/truetype/liberation*/*.ttf lib/; cp /usr/share/fonts/truetype/noto/Noto{Sans,Serif}-{Regular,Bold}.ttf ns/
conf dejavu $W/dj; conf liberation $W/lib; conf both $W/dj $W/lib; conf noto $W/ns; conf djnoto $W/dj $W/ns; conf all $W/dj $W/lib $W/ns
fc-match --version 2>&1; grep -rl "ui-sans-serif\|system-ui" /etc/fonts/conf.d/ 
for n in dejavu liberation both noto djnoto all; do
 export FONTCONFIG_FILE=$W/$n.conf
 echo "== $n: ui-sans-serif=$(fc-match ui-sans-serif family) system-ui=$(fc-match system-ui family) TNR=$(fc-match 'Times New Roman' family) sans=$(fc-match sans family)"
 timeout 60 "$CH" --headless=new --no-sandbox --disable-gpu --user-data-dir=$W/u-$n --dump-dom "file://$W/page.html" 2>/dev/null | grep -o "M [^<]*|.*[0-9]" | sed 's/^<pre[^>]*>//' > c-$n
 timeout 60 "$B" eval --script 'document.getElementById("o").textContent' --html "$(cat page.html)" 2>e.txt | sed 's/\\n/\n/g;s/"$//;s/^"//' | grep '^M ' > b-$n; head -3 e.txt
 echo "   (chrome $(wc -l < c-$n), blood $(wc -l < b-$n) lines)"
 join -t'|' <(sed 's/^M //;s/ | /|/' c-$n | sort -t'|' -k1,1) <(sed 's/^M //;s/ | /|/' b-$n | sort -t'|' -k1,1) | awk -F'|' '{split($2,a," ");split($3,b," ");d=a[1]-b[1];if(d<0)d=-d;s=(d<2&&a[2]==b[2]);k=($1=="system-ui"||$1=="ui-sans-serif, system-ui, sans-serif"||$1=="sans-serif"||$1=="serif"||$1=="monospace"||$1~/, (sans-serif|monospace)$/);print (s?"ok ":(k?"OTHER ":"FAIL ")) n ": " $0}' n=$n | tee -a all.txt
done
unset FONTCONFIG_FILE
echo "== debian trixie, chromium with fonts-dejavu-core"
docker run --rm -v "$W:/w" debian:trixie bash -c 'apt-get update -qq >/dev/null; apt-get install -y -qq --no-install-recommends chromium fonts-dejavu-core fontconfig >/dev/null 2>&1; fc-list | sort; grep -l "ui-sans-serif" -r /etc/fonts /usr/share/fontconfig; fc-match ui-sans-serif; chromium --version; chromium --headless=new --no-sandbox --disable-gpu --dump-dom file:///w/page.html 2>/dev/null | grep -o "M [^<]*|.*[0-9]"'
! grep -q "^FAIL" all.txt && [ $(grep -c "^ok" all.txt) -gt 120 ]
