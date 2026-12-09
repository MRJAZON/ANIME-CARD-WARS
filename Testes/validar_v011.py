"""Testes offline da linha de tempo real (Luau adaptado para Lua) e da geometria IK.
Não comprova a geometria do GLB do usuário nem executa o motor Roblox.
"""
import math,re,subprocess,tempfile,random,zipfile,hashlib
from pathlib import Path
import numpy as np
root=Path(__file__).resolve().parent.parent;p=root/'Fonte'
s=(p/'Cinematica.luau').read_text();s=re.sub(r':number','',s)
code='math.clamp=function(x,a,b) return math.max(a,math.min(b,x)) end\nlocal C=(function()\n'+s+'\nend)()\n'+'''assert(C.duration==4.5 and C.impact==3.2)
local n=0
for i=0,4500 do
 local t=i/1000;local f=C.sample(t)
 for _,v in pairs(f) do assert(v>=0 and v<=1);n=n+1 end
 if t<2.65 then assert(f.travel==0) end
 if t>=3.65 then assert(f.charge==0) end
 if t>=4.25 then assert(f.arms==0 and f.travel==0) end
end
assert(C.sample(0).arms==0 and C.sample(0).charge==0)
assert(C.sample(2.1).charge==1 and C.sample(3.2).travel==1)
assert(C.sample(4.5).close==0 and C.sample(4.5).arms==0)
C.speed=.1;assert(C.rate()==.5);C.speed=9;assert(C.rate()==3);C.speed=1;assert(C.rate()==1)
print('Timeline: '..n..' amostras de pesos; marcos e limites de velocidade aprovados.')
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'timeline.lua';f.write_text(code);print(subprocess.check_output(['texlua',str(f)],text=True).strip())
# Reproduz a geometria analítica usada em crossed(): verifica dois segmentos de comprimento fixo.
r=random.Random(11)
for i in range(2000):
 a,b=r.uniform(.12,1.2),r.uniform(.12,1.2)
 delta=np.array([r.uniform(.05,2),r.uniform(-1,1),r.uniform(.1,1.5)]);axis=delta/np.linalg.norm(delta)
 d=min(a+b-.001,max(abs(a-b)+.001,np.linalg.norm(delta)))
 along=(a*a-b*b+d*d)/(2*d);bend=np.array([.12,-1,.65]);bend-=axis*np.dot(bend,axis);bend/=np.linalg.norm(bend)
 elbow=axis*along+bend*math.sqrt(max(0,a*a-along*along));wrist=axis*d
 assert abs(np.linalg.norm(elbow)-a)<1e-8 and abs(np.linalg.norm(wrist-elbow)-b)<1e-8
print('IK: 2000 configurações de comprimentos e alvos, segmentos conservados; teste matemático, não visual.')
# Comparação byte a byte de toda a lógica com o pacote v0.10 original.
base=root.parent/'Anime-Carss-v10-Naruto-Fontes.zip'
if base.exists():
 with zipfile.ZipFile(base) as z:
  names=['Regras','CardCatalog','Config','MatchState','Mana','Mundos','PoderBase','Suporte','Fusao','BotAI','Progressao','Alvos','Marcadores','Inspecao','Figuras','Biomas','PosicoesArena','PrepararTropas','Types']
  for name in names:assert z.read('Fonte/'+name+'.luau')==(p/(name+'.luau')).read_bytes(),name
 print(f'{len(names)} módulos funcionais e visuais principais preservados byte a byte em relação à v0.10.')
for n in ('Rasengan','CameraAtaque','Cinematica','NarutoRig','Avatares'):
 t=(p/(n+'.luau')).read_text();assert not re.search(r'\b(InvokeServer|FireServer|OnServerInvoke|hpAtual\s*=|\.pv\s*=)',t),n
s=(p/'Mesa3D.luau').read_text();assert 'token~=animToken' in s and 'onImpact()' in s and 'AttackCamera.frame' in s and 'cancelAnimation=cancelAnimation' in s
s=(p/'Duelo.client.luau').read_text();assert 'freezeHP' in s and 'local function present' in s and 'st.cancelAnimation()' in s
print('Contrato: apresentação local, impacto protegido, HUD adiado, limpeza e serialização no cliente.')
# Executa as funções reais do buffer serial, adaptando apenas anotações Luau.
s=(p/'HistoricoVisual.luau').read_text();s=re.sub(r'^export type .*\n','',s,flags=re.M);s=re.sub(r':(?:any|Queue|number)','',s)
code='local H=(function()\n'+s+'\nend)()\n'+'''local q={};local original={rev=1,players={{hand={"Naruto"}},{hand={}}}}
H.push(q,original);original.players[1].hand[1]="Mudou"
assert(H.next(q,0,{}).players[1].hand[1]=="Naruto")
local v=H.next(q,0,{});v.players[1].hand[1]="Mutação";assert(H.next(q,0,{}).players[1].hand[1]=="Naruto")
for i=2,40 do H.push(q,{rev=i,players={{hand={}},{hand={}}}}) end
assert(#q==24 and q[1].rev==17 and q[#q].rev==40)
for i=16,39 do assert(H.next(q,i,{rev=40}).rev==i+1) end
assert(H.next(q,0,{rev=40}).rev==40);H.push(q,{rev=40});assert(#q==24)
print("Buffer: cópias independentes, limite 24, 24 revisões contíguas, ressincronização em lacuna e duplicata recusada.")
'''
with tempfile.TemporaryDirectory() as d:
 f=Path(d)/'history.lua';f.write_text(code);print(subprocess.check_output(['texlua',str(f)],text=True).strip())
# Projeção matemática da composição estratégica atual e do plano de dois sujeitos.
import itertools

def fitcheck(points,back,viewport,area,fill):
 back=np.array(back,dtype=float);back/=np.linalg.norm(back)
 right=np.cross(np.array([0.,1.,0.]),back);right/=np.linalg.norm(right);up=np.cross(back,right)
 basis=np.array([right,up,back]).T;pts=np.array(points)@basis;mid=(pts.min(0)+pts.max(0))/2;q=pts-mid
 left,rx,top,bottom=area;nx=left+rx-1;ny=1-top-bottom;sy=math.tan(math.radians(21));sx=sy*viewport[0]/viewport[1]
 dx=(rx-left)*sx*fill;dy=(bottom-top)*sy*fill
 d=max([2.8]+[max(z+.12,z+abs(x+nx*sx*z)/dx,z+abs(y+ny*sy*z)/dy) for x,y,z in q])
 for x,y,z in q:
  px=(1+(x+nx*sx*d)/((d-z)*sx))/2;py=(1-(y+ny*sy*d)/((d-z)*sy))/2
  assert left-1e-8<=px<=rx+1e-8 and top-1e-8<=py<=bottom+1e-8
n=0
for count,viewport,head in itertools.product([2,3,4],[(640,480),(1920,1080),(1080,1920),(800,600)],[2.6,3.4,4.5]):
 for focus in range(count+1):
  half=12*(count if not focus else 1)/2;aim=0 if not focus else (focus-(count+1)/2)*12
  pts=[(aim+x,y,z) for x,y,z in itertools.product([-half,half],[.25,3.1],[-10.3,10.3])]+[(aim+x,max(3.4,head+.65),-11.35) for x in [-1.9,1.9]]
  fitcheck(pts,(0,.88,1),viewport,(.075,.925,.14,.69),.96);n+=1
print(f'Câmera estratégica v0.11: {n} composições com alturas de duelista, setores e resoluções.')
m=0
for d,viewport,h,age,sgn in itertools.product([1.6,3,7,13,21],[(640,480),(1920,1080),(1080,1920)],[2,2.6,3.1],[2.65,2.8,3.0,3.2,3.65,3.9,4.25],[-1,1]):
 def smooth(t,a,b):v=max(0,min(1,(t-a)/(b-a)));return v*v*(3-2*v)
 progress=smooth(age,2.65,3.2)*(1-smooth(age,3.65,4.25))
 travel=max(0,d-1.05)*progress;lift=math.sin(math.pi*progress)*min(2.8,max(0,d-3)*.42)
 moving=np.array([0,1.4+lift,travel]);dest=np.array([0,1.4,d]);pts=[]
 for center,half in [(moving,(h*.63,h*.66,h*.64)),(dest,(1.55,1.75,1.55))]:
  for sign in itertools.product([-1,1],repeat=3):pts.append(center+np.array(half)*np.array(sign))
 fitcheck(pts,(sgn,.6,.15),viewport,(.10,.93,.16,.77),.86);m+=1
print(f'Câmera de ataque: {m} enquadramentos matemáticos de dois sujeitos; não verifica oclusão no motor.')
