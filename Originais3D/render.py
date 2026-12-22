"""Render EGL a partir dos CFrames medidos, sem redesenhar silhuetas. Execute após exportar.py."""
from exportar import *
from cabelos import mesh_for, body_mesh, RAW, KEYS, EXTRA
HAIR_KEYS={k for keys in KEYS.values() for k in keys}
from functools import lru_cache
sys.path.insert(0,str(D.parent/'ArteHUD'))
import estudo as st
from PIL import Image, ImageDraw, ImageFilter
import math,subprocess
out=D/'Previas';out.mkdir(exist_ok=True)
entries=[d[:2] for d in designs]
entries.insert(1,('NarutoSage','Sábio • R6 fornecido'))
@lru_cache(None)
def load(name):
 return json.loads(gzip.decompress((samples/(slug(name)+'.json.gz')).read_bytes()))
@lru_cache(None)
def shape(kind):
 m=mesh(kind)
 return m.vertices.view(np.ndarray),m.faces.view(np.ndarray)
@lru_cache(None)
def details(n,k,sz,c):return body_mesh(n,k,sz,c)
@lru_cache(None)
def hair(key):return mesh_for(key)
@lru_cache(None)
def fxmesh(key):
 m=EXTRA[key]();m.vertices=(m.vertices-m.bounds.mean(0))/m.extents;return m
@lru_cache(None)
def sage(name):
 m=st.source.geometry[name];return (m.vertices-m.bounds.mean(axis=0))*st.poses['scale'],m.faces,m.visual.vertex_colors[:,:3]/255
def make(name,frame,extras=True):
 tri=[]
 if name==entries[1][1]:
  for m,c,r,cf in st.chunks('Sage',frame,extras):
   v=(m.vertices-m.bounds.mean(axis=0))*r@np.array(cf[3:]).reshape(3,3).T+cf[:3]
   tri.append((v[m.faces],c[m.faces]))
  return tri
 d=load(name)
 t,pose,fx,a,hidden,*cloneHair=d['frames'][frame]
 world={j[0]:mat(p) for j,p in zip(d['nodes'],pose)}
 for n,k,sz,c,cf,alpha,*joint in (d['parts']+(fx if extras and fx else [])):
  if d['key'] in HAIR_KEYS and joint and joint[0]=='Hair' and n in RAW:continue
  matrix=mat(cf)
  if joint and joint[0]!='Clone': matrix=world[joint[0]]@matrix;alpha=max(a,alpha)
  if alpha>=.78 or (joint and joint[0] in hidden) or (n=='Espelho' and alpha>=.46) or (n=='Halo'):continue
  if k.startswith("Mesh:"):
   m=fxmesh(k.split(":",1)[1])
   pos=(m.vertices*np.asarray(sz)@matrix[:3,:3].T+matrix[:3,3])[m.faces]
   col=m.visual.face_colors[:,:3]/255*(1-.45*alpha)
   tri.append((pos,np.broadcast_to(col[:,None,:],pos.shape)));continue
  group=joint[-1] if joint else None
  detail=details(n,k,tuple(sz),tuple(c)) if d['key'] in HAIR_KEYS and group and group not in ('Hair','Mask','RightWeapon','LeftWeapon','Bag') and (group!='Head' or n=='Head') else None
  if detail is not None:
   pos=(detail.vertices@matrix[:3,:3].T+matrix[:3,3])[detail.faces]
   col=detail.visual.face_colors[:,:3]/255
   tri.append((pos,np.broadcast_to(col[:,None,:],pos.shape)));continue
  pts,f=shape(k)
  pos=(pts*sz@matrix[:3,:3].T+matrix[:3,3])[f]
  # Pontos decorativos de material translúcido são aproximados pela cor sob luz difusa.
  col=np.array(c)*(1-alpha*.55)+np.array([.09,.22,.34])*alpha*.55
  tri.append((pos,np.broadcast_to(col,pos.shape)))
 if d['key'] in HAIR_KEYS and a<.78 and 'Hair' in world:
  m=hair(d['key']);matrix=world['Hair']
  pos=(m.vertices@matrix[:3,:3].T+matrix[:3,3])[m.faces]
  col=m.visual.face_colors[:,:3]/255
  tri.append((pos,np.broadcast_to(col[:,None,:],pos.shape)))
 if cloneHair:
  for transform,fade in cloneHair[0]:
   if fade>=.78:continue
   m=hair(d['key']);matrix=mat(transform)
   pos=(m.vertices@matrix[:3,:3].T+matrix[:3,3])[m.faces]
   col=m.visual.face_colors[:,:3]/255*(1-fade*.6)
   tri.append((pos,np.broadcast_to(col[:,None,:],pos.shape)))
 return tri
def render(name,w,h,frame=0,angle=0,mode='full',fast=False):
 if mode=='portrait' and name==entries[1][1]:return st.render("Sage",w,h,frame,False,8,False)
 tris=make(name,frame)
 if not tris:return Image.new("RGBA",(w,h))
 f=np.concatenate([v for v,c in tris]);color=np.concatenate([c for v,c in tris])
 if mode=='portrait':
  cam=mat(load(name)['camera'])
  f=(f-cam[:3,3])@cam[:3,:3]
 elif mode=='action':
  f=f@Rotation.from_euler('YX',[angle,-9],degrees=True).as_matrix()
 else:
  f=(f-[0,1.34,0])@Rotation.from_euler('YX',[angle,-4],degrees=True).as_matrix()
 n=np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]);n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
 sun=np.clip(n@[-.58,.65,.69],0,1)
 shade=np.where(sun>.77,1.16,np.where(sun>.36,1.04,.785))
 col=color*shade[:,None,None]+np.maximum(0,n[:,0])[:,None,None]*[.021,.036,.071]
 if mode=='portrait':
  f[:,:,:2]/=-f[:,:,2:3]*math.tan(math.radians(13))*np.array([w/h,1])
  f[:,:,2]*=-.09
 else:
  span=3.17 if 'Shukaku' not in name else 3.56
  if mode=='action':
   lo=f.min(axis=(0,1));hi=f.max(axis=(0,1));f-=(hi+lo)*.5
   span=max(span,(hi[1]-lo[1])*1.13,(hi[0]-lo[0])*h/w*1.10)
  f*=[2*h/(w*span),2/span,-.11]
 ctx=st.ctx
 vbo=ctx.buffer(np.concatenate([f,col],axis=2).astype('f4').tobytes())
 vao=ctx.vertex_array(st.program,[(vbo,'3f 3f','pos','rgb')])
 k=1 if fast else 2
 buf=ctx.simple_framebuffer((w*k,h*k),components=4)
 buf.use();buf.clear(0,0,0,0);vao.render()
 im=Image.frombytes('RGBA',buf.size,buf.read(components=4)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 buf.release();vao.release();vbo.release()
 ink=Image.new('RGBA',im.size,(3,8,21,0));ink.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(3 if fast else 9)));ink.alpha_composite(im)
 return ink.resize((w,h),Image.Resampling.LANCZOS)
def canvas(w,h):
 return Image.fromarray(np.broadcast_to(np.linspace([10,22,42],[18,42,70],h,dtype='uint8')[:,None,:],(h,w,3))).convert('RGBA')
def panel(b,x,y,w,h,i):
 d=ImageDraw.Draw(b)
 d.rounded_rectangle((x,y,x+w,y+h),radius=18,fill='#1a3554',outline='#315273',width=2)
 d.ellipse((x+w*.14,y+h*.10,x+w*.86,y+h*.86),fill='#224569')
 d.ellipse((x+w*.19,y+h*.866,x+w*.81,y+h*.955),fill='#0e243d')
def title(b,x,y,text,size=32,col=st.ice):
 st.label(b,x,y,text,size,col,anchor='lm')
def sheet():
 board=canvas(1920,1500)
 title(board,54,65,'ANIME CARD WARS',51);title(board,55,122,'ESTUDO DE VOLUME     /     14 MODELOS ADAPTADOS     +     R6 DO PROJETO',22,st.cyan)
 st.label(board,1863,86,'03   /   ELENCO',29,st.gold,anchor='rm')
 for i,(key,name) in enumerate(entries):
  x=53+i%5*365;y=176+i//5*428
  panel(board,x,y,350,344,i)
  board.alpha_composite(render(name,344,336,0,11),(x+3,y+3))
  title(board,x+9,y+375,f'{i+1:02}',25,st.gold);title(board,x+58,y+375,name,21)
  title(board,x+59,y+403,'R6  •  GLB' if i==1 else 'PEÇAS ARTICULADAS',14,st.muted)
 board.convert('RGB').save(out/'Elenco.png')
 board.thumbnail((1100,980));board.save(out/'Miniatura.png')
def contact(name):
 if name==entries[1][1]:return 151
 d=load(name);q={'NarutoBase':.5,'NarutoKurama1':.91,'NarutoBaryon':.29,'GaaraShippuden':.64,'GaaraFerido':.88,'GaaraGuerra':.71,'GaaraBeast':.7,'Shukaku':.73,'HakuClassico':.72,'HakuFerida':.88,'HakuEdo':.70,'TsunadeSenju':1,'TsunadeHokage':.79,'TsunadeGuerra':.68}[d['key']]
 return 62+round(q*d['impact']/d['duration']*(len(d['frames'])-63))
def sets():
 for i,(key,name) in enumerate(entries):
  b=canvas(2048,1300)
  title(b,56,65,f'{i+1:02}     /     '+name,45)
  st.label(b,1986,66,'ANIME CARD WARS     •     ESTUDO 3D',24,st.cyan,anchor='rm')
  for j,a in enumerate([0,180,90,36]):
   x=50+j*492
   panel(b,x,120,474,480,i)
   b.alpha_composite(render(name,466,464,0,a),(x+4,128))
   title(b,x+9,632,['Frente','Costas','Perfil','Três quartos'][j],24,st.muted)
  for j,(x,w,mode) in enumerate([(50,474,'full'),(542,556,'portrait'),(1116,884,'action')]):
   panel(b,x,686,w,494,i)
   frame=([97,13,151] if i==1 else [61,18,contact(name)])[j]
   im=render(name,w-4,480,frame,[-22,8,137 if key in ('HakuEdo','HakuFerida') else -38][j],mode)
   b.alpha_composite(im,(x+2,692))
   title(b,x+9,1216,['Guarda','Retrato','Cura' if key=='TsunadeSenju' else 'Habilidade'][j],25,st.gold)
  title(b,59,1263,'Geometria e transformações amostradas em Luau    /    Luz de estúdio externa    /    Efeitos translúcidos aproximados',17,st.muted)
  b.convert('RGB').save(out/(slug(name)+'.png'))
def video():
 pipe=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-vcodec','rawvideo','-pix_fmt','rgb24','-s','1280x720','-r','20','-i','-','-pix_fmt','yuv420p','-vcodec','libx264','-crf','17','-movflags','+faststart',str(out/'Elenco.mp4')],stdin=subprocess.PIPE)
 for group in range(5):
  base=canvas(1280,720);title(base,44,63,'ANIME CARD WARS',42);st.label(base,1232,65,'POSES  3D       /       0'+str(group+1),26,st.cyan,anchor='rm')
  for j,(_,name) in enumerate(entries[group*3:group*3+3]):
   panel(base,38+j*408,125,386,467,0);title(base,49+j*408,631,name,25)
  title(base,47,681,'Estudo externo de articulação    /    Câmera orbital    /    Reprodução sincronizada das poses',19,st.muted)
  actionSeconds=max(4.50 if name==entries[1][1] else load(name)["duration"] for _,name in entries[group*3:group*3+3])
  for frame in range(80+math.ceil(actionSeconds*20)):
   b=base.copy()
   for j,(_,name) in enumerate(entries[group*3:group*3+3]):
    if name!=entries[1][1]:
     obj=load(name)
     i=round((frame/20%obj["frames"][60][0])/obj["frames"][60][0]*60) if frame<80 else 62+round(min(1,(frame-80)/20/obj["duration"])*(len(obj["frames"])-63))
    else: i=frame if frame<80 else 90+round(min(1,(frame-80)/90)*90)
    im=render(name,382,449,i,math.sin(frame/19)*34,'full' if frame<80 else 'action',True)
    b.alpha_composite(im,(40+j*408,130))
   pipe.stdin.write(b.convert('RGB').tobytes())
 pipe.stdin.close();assert pipe.wait()==0
if __name__=='__main__':
 sheet()
 if '--sheet' not in sys.argv:sets();video()
