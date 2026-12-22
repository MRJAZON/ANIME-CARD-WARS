"""Cabelos low-poly reais, guiados pela malha e paleta do Naruto Sábio.
Produz GLB importável, uma malha fechada por forma, e dados do EditableMesh.
As coordenadas são as mesmas do Model nativo (frente +Z, piso Y=0).
"""
from pathlib import Path
import base64, json, math, struct
import numpy as np
import trimesh
from trimesh.visual import ColorVisuals
from trimesh.visual.material import PBRMaterial
from PIL import Image

D=Path(__file__).resolve().parent
CENTER=np.array([0.,263.26*.0082,0.])
HEAD_WIDTH=87.42*.0082
SAGE=D.parent/'ModelosTropa/Naruto_Sage_R6.glb'
CORE={'Head','Cabeça','Quadril','Colete','Manga','Antebraço','Mão','Calça','Perneira','Sandália','Sola','Punho','Bota','Túnica','Luva','Ombro'}
RAW={'Copa','Nuca','Ponta','Têmpora','Mecha','Franja','Rabo de cabelo','Coque','Fita','Elástico'}
KEYS={'Naruto':['NarutoBase','NarutoKurama1','NarutoBaryon'],
      'Gaara':['GaaraShippuden','GaaraFerido','GaaraGuerra','GaaraBeast'],
      'Haku':['HakuClassico','HakuFerida','HakuEdo'],
      'Tsunade':['TsunadeSenju','TsunadeHokage','TsunadeGuerra']}
def unit(v):
    v=np.asarray(v,float);return v/max(1e-9,np.linalg.norm(v))
def color(hex):return np.array([int(hex[i:i+2],16) for i in (0,2,4)])
def palette(hex):
    c=color(hex)
    # Tons contrastantes permanecem visíveis sem depender da luz do mapa.
    return [np.clip(c*v+np.array([warm,warm*.70,cool]),0,255).astype('uint8')
            for v,warm,cool in [(0.39,-2,7),(.48,0,12),(.60,0,8),(.69,4,9),(.78,6,7),(.88,5,3),
               (.96,8,2),(1.04,10,1),(1.12,14,4),(1.20,16,7),(1.29,21,11),(1.38,28,15)]]
class Hair:
    def __init__(self,hex):
        self.parts=[];self.colors=palette(hex)
    def add(self,v,f,rank):
        v=np.asarray(v,float);f=np.asarray(f,int)
        m=trimesh.Trimesh(v,f,process=False)
        m.fix_normals()
        assert m.is_watertight and m.is_winding_consistent and m.volume>0 and np.all(m.area_faces>1e-9)
        # Pontos de luz por faceta, discretos, como no cabelo fornecido.
        if isinstance(rank,int):rank=[rank]*len(f)
        light=np.clip((m.face_normals@unit([-.5,.65,.65])+.4)*1.25,0,1)
        ids=np.clip(2*np.asarray(rank)+np.rint(light*3-1).astype(int),0,len(self.colors)-1)
        m.visual.face_colors=np.c_[np.array(self.colors)[ids],np.full(len(f),255)]
        self.parts.append(m)
    def cap(self,front=.18,back=-.25,side=-.10,top=.385,wide=.425,deep=.390,rank=2):
        # Capa fechada: cabeça quadrada arredondada, linha frontal elevada,
        # laterais e nuca descem progressivamente. Nenhum plano na face.
        n=16;v=[]
        for level in range(5):
            for i in range(n):
                t=2*math.pi*i/n;s,c=math.sin(t),math.cos(t)
                low=front*max(0,c)**1.7+back*max(0,-c)**1.3+side*(1-abs(c))
                # Mantém a cobertura inteira dos cantos da cabeça até acima
                # do topo; só então começa o bisel do couro cabeludo.
                r=[1,1.035,1.02,.94,.64][level]
                x=math.copysign(abs(s)**.40,s)*wide*r
                z=math.copysign(abs(c)**.40,c)*deep*r
                y=[low,(low+.30)*.5,.31,top+.01,top+.045][level]
                if level<2:y+=.012*math.sin(t*3)
                v.append([x,y,z])
        f=[]
        for j in range(4):
            for i in range(n):
                a=j*n+i;b=j*n+(i+1)%n;c=(j+1)*n+(i+1)%n;d=(j+1)*n+i
                f.extend([[a,b,c],[a,c,d]])
        low=len(v);v.append([0,-.10,0])
        hi=len(v);v.append([0,top+.065,0])
        for i in range(n):f.extend([[low,(i+1)%n,i],[hi,4*n+i,4*n+(i+1)%n]])
        self.add(v,f,rank)
    def strand(self,points,widths,depths=None,rank=3,twist=.0,n=6):
        # Seção poligonal e perfil longitudinal curvo. Ponta única; raízes
        # sobrepostas ao volume da cabeça, crista e sombra por faceta.
        points=np.array(points,float);depths=widths if depths is None else depths
        v=[];f=[];ranks=[]
        for j,p in enumerate(points[:-1]):
            t=unit(points[min(j+1,len(points)-1)]-points[max(j-1,0)])
            u=unit(np.cross(t,[0,0,1] if abs(t[2])<.86 else [0,1,0]))
            w=unit(np.cross(t,u))
            for i in range(n):
                a=2*math.pi*i/n+twist*j
                v.append(p+u*(math.cos(a)*widths[j])+w*(math.sin(a)*depths[j]))
        start=len(v);v.append(points[0]-unit(points[1]-points[0])*.011)
        end=len(v);v.append(points[-1])
        for i in range(n):f.append([start,(i+1)%n,i]);ranks.append(max(0,rank-1))
        for j in range(len(points)-2):
            for i in range(n):
                a=j*n+i;b=j*n+(i+1)%n;c=(j+1)*n+(i+1)%n;d=(j+1)*n+i
                f.extend([[a,b,c],[a,c,d]])
                rr=rank+1 if i in (0,1) else rank-1 if i in (3,4) else rank
                ranks.extend([rr,rr])
        for i in range(n):f.append([end,(len(points)-2)*n+i,(len(points)-2)*n+(i+1)%n]);ranks.append(rank)
        self.add(v,f,ranks)
    def mesh(self):return trimesh.util.concatenate(self.parts)
def tie(h,center,outer,inner,height,col,stretch=(1,1,1)):
    # Anel fechado (laço físico sobre a mecha), com cor de acessório.
    m=trimesh.creation.annulus(r_min=inner,r_max=outer,height=height,sections=16)
    m.apply_transform(trimesh.transformations.rotation_matrix(math.pi/2,[1,0,0]))
    m.apply_scale(stretch);m.apply_translation(center)
    c=color(col);m.visual.face_colors=np.tile(np.r_[c,255],(len(m.faces),1))
    h.parts.append(m)
def sage_hair(key):
    scene=trimesh.load(SAGE,force='scene',process=False)
    m=scene.geometry['Hair'].copy()
    m.vertices=(m.vertices-scene.geometry['Head'].bounds.mean(0))*(HEAD_WIDTH/1.58)
    # Naruto Base preserva exatamente a silhueta e a paleta da malha de referência;
    # a cópia é dimensionada para a nova cabeça. As outras formas têm variação.
    if key=='NarutoKurama1':
        old=m.visual.vertex_colors.copy();base=old[:,:3].astype(float)
        old[:,:3]=np.clip(base*.75+np.array([67,71,18]),0,255).astype('uint8')
        m.visual.vertex_colors=old
        m.vertices[:,1]=m.vertices[:,1]*1.06
    elif key=='NarutoBaryon':
        m.vertices[:,1]=m.vertices[:,1]*.86
        ear=Hair('d82023')
        for s in (-1,1):
            ear.strand([[s*.24,.28,-.05],[s*.33,.49,-.06],[s*.36,.67,-.06],[s*.30,.79,-.05]],[.13,.13,.075], [.14,.11,.07],3,twist=.12)
        m=trimesh.util.concatenate([m,ear.mesh()])
    micro=Hair('ffd139' if key=='NarutoKurama1' else 'ffce23')
    for i in range(7):
        x=-.31+i*.102
        micro.strand([[x,.30,-.20],[x*.98,.34,-.36],[x*.96,.30+.05*sin_i(i),-.49],
                      [x*.89,.22+.05*(i%3),-.53]], [.073,.075,.042],[.077,.063,.030],3+i%2,twist=.12)
    return trimesh.util.concatenate([m,micro.mesh()])
def sin_i(i):return math.sin(i*2.4)
def gaara(key):
    shades={'GaaraShippuden':'9e1c31','GaaraFerido':'831a2b','GaaraGuerra':'b11e31','GaaraBeast':'b61c30'}
    h=Hair(shades[key]);h.cap(front=.13,back=-.20,side=-.10,top=.36,rank=2)
    # Camadas: mechas achatadas saem de trás e desviam para cima/esquerda.
    for j,(x,z) in enumerate([(x,z) for z in [-.24,-.065,.13,.29] for x in [-.30,-.16,-.01,.14,.28]]):
        yy=.29+.07*(1-abs(x)/.31)
        v=.14+(.037*(j%4))
        dx=(-.17 + x*.44+.05*math.sin(j*2.3))*(1.1 if key=='GaaraFerido' else 1)
        h.strand([[x,yy,z],[x+dx*.28,yy+.13,z-.055],[x+dx*.62,yy+v*.72,z-.075],[x+dx,yy+v+.06,z-.10]],
                 [.104,.099,.063],[.13,.118,.075],2+j%3,twist=.10,n=6)
    # Franja diagonal em pequenas mechas triangulares, sem textura de rosto.
    for j in range(7):
        x=-.33+j*.103
        h.strand([[x,.36,.26],[x-.04,.28,.39],[x-.075,.20,.423],[x-.095,.07+.033*(j%3)+.012*j,.397]],
                 [.091,.075,.040],[.11,.075,.039],2+j%3,twist=.08)
    for s in [-1,1]:
        for j in range(3):
            h.strand([[s*.29,.24,-.15+j*.16],[s*.40,.15,-.13+j*.16],[s*.425,.03,-.15+j*.16],[s*.365,-.115,-.17+j*.16]], [.10,.09,.055],[.11,.10,.045],2)
    # A nuca também tem direção e mechas; nada de plano vermelho atrás.
    for j in range(8):
        x=-.33+j*.091
        h.strand([[x,.35,-.27],[x-.05,.21,-.405],[x-.075,.025,-.43],[x-.10,-.20+.025*(j%3),-.355]],
                 [.087,.082,.047],[.105,.072,.035],2+j%3,twist=.06)
    return h.mesh()
def haku(key):
    h=Hair({'HakuClassico':'201927','HakuFerida':'211d26','HakuEdo':'171822'}[key])
    h.cap(front=.21,back=-.28,side=-.12,top=.365,rank=2)
    # Coque alto em mechas enroladas, com volume visível atrás.
    for j in range(10):
        a=2*math.pi*j/10
        p=np.array([.16*math.cos(a),.38,-.11+.14*math.sin(a)])
        h.strand([p,p+[.025,.15,-.03],p*.45+[0,.39,-.15],[0,.60,-.13]], [.105,.10,.06],[.11,.10,.055],2+j%3,twist=.2)
    for s in [-1,1]:
        for i in range(4):
            x=s*(.25+.042*i);z=.28-.08*i
            h.strand([[s*(.12+.04*i),.32,z+.02],[x,.15,z+.08],[x+s*.045,-.19,z+.075],[x+s*.045,-.52-(i%2)*.07,z+.01]], [.105,.086,.051],[.07,.059,.04],2+i%3,twist=.12)
        for i in range(3):
            x=s*(.08+.09*i)
            h.strand([[x,.28,-.22],[x+s*.1,.00,-.365],[x+s*.12,-.30,-.33],[x+s*.12,-.58,-.25]], [.11,.10,.07],[.11,.095,.058],2+i%3)
    for j in range(7):
        x=-.31+j*.103
        h.strand([[x*.62,.36,-.23],[x,.17,-.397],[x*.99,-.10,-.429],[x*.91,-.32-.025*(j%2),-.36]],
                 [.086,.082,.055],[.095,.070,.038],1+j%3,twist=.09)
    tie(h,[0,.418,-.11],.187,.16,.045,'fff9ea',(1,1,.92))
    return h.mesh()
def tsunade(key):
    h=Hair({'TsunadeSenju':'f5cd83','TsunadeHokage':'f7cf86','TsunadeGuerra':'f4c579'}[key])
    h.cap(front=.23 if key=='TsunadeSenju' else .19,back=-.22,side=-.10,top=.375,rank=2)
    # Risca central, franja em mechas finas, caem junto às laterais,
    # dois rabos traseiros abaixo dos ombros; não cruzam a face exposta.
    for s in [-1,1]:
        for i in range(4):
            root=[s*(.035+.057*i),.41,.22-.05*i]
            h.strand([root,[s*(.19+.029*i),.33,.34-.035*i],
                      [s*(.30+.025*i),.095,.39-.043*i],[s*(.36+.015*i),-.24-i*.035,.34-.045*i],
                      [s*(.35+.022*i),-.45-i*.037,.28-.05*i]], [.082,.082,.072,.048],[.07,.073,.052,.035],2+i%3,twist=.11)
        for i in range(4):
            x=s*(.24+.026*i)
            h.strand([[x,.18,-.19-.028*i],[s*(.34+.037*i),-.11,-.31-.018*i],
                      [s*(.29+.034*i),-.45,-.35-.027*i],[s*(.26+.037*i),-.77,-.34+.026*i],
                      [s*(.28+.038*i),-.94+.055*i,-.30]], [.105,.10,.087,.053],[.10,.10,.08,.049],2+i%3,twist=.10)
    # Mechas da coroa convergem para os dois elásticos. A traseira deixa de
    # ser um bloco amarelo, com cristas douradas finas e sombras entre fios.
    for s in [-1,1]:
        for i in range(5):
            x=s*(.06+.068*i)
            h.strand([[x*.58,.40,-.05],[x,.32,-.30],[s*(.18+.045*i),.11,-.425],
                      [s*(.26+.035*i),-.17,-.418],[s*(.29+.034*i),-.31,-.36]],
                     [.064,.069,.060,.038],[.08,.071,.047,.031],2+i%3,twist=.06)
    for s in [-1,1]:tie(h,[s*.34,-.24,-.37],.145,.105,.043,'773b39',(1,1,.86))
    return h.mesh()
def mesh_for(key):
    m=sage_hair(key) if key.startswith('Naruto') else gaara(key) if key.startswith('Gaara') else haku(key) if key.startswith('Haku') else tsunade(key)
    m.vertices+=CENTER
    assert np.isfinite(m.vertices).all() and np.all(m.area_faces>1e-10)
    return m
def head_mesh():
    source=trimesh.load(SAGE,force='scene',process=False).geometry['Head'].copy()
    source.vertices=(source.vertices-source.bounds.mean(0))/source.extents
    old=source.visual.vertex_colors.copy()
    val=old[:,:3].mean(axis=1);val=np.rint(255*val/val.max()).astype('uint8')
    source.visual.vertex_colors=np.c_[np.repeat(val[:,None],3,axis=1),np.full(len(val),255)]
    return source

def bevel_mesh():
    # Convexo biselado em unidade 1, com cantos aparados e facetas claras.
    # A mesma geometria é redimensionada pelos tamanhos das peças originais.
    points=[]
    for axis in range(3):
        for sign in (-1,1):
            for a in (-1,1):
                for b in (-1,1):
                    p=[0.,0.,0.]
                    p[axis]=sign*.5;p[(axis+1)%3]=a*.45;p[(axis+2)%3]=b*.45
                    points.append(p)
    m=trimesh.convex.convex_hull(np.array(points))
    normals=m.face_normals
    col=np.clip(204+46*np.maximum(0,normals@unit([-.4,.7,.6])),178,255).round().astype('uint8')
    m.visual.face_colors=np.c_[np.repeat(col[:,None],3,axis=1),np.full(len(col),255)]
    return m

def legacy_mesh():
    h=Hair('292e41');h.cap(front=.19,back=-.19,side=-.08,top=.32,rank=2)
    for i in range(8):
        x=-.35+i*.10
        h.strand([[x,.22,-.22],[x+.025,.36,-.035],[x+.045,.39,.20],[x+.10,.22,.39]], [.08,.11,.07],[.10,.12,.08],2+i%3)
    return h.mesh()
def sand_wave():
    """Crista de areia sólida e curva: perfil de surfe assimétrico e veio por faceta."""
    h=Hair('da9d59')
    v=[];f=[];ranks=[];n=19
    # Perfil fechado (y,z). O pico se inclina à frente, com base contínua.
    profile=[(0.,-1.),(.13,-.85),(.32,-.62),(.79,-.43),(1.29,-.13),(1.48,.25),(1.33,.65),(1.05,.83),(.76,.54),(.32,.67),(.02,.97)]
    count=len(profile)
    for i in range(n):
        x=-1.65+3.3*i/(n-1)
        envelope=.29+.72*math.sin(math.pi*i/(n-1))**.62
        jag=.09*math.sin(i*2.17)+.055*math.sin(i*.91)
        for j,(y,z) in enumerate(profile):
            v.append([x,y*(envelope+jag*(.2+.8*y/1.47)),z*(.8+.2*envelope)+.065*math.sin(i*1.6+j*.8)*min(1,y*2)])
    for i in range(n-1):
        for j in range(count):
            a=i*count+j;b=i*count+(j+1)%count;c=(i+1)*count+(j+1)%count;d=(i+1)*count+j
            f.extend([[a,b,c],[a,c,d]])
            rank=[1,2,3,4,5,4,3,2,2,1,1][j]
            ranks.extend([rank if (i+j)%4 else max(1,rank-1),rank])
    for row in [0,n-1]:
        ids=list(range(row*count,row*count+count))
        center=len(v);v.append(np.mean(np.array(v)[ids],axis=0))
        for j in range(count):
            f.append([center,ids[j],ids[(j+1)%count]]);ranks.append(2)
    h.add(v,f,ranks)
    # Pequenos veios e dentes sobre a crista, todos sólidos e facetados (sem bolas).
    for i in range(11):
        x=-1.42+i*.284
        envelope=.29+.72*math.sin(math.pi*(i+1)/12)**.62
        y=1.24*envelope
        h.strand([[x,y-.12,.05],[x+.055,y+.14,.24],[x+.02,y+.24,.45],[x-.03,y+.08,.62]], [.10,.083,.036],[.095,.080,.030],3+i%3,twist=.16)
    return h.mesh()
def sand_wall():
    """Painel sólido para caixão: 8 lados chanfrados, estratos e topo irregular."""
    h=Hair('b77b3e')
    v=[];f=[];ranks=[]
    outline=[(-.42,-.21),(-.31,-.31),(.31,-.31),(.42,-.21),(.42,.21),(.31,.31),(-.31,.31),(-.42,.21)]
    for level in range(7):
        y=2.6*level/6
        factor=1-.12*math.sin(level*.75)+.045*math.sin(level*2.3)
        for i,(x,z) in enumerate(outline):
            v.append([x*factor+.016*math.sin(level*3+i),y+(.11*math.sin(i*2.17) if level==6 else 0),z*factor+.021*math.sin(level+i)])
    for level in range(6):
        for j in range(8):
            a=level*8+j;b=level*8+(j+1)%8;c=(level+1)*8+(j+1)%8;d=(level+1)*8+j
            f.extend([[a,b,c],[a,c,d]]);ranks.extend([2+level%3,1+level%3])
    for row in [0,6]:
        ids=list(range(row*8,row*8+8));center=len(v);v.append(np.mean(np.array(v)[ids],axis=0))
        for j in range(8):f.append([center,ids[j],ids[(j+1)%8]]);ranks.append(2)
    h.add(v,f,ranks);return h.mesh()
def sand_swirl():
    """Faixa helicoidal sólida com pontas diminuindo e estratos de cor."""
    h=Hair('d6a167');v=[];f=[];ranks=[]
    n=43
    for i in range(n):
        t=i/(n-1);a=t*math.pi*2.25
        radius=.88-.33*t
        center=np.array([radius*math.cos(a),.20*t+.08*math.sin(a*2),radius*math.sin(a)])
        side=np.array([math.cos(a),0,math.sin(a)])
        taper=.18+.82*math.sin(math.pi*t)**.45
        width=.34*taper;depth=.19*taper
        for j in range(6):
            b=2*math.pi*j/6
            v.append(center+side*(width*math.cos(b))+np.array([0,depth*math.sin(b),0]))
    for i in range(n-1):
        for j in range(6):
            a=i*6+j;b=i*6+(j+1)%6;c=(i+1)*6+(j+1)%6;d=(i+1)*6+j
            f.extend([[a,b,c],[a,c,d]]);ranks.extend([1+j%4,2+j%3])
    for row in [0,n-1]:
        ids=list(range(row*6,row*6+6));center=len(v);v.append(np.mean(np.array(v)[ids],axis=0))
        for j in range(6):f.append([center,ids[j],ids[(j+1)%6]]);ranks.append(2)
    h.add(v,f,ranks);return h.mesh()
EXTRA={'HeadRoblox':head_mesh,'VolumeBisel':bevel_mesh,'Legado':legacy_mesh,'SandWave':sand_wave,'SandWall':sand_wall,'SandSwirl':sand_swirl}

def colored(m):
    # Preserva cores por face (a malha do Sábio também tem uma cor por face).
    colors=m.visual.face_colors.copy()
    v=m.vertices[m.faces].reshape(-1,3)
    f=np.arange(len(v)).reshape(-1,3)
    return trimesh.Trimesh(v,f,visual=ColorVisuals(vertex_colors=np.repeat(colors,3,axis=0)),process=False)
def textured(m):
    # Atlas de paleta como o import atual do Sábio: cada triângulo recebe a
    # coordenada central de sua cor (não depende de vertex colors do importador).
    color=m.visual.face_colors[:,:3]
    pal,idx=np.unique(color,axis=0,return_inverse=True)
    idx=idx.flatten()
    assert len(pal)<256
    atlas=np.zeros((16,16,3),np.uint8);atlas.reshape(-1,3)[:len(pal)]=pal
    uv=np.stack([(idx%16+.5)/16,1-(idx//16+.5)/16],axis=1)
    v=m.vertices[m.faces].reshape(-1,3);f=np.arange(len(v)).reshape(-1,3)
    return trimesh.Trimesh(v,f,visual=trimesh.visual.TextureVisuals(uv=np.repeat(uv,3,axis=0),
      material=PBRMaterial(baseColorTexture=Image.fromarray(atlas).resize((256,256),Image.Resampling.NEAREST),metallicFactor=0,roughnessFactor=.8)),
      vertex_normals=np.repeat(m.face_normals,3,axis=0),process=False)
def body_mesh(name,shape,sz,rgb):
    if name=="Head":m=head_mesh()
    elif shape=='Block' and name in CORE:m=bevel_mesh()
    else:return None
    m.apply_scale(sz)
    col=np.clip(m.visual.face_colors[:,:3]*np.asarray(rgb),0,255).round().astype('uint8')
    m.visual.face_colors=np.c_[col,np.full(len(col),255)]
    return m
def serialize(m):
    center=m.bounds.mean(0)
    v,inv=np.unique(np.round(m.vertices,6),axis=0,return_inverse=True)
    fs=inv.flatten()[m.faces]
    colors=np.unique(m.visual.face_colors[:,:3],axis=0)
    assert len(colors)<256 and len(v)<65536
    lookup={tuple(c):i for i,c in enumerate(colors)}
    vq=np.rint((v-center)*8192)
    assert np.abs(vq).max()<32767
    t=vq[fs]/8192
    normal=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])
    assert np.all(np.linalg.norm(normal,axis=1)>1e-10) and np.all((normal*m.face_normals).sum(1)>0)
    raw=vq.astype('<i2').tobytes()+b''.join(struct.pack('<HHHB',*f,lookup[tuple(c)]) for f,c in zip(fs,m.visual.face_colors[:,:3]))
    assert len(raw)==6*len(v)+7*len(fs)
    return center,m.extents,len(v),colors.tobytes().hex(),base64.b64encode(raw).decode()
def main():
    sc=trimesh.Scene()
    dest=D/'Cabelos';dest.mkdir(exist_ok=True)
    results={}
    for family,keys in {**KEYS,'Comum':list(EXTRA)}.items():
        lines=['--!strict','-- Cabelos esculpidos; gerado por Originais3D/cabelos.py.','return {']
        for ix,key in enumerate(keys):
            m=EXTRA[key]() if key in EXTRA else mesh_for(key)
            center,size,n,pal,b64=serialize(m)
            local=textured(m);local.vertices-=center
            single=trimesh.Scene();single.add_geometry(local,geom_name='Hair_'+key,node_name='Hair_'+key)
            single.export(dest/('Hair_'+key+'.glb'),include_normals=True)
            offset=np.array([len(results)%5*2.0,0,len(results)//5*2.0])
            sc.add_geometry(local.copy(),geom_name='Hair_'+key,node_name='Hair_'+key,transform=trimesh.transformations.translation_matrix(offset))
            fmt=lambda v:'{'+','.join(f'{a:.6f}' for a in v)+'}'
            lines.append(f' {key}={{centro={fmt(center)},size={fmt(size)},n={n},cores="{pal}",dados="{b64}"}},')
            results[key]={'triangulos':len(m.faces),'vertices':n,'cores':len(pal)//6,'dimensoes':size.tolist(),'centro':center.tolist()}
        lines.append('} :: {[string]:{centro:{number},size:{number},n:number,cores:string,dados:string}}')
        (D.parent/'Fonte'/('Cabelos'+family+'.luau')).write_text('\n'.join(lines)+'\n')
    sc.export(dest/'AnimeCarss-Cabelos-v135.glb',include_normals=True)
    (dest/'manifesto.json').write_text(json.dumps(results,indent=2,ensure_ascii=False)+'\n')
    print(json.dumps({k:(v['triangulos'],v['cores']) for k,v in results.items()},ensure_ascii=False))
if __name__=='__main__':main()
