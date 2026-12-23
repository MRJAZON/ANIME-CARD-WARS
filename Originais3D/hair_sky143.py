"""Esculturas facetadas originais v143 (coordenadas finais, frente +Z, piso Y=0).
Compatíveis com dados EditableMesh e GLB colorido. Modelos nativos mantidos de fallback.
A flor da Konan e o elástico do Shikamaru integram a malha; chifres de Kaguya ficam na cabeça rígida do modelo.
"""
import math
import numpy as np
import trimesh
from cabelos import Hair,tie
CENTER=np.array([0,262*.0082,0])
def absolute(h):
    m=h.mesh()
    m.apply_translation(CENTER)
    return m
def fitted_cap(h, *, front, side, back, width, depth, top=.365, asym=0., rank=3):
    """Rounded square helmet built around the *actual* 78 x 70 x 68 head.
    The lower rings retain full width; only the crown above y=.29 curves in.
    This prevents exposed skin at the top corners in orthographic/profile view."""
    n=32;v=[];f=[]
    for level in range(6):
        for i in range(n):
            a=i*2*math.pi/n
            u,w=math.sin(a),math.cos(a)
            # squared circle, not an ellipse: at the corners, each axis
            # remains about 93% of its half-extents.
            x=math.copysign(abs(u)**.18,u)*width
            z=math.copysign(abs(w)**.18,w)*depth
            low=side+(front-side)*max(0,w)**5+(back-side)*max(0,-w)**3
            low+=asym*u*max(0,w)**2
            ys=[low,low*.54+.275*.46,.278,.315,top,top+.018]
            rs=[1.,1.025,1.025,1.005,.865,.52]
            r=rs[level]
            v.append([x*r,ys[level]+.005*math.sin(3*a+level*.5),z*r])
    for j in range(5):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n;c=(j+1)*n+(i+1)%n;d=(j+1)*n+i
            f.extend([[a,b,c],[a,c,d]])
    low=len(v);v.append([0,-.08,0])
    high=len(v);v.append([0,top+.032,0])
    for i in range(n):f.extend([[low,(i+1)%n,i],[high,5*n+i,5*n+(i+1)%n]])
    h.add(v,f,rank)

def konan():
    # Casco discreto para garantir encaixe inclusive nos cantos; as mechas
    # maiores e curvas são a escultura visível, não um capacete retangular.
    h=Hair('464f70')
    fitted_cap(h,front=.185,side=-.165,back=-.245,width=.369,depth=.329,top=.354,asym=-.07,rank=2)
    # Risca deslocada: mechas se desviam em duas direções e terminam em
    # pontas reais, sem fileira de tiras paralelas ou recorte reto.
    for i in range(9):
        u=i/8
        tipx=-.34+.47*u
        tipy=.015+.15*u+.04*math.sin(i*2.1)
        h.strand([[.11-.085*u,.356+.04*u,.07+.05*u],
                  [tipx*.46,.423-.03*u,.209+.09*u],
                  [tipx*.81,.318-.045*u,.367],
                  [tipx-.005,tipy+.10,.367+.009*math.sin(i)],
                  [tipx-.018,tipy,.328]],
                 [.056,.093,.067,.036],[.037,.051,.046,.018],
                 rank=3+i%2,twist=.05,n=7)
    for i in range(5):
        u=i/4
        x=.11+u*.24
        h.strand([[.12,.384,.05-u*.12],
                  [x*.90,.402-.033*u,.22+.09*u],
                  [x+.025,.263-.04*u,.367],
                  [x+.025,.04-.13*u,.342],
                  [x+.004,-.075-.13*u,.301]],
                 [.052,.088,.064,.035],[.033,.048,.036,.019],rank=3+i%2,twist=-.065,n=7)
    # Linha do bob, com os volumes de trás e dos lados conectados. Amostra
    # linear das costas: nenhum painel vazio no centro e nada tipo fone.
    for i in range(11):
        u=(i-5)/5
        x=u*.342
        t=i*1.9
        h.strand([[x*.60,.287,-.185],[x*.83,.355-.025*abs(u),-.310],
                  [x,.18,-.367+.015*abs(u)],
                  [x+.015*math.sin(t),-.095,-.373],
                  [x*.97,-.279-.048*math.cos(t),-.337]],
                 [.058,.078,.080,.049],[.041,.041,.043,.027],rank=3+i%2,twist=.08,n=7)
    for sign in (-1,1):
        for i in range(6):
            z=-.255+i*.088
            # ponta contorna o maxilar; raiz penetra na escultura de coroa
            tipy=-.23-.045*math.cos(i*1.7+sign)
            h.strand([[sign*.27,.28,z*.62],[sign*.355,.345-.025*i/6,z],
                      [sign*.390,.174,z+.012],[sign*.397,-.07,z+.014],
                      [sign*.350,tipy,z+.048]],
                     [.058,.079,.078,.042],[.036,.042,.042,.027],
                     rank=3+(i%2),twist=sign*.085,n=7)
    # Mechas largas e mais planas abraçam o cabelo por cima, com direções
    # divergentes a partir da risca, em vez de riscas horizontais repetidas.
    for side in (-1,1):
        for i in range(6):
            z=-.26+i*.088
            h.strand([[.085,.358,z*.70],[.025+side*.08,.409+.025*math.cos(i),z],
                      [side*.20+.035,.409-.02*abs(z),z+.021],
                      [side*.328,.346-.035*abs(z),z+.047],
                      [side*.362,.22,z+.080]],
                     [.044,.073,.069,.044],[.025,.032,.026,.020],
                     rank=3+i%2,twist=side*.07,n=6)
    # Flor de papel dobrado, em diagonal para a câmera de frente e perfil.
    flower=Hair('c0ccda')
    center=np.array([.345,.263,.300])
    ex=np.array([.76,0,-.65]);ey=np.array([0,1.,0]);normal=np.cross(ex,ey)
    for ring,n,outer in [(0,9,.148),(1,7,.098),(2,5,.055)]:
        for i in range(n):
            a=i*2*math.pi/n+ring*.36
            radial=ex*math.cos(a)+ey*math.sin(a)
            z=normal*(.026+ring*.026)
            flower.strand([center+radial*outer*.15+z,
                           center+radial*outer*.53+z+normal*.027,
                           center+radial*outer*.86+z+normal*.027,
                           center+radial*outer+z-normal*.012],
                          [outer*.28,outer*.34,outer*.19],[.012,.019,.011],
                          rank=3+ring%2,twist=.05,n=5)
    core=trimesh.creation.icosphere(subdivisions=1,radius=.028)
    core.apply_translation(center+normal*.10)
    core.visual.face_colors=np.tile([220,217,204,255],(len(core.faces),1))
    m=trimesh.util.concatenate([h.mesh(),flower.mesh(),core]);m.apply_translation(CENTER)
    return m
def kaguya():
    h=Hair('9da4c3')
    h.cap(front=.19,back=-.21,side=-.15,top=.316,wide=.348,deep=.308,rank=4)
    # Longas mechas soltas pelo chão; curvatura e afinamento real. As duas
    # camadas cobrem as costas sem formar uma parede plana de peças.
    for row,count in [(0,17),(1,12)]:
        for i in range(count):
            u=i/(count-1)*2-1
            sign=-1 if u<0 else 1
            endX=u*(.79 if row==0 else .70)
            z0=-.23-row*.025+abs(u)*.05
            z1=-.375-row*.025+abs(u)*.075
            endY=-1.81+abs(u)*.17+.12*row+(i%3)*.026
            points=[
              [u*.31,.26,z0],
              [u*.39,.03,z1],
              [u*.47,-.44,z1-.035],
              [u*.60,-.98,z1-.075],
              [endX*.89,-1.46,z1-.11],
              [endX,endY,z1-.14+abs(u)*.13],
            ]
            h.strand(points,[.075,.089,.096,.103,.068],[.031,.047,.049,.048,.034],rank=3+(i+row)%3,twist=.11*sign,n=6)
    # Mechas frontais alongam os lados, preservando rosto liso central.
    for sign in [-1,1]:
        for i in range(5):
            x=.27+i*.031
            h.strand([[sign*x,.255,.16],[sign*(x+.02),.11,.265],[sign*(x+.06),-.38,.276],
                      [sign*(x+.08),-.90,.198],[sign*(x+.14),-1.43+i*.043,.015]],
                     [.062,.066,.071,.052],[.034,.036,.039,.030],rank=4+i%2,twist=.05*sign)
    # Cabelo superior curvado do centro para trás, deixa os chifres livres.
    for i in range(9):
        x=-.30+i*.075
        h.strand([[x,.268,.20],[x*.95,.36,.03],[x*.98,.35,-.17],[x*.97,.245,-.32]],
                 [.055,.052,.039],[.033,.034,.022],rank=4+i%2,twist=.07)
    return absolute(h)
def shikamaru():
    h=Hair('2d2b3c')
    fitted_cap(h,front=.205,side=-.07,back=-.15,width=.367,depth=.327,top=.320,rank=2)
    # Risca frontal em V, têmporas estreitas e fios curvos que se reúnem
    # num único nó de cabelo alto. A parte rente à cabeça não é um bloco.
    tiepoint=np.array([0,.365,-.225])
    for i in range(11):
        u=(i-5)/5
        x=.32*u; z=.317-.020*abs(u)
        y=.16+.080*abs(u)
        h.strand([[x,y,z],[x*.96,.316,z*.86],
                  [x*.64,.375,.075],[x*.28,.357,-.118],tiepoint],
                 [.038,.061,.043,.032],[.023,.025,.024,.018],rank=2+i%2,twist=u*.055,n=6)
    for sign in (-1,1):
        for i in range(6):
            z=-.25+i*.088
            h.strand([[sign*.316,-.045+.09*(i/5),z],
                      [sign*.369,.18,z-.024],[sign*.283,.309,z-.046],
                      [sign*.135,.355,-.18],tiepoint],
                     [.052,.064,.044,.028],[.024,.026,.023,.018],rank=2+(i%3==0),twist=sign*.06)
    for i in range(8):
        u=(i-3.5)/3.5
        h.strand([[u*.316,-.13,-.29],[u*.338,.12,-.339],
                  [u*.20,.276,-.315],tiepoint],
                 [.057,.061,.047],[.026,.026,.019],rank=2+(i%2),twist=.04)
    # Abacaxi alto e robusto, formado por mechas grossas com curvatura e
    # pontas finas. Variações em profundidade criam silhueta em três planos.
    specs=[
      (-.83,.40,-.42,.43),(-.69,.64,-.30,.50),(-.35,.90,-.23,.58),
      (.00,1.0,-.20,.64),(.28,.91,-.30,.56),(.63,.68,-.33,.54),
      (.85,.43,-.38,.45),(-.54,.65,.20,.41),(.15,.95,.16,.46),
      (.54,.69,.22,.44),(-.37,.72,-.58,.44),(.34,.75,-.55,.49),
    ]
    for i,(dx,dy,dz,length) in enumerate(specs):
        direction=np.asarray([dx,dy,dz]);direction/=np.linalg.norm(direction)
        st=tiepoint+np.array([dx*.032,.025,dz*.035])
        end=st+direction*length
        h.strand([st,st+direction*.14+[0,.02,0],
                  st+direction*length*.51+[0,.047,-.025],
                  st+direction*length*.81+[0,.042,-.016],end],
                 [.067,.088,.076,.043],[.051,.068,.052,.026],
                 rank=2+i%3,twist=(i%3-.8)*.12,n=7)
    tie(h,tiepoint+[0,.002,0],.111,.065,.048,'252232',stretch=(1,.92,1.08))
    return absolute(h)
def build():
    out={'KonanShippuden':konan(),'KaguyaOtsutsuki':kaguya(),'ShikamaruShippuden':shikamaru()}
    for k,m in out.items():
        assert m.is_watertight and m.volume>0 and np.isfinite(m.vertices).all()
        assert np.min(m.area_faces)>1e-10
    return out
if __name__=='__main__':
    for k,m in build().items():
        print(k,len(m.vertices),len(m.faces),'bounds',m.bounds.round(3).tolist(),'colors',len(np.unique(m.visual.face_colors,axis=0)))
