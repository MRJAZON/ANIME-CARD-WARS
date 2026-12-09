"""Validação matemática e estrutural local; não é execução Luau nem teste de malha real."""
from pathlib import Path
import itertools,math,zipfile,hashlib,random
import numpy as np
root=Path(__file__).resolve().parent.parent; p=root/'Fonte'
def ry(a):
 c,s=math.cos(a),math.sin(a);return np.array([[c,0,s],[0,1,0],[-s,0,c]])
n=0
for a,b in itertools.product(range(-180,181,5),range(-180,181,15)):
 front=ry(math.radians(a))@np.array([0.,0.,1.]); correction=ry(-math.atan2(front[0],front[2])); logical=ry(math.radians(b))
 assert np.allclose(logical@correction@front,logical[:,2]);n+=1
print(f'Orientação: {n} combinações de frente importada e direção lógica.')
# Solução de dois segmentos, incluindo os casos de alcance degenerado.
r=random.Random(111)
for i in range(3000):
 a,b=r.uniform(.015,1.2),r.uniform(.015,1.2);delta=np.array([r.uniform(-2,2),r.uniform(-1,1),r.uniform(-2,2)])
 if i%100==0:delta=np.zeros(3)
 if np.linalg.norm(delta)<.001:delta=np.array([-1,-.3,.4])
 axis=delta/np.linalg.norm(delta);d=max(abs(a-b)+.001,min(a+b-.001,np.linalg.norm(delta)))
 along=(a*a-b*b+d*d)/(2*d);bend=np.array([.12,-1,.65]);bend-=axis*np.dot(bend,axis)
 if np.linalg.norm(bend)<.001:bend=np.cross(axis,[0,0,1])
 if np.linalg.norm(bend)<.001:bend=np.cross(axis,[0,1,0])
 e=axis*along+bend/np.linalg.norm(bend)*math.sqrt(max(0,a*a-along*along));w=axis*d
 assert np.isfinite(e).all() and abs(np.linalg.norm(e)-a)<1e-8 and abs(np.linalg.norm(w-e)-b)<1e-8
print('IK: 3.000 combinações analíticas de comprimentos e alvos, inclusive alvo zero.')
def fit(points,back,viewport,area,fill,fov):
 back=np.array(back,dtype=float);back/=np.linalg.norm(back);right=np.cross([0.,1.,0.],back);right/=np.linalg.norm(right);up=np.cross(back,right);basis=np.array([right,up,back]).T
 coords=np.array(points)@basis;mid=(coords.min(0)+coords.max(0))/2;q=coords-mid;left,rx,top,bottom=area;nx=left+rx-1;ny=1-top-bottom
 sy=math.tan(math.radians(fov/2));sx=sy*max(.15,viewport[0]/viewport[1]);dx=(rx-left)*sx*fill;dy=(bottom-top)*sy*fill
 d=max([2.8]+[max(z+.12,z+abs(x+nx*sx*z)/dx,z+abs(y+ny*sy*z)/dy) for x,y,z in q])
 pixels=np.array([[(1+(x+nx*sx*d)/((d-z)*sx))/2,(1-(y+ny*sy*d)/((d-z)*sy))/2] for x,y,z in q]);assert np.all(pixels[:,0]>=left-1e-8) and np.all(pixels[:,0]<=rx+1e-8) and np.all(pixels[:,1]>=top-1e-8) and np.all(pixels[:,1]<=bottom+1e-8)
 return pixels
n=0
for w,h,d,viewport in itertools.product([1,1.8,2.4],[1.8,2.6,3.2],[.6,1.2,2.2],[(100,45),(120,65),(300,400),(60,80),(192,108)]):
 points=[(x,y,z) for x,y,z in itertools.product([-w/2,w/2],[h*.37,h],[-d/2,d/2])];fit(points,(math.sin(math.radians(12)),.055,math.cos(math.radians(12))),viewport,(.04,.96,.035,.965),.93,31);n+=1
print(f'Retrato: {n} projeções de regiões cabeça/torso com diferentes formatos de carta.')
n=0
for count,viewport,head,width in itertools.product([2,3,4],[(640,480),(1920,1080),(1080,1920),(800,600)],[6.3,7,8],[5.6,7,8]):
 for focus in range(count+1):
  half=12*(count if not focus else 1)/2;aim=0 if not focus else (focus-(count+1)/2)*12
  pts=[(aim+x,y,z) for x,y,z in itertools.product([-half,half],[.25,3.1],[-10.3,10.3])]+[(aim+x,head,-12.1) for x in [-width/2,width/2]]
  fit(pts,(0,.64,1),viewport,(.06,.94,.075,.745),.97,42);n+=1
print(f'Arena: {n} enquadramentos geométricos com a nova referência de duelistas; oclusão e tamanho projetado real pendentes.')
base=root.parent/'Anime-Carss-v11-Fontes.zip'
with zipfile.ZipFile(base) as z:
 rules=['Regras','CardCatalog','Config','MatchState','Mana','Mundos','PoderBase','Suporte','Fusao','BotAI','Progressao','Alvos','Marcadores','PosicoesArena','Types','Cinematica','Rasengan','AtaquesAnime','CameraAtaque','HistoricoVisual','Servidor.server','PrepararTropas','Biomas']
 for name in rules:assert z.read('Fonte/'+name+'.luau')==(p/(name+'.luau')).read_bytes(),name
print(f'{len(rules)} módulos de regras, servidor, biomas e cinematográfica preservados byte a byte.')
