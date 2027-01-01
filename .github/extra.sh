cat > /tmp/f.js <<'EOF'

        var q=(s,root=document)=>root.querySelector(s), log;
        var host=(id,shadow,light)=>'<div id='+id+'><template shadowrootmode=open shadowrootdelegatesfocus>'+shadow+'</template>'+light+'</div>';
        var I='<button id=i>i</button>', B='<button id=b>b</button>', S='<slot></slot>';
        var active=()=>{let a=document.activeElement,s=[];while(a){s.push(a.id||a.tagName);a=a.shadowRoot&&a.shadowRoot.activeElement}return s.join('>')};
        w.onfocusin=e=>log.push('in '+e.target.id); w.onfocusout=e=>log.push('out '+e.target.id);
        function run(html,first,to=()=>q('#a')){
          document.activeElement.blur(); w.setHTMLUnsafe(html); first(); log=[];
          to().focus(); return active()+' '+log.join();
        }
        var b=()=>q('#b').focus(); 1
        ;var two=host('a','<button id=f>f</button>'+host('n',I+S,S),B);
[run(host('a',S+I,B),b),run(host('a',S+I,'<p>'+B+'</p>'),b),run(host('a',I+'<slot name=s></slot>','<div id=c slot=s><template shadowrootmode=open><button id=x>x</button><button id=y>y</button></template></div>'),()=>q('#y',q('#c').shadowRoot).focus()),run(two,b),run(two,b,()=>q('#n',q('#a').shadowRoot)),run(host('a',I+'<button id=j>j</button>'+S,B),()=>q('#j',q('#a').shadowRoot).focus()),run('<button id=z>z</button>'+host('a',S+I,B),()=>q('#z').focus()),run('<div id=p tabindex=0>'+host('a',S+I,B)+'</div>',()=>q('#p').focus()),run(host('a',I,B),b).split(' ')[0],run(host('a',S+I,B),()=>{b();q('#b').hidden=true}).split(' ')[0],run(host('a',S+I,'<p id=b tabindex=0>b</p>'),()=>{b();q('#b').removeAttribute('tabindex')}).split(' ')[0],run(two,b,()=>q('#n',q('#a').shadowRoot))+' '+q('#n',q('#a').shadowRoot).shadowRoot?.innerHTML+' '+q('#n',q('#a').shadowRoot).shadowRoot?.delegatesFocus+' '+w.getHTML({serializableShadowRoots:true})].join(' | ')
EOF
"$HOME/.local/bin/blood-browser" eval 'data:text/html,<body><div id=w></div>' --script "$(cat /tmp/f.js)"; echo "ok exit $?"
