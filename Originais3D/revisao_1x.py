"""Revisão externa em tempo real de três ações, diretamente dos CFrames da partida.
Alvo neutro apenas para leitura de trajetória; sem simular resultado de dano.
"""
from render import *
import subprocess
W,H=960,540
names=['Gaara • Shippuden','Gaara • Ferido','Gaara • Guerra Ninja','Gaara • Beast Mode','Shukaku','Naruto • Shippuden','Naruto • Kurama 1','Haku • Edo Tensei','Tsunade • Hokage']
labels=['Crista esculpida • areia, sulcos e dispersão','Caixão de areia • placas, compressão e fragmentos','Chuva de espinhos • espiral e queda','Voo orbital • fitas de areia e três ondas','Duas frentes • três ondas e pressão final','Clones, elevação, arremesso e choque','Três deslocamentos e Rasengan • trilhas e clarão','Espelhos • três lançamentos sucessivos','Chute aéreo e ruptura do chão']
camera=Rotation.from_euler('YX',[69,-12],degrees=True).as_matrix()
def dummy(offset=(0,0,0)):
    tris=[]
    for pos,size,c in [
        ([0,1.25,5.3],[.86,.86,.48],[.46,.54,.64]),
        ([0,1.99,5.3],[.65,.63,.55],[.64,.68,.72]),
        ([-.63,1.18,5.3],[.37,.88,.43],[.42,.51,.59]),
        ([.63,1.18,5.3],[.37,.88,.43],[.42,.51,.59]),
        ([-.22,.40,5.3],[.40,.80,.43],[.38,.46,.55]),
        ([.22,.40,5.3],[.40,.80,.43],[.38,.46,.55])]:
        m=trimesh.creation.box(extents=size);m.apply_translation(np.asarray(pos)+offset);v=m.vertices[m.faces]
        tris.append((v,np.broadcast_to(c,v.shape)))
    return tris
DUMMY=dummy();DUMMY2=dummy((2.7,0,-.3))
def scene(name,index):return make(name,index)+DUMMY+(DUMMY2 if name=="Shukaku" else [])
def view(name):
    obj=load(name);last=len(obj["frames"])-1
    lo=np.ones(3)*np.inf;hi=-lo.copy()
    for index in sorted(set(range(62,last,4))|{62,last}):
        pts=np.concatenate([v for v,c in scene(name,index)])@camera
        lo=np.minimum(lo,pts.min((0,1)));hi=np.maximum(hi,pts.max((0,1)))
    span=hi-lo
    return (lo+hi)*.5,min(W*.91/max(span[0],.01),H*.66/max(span[1],.01))
def draw(name,index,shot):
    mesh=scene(name,index)
    f=np.concatenate([v for v,c in mesh]);col=np.concatenate([c for v,c in mesh])
    center,scale=shot
    f=f@camera-center
    n=np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0]);n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
    sun=np.clip(n@[-.58,.65,.69],0,1);shade=np.where(sun>.77,1.16,np.where(sun>.36,1.04,.785))
    col=col*shade[:,None,None]+np.maximum(0,n[:,0])[:,None,None]*[.021,.036,.071]
    f*=[2*scale/W,2*scale/H,-.11]
    f[:,:,1]-=.055
    ctx=st.ctx
    vbo=ctx.buffer(np.concatenate([f,col],axis=2).astype('f4').tobytes())
    vao=ctx.vertex_array(st.program,[(vbo,'3f 3f','pos','rgb')])
    buf=ctx.simple_framebuffer((W,H),components=4)
    buf.use();buf.clear(0,0,0,0);vao.render()
    im=Image.frombytes('RGBA',buf.size,buf.read(components=4)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    buf.release();vao.release();vbo.release()
    ink=Image.new('RGBA',im.size,(3,8,21,0));ink.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(3)));ink.alpha_composite(im)
    return ink
path=out/'Animacoes-1x-v135.mp4'
pipe=subprocess.Popen(['ffmpeg','-loglevel','error','-y','-f','rawvideo','-vcodec','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','30','-i','-','-pix_fmt','yuv420p','-vcodec','libx264','-crf','18','-movflags','+faststart',str(path)],stdin=subprocess.PIPE)
for name,label in zip(names,labels):
    obj=load(name);dur=obj['duration'];contact=obj['impact'];frames=len(obj['frames'])-63;shot=view(name)
    for i in range(math.ceil((dur+.5)*30)):
        t=min(dur,i/30);idx=62+round(t/dur*frames);b=canvas(W,H)
        d=ImageDraw.Draw(b);d.rounded_rectangle((18,96,W-18,H-67),radius=16,fill='#1b3650',outline='#314e68')
        im=draw(name,idx,shot);b.alpha_composite(im)
        st.label(b,24,34,name,28,st.ice,anchor='lm')
        st.label(b,24,73,label,18,st.muted,anchor='lm')
        phase='Preparação' if t<.55 else 'Execução' if t<contact else 'Contato' if t<contact+.18 else 'Recuperação'
        st.label(b,W-24,35,f'{t:04.2f} s / {dur:.2f} s',22,st.gold,anchor='rm')
        st.label(b,W-24,73,phase,18,st.cyan,anchor='rm')
        d.rounded_rectangle((26,H-53,W-26,H-44),radius=3,fill='#20364b')
        d.rounded_rectangle((26,H-53,26+(W-52)*t/dur,H-44),radius=3,fill='#eecb83')
        x=26+(W-52)*contact/dur;d.line((x,H-59,x,H-40),fill='#fcf8e8',width=2)
        st.label(b,26,H-23,'REVISÃO EXTERNA • 1× • malhas e CFrames; partículas nativas no Studio',14,st.muted,anchor='lm')
        pipe.stdin.write(b.convert('RGB').tobytes())
pipe.stdin.close();assert pipe.wait()==0
print(path)
