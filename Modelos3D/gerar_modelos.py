from pathlib import Path
import math,json,numpy as np,trimesh
from trimesh.transformations import euler_matrix
root=Path(__file__).resolve().parent; models={}
def model(n):
 global parts
 parts=[];models[n]=parts
def obj(n,k,p,s,c,r=None,t=0):parts.append([n,k,list(p),list(s),list(c),(np.eye(3) if r is None else r).flatten().tolist(),t])
def ball(n,p,s,c,t=0):obj(n,'ball',p,s,c,t=t)
def box(n,p,s,c,a=(0,0,0),k='block'):obj(n,k,p,s,c,euler_matrix(*a)[:3,:3])
def stem(n,a,b,r,c):
 a,b=np.array(a),np.array(b);d=b-a;l=np.linalg.norm(d);x=d/l;ref=np.array([0,0,1]) if abs(x[2])<.9 else np.array([0,1,0]);y=np.cross(ref,x);y/=np.linalg.norm(y);z=np.cross(x,y)
 obj(n,'cylinder',(a+b)/2,(l,2*r,2*r),c,np.column_stack([x,y,z]));ball(n+' ponta',b,(2*r,)*3,c)
def path(n,pts,r,c):
 for a,b in zip(pts,pts[1:]):stem(n,a,b,r,c)
def cactus(n,h,w):
 model(n);c=(57,139,91);l=(105,181,109)
 stem('Caule',(0,.23,0),(0,h-.24,0),.24,c);ball('Base',(0,.17,0),(.54,.34,.48),(40,104,77))
 for s,y,u in [(-1,.48,.83),(1,.32,.68)]:path('Braço curvo',[(0,h*y,0),(s*w*.6,h*y+.04,0),(s*w,h*y+.19,0),(s*w,h*u,0)],.15,c if s<0 else l)
 ball('Luz',(-.09,h*.51,.205),(.09,h*.65,.065),l)
 for y in [.35,.54,.72]:ball('Aréola',(.08,h*y,.235),(.05,.05,.035),(231,214,151))
 ball('Flor',(0,h-.02,0),(.31,.16,.30),(232,123,106));ball('Miolo',(0,h+.04,0),(.14,.09,.14),(244,202,109))
cactus('Cacto',2.02,.53);cactus('CactoJovem',1.60,.42)
model('Duna');ball('Duna',(0,.16,0),(1.82,.64,1.16),(224,167,88));ball('Crista',(0,.30,-.18),(1.22,.34,.65),(242,194,112))
def rock(c,l):
 ball('Massa da rocha',(0,.31,0),(1.19,.76,.94),c);box('Crista',(-.16,.63,.05),(.86,.61,.83),l,(0,.3,-.18),'wedge');box('Face lateral',(.38,.35,.07),(.59,.57,.73),c,(.05,.72,.29),'wedge');ball('Fragmento',(-.48,.18,-.16),(.49,.40,.54),l);box('Face diagonal',(-.35,.38,-.30),(.47,.40,.37),c,(.22,-.5,-.15),'wedge')
model('RochaDeserto');rock((149,101,66),(200,150,94))
def tree(n,night=False,forest=False):
 model(n);c=(68,50,81) if night else (115,73,48) if forest else (142,91,51);l=(101,76,111) if night else (170,114,64)
 path('Tronco curvo',[(0,.13,0),(.04,.68,.015),(-.10,1.10,0),(.03,1.77 if forest else 1.62,0)],.23 if forest else .20,c);ball('Base robusta',(0,.18,0),(.60,.36,.53),c)
 for a in [0,2.1,4.2]:stem('Raiz',(0,.22,0),(.48*math.cos(a),.09,.43*math.sin(a)),.115,c)
 for s,dy in [(-1,.13),(1,0)]:path('Galho',[(-.04,1.02,0),(s*.36,1.42+dy,.04),(s*.61,1.85+dy,.10)],.11,c)
 if night:
  for s in [-1,1]:path('Galho retorcido',[(s*.43,1.58,.02),(s*.77,1.93,.02),(s*.70,2.22,-.02)],.075,l)
  ball('Copa sombria',(-.20,2.03,-.13),(1.02,.68,.83),(53,65,88));ball('Copa lilás',(.40,1.95,.04),(.85,.52,.72),(83,83,119))
 else:
  a=(53,115,74) if forest else (77,150,74);b=(89,153,80) if forest else (135,186,78)
  ball('Copa inferior',(-.42,1.86,.05),(1.15,.95,1.06),a);ball('Copa lateral',(.46,1.94,-.08),(1.12,1.05,1.0),a);ball('Copa central',(.03,2.26,-.03),(1.36,1.03,1.20),b);ball('Folhas claras',(-.23,2.40,.16),(.79,.55,.71),b)
 ball('Luz do tronco',(.09,.70,.186),(.085,.63,.05),l)
tree('ArvorePradaria');tree('ArvoreBosque',forest=True);tree('ArvoreNoturna',night=True)
model('Arbusto');ball('Folhas',(-.30,.28,0),(.71,.56,.63),(69,135,79));ball('Folhas centrais',(0,.40,0),(.83,.80,.76),(108,168,80));ball('Folhas laterais',(.32,.26,.11),(.68,.53,.59),(81,149,77))
model('Grama');
for i in range(5):
 x=(i-2)*.12;stem('Lâmina',(x,.035,0),(x+(i-2)*.055,.30+.17*(1-abs(i-2)/3),.04*(i%2)),.045,(146,185,76) if i%2 else (83,148,72))
model('Cogumelos')
for x,h in [(-.20,.51),(.20,.34)]:
 stem('Haste',(x,.05,0),(x,h*.68,0),.095,(229,204,158));ball('Chapéu',(x,h*.78,0),(.42,h*.45,.40),(177,88,89));ball('Mancha',(x-.05,h*.98,.06),(.10,.035,.10),(242,218,155))
model('Basalto');rock((54,48,65),(91,72,81));box('Crista rubra',(.10,.61,.39),(.20,.16,.15),(160,76,58),(.2,.3,.6),'wedge')
def pool(n,c,e,l):
 model(n);ball('Fundo',(0,.12,0),(1.8,.23,1.34),e);ball('Líquido',(0,.245,0),(1.52,.12,1.06),c,.08)
 for i in range(9):
  a=i*math.tau/9;r=1+.06*math.sin(i*4);ball('Margem',(.83*math.cos(a)*r,.22,.58*math.sin(a)*r),(.44,.30,.37),e if i%3 else l)
 ball('Reflexo',(-.23,.308,.11),(.53,.025,.105),l,.1);ball('Reflexo curto',(.28,.31,-.15),(.25,.025,.065),l,.12)
pool('Lava',(231,103,35),(64,47,53),(255,177,67));ball('Lava quente',(.12,.31,-.02),(.69,.035,.44),(255,170,54))
pool('AguaNoturna',(48,78,121),(57,54,83),(113,139,171))
model('Nuvem')
for x,y,z,w,h,d,c in [(-.52,.37,.07,.91,.66,.83,(184,203,224)),(.44,.41,.08,1.02,.72,.85,(212,224,234)),(0,.60,-.12,1.28,1.0,1.05,(234,238,244)),(-.16,.53,.29,.91,.67,.77,(223,231,242))]:ball('Volume de nuvem',(x,y,z),(w,h,d),c)
pool('AguaCeu',(91,173,203),(143,174,207),(209,235,239))
model('RochaMineral');rock((104,110,130),(163,161,164));ball('Musgo',(-.25,.67,-.19),(.45,.17,.32),(114,151,88))
model('Lanterna');stem('Poste',(0,.13,0),(0,1.12,0),.10,(105,77,58));ball('Pedestal',(0,.12,0),(.48,.24,.46),(115,109,121));box('Base',(0,1.10,0),(.50,.15,.50),(82,63,53));box('Vidro âmbar',(0,1.36,0),(.37,.45,.37),(245,194,104))
for x in [-.20,.20]:
 for z in [-.20,.20]:box('Armação',(x,1.36,z),(.055,.45,.055),(82,63,53))
box('Tampa',(0,1.63,0),(.55,.14,.55),(112,83,55));ball('Finial',(0,1.76,0),(.16,.19,.16),(211,168,85))
model('Cristais')
for x,z,h in [(-.28,0,1.02),(.12,.05,1.53),(.37,-.12,.82)]:
 box('Prisma',(x,h*.40,z),(.36,h*.8,.33),(106,170,204));box('Ponta anterior',(x,h*.92,z-.0825),(.36,h*.24,.165),(164,215,231),(0,0,0),'wedge');box('Ponta posterior',(x,h*.92,z+.0825),(.36,h*.24,.165),(135,193,224),(0,math.pi,0),'wedge');box('Face clara',(x-.11,h*.37,z+.17),(.075,h*.65,.018),(186,224,235))
model('Neve');ball('Neve',(0,.16,0),(1.54,.55,1.02),(218,232,240));ball('Neve menor',(.44,.16,.12),(.84,.42,.71),(240,242,243))
pool('Gelo',(129,192,217),(177,205,225),(221,237,242))
def geometry(d):
 n,k,p,s,c,r,t=d;s=np.array(s)
 if k=='ball':m=trimesh.creation.uv_sphere(count=[16,12]);m.apply_scale(s/2)
 elif k=='cylinder':m=trimesh.creation.cylinder(radius=.5,height=1,sections=16);m.apply_transform(euler_matrix(0,math.pi/2,0));m.apply_scale(s)
 elif k=='wedge':
  v=np.array([[-.5,-.5,-.5],[.5,-.5,-.5],[-.5,-.5,.5],[.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]])*s;m=trimesh.Trimesh(vertices=v,faces=[[0,1,3],[0,3,2],[2,3,5],[2,5,4],[0,2,4],[1,5,3],[0,4,5],[0,5,1]]);m.fix_normals()
 else:m=trimesh.creation.box(extents=s)
 tf=np.eye(4);tf[:3,:3]=np.array(r).reshape(3,3);tf[:3,3]=p;m.apply_transform(tf);m.visual.face_colors=[*c,round(255*(1-t))];return m
def lua(v):
 if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
 if isinstance(v,(list,tuple)):return '{'+','.join(lua(i) for i in v)+'}'
 return f'{float(v):.5f}'
lines=['--!strict','-- Dados geométricos originais gerados por Modelos3D/gerar_modelos.py.','return {']
for n,ps in models.items():
 lines.append(' '+n+'={');lines.extend('  '+lua(d)+',' for d in ps);lines.append(' },')
 sc=trimesh.Scene()
 for i,d in enumerate(ps):sc.add_geometry(geometry(d),node_name=f'{i:02d}_{d[0]}')
 (root/(n+'.glb')).write_bytes(sc.export(file_type='glb'))
lines.append('}');(root.parent/'Fonte'/'ModelosDados.luau').write_text('\n'.join(lines)+'\n');(root/'catalogo.json').write_text(json.dumps(models,ensure_ascii=False,indent=1));print(len(models),'modelos,',sum(map(len,models.values())),'componentes')
