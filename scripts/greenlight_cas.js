;(function(){try{
/* Nitidez AMD CAS (FidelityFX Contrast Adaptive Sharpening) sobre o video do stream do Greenlight.
   Um canvas WebGL por cima do <video> (sem receber cliques) desenha cada quadro com CAS.
   F10 liga/desliga (lembra a escolha). Forca: localStorage gl_cas_forca (0 a 1, padrao 0.5); contraste: gl_cas_contraste (0 a 1, padrao 0). */
if(window.__glCas)return;window.__glCas=1;
function num(k,d){try{var v=parseFloat(localStorage.getItem(k));return(v>=0&&v<=1)?v:d}catch(e){return d}}
// niveis (mistura, contraste do CAS): 1 suave, 2 medio, 3 forte, 4 maximo. Shift+F10 troca; o padrao e o 1
var NIVEIS=[[0.5,0.0],[0.8,0.35],[1.0,0.7],[1.0,1.0]],NIVEL=0;
try{var nv=parseInt(localStorage.getItem("gl_cas_nivel"),10);if(nv>=0&&nv<NIVEIS.length)NIVEL=nv}catch(e){}
var FORCA=NIVEIS[NIVEL][0],CONTRASTE=NIVEIS[NIVEL][1];
function aviso(txt){try{var d=document.getElementById("gl_cas_aviso");if(!d){d=document.createElement("div");d.id="gl_cas_aviso";d.style.cssText="position:fixed;left:16px;top:16px;z-index:2147483647;padding:8px 14px;border-radius:8px;background:rgba(0,0,0,.72);color:#9f9;font:600 15px/1.3 sans-serif;pointer-events:none;transition:opacity .3s";(document.fullscreenElement||document.body).appendChild(d)}
d.textContent=txt;d.style.opacity="1";clearTimeout(d.__t);d.__t=setTimeout(function(){d.style.opacity="0"},1500)}catch(e){}}
// Padrao DESLIGADA (medido 14/11: a versao antiga, presa ao aviso de quadro do video, derrubava a tela de ~54 para ~42 quadros/s). F10 liga
var ligado=false;try{ligado=localStorage.getItem("gl_cas_off")==="0"}catch(e){}
var ultQ=-1,ultT=0;
function decodificados(){try{if(typeof vid.webkitDecodedFrameCount==="number")return vid.webkitDecodedFrameCount;var q=vid.getVideoPlaybackQuality();return q.totalVideoFrames}catch(e){return -2}}
var VS="attribute vec2 p;varying vec2 uv;void main(){uv=vec2(p.x*0.5+0.5,0.5-p.y*0.5);gl_Position=vec4(p,0.0,1.0);}";
var FS="#ifdef GL_FRAGMENT_PRECISION_HIGH\nprecision highp float;\n#else\nprecision mediump float;\n#endif\n"+
"uniform sampler2D t;uniform vec2 px;uniform float c;uniform float s;varying vec2 uv;"+
"vec3 T(float x,float y){return texture2D(t,uv+vec2(x,y)*px).rgb;}"+
"void main(){vec3 a=T(-1.,-1.),b=T(0.,-1.),cc=T(1.,-1.),d=T(-1.,0.),e=T(0.,0.),f=T(1.,0.),g=T(-1.,1.),h=T(0.,1.),i=T(1.,1.);"+
"vec3 mn=min(min(min(d,e),min(f,b)),h);mn+=min(mn,min(min(a,cc),min(g,i)));"+
"vec3 mx=max(max(max(d,e),max(f,b)),h);mx+=max(mx,max(max(a,cc),max(g,i)));"+
"vec3 amp=clamp(min(mn,2.0-mx)/max(mx,vec3(1e-4)),0.0,1.0);amp=inversesqrt(max(amp,vec3(1e-4)));"+
"float pk=-3.0*c+8.0;vec3 w=-1.0/(amp*pk);vec3 rw=1.0/(4.0*w+1.0);"+
"vec3 o=clamp(((b+d+f+h)*w+e)*rw,0.0,1.0);gl_FragColor=vec4(mix(e,o,s),1.0);}";
var cv=null,gl=null,vid=null,U={},tw=0,th=0;
function sh(tp,src){var o=gl.createShader(tp);gl.shaderSource(o,src);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(o));return o}
function limpar(){try{if(cv&&cv.parentNode)cv.parentNode.removeChild(cv)}catch(e){}cv=null;gl=null;vid=null}
function preparar(v){
  var c=document.createElement("canvas");c.id="gl_cas";c.style.cssText="position:fixed;left:0;top:0;width:0;height:0;pointer-events:none;display:none;";
  var g=c.getContext("webgl",{alpha:false,antialias:false,depth:false,stencil:false,preserveDrawingBuffer:false,desynchronized:true,powerPreference:"high-performance"});
  if(!g){console.warn("CAS: sem WebGL");return}
  cv=c;gl=g;vid=v;
  var pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,VS));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,FS));gl.linkProgram(pr);
  if(!gl.getProgramParameter(pr,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(pr));gl.useProgram(pr);
  var bf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,bf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,1,1]),gl.STATIC_DRAW);
  var lp=gl.getAttribLocation(pr,"p");gl.enableVertexAttribArray(lp);gl.vertexAttribPointer(lp,2,gl.FLOAT,false,0,0);
  var tx=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,tx);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
  U.px=gl.getUniformLocation(pr,"px");U.c=gl.getUniformLocation(pr,"c");U.s=gl.getUniformLocation(pr,"s");gl.uniform1i(gl.getUniformLocation(pr,"t"),0);
  v.parentNode.insertBefore(c,v.nextSibling);
  ultQ=-1;ultT=0;requestAnimationFrame(quadro);   // a cada atualizacao da tela, com o ultimo quadro decodificado (nao depende do aviso de quadro do video)
  console.log("CAS: ligado ao video, forca "+FORCA+", contraste "+CONTRASTE);
}
function quadro(){
  if(!vid||!vid.isConnected||!cv){limpar();return}
  if(!ligado){if(cv.style.display!=="none")cv.style.display="none";ultQ=-1;ultT=0;requestAnimationFrame(quadro);return}
  try{
    var vw=vid.videoWidth,vh=vid.videoHeight;
    if(ligado&&vw&&vh){
      var r=vid.getBoundingClientRect(),fit=getComputedStyle(vid).objectFit,x=r.left,y=r.top,w=r.width,h=r.height;
      if(fit!=="fill"&&w>0&&h>0){var k=Math.min(w/vw,h/vh);if(fit==="cover")k=Math.max(w/vw,h/vh);var cw=vw*k,ch=vh*k;x+= (w-cw)/2;y+=(h-ch)/2;w=cw;h=ch}
      var dpr=window.devicePixelRatio||1,pw=Math.max(1,Math.round(w*dpr)),ph=Math.max(1,Math.round(h*dpr));
      var st=cv.style;st.left=x+"px";st.top=y+"px";st.width=w+"px";st.height=h+"px";st.display="block";
      var mudou=false;if(cv.width!==pw||cv.height!==ph){cv.width=pw;cv.height=ph;mudou=true}
      var dq=decodificados();
      if(dq!==ultQ||mudou){   // so desenha quando ha quadro novo (ou o tamanho mudou); sem quadro novo o canvas mantem o ultimo
        var t0=performance.now();
        gl.viewport(0,0,pw,ph);
        if(tw!==vw||th!==vh){tw=vw;th=vh;gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,vid)}
        else gl.texSubImage2D(gl.TEXTURE_2D,0,0,0,gl.RGBA,gl.UNSIGNED_BYTE,vid);
        gl.uniform2f(U.px,1/vw,1/vh);gl.uniform1f(U.c,CONTRASTE);gl.uniform1f(U.s,FORCA);
        gl.drawArrays(gl.TRIANGLE_STRIP,0,4);
        var agora=performance.now(),dt=agora-t0,S=window.__glCasStat||(window.__glCasStat={n:0,soma:0,max:0});S.n++;S.soma+=dt;if(dt>S.max)S.max=dt;
        if(ultT){S.longos=(S.longos||0)+((agora-ultT)>25?1:0)}ultT=agora;ultQ=dq;
      }
    }else{cv.style.display="none";ultQ=-1;ultT=0}
  }catch(e){console.warn("CAS: desligado por erro",e);limpar();return}
  requestAnimationFrame(quadro);
}
var NOMES=["1 suave","2 medio","3 forte","4 maximo"];
/* Video suave (F9): buffer de jitter do video em ms. Medido: o Greenlight mostra cada quadro na hora que chega (buffer ~0,5 ms), e ~1/3 dos
   intervalos saiam com 33 ms (quadro pulado). Um buffer pequeno espaca os quadros, ao custo desse tanto de atraso. Padrao: desligado */
var JB=[0,20,40,60],JBN=0;try{var jn=parseInt(localStorage.getItem("gl_jb_nivel"),10);if(jn>=0&&jn<JB.length)JBN=jn}catch(e){}
var PCS=[];
function aplicarJB(pc){try{pc.getReceivers().forEach(function(r){if(r.track&&r.track.kind==="video"&&("jitterBufferTarget" in r))r.jitterBufferTarget=JB[JBN]||null})}catch(e){}}
try{var gs0=RTCPeerConnection.prototype.getStats;RTCPeerConnection.prototype.getStats=function(){if(PCS.indexOf(this)<0){PCS.push(this);aplicarJB(this)}return gs0.apply(this,arguments)}}catch(e){}
window.addEventListener("keydown",function(e){if(e.code==="F9"){e.preventDefault();e.stopImmediatePropagation();JBN=(JBN+1)%JB.length;try{localStorage.setItem("gl_jb_nivel",String(JBN))}catch(x){}
PCS=PCS.filter(function(p){return p.connectionState!=="closed"});PCS.forEach(aplicarJB);aviso(JB[JBN]?"Video suave: +"+JB[JBN]+" ms (mais suave, um pouco mais de atraso)":"Video suave: desligado (menor atraso)");return}
if(e.code==="F10"&&e.shiftKey){e.preventDefault();e.stopImmediatePropagation();NIVEL=(NIVEL+1)%NIVEIS.length;FORCA=NIVEIS[NIVEL][0];CONTRASTE=NIVEIS[NIVEL][1];try{localStorage.setItem("gl_cas_nivel",String(NIVEL))}catch(x){}
if(!ligado){ligado=true;try{localStorage.setItem("gl_cas_off","0")}catch(x){}}aviso("Nitidez: nivel "+NOMES[NIVEL]);console.log("CAS: nivel "+NOMES[NIVEL]);return}
if(e.code==="F10"){e.preventDefault();e.stopImmediatePropagation();ligado=!ligado;try{localStorage.setItem("gl_cas_off",ligado?"0":"1")}catch(x){}if(cv&&!ligado)cv.style.display="none";aviso(ligado?"Nitidez: ligada (nivel "+NOMES[NIVEL]+")":"Nitidez: desligada");console.log("CAS: "+(ligado?"ligado":"desligado"))}},true);
var falhas=0;
setInterval(function(){if(falhas>=3)return;if(cv&&cv.isConnected)return;if(cv)limpar();var v=document.querySelector("video");if(v&&v.requestVideoFrameCallback&&v.parentNode){try{preparar(v)}catch(e){falhas++;console.warn("CAS: falhou",e);limpar()}}},1000);
}catch(e){console.warn("CAS: erro ao iniciar",e)}})();
