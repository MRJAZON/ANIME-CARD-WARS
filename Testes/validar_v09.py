"""Validação geométrica e estrutural fora do Roblox; não simula o motor gráfico."""
from pathlib import Path
import numpy as np, math, json, re, itertools, subprocess, tempfile, trimesh
root=Path(__file__).resolve().parent.parent;p=root/'Fonte';models=json.loads((root/'Modelos3D/catalogo.json').read_text());layout=[]
for l in (p/'CatalogoBiomas.luau').read_text().splitlines():
 if l.startswith(' {{'):layout.append([(n,*map(float,[x,z,s,a])) for n,x,z,s,a in re.findall(r'\{"(\w+)",([-\d.]+),([-\d.]+),([-\d.]+),([-\d.]+)\}',l)])
assert len(layout)==8 and len(models)==20
for n,parts in models.items():
 sc=trimesh.load(root/'Modelos3D'/f'{n}.glb',force='scene');assert len(sc.geometry)==len(parts) and np.isfinite(sc.bounds).all()
print('20 arquivos GLB: lidos, geometria finita e componentes conferidos.')
# Usa as caixas orientadas reais de cada componente (conservador para esferas), não apenas a origem.
assert 'local spacing,halfDepth=15,12.9' in (p/'PosicoesArena.luau').read_text()
checks=0
for world in layout:
 for side in [1,-1]:
  for n,x,z,s,a in world:
   x*=1.25;z*=12.9/10.3;s*=1.25
   a=math.radians(a);rot=np.array([[math.cos(a),0,math.sin(a)],[0,1,0],[-math.sin(a),0,math.cos(a)]]);pts=[]
   for _,_,pos,size,col,r,t in models[n]:
    r=np.array(r).reshape(3,3);corners=np.array(list(itertools.product([-1,1],repeat=3)))*np.array(size)/2
    pts.extend((corners@r.T+np.array(pos))@rot.T*s+np.array([x,.25,side*z]))
   lo=np.min(pts,axis=0);hi=np.max(pts,axis=0)
   assert lo[0]>=-(5.63*1.25) and hi[0]<=(5.63*1.25) and (min(abs(lo[2]),abs(hi[2]))>=.05) and max(abs(lo[2]),abs(hi[2]))<=12.8,(n,lo,hi)
   for cx in [-2.625,2.625]:
    for cz in [x0*12.9/10.3 for x0 in (1.75,4.95,8.15)]:
     cz*=side;assert not(lo[0]<cx+(1.35*1.25) and hi[0]>cx-(1.35*1.25) and lo[2]<cz+(1.22*1.25) and hi[2]>cz-(1.22*1.25)),(n,lo,hi,cx,cz);checks+=1
print(f'{checks} testes de exclusão espacial: 8 biomas, 2 orientações, 5 grupos por terreno, 6 zonas reservadas.')
# Projeção do mesmo cálculo por vértice usado por EnquadramentoCamera.fit(...,fill).
right=np.array([1.,0.,0.]);back=np.array([0.,1.12,1.]);back/=np.linalg.norm(back);up=np.cross(back,right);basis=np.array([right,up,back]).T
left,rightX,top,bottom=.075,.925,.14,.69;nx=left+rightX-1;ny=1-top-bottom
checks=0;slots=0
for count in [2,3,4]:
 for focus in range(count+1):
  half=15*(count if not focus else 1)/2;aim=0 if not focus else (focus-(count+1)/2)*12
  worldpts=np.array([(aim+x,y,z) for x,y,z in itertools.product([-half,half],[.25,4.25],[-12.9,12.9])]+[(aim,5.2,-14.7)])
  points=worldpts@basis;mid=(points.max(0)+points.min(0))/2;q=points-mid
  for vw,vh in [(650,460),(1920,1080),(1280,720),(800,600),(320,568),(2560,1080)]:
   sy=math.tan(math.radians(21));sx=sy*max(.15,vw/vh);dx=(rightX-left)*sx*.96;dy=(bottom-top)*sy*.96
   dist=max(2.8,max(float(v[2]+max(.12,abs(v[0]+nx*sx*v[2])/dx,abs(v[1]+ny*sy*v[2])/dy)) for v in q))
   def project(v):
    x,y,z=v@basis-mid;return (1+(x+nx*sx*dist)/((dist-z)*sx))/2,(1-(y+ny*sy*dist)/((dist-z)*sy))/2
   for v in worldpts:
    x,y=project(v);assert left<=x<=rightX and top<=y<=bottom
   for i in (range(1,count+1) if not focus else [focus]):
    for x,z,side in itertools.product([-2.625,2.625],[x0*12.9/10.3 for x0 in (1.75,4.95,8.15)],[-1,1]):
     xx=(i-(count+1)/2)*15+x;zz=z*side
     center=np.array([xx,.383,zz]);u,v=project(center);assert left<=u<=rightX and top<=v<=bottom
     # O raio em direção ao centro do marcador encontra a hitbox abaixo dele, em vez da vizinha.
     eye=(mid+np.array([-nx*sx*dist,-ny*sy*dist,dist]))@basis.T
     t=(.275-eye[1])/(center[1]-eye[1]);hit=eye+t*(center-eye)
     assert abs(hit[0]-xx)<3.55*1.25/2 and abs(hit[2]-zz)<2.86*1.25/2;slots+=1
   checks+=1
print(f'{checks} enquadramentos estratégicos; {slots} centros de slots projetados e raios matemáticos dentro das hitboxes.')
# Executa as funções reais de mapeamento, adaptando apenas sintaxe Luau para Lua.
w=(p/'Mundos.luau').read_text();w=w[w.index('local W={}'):w.index('function W.count')];w=re.sub(r':number','',w)
f=(p/'PosicoesArena.luau').read_text();f=re.sub(r':number','',f).replace(':(number,number)','').replace(':string','').replace('(if side==1 then 1 else -1)','(side==1 and 1 or -1)').replace('(if row==1 then "A" else "B")','(row==1 and "A" or "B")')
script='local W=(function()\n'+w+'\nreturn W end)()\nlocal P=(function()\n'+f+'\nend)()\n'+'''for count=2,4 do
 local ids={} local n=0
 for side=1,2 do for world=1,count do for row=1,2 do for depth=1,3 do
  local i=W.pos((world-1)*2+row,depth);assert(W.world(i)==world and W.faixa(i)==(world-1)*2+row)
  local k=(side-1)*24+i;assert(not ids[k]);ids[k]=true;n=n+1
  local x,z=P.offset(row,depth,side);assert(x==(row==1 and -2.625 or 2.625));assert((z>0)==(side==1))
 end end end end
 assert(n==count*12)
end
print("Mapeamento: 24/36/48 IDs distintos; lados, fileiras e profundidades conferidos.")
'''
with tempfile.TemporaryDirectory() as td:
 t=Path(td)/'test.lua';t.write_text(script);print(subprocess.check_output(['texlua',str(t)],text=True).strip())
# Compara os módulos de regras preservados com a base, quando ela estiver disponível.
base=root.parent/'v08'/'Fonte'
if base.exists():
 names=['Regras','Mundos','Mana','Progressao','Fusao','CardCatalog','BotAI','Suporte','PoderBase','MatchState','Config','Alvos','Mao3D','Inspecao','Marcadores']
 for n in names:assert (p/f'{n}.luau').read_bytes()==(base/f'{n}.luau').read_bytes(),n
 print(f'{len(names)} módulos de regras e interação idênticos byte a byte à v0.8.')
