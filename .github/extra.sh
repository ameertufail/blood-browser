#!/bin/bash
# Same URLPattern calls in the built program and in release 0.1.14; results are printed compressed for a comparison with Edge.
B=$HOME/.local/bin/blood-browser; cd "$(mktemp -d)"
curl -sSfL https://github.com/context-dot-dev/blood-browser/releases/download/v0.1.14/blood-browser-linux-x64.gz | gunzip > old; chmod +x old
base64 -d <<'X' | gunzip > c.js
H4sIAAAAAAAC/91d25LbxhF9d5X/gSYjEQCXACnJEYU1BV1KLldsxyrZKSchVjJAYrW0lheBoEQtFqm85g/ykCo/7z/kbX8on5C5AjPADAAOqLUTeU0MZvp0
9/T0TDfumqaPH8affjJdLTdRa7WNxpOTY7r79XjSXoeraDVdnbeP2ttNEC69RQCKa2+zeb8KZ6B4ttpEtHYVRqgxOiM1m8ALp2eQytuctSHn0+1yGs1Xy9Zr
bb6cR0e+twn0+DyIWuFxFH6IseT1eBm8b/3pxTfPvSgCUhGtfhyOvzZP5+egRnszfrievDn5bDzuGl3dXHhrWPWm1x13e7BBN39ezZdat9XVk6kXTc80ICYc
d5+9eNHq9gITKpiA/prr7eZM6z4HlX/4/rs/mpsonC9fz08/YJG9bqv/ELSFesLovsC6z5frbVRUfidU3gx2wVTDENCRnfM1VXoH1DVRQ14F1PI6XG3XG53p
kN1dbs/Pu3X69a28X4IGqBvf41Wo4U5tWqvT1qRtTb3T6yswoJbX8tHGMk0rKxm0lNbY8xktk6Jp79DGwlvQAjfXV6QZbFz31Y4U411CSlgsrLq+QnVw61DZ
sWkmpBwjlRIn3SFUiEGqb6q265qocOv+s9PVCpZAH29N797yHqDqiwtC5lD6Di506L7r+kQ17fpKh0W6jUFdgroSe6hfPtUc7JlQf8wiIqyWcNsCtsUWRvLv
BOCPdpPdi70kRvxwE6786YuHbju+fJmkO5cvMbHrJlj6ZHcCN//55Z9/x0iDGUN7l+3ECd3irsfIrrDko/IUqH+ig5kc0ylvbxL9WOA2My/yAA7bF/xpoHR5
FkXAr+HiAArxBjPLoGvicXjEWtdXXTh8wOuISLIw2ZujVPpaLP3tGA29Q7bYc70u+nXbeINHF48pHeKYDNDbsf0ObW49JV7h/YQGCo0QGj2gUwyUwusdsgLY
g4seLIsmkn/97+lZEJozuEw+uf7X06+evcA7hsm12Rt+P37//j3waK5ueOe+OQD/GUx5CMqD3f1TVCBdvmT6aJGe2mh76x4k82EHnzzNGE9AO/gbnmTlx0/A
j71kanZ/gTsx2fP8E+giu2W/70NG/TfvPMyMqgyJSTlJW+LpWUKlUqMCPyF0Om4Aa5V3/UuAdzwTzVsoiAjwXqG++PZoQAeERic6JKnXEJdk20XD9DPrMTZn
skeZGfEagT3K3qaeQ3SgcTPVgQRPmUygPRi6AdqMBnDeeKgEne0B/AcFjAbINUfxAFp7BEdeGw0uR0MdG3DkugM6U0BYlk1MNAcB+Vc//PD8e5udi2S9PIta
0Rq6FdSBLGueTeyA2l2AKMxJJI2zN5GElGkP7t27286PCEdBCGQq25a1M1fhaxyPnOurDtEWt2Wzg8Qp2gDG015fXz3C4DQYQGcA/QGrUovjw5I5gFMnXX82
vG5zpFu2DtJAmRyxdUQeVwk5gorUEdmVgasvEMKZPoRVZNVpAzMQGrjwtDt0N3VAMKRgzFL/A7uPkDLpEFA3YMbgKBbsQLdMd5gids90FzkxJ4CYJDcLWWtc
X2VGSslQ4GANKSY7AzJzFnf8zpS1EVz9wC5MO0GGZhdG2qe+lDEBcrDalSCWBvbMRs6XcQIDMuXHcGKDBfUkVzewBzZcc/nhz3d26PF95cn5PSbAiPpxfQU7
Yo8stJyRoWwnwNEXWpwczaGvL7Scd7vbwSB4gPK75Eg0K6HV9OMCDsaYxw8kmALg6eMvr/8hJIZ8Rg8KgDTpLGB8Ma3RhDIlLfVoiCP+IOiinya1vO/61n0I
Jcbn5z2O9ow6adi32hDw6SeW1QqDd/PgfRB2N61gB0JnawoGfiPK6j2auBsoITVIAogqY6geSVRxQouSXZAq+rjS9nu4pm/jPNgzbZJNajsYL2LLSwy0BZ3s
kdTVpjmsQ4ljH+bq6NAAHRGgH4sePEAGNgxCKNSZBs6vjQQfOxjkoARl3kgtsJzj44kYlRDdLfjT2+FmvPWOkfRL+IMS5d+RpD72QcKMKRFv17U8ws5K6KEK
OLywyZEGKGelIbFReqhie8mQFnDSDg47wJ8FlUApN/j7QDMGLp1ecPvF2JR31k0+5oB1Q5hnGOCQ1FuszwPICA6PAfJKvgoNJSnTFjSSICtNDJ5WA4np5ULP
MYXZakyqElL37M+Pv33+zTOGbwx2k3TfwOsRHOu0BHI8XPD6Bsn6sEcgE4uyvQW3n9kNasToCOaLyDje2PZvT8cGcThvjJwcbIDjZA7o3b6+QjQdeHwB/3dQ
vhbf9rP8jzkoWDB7+ZF0AHMgcdbOHzuAPcmKbcEIT2MPghUIJzCSWLJW4kM9nyZjTKhqH8njXYEcx8h9EGgx2AsBTxfsQW7sRc1pn8ZuTEVzB3kP7dGQcoXj
1RYmkT4aWZilyRs74kZnipuBzcgJFQmeVhsmiekGhBhZI8ztWf/hYVxazLWkR4IpBuRkGSMEyXNj5zk9HkhzySM+8UfHHGRQSIqZJ+Ga7wzZ5tNca04ASmsL
BCSy5joPB4BdP1EumD9GyYIxAmFWosAKI3uiue5MpyevEovu4jYSyTxCusPRC+6A8JCD8qw0TwcVfnaiCTceKIbkaYZtshZlfQeLL5KfP5ATHEUgv8D1dMqA
ekvgfbR+UX5omNevndMhRs1JQQkZ0xhQJHQc8Rj+OJ5MJnF2OttutS3g9JbvhSA3PmrJ22Dj/khlYGg1gPreRR10am4aOqerRUrRDI5UqKN/eqkBtDF82ket
BgOxJ9O69pK0Aa4kgsBqgVEajmRT/pV45+02CD900PUc9UmgIuawo6/UUXotjCIglxtW6/9Vlxrz6lcbMlBPLmSC2lV0FoRIEGIFZdFaIvi3M743qbiT8e+w
TP9He5N3JfX4d1hZYjPfpAIM8Q2KrU4SGshDhvzoI3oTgj5S2nFzivCMbkKn31beJGaU+s2vp0Ztc9jqx0fa5KXrWic9R1dkUCp7vpwFO/MsWpw30N5SxZZ1
G54DUOuwoWrpCpEV6ZjRAFsqWkmmojAVWRWj32Ak68ArLFvJogG2Auo06LVzcJmqwAa61hyeXgM79T6WbGW5qsDqvhoN7GQ0tJPq5DdU7WSo2QlOV9V5ZzgN
AkeTSWA4DUOHymphqIDKe6rWRVVxqoOpPpYq4ipEqa59Rq+BrzZZNI1eQ19VWXGNnqKvKi3TRk/VVxUXd6On7qs9BV/tqfmqavwxmiTkTQKX0TQlV4l6hqHo
q0qh0lA+AlAMsEaDwGwo+Or+mBgObqLmctXYcq8pxyvLrQI6TXrrNO2uo9pfR7nDvSYdropgjRlcKDNQl1yFNJpYzGhqMaOpxQxVi9VaH5krMVp6Fy857KdE
6ZN+ZUTpM4BlROw1nhJOmbpSouzSj1wYuQokF8R03k6JRBepOGuz5ijC2NbcIGUGEkhjWjkYa7IijG2Vu4RInMyXMsMWUVkbryIxtEA90sKrxprd3d4ZDkf7
2ZzH1DN4Tk4ta/OYmqbOC6phZx5SZeScVjUsfPfeYLCvhVlMXQtzcmpamMXUtjAvqJaFWUi1hTmtqizMnSdl6tnZsB8sECOABn32moKwSTCczFMWxQEVaClr
VsCSB2frYVmfKeica6zAyhfXGnI5nSuwrM/Cu9ABSX+28Nh7N1iSlAN/1ayMpB4PelHO3c5Gd2fgN/DvoCvLbfaCs6BVgG5hgrYscvNU0thdk8yuS+cBCv/e
APzOBgNfThgFm8hC1KPBEPxOP6fUAjrpOmOztsoJgy82ACSy21nQLSuEBj7xJprLQroDcovvDJiDjIOwbB2S3XAA/9XhmFLmrN/cYvjB1kZjUETuR+VGNbnt
6pE5NelcV0DIRSRSN1++887nszIzbljr3Lt31yi9zYshrMvTQLdr1+A5xIQqd8yalXdAXpQeyMFHJKTHcoJgxrcWI5KkXQmdD2h7oEvMpnx/+yHuQjJN6WhK
dTIVbrs8nNpqQi1VceS0WiWang8oSDbrdbbkDIzr7sfiI6jgN5PeSHaz5yX2dNW9+duwgO9+aigCMykedL0dF5a9XGN+5ZE1K2D5Ja8CS4/wCvoyDSUY8SmP
CjmcfiUYNt55/mob5e+H1vxzb/nmcrPahtNgtpqSCI6JbdTYFjHDD6a3ck6xXfhBqE0G/QcnPcoJPf44+v39z+8OHohvUNVcd1FyEg96yWey6PmZfJWHrxSR
oOwyVCxDxWUoTYbSxKPxs/fO20zD+bowJO+8sLVrjVvDY1HWUhMn0POgfBV7wqwUGcyukqBBH7rMAPpHNRkrGC1aNya5nO8e6NzjclzqIlqhlZ9AS0oZiprs
0WA0gHgH4DvoPnzxiTjuAQ2qO1npat1kjSSlJzg4kUclgJtThzlD0s5FRbaJedCae6kCJLWBt82208iyg+VsvZovozYXbDdb35THdOE93VS6MGDjVim4Uwru
lIORgUrFY99xarDpVLOp0MZqZAirkSUso5lww3WbMUDpXTkLePtqHS5VqtTgowEa/TBcDqBNjC7AH4TLAbSpcHIKRUkYudUky8poRUaDX1tWRkVFxXBp4Rej
0r4I+sGziBFZUpdJTNuTJipoUAXdORwLDZHpdZlotF1vasjYTBpbQnNsU1ezxun8PACtWYCBmEIl44yMg6U80DtAMjTZnb3ahuev/HD1fhOEr0CIC8LVOjVg
dnXetkSRU6BzPvPInxO0+WDv5KJ9RxzuBbYpPXVcRwr3uJ+0F7izFclNNpK1CDOeJWSpESsJN0vvdEu5Vgh3Ug+oRViLZy1+wjSYnI5ukxwQOSz86QOn3PSn
3nK5ivp+0IfegOrqcAGYS+8SnRq/BJj8XMQHr6B3j7icmp2GcHIUCApcSvFl2CrxVbJteK3WtuHVT/U+4GBUrkoJjyyeyVjQ8FbDkvC9b4nqiEA5iMH0DPhL
cJ6eOBMeOslWW6Qtx4G/+pq9VIm7aEve2SWhpWlCHsCnDzzKK0rwihJsbzYLg81mD3XI24C3C4EAn4Hx15MLYNFVb8pCfNE8ffcwz0JEmr2ZmNIm+8ujTEjo
ynEqQ0A6NHANpBIeRHiZ1ImB39e8tygWJ5hM8SMuWdlraYL4vdc1shZEwS6yspMyR/Bl++g8ymBggcblxvn8mFkaysghofD+ovkMvzC07HRmLn3g7ETb26UM
kpLVQ3rC3pBcmJJe80KonhKqFoi90YxXkL85qRzVU0LVAbEuDRLRVrovnTGAqsNTFdql7G/VYm+psgf+X0vAF7WoHtaicmpRPapFNalFdVKLCn5mocKOTLOY
x8taki7r6bNsqo0bNuYQ7ctBfmGPrI112uMkKwvv4QaTUpc9TI4nrPTWiRiB4akWRQYI76hKh7ll0gyMSdQZxFB80gwue8KmHgfyKgB1DmUvE6jFoNH4uW55
90uhZgnWLAennqskOpHfPCMP27S3KsC4ws/LkMoiHQWkESeG+JnjKnkanIiyXoK2arBE3TKsYRl73z0Fkm8VFHr/+f4oBVEWtIgpu/3KLAPJUWbJbVviG3Sk
N++aclAJCulniQc4NK0SkBwlg1mlk9Uq8yj22m3cnr9ersLgKTgWAW1RuA1E7L787jvryeMXGT8VVL2LwfvoxJ9AhaKY86dPHv/1o10i/g0pKVJkz6vbh1cy
/4xM9X1wntWzfPEDNvXBufuk6oGdt2Pj9ruxc/tssRjHye0t2Gi66OmdBrzIOWrCZQ+o/AqukL4jO4ttaZOJ17846fe9E/FbmWQvjK4EXkiBrju7fXsy6A9P
JNCBOvRu+XMCkreBWniyzCAr+cWVtgJn13UIb+K9B+XeIbyL74AUcBZ+mwLdFsC7U7551xT/4aIhB1JuyAWetWvIAvqH9X4OfnbCU872bLXw5ks2GWSbz1dT
7xxWpFNf05wXum6zFyc11/2KqxFEeAD7YvfQ0/ebsuitEfCgCYJh3ln6Gjj5cwfoGSb0xNS0/IHJE+7rZZP10fwEfrHgx+LXTLf5r5maprnGn2Il3y/dsp9b
/Vurq3PfQt3iD58C1BygeuNuaww/L7o14dNYuBp9jFQ7wBdR2U+9Ekncd1HrfDH1x+KHUdfiz6Xyn0oNg2gbLls5IsBXT3RN/y8eWx7gaHcAAA==
X
cat > p.js <<'X'
(()=>{const t=(n,f)=>{const a=performance.now();let r;try{r=f()}catch(e){r=e.name}return n+' '+Math.round(performance.now()-a)+'ms '+r};
const P=s=>()=>new URLPattern({pathname:s}).pathname.length;
return [t('accents',P('/é'.repeat(20000))),t('groups',P('{a}?'.repeat(13000))),t('plain',P('{a}'.repeat(20000))),t('open',P('{'.repeat(60000))),t('spaces',P('/'+' '.repeat(60000))),
t('names',P(Array.from({length:500},(_,i)=>'/:a'+i+'b{c}').join(''))),t('host',()=>new URLPattern({hostname:'é.'.repeat(20000)})),
t('many',()=>{for(let i=0;i<5000;i++)new URLPattern({pathname:'/café/:id'});return 5000}),t('dict',()=>{const p=new URLPattern({pathname:'/a/:id'});for(let i=0;i<20000;i++)p.test({pathname:'/a/é'});return 20000})].join('; ')})()
X
bad=0
for n in new old; do
  b=$B; [ $n = old ] && b=./old
  timeout 120 $b eval 'data:text/html,x' --script "$(cat c.js)" > $n.txt 2> $n.err || { echo "FAIL corpus $n"; head -c 500 $n.err; bad=1; }
  echo "ok corpus $n $(wc -c < $n.txt)"; echo "BEGIN $n"; gzip -9 < $n.txt | base64 -w 200; echo "END $n"
  echo "ok time $n: $(timeout 300 /usr/bin/time -f '%es %MKB' $b eval 'data:text/html,x' --script "$(cat p.js)" 2>&1 | tr '\n' ' ')"
done
i=$($B eval 'data:text/html,x' --script '[new URLPattern({pathname: "/cafe"}).test("https://x.org/cafe"),new URLPattern({pathname: "/café"}).test("https://x.org/café"),new URLPattern({pathname: "/a b"}).test("https://x.org/a b"),new URLPattern({pathname: "/a/../b"}).test("https://x.org/a/../b"),new URLPattern({search: "q=é"}).test("https://x.org/?q=é"),new URLPattern({hostname: "bücher.de"}).test("https://bücher.de/")].join()' 2>&1 | tr -d '"')
[ "$i" = true,true,true,true,true,true ] && echo "ok issue $i" || { echo "FAIL issue $i"; bad=1; }
exit $bad
