// botões que abrem e mostram o nome
function rotulo(id,v){const b=$(id);if(b.classList.contains('ab')===v)return;if(v)b.style.setProperty('--l',b.lastElementChild.offsetWidth+32+'px');b.classList.toggle('ab',v)}
// modo automático: o nome fica 2,4 s. No celular, o menu espera o nome sumir pra fechar
const AVISO=2400;let av=0;function avisaAuto(v){clearTimeout(av);rotulo('roda',v);if(v)av=setTimeout(()=>{rotulo('roda',false);menu(false)},AVISO)}
// no computador, o nome também aparece sozinho uma vez, 1 s depois que a abertura termina
let dica=0;function apresenta(dt){if(dica<0||auto<ESP+DUR)return;if(m||rod){dica=-1;return}dica+=dt;if(dica>1){dica=-1;avisaAuto(true)}}
// rever a animação: o nome aparece depois de 6 s parado na abertura, ou logo que a pessoa volta pra ela, e some 2,4 s depois
const DEMORA=6,VOLTA=.5;let visto=0,saiu=false;function vigia(dt,v){apresenta(dt);$('denovo').classList.toggle('v',v);if(auto<ESP)saiu=false;else if(cur>.2)saiu=true;visto=v?visto+dt:0;const q=visto-(saiu?VOLTA:DEMORA);rotulo('denovo',q>0&&q<AVISO/1000)}
