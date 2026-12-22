"""Estudo reprodutível em EGL. Usa os vértices do proprietário e os CFrames do Luau."""
from pathlib import Path
from functools import lru_cache
import json, gzip, math
import trimesh
import numpy as np
import moderngl as gl
from PIL import Image, ImageFont, ImageDraw, ImageFilter, ImageOps
D=Path(__file__).resolve().parent
A=D.parent/'ArteArena'
M=D.parent/'ModelosTropa'
poses=json.loads(gzip.decompress((M/'Poses.json.gz').read_bytes()))
source=trimesh.load(M/'Naruto_Sage_R6.glb',force='scene',process=False)
rei=json.loads((D/'Rei.json').read_text())
ctx=gl.create_standalone_context(backend='egl')
ctx.enable(gl.DEPTH_TEST)
program=ctx.program(vertex_shader="""#version 330
in vec3 pos;
in vec3 rgb;
out vec3 color;
void main(){gl_Position=vec4(pos,1.0);color=rgb;}
""",fragment_shader="""#version 330
in vec3 color;
out vec4 pixel;
void main(){pixel=vec4(color,1.0);}
""")
def gem(age):
    m=trimesh.creation.icosphere(subdivisions=3)
    u=(np.linalg.norm(m.vertices[:,[0,1]],axis=1)**5)[:,None]
    swirl=np.sin((m.vertices[:,0]+m.vertices[:,2])*12+age*17)
    c=(1-u)*np.array([.06,.67,1])+u*np.array([.87,1,1])+np.maximum(0,swirl[:,None])**3*.32
    return m,c
def chunks(name,i,effect):
    if name=='Rei':
        for o in rei:
            m=trimesh.creation.box(extents=o['size'])
            yield m, np.tile(o['rgb'],(8,1)),1,o['cf']
    else:
        pose=poses['frames'][i]
        for key,m in source.geometry.items():
            yield m,m.visual.vertex_colors[:,:3]/255,poses['scale'],pose[key]
        if 112<i<163 and effect:
            m,c=gem(i/20)
            amt=min(1,(i-112)/20,(163-i)/9)
            yield m,c,.29*amt,pose['Hand']+[1,0,0,0,1,0,0,0,1]
def render(name,w,h,i=0,full=False,angle=8,effect=False):
    tri=[]
    rot=trimesh.transformations.rotation_matrix(-math.radians(angle),[0,1,0])[:3,:3]
    scale=3.08 if full else (1.68 if name=='Rei' else 1.99)
    center=1.33 if full else (1.816 if name=='Rei' else 1.807)
    for m,c,r,cf in chunks(name,i,effect):
        p=(m.vertices-m.bounds.mean(axis=0))*r@np.array(cf[3:]).reshape(3,3).T+cf[:3]
        p=(p-[0,center,.18])@rot.T
        f=p[m.faces]
        n=np.cross(f[:,1]-f[:,0],f[:,2]-f[:,0])
        n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
        sun=np.clip(n@[-.52,.66,.64],0,1)
        shade=np.where(sun>.66,1.12,np.where(sun>.22,1.02,.79))[:,None,None]
        col=c[m.faces]*shade
        tri.append(np.concatenate([f*[2*h/(w*scale),2/scale,-.17],col],axis=2))
    vbo=ctx.buffer(np.concatenate(tri).astype('f4').tobytes())
    vao=ctx.vertex_array(program,[(vbo,'3f 3f','pos','rgb')])
    buf=ctx.simple_framebuffer((w*2,h*2),components=4)
    buf.use();buf.clear(0,0,0,0);vao.render()
    im=Image.frombytes('RGBA',buf.size,buf.read(components=4)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    buf.release();vao.release();vbo.release()
    ink=Image.new('RGBA',im.size,(3,10,24,0))
    ink.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(9)))
    ink.alpha_composite(im)
    return ink.resize((w,h),Image.Resampling.LANCZOS)
ice='#EAF8FF';cyan='#51E5FF';gold='#F4C65D';dark='#07162E';green='#39E6A0';muted='#ABC7DE';red='#FF525B'
@lru_cache(None)
def font(f,s):
    t=ImageFont.truetype(str(D/'fontes'/(f+'.ttf')),s)
    if f=='fredoka': t.set_variation_by_axes([700,100])
    if f=='nunito': t.set_variation_by_axes([650])
    return t
def label(b,x,y,text,size=18,col=ice,f='fredoka',anchor='mm',stroke=0):
    d=ImageDraw.Draw(b)
    d.text((x,y),text,fill=col,font=font(f,size),anchor=anchor,stroke_width=stroke,stroke_fill='#031029')
@lru_cache(None)
def art(name):
    return Image.open(next(root/(name+'.png') for root in (D,A) if (root/(name+'.png')).exists())).convert('RGBA')
def blit(b,name,x,y,w,h=None):
    b.alpha_composite(art(name).resize((w,h or w),Image.Resampling.LANCZOS),(x,y))
def slice9(b,name,x,y,w,h,k=26):
    src=art(name);a=src.width*38//96
    for a0,a1,x0,x1 in [(0,a,0,k),(a,src.width-a,k,w-k),(src.width-a,src.width,w-k,w)]:
        for b0,b1,y0,y1 in [(0,a,0,k),(a,src.height-a,k,h-k),(src.height-a,src.height,h-k,h)]:
            im=src.crop((a0,b0,a1,b1)).resize((x1-x0,y1-y0),Image.Resampling.LANCZOS)
            b.alpha_composite(im,(x+x0,y+y0))
def mana(b,x,y,v,s=64):
    blit(b,'Mana',x-s//2,y-s//2,s,round(s*248/240))
    label(b,x,y+int(s*.08),str(v),int(s*(.31 if v<100 else .264)),ice,stroke=1)
def button(b,x,y,w,h,title,state='Botao'):
    slice9(b,state,x,y,w,h,15)
    if title:label(b,x+w//2,y+h//2-1,title,19,dark if state=='Primario' else muted if state=='Inativo' else ice)
def panel(b,x,y,name,tier,role,land,world,stats,desc,status,actions,actor=False):
    p=Image.new('RGBA',(414,630))
    slice9(p,'Painel',0,0,414,630,34)
    slice9(p,'Tipo'+str(tier),20,24,52,51,14)
    label(p,46,49,'T'+str(tier),18,gold)
    lines=name.replace(' Guerra Ninja','\nGuerra Ninja').splitlines()
    for i,l in enumerate(lines):label(p,84,49+(i-(len(lines)-1)/2)*25,l,26,ice,'fredoka','lm',1)
    mana(p,313,47,tier,57)
    button(p,350,25,45,47,'');blit(p,'Fechar',360,36,24)
    view=ImageOps.fit(art(land),(370,246))
    if actor:view.alpha_composite(render('Rei',370,216))
    else:
        view.alpha_composite(Image.new('RGBA',view.size,(4,17,41,138)))
        label(view,185,102,'Modelo pendente',18,ice,'nunito')
    view.alpha_composite(Image.new('RGBA',(370,44),(4,17,41,224)),(0,202))
    blit(view,'Cura' if role=='Suporte' else 'Espada',13,207,34)
    label(view,104,223,role,17)
    blit(view,land+'I',193,207,34);label(view,290,223,world,17)
    p.alpha_composite(view,(22,92))
    d=ImageDraw.Draw(p)
    for j,(icon,caption,value) in enumerate(stats):
        step=366//len(stats);a=24+step*j
        if j:d.line((a,361,a,401),fill='#27648C')
        blit(p,icon,a+step//2-52,359,42)
        label(p,a+step//2+1,367,caption,13,muted,'nunito','lm')
        label(p,a+step//2+1,390,value,22,green if caption=='CURA' else ice,'fredoka','lm')
    d.line((40,418,374,418),fill='#30729D')
    d.polygon([(201,418),(207,413),(213,418),(207,423)],fill=gold)
    for i,l in enumerate(desc.splitlines()):label(p,34,450+i*23,l,17,ice,'nunito','lm')
    blit(p,'Pronto',36,490,30);label(p,82,504,status,18,green,'fredoka','lm')
    w=366//len(actions)
    for i,a in enumerate(actions):
        button(p,26+i*w,539,w-4,60,a,'Primario' if i==len(actions)-1 else 'Botao')
    b.alpha_composite(p,(x,y))
def ground(w,h):
    m=np.mgrid[:h,:w]
    ramp=np.clip(1-((m[1]/w-.41)**2+(m[0]/h-.3)**2)*2,0,1)
    return Image.fromarray((np.array([4,13,30])+ramp[:,:,None]*[5,21,38]).astype('uint8')).convert('RGBA')
def main():
    b=ground(1392,884)
    blit(b,'Letreiro',36,22,364,96)
    label(b,1347,56,'Estudo de interface   /   renderização fora do Studio',19,muted,'nunito','rm')
    label(b,1347,89,'01     INSPEÇÃO      •      MÃO      •      CONTROLES',15,cyan,'fredoka','rm')
    panel(b,32,142,'Rei',1,'Ofensiva','Pradaria','Pradaria',[('Espada','ATK','3'),('Escudo','DEF','3/3')],'A primeira tropa protege a faixa.','Pronta para agir',['Atacar'],True)
    x,y=514,159
    slice9(b,'Tipo2',x,y,255,357,23)
    a=ImageOps.fit(art('Pradaria'),(221,192))
    a.alpha_composite(render('Sage',221,192))
    b.alpha_composite(a,(x+17,y+21))
    mana(b,x+42,y+43,2,74)
    slice9(b,'Botao',x+180,y+14,63,45,13);label(b,x+211,y+36,'T2',19)
    label(b,x+127,y+242,'Naruto Sábio',25)
    label(b,x+127,y+278,'Ofensiva',18,muted,'nunito')
    for k,(icon,v) in enumerate([('Espada','5'),('Escudo','4')]):
        blit(b,icon,x+42+k*107,y+295,38);label(b,x+96+k*107,y+314,v,24)
    blit(b,'Verso',800,159,255,357)
    label(b,784,555,'Frente T2    /    Verso compartilhado',18,muted,'nunito')
    for i,n in enumerate([9,10,100]):mana(b,1137+i*83,201,n,74)
    button(b,1103,278,245,57,'Finalizar turno','Primario')
    button(b,1103,354,245,57,'Cancelar')
    button(b,1103,430,245,57,'Ação indisponível','Inativo')
    d=ImageDraw.Draw(b)
    d.line((510,602,1350,602),fill='#24527A')
    icons=['Espada','Escudo','Cura','Tempo','Fechar','Voltar','Pronto','Mira','DunasI','PradariaI','InfernoI','NoiteI','BosqueI','GeleiraI','CeuI','RochaI']
    for i,size in enumerate([16,24,40]):
        v=643+i*57
        label(b,526,v,str(size)+' px',16,muted,'nunito','lm')
        for j,n in enumerate(icons):blit(b,n,610+j*48-size//2,v-size//2,size)
    d.line((40,808,1350,808),fill='#24527A')
    label(b,44,839,'Modelos do projeto   /   Rei em peças do jogo e Sábio a partir do GLB recebido',18,muted,'nunito','lm')
    label(b,1344,839,'ANIME CARD WARS     •     0.12',16,gold,'fredoka','rm')
    b.convert('RGB').save(D/'Painel-e-cartas.png')
    b=ground(1392,1040)
    label(b,40,45,'Composição e prova tipográfica',28,ice,'fredoka','lm')
    label(b,1340,45,'02     ESTUDO FORA DO STUDIO',16,cyan,'fredoka','rm')
    for i,(n,t,land,stats,d,s,acts) in enumerate([
        ('Tsunade Senju',1,'Bosque',[('Escudo','DEF','3/3'),('Cura','CURA','+3')],'Recupera até 3 PV de outra aliada ferida.','Pronta para agir',['Curar']),
        ('Naruto Baryon',4,'Pradaria',[('Espada','ATK','9'),('Escudo','DEF','10/10')],'Carga 2/2  ·  Banir por 2 rodadas sem\\ngastar mana.','Especial pronto',['Atacar','Banir · 0 mana']),
        ('Tsunade Guerra Ninja',3,'Bosque',[('Espada','ATK','3'),('Escudo','DEF','4/4'),('Cura','CURA','+6')],'Recupera até 6 PV de outra aliada ferida.','Pronta para agir',['Atacar','Curar'])]):
        panel(b,38+i*450,89,n,t,'Ofensiva' if t==4 else 'Suporte',land,land,stats,d.replace('\\n','\n'),s,acts)
    for i,(f,title) in enumerate([('fredoka','Fredoka 700'),('nunito','Nunito 650'),('luckiestguy','Luckiest Guy')]):
        x=55+i*450
        for j,(msg,sz) in enumerate([(title,18),('Tsunade Guerra Ninja',26),('Noite Escura',22),('A primeira tropa protege a faixa.',17),('12/12       +6       0/2',22),('Ação indisponível      Finalizar turno',19)]):
            label(b,x,766+j*40,msg,sz,cyan if not j else ice,f,'lm')
    b.convert('RGB').save(D/'Tipografia.png')
if __name__=='__main__':main()
