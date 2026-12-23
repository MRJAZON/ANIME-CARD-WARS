"""Pranchas renderizadas das peças/CFrames produzidos pelos módulos Luau reais."""
from pathlib import Path
import json, math, numpy as np, trimesh, moderngl
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy.spatial.transform import Rotation
D=Path(__file__).resolve().parent/'Previas143'
data=json.loads((D/'amostras.json').read_text())
ctx=moderngl.create_standalone_context(backend='egl')
program=ctx.program(vertex_shader='''#version 330
in vec3 pos;in vec3 rgb;out vec3 col;void main(){gl_Position=vec4(pos,1);col=rgb;}''',fragment_shader='''#version 330
in vec3 col;out vec4 f;void main(){f=vec4(col,1);}''')
ctx.enable(moderngl.DEPTH_TEST)
hair={}
for family in ('west','rock','sky','dark'):
 try:
  mod=__import__('hair_'+family+'143')
 except ModuleNotFoundError:continue
 hair.update(mod.build())
for key in ('SasoriMarionnette','Tobi'):hair.pop(key,None)
wedge=trimesh.convex.convex_hull(np.array([[-.5,-.5,-.5],[-.5,-.5,.5],[.5,-.5,-.5],[.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]]))
shapes={'Block':trimesh.creation.box(),'Ball':trimesh.creation.icosphere(subdivisions=2,radius=.5),'Cylinder':trimesh.creation.cylinder(radius=.5,height=1,sections=16),'Wedge':wedge}
shapes['Cylinder'].apply_transform(trimesh.transformations.rotation_matrix(math.pi/2,[0,1,0]))
def triangles(parts,key=None,hairCF=None):
 fs=[];cs=[]
 for p in parts:
  if p.get('alpha',0)>.78:continue
  if hairCF and key in hair and p.get('joint')=='Hair':continue
  m=shapes.get(p.get('shape','Block'),shapes['Block'])
  r=np.array(p['cf'][3:]).reshape(3,3)
  v=(m.vertices*np.array(p['size']))@r.T+np.array(p['cf'][:3])
  f=v[m.faces]
  col=np.array(p['rgb'])*(1-.35*p.get('alpha',0))
  fs.append(f);cs.append(np.broadcast_to(col,f.shape))
 if hairCF and key in hair:
  m=hair[key]
  f=(m.vertices@np.array(hairCF[3:]).reshape(3,3).T+np.array(hairCF[:3]))[m.faces]
  col=m.visual.face_colors[:,:3]/255.
  fs.append(f);cs.append(np.broadcast_to(col[:,None,:],f.shape))
 return np.concatenate(fs),np.concatenate(cs)
def render(parts,W,H,angle=16,elev=-9,key=None,hairCF=None):
 f,c=triangles(parts,key,hairCF)
 f=f@Rotation.from_euler('YX',[angle,elev],degrees=True).as_matrix()
 lo=f.min(axis=(0,1));hi=f.max(axis=(0,1));f-=(hi+lo)*.5
 span=max((hi[1]-lo[1])*1.12,(hi[0]-lo[0])*H/W*1.10,.5)
 n=np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]);n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
 sun=np.maximum(0,n@[-.52,.65,.62]);shade=.65+.43*sun+.12*(sun>.75)
 col=np.clip(c*shade[:,None,None]+.025,0,1)
 f*=np.array([2*H/(W*span),2/span,-1/max(10,(hi[2]-lo[2])*2)])
 buf=ctx.simple_framebuffer((W*2,H*2),components=4);buf.use();buf.clear(0,0,0,0)
 vbo=ctx.buffer(np.concatenate([f,col],axis=2).astype('f4').tobytes());vao=ctx.vertex_array(program,[(vbo,'3f 3f','pos','rgb')]);vao.render()
 im=Image.frombytes('RGBA',buf.size,buf.read(components=4)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 buf.release();vao.release();vbo.release()
 outline=Image.new('RGBA',im.size,(9,14,25,0));outline.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(5)));outline.alpha_composite(im)
 return outline.resize((W,H),Image.Resampling.LANCZOS)
font='/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';bold='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
def label(im,xy,s,size=22,col='#deedf7',b=False):ImageDraw.Draw(im).text(xy,s,font=ImageFont.truetype(bold if b else font,size),fill=col)
def panel(im,x,y,w,h):
 d=ImageDraw.Draw(im);d.rounded_rectangle((x,y,x+w,y+h),radius=15,fill='#1d3249',outline='#355471',width=2)
 d.ellipse((x+w*.12,y+h*.17,x+w*.88,y+h*.93),fill='#24445b')
def paste(im,parts,x,y,w,h,angle=16,key=None,hairCF=None):
 panel(im,x,y,w,h);im.alpha_composite(render(parts,w-12,h-12,angle,key=key,hairCF=hairCF),(x+6,y+6))
board=Image.new('RGBA',(1620,1440),'#0d1b2b')
label(board,(42,27),'ANIME CARD WARS  /  V143.3',45,b=True)
label(board,(45,82),'Modelos restaurados e revisados • geometria e poses reais Luau',23,'#80d8d3')
for i,row in enumerate(data):
 x=40+i%4*394;y=130+i//4*430
 paste(board,row['parts'],x,y,360,345,20,row['key'],row.get('hairCF'))
 label(board,(x+5,y+355),row['name'],22,b=True)
 label(board,(x+5,y+386),f"{len(row['parts'])} peças · {row['tones']} tons",17,'#91b8cd')
 # Render per-character front, rear, profile, and contact.
 sheet=Image.new('RGBA',(1350,790),'#0d1b2b');label(sheet,(24,14),row['name'],32,b=True)
 for j,a in enumerate([0,180,90]):
  paste(sheet,row['parts'],22+j*435,62,410,342,a,row['key'],row.get('hairCF'));label(sheet,(28+j*435,410),['Frente','Costas','Perfil'][j],18)
 for j,a in enumerate(row['actions']):
  pts=a['contact']['parts']+a['contact']['fx']
  paste(sheet,pts,22+j*655,448,630,290,-37,row['key'],a['contact'].get('hairCF'));label(sheet,(26+j*655,744),f"{a['kind']}  •  contato {a['contact']['t']:.2f}s",19)
 sheet.convert('RGB').save(D/(row['key']+'.jpg'),quality=93)
board.convert('RGB').save(D/'Elenco143.jpg',quality=94)
print("Rendered",len(data),"sheets, actual native parts.")
