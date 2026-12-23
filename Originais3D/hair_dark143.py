"""Cabelos escuros v143.3: volumes contínuos, linha de cabelo cúbica ajustada.
A cabeça não é uma esfera: a calota cobre os cantos superiores reais. Os
longos feixes saem de uma cortina contínua e são cônicos apenas nas pontas.
"""
import math
import numpy as np
from cabelos import Hair,color
CENTER=np.array([0.,263*.0082,0.])
PALETTES={
 'Hashirama':['101115','15161a','191a1e','202126','27292e','2c2e33','33363c','3a3d43','41454a','484c52','53565d','5e6269'],
 'MadaraUchiha':['0e1117','13161d','171b23','1c2029','222631','282d38','303541','363c48','3e4551','47505d','505a68','5c6572'],
 'Orochimaru':['101117','15161d','191c24','1e2129','232631','2b2d38','313541','383d48','414551','4a4f5c','555a68','606674'],
}
def signed_pow(v,p):
    return math.copysign(abs(v)**p,v)
def close_rings(h,rings,rank=2):
    """Uma peça volumétrica fechada. Não há mechas suspensas."""
    n=len(rings[0]);v=np.asarray(rings,float).reshape(-1,3).tolist();faces=[];ranks=[]
    for j in range(len(rings)-1):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n;c=(j+1)*n+(i+1)%n;d=(j+1)*n+i
            faces.extend([[a,b,c],[a,c,d]])
            val=rank+int(i%7==2)-int(i%7==6)
            ranks.extend([val,val])
    bottom=len(v);v.append(np.mean(rings[0],axis=0).tolist())
    top=len(v);v.append(np.mean(rings[-1],axis=0).tolist())
    for i in range(n):
        faces.extend([[bottom,(i+1)%n,i],[top,(len(rings)-1)*n+i,(len(rings)-1)*n+(i+1)%n]])
        ranks.extend([rank,rank])
    h.add(v,faces,ranks)
def fitted_cap(h,key):
    # Head x=±.3403, y=±.2952, z=±.3034. The enclosing ring includes
    # corners and a small seam allowance; the narrowed bevel begins at y>.30.
    n=32;rows=[]
    front=.262 if key=='Hashirama' else .255 if key=='Orochimaru' else .205
    for level,(wx,dz,yy) in enumerate([
            (.367,.331,0),(.379,.338,.0),(.379,.338,.309),
            (.361,.324,.350),(.294,.285,.384),(.156,.138,.405)]):
        ring=[]
        for i in range(n):
            t=2*math.pi*i/n;s,c=math.sin(t),math.cos(t)
            f=max(0,c)
            hairline=front-((.115*max(0,s)) if key=="MadaraUchiha" else (.03*abs(s) if key=="Orochimaru" else 0))
            low=hairline*f**9+(-.30 if key!='MadaraUchiha' else -.27)*(1-f**9)
            # The front hairline stays above bandana; narrow side locks
            # cover temples without painting or covering the center face.
            if level==0:y=low
            elif level==1:y=low+(0.309-low)*.48
            else:y=yy+(.009*math.sin(t*3+.4) if level>=3 else 0)
            # Exact outer shape where it meets the head; gently faceted top.
            expo=.12 if level<=2 else .40
            x=signed_pow(s,expo)*wx
            z=signed_pow(c,expo)*dz-(.014 if level>=3 else 0)
            ring.append([x,y,z])
        rows.append(ring)
    close_rings(h,rows,2)
def curtain(h,key):
    # Continuous hair mass from the occiput. Broad roots, thin smooth lower
    # end. Separate surface ribbons break the silhouette without gaps.
    length={'Hashirama':1.25,'MadaraUchiha':1.29,'Orochimaru':1.02}[key]
    n=28;rows=[]
    if key=='MadaraUchiha':
        levels=[(.275,.32,-.24,.17),(.04,.43,-.37,.178),(-.31,.51,-.465,.152),
                (-.65,.47,-.51,.13),(-length*.84,.37,-.53,.09),(-length*.89,.27,-.515,.045)]
    elif key=='Hashirama':
        levels=[(.26,.31,-.24,.17),(.025,.365,-.356,.145),(-.31,.39,-.44,.105),
                (-.67,.39,-.47,.09),(-1.02,.345,-.45,.065),(-length*.90,.30,-.43,.039)]
    else:
        levels=[(.26,.31,-.24,.17),(.00,.35,-.356,.14),(-.29,.34,-.415,.10),
                (-.60,.31,-.43,.075),(-.85,.27,-.44,.054),(-length*.89,.20,-.41,.038)]
    for k,(y,w,z,d) in enumerate(levels):
        ring=[]
        for i in range(n):
            a=2*math.pi*i/n;si,co=math.sin(a),math.cos(a)
            # A continuous fine scallop corresponds to the valleys between
            # strands; it does not create individual floating blades.
            scallop=(.006+.003*k)*math.cos(a*5+.31*math.sin(a*3)) if k>1 else .003*math.cos(a*5)
            x=w*signed_pow(si,.65)
            zz=z+d*signed_pow(co,.70)+scallop*co
            yy=y
            if k>=4: yy+=(.016 if k==4 else .033)*math.sin(a*4+.7*math.sin(a*7)+.4)
            ring.append([x,yy,zz])
        rows.append(ring)
    close_rings(h,rows,1)
def hash_style(h,key):
    is_hash=key=='Hashirama'
    # Two long, smooth curtains start at a shallow center part, not raised
    # spikes. Hashirama tucks the front locks either side of his headband.
    for s in [-1,1]:
        roots=[(.055,.275,.29),(.105,.29,.255),(.18,.275,.19),(.235,.25,.13),(.29,.225,.065)]
        for j,(x,y,z) in enumerate(roots):
            endy=([-.57,-.68,-.82,-.92,-1.00] if is_hash else [-.84,-.91,-.98,-.93,-.86])[j]
            if not is_hash:endy+=.06*s*math.sin(j*1.9)
            endx=s*((.35+.012*j) if is_hash else (.30+.012*j))
            # First locks are beside the temple; keep front ends away from
            # the center of the visible face.
            midz=(.28 if is_hash else .34)-.061*j
            if is_hash:
                pts=[[s*x,y,z-.05],[s*(.29+.011*j),.265,midz+.035],
                     [s*(.365+.009*j),.06,midz+.022],[s*(.40+.01*j),endy*.56,midz-.025],
                     [endx,endy,midz-.09]]
            else:
                pts=[[s*x,y+.068,z-.045],[s*(.23+.024*j),.29,midz+.018],
                     [s*(.36+.010*j),.045,midz+.035],[s*(.36+.008*j),endy*.6,midz+.005],
                     [endx,endy,midz-.012]]
            h.strand(pts,[.072,.085,.092,.066],[.055,.06,.065,.045],2+j%2,twist=.026*s,n=8)
        # Back ribbons follow the smooth silhouette. Thick beginning embedded
        # in cap and body, shallow relief with a small offset from the mass.
        for j in range(6):
            x=(.035+.062*j)*s
            deep=-.365+.048*(j/5)**2
            length=1.23 if is_hash else .96
            dy=-length+.037*j+.052*math.sin(j*1.77+s*.75)
            h.strand([[x*.69,.253,-.21],[x,.075,deep-.07],
                [x*1.08,-.29,deep-.18],[x*1.02,dy*.70,deep-.23],
                [x*.79,dy,deep-.12]],
                [.071,.073,.087,.064],[.055,.061,.050,.032],2+j%2,twist=.026*s,n=8)
    # Visible fine center part with narrow sweeping root mechas; no protruding
    # ridges on the crown, color contrast only one or two steps from base.
    for j in range(6):
        s=-1 if j<3 else 1;k=j%3
        x=s*(.035+.037*k)
        h.strand([[x,.365,.188-.052*k],[s*(.14+.027*k),.382,.142-.031*k],
            [s*(.27+.018*k),.318,.067-.06*k],[s*(.35+.015*k),.23,-.014-.057*k]],
            [.056,.064,.054],[.034,.039,.03],2+k%2,twist=.04*s,n=7)
def madara_style(h):
    # Madara is not a generic brush of spikes: the larger mass sweeps back
    # as overlapping angular locks descending from crown toward the waist.
    for s in [-1,1]:
        # Layered pointed silhouettes. Small, staggered deviations, excluding
        # large stand-alone cones that used to resemble horns.
        for j,(x,z,dy,dx) in enumerate([
            (.13,-.13,-1.25,.26),(.21,-.11,-1.10,.43),(.275,-.05,-.94,.50),
            (.29,.05,-.68,.60),(.29,.14,-.49,.62),(.25,.19,-.27,.54)]):
            dy+=.045*s*math.sin(j*1.77)
            dx+=.023*s*math.cos(j*2.3)
            h.strand([[s*x,.30,z-.045],[s*(x+.053),.115,z-.18],
                [s*(dx*.93),dy*.43,z-.30],[s*(dx*.98),dy*.76,z-.35],
                [s*dx,dy,z-.24]],
                [.10,.123,.103,.065],[.085,.101,.076,.046],2+j%3,twist=.075*s,n=7)
        for j in range(5):
            x=s*(.038+.069*j)
            y=-1.26+.043*j+.07*math.sin(j*1.8+s)
            h.strand([[x*.66,.22,-.255],[x,.04,-.43],[x*1.18,-.30,-.57],
                [x*1.1,y*.73,-.632],[x*.87,y,-.53]],
                [.085,.10,.09,.056],[.071,.084,.063,.036],2+j%2,twist=.061*s,n=7)
    # The forehead fringe is one continuous diagonal sweep, with two layers
    # terminating over one side of the face like the actual character.
    for j,(x,dy,ex) in enumerate([(-.26,.17,-.19),(-.17,.10,-.06),
                                 (-.075,-.09,.13),(.045,-.24,.27),(.15,-.34,.37),(.24,-.30,.41)]):
        h.strand([[x*.6,.365,.17],[x+.018,.264,.315],
            [x+.066,.12,.365],[ex*.81,dy*.48,.371],[ex,dy,.326]],
            [.092,.10,.09,.054],[.077,.066,.05,.032],2+j%3,twist=.11,n=7)
    # Short crown slopes blend into back mass; minimum height increment.
    for j,(x,z) in enumerate([(-.24,-.02),(-.14,-.13),(-.035,-.18),(.07,-.19),(.17,-.11),(.25,.01)]):
        tipx=x*1.16
        tipz=z-.19
        h.strand([[x,.33,z],[x*.97,.379,z-.025],[tipx,.41+.025*math.sin(j*2.5),tipz*.8],
                [tipx,.31+.04*math.cos(j),tipz]],[.09,.088,.057],[.073,.067,.041],2+j%2,twist=.07,n=6)

def transition(h,key):
    # Comb-direction ridges cross the scalp/body seam continuously, eliminating
    # the appearance of helmet stacked on a separate hairpiece.
    for j in range(11):
        x=(j-5)*.063
        end=-.58-.13*math.sin(j*1.4)**2
        if key=='MadaraUchiha':
            end=-.66-.16*math.sin(j*1.7)**2
        elif key=='Orochimaru':
            end=-.61-.09*math.sin(j*1.8)**2
        zmid=-.545 if key=='MadaraUchiha' else -.49
        zlow=-.61 if key=='MadaraUchiha' else -.555 if key=='Hashirama' else -.53
        h.strand([[x*.61,.338,-.184],[x*.88,.235,-.384],
                  [x*1.03,.056,zmid],[x*1.15,-.285,zlow],
                  [x*1.22,end,-.565 if key=='MadaraUchiha' else -.535]],
                 [.065,.07,.074,.06],[.055,.051,.046,.029],2+j%2,twist=.038,n=7)

def make(key):
    h=Hair(PALETTES[key][5]);h.colors=[color(x).astype('uint8') for x in PALETTES[key]]
    fitted_cap(h,key);curtain(h,key);transition(h,key)
    if key=='MadaraUchiha':madara_style(h)
    else:hash_style(h,key)
    m=h.mesh();m.vertices+=CENTER
    assert m.is_watertight and m.is_winding_consistent and np.isfinite(m.vertices).all()
    return m

def build():return {key:make(key) for key in PALETTES}

if __name__=='__main__':
    for key,m in build().items():
        print(key,len(m.vertices),len(m.faces),len(np.unique(m.visual.face_colors[:,:3],axis=0)),m.bounds.round(3))
