"""Revisão v136 de Gaara/Haku/Tsunade e materiais de Shukaku.
Coordenadas globais da tropa: +Z é a frente. O GLB contém quatro
marcadores de referência para o importador, nunca clonados no tabuleiro.
"""
from pathlib import Path
import numpy as np
import math,json
import trimesh
from PIL import Image
from trimesh.visual.material import PBRMaterial
from cabelos import Hair,CENTER,KEYS,color,tie
D=Path(__file__).resolve().parent
OUT=D/'Acabamento136'
PALETTES={
'GaaraShippuden':['43191d','592024','742a2a','8a3431','a24135','b44c3a','c35a40','d26b49','da7955','e28762','e69b74','f0ac87'],
'GaaraFerido':['39151d','501c24','672629','7f2b31','943735','ad433b','bd503f','c65a44','d46c51','df8060','e7906c','eea27b'],
'GaaraGuerra':['3b171b','532124','6c2a28','873332','9c4038','b34e3b','c35a42','d16a49','dd7954','e38b66','e99d76','f0ad87'],
'GaaraBeast':['4b131e','651e27','7f2630','982f32','b03b36','c44b3d','d25b45','dd6d4e','e47d5e','ee8c6a','f09c78','f5ae85'],
'HakuClassico':['12131d','191b28','202132','292838','353044','42394d','514659','5f5066','715d72','857287','9a8299','b39baa'],
'HakuFerida':['13131b','1a1b24','23242e','30303b','3b3546','494050','5a4a5c','69586c','7a657b','8f778b','a88e9d','bea8b3'],
'HakuEdo':['10121b','171a26','212536','2c2d3e','37384c','45465a','555266','665e74','776c83','8d7f96','a596aa','baacbd'],
'TsunadeSenju':['6b4722','856032','a2773b','b78d48','caa15a','dfb86b','edc87c','f4d58d','f6dfa0','f9e7b3','fbefc6','fff5d5'],
'TsunadeHokage':['6d4a25','886234','a4793d','b88e4c','cea25c','dfb570','edc884','f3d594','f7dfa7','fbebba','fdf1cb','fff6d9'],
'TsunadeGuerra':['614325','7e5830','9a703c','af8346','c49a58','d6ac69','e9bf7a','f1ce8d','f6d9a1','fae5b4','fcede0','fff4d0'],
}
def sculpt(key):
 h=Hair(PALETTES[key][5]);h.colors=[color(c).astype('uint8') for c in PALETTES[key]]
 if key.startswith('Gaara'):
  variant=KEYS['Gaara'].index(key)
  h.cap(front=.17,back=-.14,side=-.08,top=.329,wide=.389,deep=.352,rank=2)
  rng=np.random.default_rng(112+variant)
  # Tufts arranged as irregular overlapping shingles, NEVER a rectangular grid.
  # Five major sweeps define the silhouette; smaller tufts break gaps and roots.
  crown=[(-.23,-.19,-.09,.15),(-.06,-.25,-.15,.19),(.12,-.20,-.04,.20),
         (.26,-.13,.05,.14),(-.32,-.02,-.13,.12),(-.16,-.06,-.12,.23),
         (.02,-.03,-.17,.26),(.19,.01,-.10,.21),(.31,.08,.03,.13),
         (-.25,.17,-.13,.16),(-.08,.13,-.10,.24),(.08,.19,-.14,.21),
         (.25,.23,-.12,.16),(-.06,.31,-.12,.14)]
  for j,(x,z,dx,rise) in enumerate(crown):
   root=[x,.265+.035*(1-abs(x)/.32),z]
   w=float(rng.uniform(.083,.135))
   dy=rise*(1.09 if variant in (1,3) else 1)
   dz=float(rng.uniform(-.12,.065))
   points=[root,[x+dx*.16,root[1]+dy*.44,z+dz*.4],
         [x+dx*.60,root[1]+dy*.85,z+dz*.71],[x+dx,root[1]+dy+.015,z+dz]]
   h.strand(points,[w,w*.78,w*.36],[w*.85,w*.7,w*.36],2+j%3,twist=float(rng.uniform(-.2,.21)),n=5+(j%3==0))
  # Diagonal front hairline, short tapered fringe; eyebrow zone remains blank.
  for x,y,z,dx,rank in [(-.29,.16,.33,-.05,2),(-.19,.10,.36,-.06,3),(-.07,.07,.38,-.09,4),(.07,.12,.37,-.11,3),(.20,.19,.35,-.13,3),(.30,.22,.28,-.08,2)]:
   h.strand([[x,.315,z-.12],[x+dx*.28,.27,z+.015],[x+dx*.77,.21,z+.06],[x+dx,y,z]],[.106,.081,.039],[.095,.058,.032],rank,twist=.12,n=5)
  # Short tapered nape, asymmetrical ends.
  for j,x in enumerate([-.29,-.17,-.05,.08,.19,.29]):
   h.strand([[x,.25,-.23],[x-.03,.15,-.35],[x-.05,.015,-.395],[x-.055,-.125+.022*(j%3),-.345]],
           [.088,.079,.037],[.093,.062,.035],2+j%2,twist=.12,n=5)
  for s in (-1,1):
   for j,z in enumerate([-.20,-.045,.14]):
    h.strand([[s*.28,.23,z],[s*.37,.16,z-.025],[s*.41,.04,z-.03],[s*.36,-.075+.024*j,z-.07]],
            [.080,.074,.034],[.089,.065,.034],2+j%2,twist=.12*s,n=5)
 elif key.startswith('Haku'):
  h.cap(front=.235,back=-.19,side=-.11,top=.350,wide=.398,deep=.36,rank=2)
  # Bun sits toward +Y, -Z (rear) with spiralling strips and a physical band.
  for j in range(8):
   a=2*math.pi*j/8
   x,z=.16*math.cos(a),-.135+.13*math.sin(a)
   h.strand([[x,.32,z],[x+.025,.47,z-.022],[x*.55,.55,z*.55-.09],[.035,.58,-.135]],
            [.105,.093,.049],[.103,.078,.040],2+j%3,twist=.26,n=6)
  for s in (-1,1):
   # Three different forelock lengths; tightly frame the cheeks, not the face.
   for j,(x,z,l) in enumerate([(.23,.31,-.43),(.28,.235,-.61),(.34,.11,-.52)]):
    h.strand([[s*(x-.11),.34,z-.07],[s*(x-.02),.18,z+.025],[s*(x+.035),-.16,z+.03],[s*(x+.010),l,z-.01]], [.085,.072,.048],[.067,.056,.031],2+j%3,twist=.1*s,n=6)
   for j,(x,z,l) in enumerate([(.13,-.30,-.44),(.23,-.24,-.52),(.32,-.16,-.41)]):
    h.strand([[s*(x-.035),.29,z+.095],[s*(x+.040),.06,z-.095],[s*(x+.046),-.21,z-.085],[s*(x+.019),l,z-.02]], [.095,.089,.052],[.086,.071,.042],1+j%3,twist=.11*s,n=6)
  tie(h,[0,.395,-.135],.175,.145,.041,'e9dfd0',(1,1,.89))
 elif key.startswith('Tsunade'):
  h.cap(front=.245 if key=='TsunadeSenju' else .21,back=-.16,side=-.07,top=.359,wide=.39,deep=.355,rank=2)
  for s in (-1,1):
   # Two main front locks and two shorter overlapping sweeps by each temple.
   for j,(x,z,l) in enumerate([(.28,.35,-.43),(.35,.27,-.53),(.32,.16,-.31)]):
    h.strand([[s*(.035+.068*j),.395,.18-.045*j],[s*(.18+.040*j),.318,z-.032],
      [s*x,.10,z+.03],[s*(x+.027),-.18,z+.014],[s*(x+.004),l,z-.019]], [.095,.089,.071,.044],[.075,.065,.054,.032],2+j,twist=.10*s,n=6)
   # Thick rear pigtail per side, broken into overlapping lobes instead of rails.
   for j,(x,z,l) in enumerate([(.24,-.27,-.93),(.31,-.30,-.81),(.36,-.21,-.76)]):
    h.strand([[s*(x-.09),.25,z+.11],[s*(x+.012),.035,z-.03],
      [s*(.29+.02*j),-.24,-.38],[s*(x+.012),-.54,z-.055],[s*(x-.015),l,z+.025]], [.105,.10,.092,.068],[.097,.086,.079,.053],2+j,twist=.15*s,n=7)
   for j in range(4):
    x=.052+.080*j
    h.strand([[s*x,.35,.06-j*.048],[s*(x+.044),.31,-.19],[s*(.17+.04*j),.07,-.39],[s*(.26+.016*j),-.225,-.36]],
            [.071,.073,.060],[.083,.070,.040],2+j%3,twist=.08*s,n=6)
   tie(h,[s*.31,-.23,-.36],.130,.102,.033,'733d42',(1,1,.83))
 else:raise KeyError(key)
 m=h.mesh();m.vertices+=CENTER
 return m

def hair_texture(m,seed):
 # Atlasing by material face with deliberately subtle streaks and luminance.
 # UVs span each swatch rather than sampling a single pixel (v135).
 col=m.visual.face_colors[:,:3]
 pal,idx=np.unique(col,axis=0,return_inverse=True);idx=idx.flatten()
 n=math.ceil(math.sqrt(len(pal)));tile=32
 atlas=np.zeros((n*tile,n*tile,3),np.uint8)
 y,x=np.mgrid[0:tile,0:tile];rng=np.random.default_rng(seed)
 for k,c in enumerate(pal):
  # Longitudinal bands, subtle gradient/striations, low contrast.
  v=(.94+.08*x/(tile-1)+.042*np.sin(x*.89+k)+.022*np.sin(x*2.43-k*.81)+.012*rng.normal(size=(tile,tile)))
  atlas[(k//n)*tile:(k//n+1)*tile,(k%n)*tile:(k%n+1)*tile]=np.clip(c[None,None,:]*v[:,:,None],0,255).astype(np.uint8)
 corners=np.array([[.12,.15],[.86,.26],[.31,.85]])
 uv=(np.repeat(np.c_[idx%n,idx//n],3,axis=0)+np.tile(corners,(len(idx),1)))/n;uv[:,1]=1-uv[:,1]
 v=m.vertices[m.faces].reshape(-1,3);f=np.arange(len(v)).reshape(-1,3)
 return trimesh.Trimesh(v,f,visual=trimesh.visual.TextureVisuals(uv=uv,material=PBRMaterial(baseColorTexture=Image.fromarray(atlas),metallicFactor=0,roughnessFactor=.85)),vertex_normals=np.repeat(m.face_normals,3,axis=0),process=False)

def sand_material(kind):
 # Genuine stone/sand UV textures: pigment clouds, dune veins, crust, fine speckle.
 # Each material has a different base/light/shadow. Never tint this atlas white
 # except neutral MeshPart base; preserve its baked RGB.
 rng=np.random.default_rng(882+sum(map(ord,kind)));N=256
 x,y=np.meshgrid(np.linspace(0,1,N,endpoint=False),np.linspace(0,1,N,endpoint=False))
 # Tileable spherical texture with smooth bands and small grain.
 warp=np.sin(2*np.pi*(x*2+y))*.13+np.sin(2*np.pi*(x*5-y*3))*.045
 dunes=np.sin(2*np.pi*(y*3+warp+np.sin(2*np.pi*x*3)*.065))
 ridges=np.maximum(0,np.sin(2*np.pi*(y*8+warp*2)))**7
 cloud=np.sin(2*np.pi*(x*3+y*2))*np.cos(2*np.pi*(x*2-y*5))
 grain=rng.normal(0,.075,(N,N))
 if kind=="ShuBody": dark,light=np.array([122,75,42]),np.array([232,191,120]);base=.53+.20*np.cos(2*np.pi*(x-.5))+.10*np.cos(2*np.pi*(y-.5))
 elif kind=="ShuHead": dark,light=np.array([146,85,44]),np.array([236,199,128]);base=.58+.16*np.cos(2*np.pi*(x-.5))-.12*np.cos(2*np.pi*y)
 elif kind=="ShuTail": dark,light=np.array([115,66,39]),np.array([218,166,91]);base=.43+.20*np.cos(2*np.pi*y*2)
 elif kind=="ShuFeet": dark,light=np.array([113,66,39]),np.array([205,152,83]);base=.43+.16*np.cos(2*np.pi*y)
 else: dark,light=np.array([133,79,43]),np.array([226,179,102]);base=.50+.18*np.cos(2*np.pi*y)
 amount=np.clip(base+.105*dunes+.07*cloud+.10*ridges+grain,0,1)
 tex=np.clip(dark[None,None,:]+(light-dark)[None,None,:]*amount[:,:,None],0,255).astype(np.uint8)
 return Image.fromarray(tex)
def sand_mesh(kind):
 if kind=="ShuFeet":
  from cabelos import bevel_mesh
  m=bevel_mesh()
 else:
  m=trimesh.creation.icosphere(subdivisions=3,radius=.5)
  v=m.vertices.copy()
  # Irregular facets and sand-rock crust, low-poly without altering creature joints.
  ang=np.arctan2(v[:,2],v[:,0]);h=v[:,1]*2
  jitter=1+.025*np.sin(ang*7+h*5)+.018*np.cos(ang*13-h*9)
  m.vertices=v*jitter[:,None]
  m.vertices=(m.vertices-m.bounds.mean(0))/m.extents
 m.fix_normals()
 vv=m.vertices[m.faces].reshape(-1,3);f=np.arange(len(vv)).reshape(-1,3)
 u=(np.arctan2(vv[:,2],vv[:,0])/(2*np.pi)+.5)
 v=np.arcsin(np.clip(vv[:,1]/np.maximum(np.linalg.norm(vv,axis=1),1e-8),-1,1))/np.pi+.5
 # Avoid UV seam stretching: wrap the low side when crossing the seam.
 uv=np.c_[u,v].reshape(-1,3,2)
 for tri in uv:
  if np.ptp(tri[:,0])>.5:tri[tri[:,0]<.5,0]+=1
 uv=uv.reshape(-1,2)
 material=PBRMaterial(baseColorTexture=sand_material(kind),metallicFactor=0,roughnessFactor=.92)
 return trimesh.Trimesh(vv,f,visual=trimesh.visual.TextureVisuals(uv=uv,material=material),vertex_normals=np.repeat(m.face_normals,3,axis=0),process=False)
HAIR_KEYS=[k for f in ['Gaara','Haku','Tsunade'] for k in KEYS[f]]
SAND_KEYS=['ShuBody','ShuHead','ShuLimb','ShuTail','ShuFeet']
def main():
 OUT.mkdir(exist_ok=True);s=trimesh.Scene();meta={}
 for j,key in enumerate(HAIR_KEYS):
  m=sculpt(key);assert m.is_watertight and m.is_winding_consistent and np.isfinite(m.vertices).all()
  cen=m.bounds.mean(0);sz=m.extents
  n=hair_texture(m,j+65);n.vertices-=cen
  s.add_geometry(n,geom_name='Hair_'+key,node_name='Hair_'+key,transform=trimesh.transformations.translation_matrix([j%5*2,0,j//5*2]))
  meta[key]={'center':cen.tolist(),'size':sz.tolist(),'faces':len(m.faces),'bounds':m.bounds.tolist()}
  print(key,'faces',len(m.faces),'size',sz.round(3))
 for j,key in enumerate(SAND_KEYS):
  m=sand_mesh(key);s.add_geometry(m,geom_name='Hair_'+key,node_name='Hair_'+key,transform=trimesh.transformations.translation_matrix([j*2,0,6]))
  sand_material(key).save(OUT/(key+'-textura.png'))
  print(key,len(m.faces),'triângulos')
 # Markers encode orientation of this exact imported scene. All are inert source objects.
 for key,pos in [('ACW_Origin',[0,0,10]),('ACW_Front',[0,0,12]),('ACW_Up',[0,2,10]),('ACW_Right',[2,0,10])]:
  m=trimesh.creation.box(extents=[.13,.13,.13])
  s.add_geometry(m,geom_name=key,node_name=key,transform=trimesh.transformations.translation_matrix(pos))
 (OUT/'manifesto.json').write_text(json.dumps(meta,indent=2))
 s.export(OUT/'AnimeCarss-Acabamento-v136.glb',include_normals=True)
 print('Pacote:',len(s.geometry),'malhas; 10 cabelos, 5 superfícies, 4 marcadores')
if __name__=='__main__':main()
