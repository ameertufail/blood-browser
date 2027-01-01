#!/bin/bash
# Old test and new tests in one file on one machine: times, and whether both notice a broken index.
exec > >(tee /proc/$PPID/fd/1) 2>&1 # seen at once, also if the job is cut off
export BLOOD_NO_VERDICT_CACHE=1 BLOOD_TEST_VM=1
F=pkg/engine/web/geom_index_tests.blood; X=pkg/engine/web/geom_index.blood; rc=0
OLD='web.the index finds what looking at every box finds, on random pages and while they scroll and change'
N='web.the index finds what looking at every box finds while random pages scroll and change,'
base=$(git log --format=%H -1 --skip=1 -- "$F"); git cat-file -e "$base" || exit 1
git show "$base:$F" | awk '/^test "the index finds what looking/{p=1} p{print} p&&/^}$/{exit}' > old.txt
grep -q '0u64..60' old.txt || { echo "FAIL old test not found in $base"; exit 1; }
{ echo; cat old.txt; } >> "$F"
run() { l=$1; shift; s=$(date +%s.%N); timeout 25m "$@" > o.txt 2>&1; c=$?; e=$(date +%s.%N)
  echo "== $l: exit $c, wall $(echo "$e - $s" | bc) s"; sed 's/^/   /' o.txt | cut -c1-240 | grep -vE 'word|<div|<span' | tail -${T:-14}; return $c; }
old() { run "$1" blood test "$OLD" --engine native --slowest 5 "--timeout=$OLD=240"; }
new() { run "$1" blood test --exact -k "$N first seed" -k "$N second seed" -k "$N third seed" -k "$N fourth seed" --engine native --slowest 5; }
nproc
old "warm up"
for i in 1 2 3; do old "old $i"; new "new $i" && echo "ok new $i" || { echo "FAIL new $i"; rc=1; }; done
cp "$X" x.orig
mutant() { cp x.orig "$X"; python3 - "$X" "$2" "$3" <<'P'
import sys
p,a,b=sys.argv[1:]; s=open(p).read(); assert s.count(a)==1,(a,s.count(a)); open(p,'w').write(s.replace(a,b))
P
  [ $? = 0 ] || { echo "FAIL mutant $1 not made"; rc=1; return; }
  T=6; old "mutant $1 old"; o=$?; new "mutant $1 new"; n=$?; unset T; echo "mutant $1: old exit $o, new exit $n"; }
mutant level 'if bits & H_LAYER != 0 && level_of(h, i, s) != level_of(h, i, ix.style[b]) { return false }' ''
mutant turn 'if bits & H_TURNS != 0 { again = true }' ''
mutant scroll 'if !whole { h.view.solves += 1 }' ''
cp x.orig "$X"
exit $rc
