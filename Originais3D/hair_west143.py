"""Two original, closed low-poly hair sculptures for the new West roster.
Game coordinates: +Z front, Y up, unit is studs. Teuchi wears a cloth cap,
which remains native geometry; none of its fabric is replaced by this pack.
"""
import math
import numpy as np
from cabelos import Hair,color
import trimesh

def _bee():
    # Warm grey-blonde buzzed base, narrow swept tufts above the white headwrap.
    # Keep forehead relief high enough to preserve the metal band and glasses.
    h=Hair('d2c7a9')
    h.colors=[color(c).astype('uint8') for c in
       ['555447','727063','898575','a19984','a9a18a','bab09a','c7bea6','d3cbb3','e2d8c0','e9e0ca','f2e8d1','f7f0de']]
    h.cap(front=.23,back=-.24,side=.11,top=.37,wide=.454,deep=.389,rank=2)
    h.parts[0].vertices[:,1]+=.12
    # 15 asymmetrical blades drift toward the rear; differing thickness and tip
    # angles break the sawtooth silhouette. The root clusters overlap.
    peaks=[(-.33,-.10,-.12,.19),(-.21,-.20,-.10,.23),(-.12,-.25,-.08,.17),(.02,-.25,-.04,.22),
      (.15,-.20,.10,.22),(.30,-.14,.10,.15),(-.34,.07,-.14,.15),(-.20,.02,-.07,.24),
      (-.05,.01,.025,.26),(.10,.03,.04,.26),(.24,.07,.11,.20),(-.24,.20,-.10,.18),
      (-.08,.20,-.04,.23),(.092,.19,.06,.18),(.27,.18,.14,.14)]
    for j,(x,z,dx,rise) in enumerate(peaks):
        y=.42-.08*abs(x)/.34
        h.strand([[x,y,z],[x+.23*dx,y+rise*.48,z-.04],
                  [x+.72*dx,y+rise*.83,z-.105],[x+dx,y+rise,z-.16]],
                 [.102+(j%3)*.008,.078,.038],[.084,.065,.033],2+(j%3),
                 twist=.09*math.sin(j*2.1),n=6)
    # Nape is a dense comb of distinct shorter facets, not a single slab.
    for i,x in enumerate(np.linspace(-.33,.33,9)):
        h.strand([[x*.83,.31,-.23],[x,.19,-.35],[x*1.04,-.075,-.395],
                  [x*1.03+.025*math.sin(i),-.24+.035*math.sin(i*1.8),-.37]],
                 [.080,.077,.042],[.079,.063,.041],1+i%3,twist=.08,n=5)
    for s in (-1,1):
        for i,z in enumerate([-.26,-.15,-.02]):
            h.strand([[s*.33,.26,z],[s*.425,.12,z-.05],[s*.443,-.025,z-.07],
                     [s*.388,-.17-i*.015,z-.08]], [.074,.065,.03],[.083,.055,.034],1+i%2,n=5)
    m=h.mesh()
    # User's tank-sized Bee anatomy uses native scale .0095.
    m.vertices+=np.array([0,266*.0095,0])
    return m

def _hiruko():
    # Uneven charcoal-brown spiked crest. Front hairline higher so the
    # puppet's bandages and angular mask remain physical objects.
    h=Hair('514247')
    h.colors=[color(c).astype('uint8') for c in
       ['211f28','292631','302b36','3a333e','463c45','55454b','645058','735d5e','806a67','8c7972','a08a7c','ae9a87']]
    h.cap(front=.205,back=-.135,side=-.035,top=.285,wide=.323,deep=.285,rank=2)
    # Actual native head is tilted; local crest geometry follows its angle.
    spikes=[(-.22,-.17,-.10,.15),(-.07,-.20,-.08,.21),(.09,-.20,.035,.18),(.23,-.14,.10,.12),
      (-.27,-.01,-.09,.16),(-.14,-.03,-.08,.24),(.01,.01,-.03,.26),(.18,.02,.07,.20),
      (-.22,.12,-.07,.15),(-.07,.12,-.03,.21),(.09,.13,.04,.19),(.22,.14,.11,.15),(-.01,.21,-.04,.14)]
    for i,(x,z,dx,dy) in enumerate(spikes):
        y=.245-.04*abs(x)/.28
        dy*=1.35+.10*math.sin(i*2.5)
        h.strand([[x,y-.025,z],[x+dx*.28,y+dy*.48,z-.034],[x+dx*.68,y+dy*.82,z-.09],
                  [x+dx,y+dy,z-.14]], [.078,.064,.032],[.068,.054,.028],2+i%3,twist=.08,n=5+(i%2))
    for i,x in enumerate(np.linspace(-.23,.23,7)):
        # Only short, pointed fringe above the wrapped forehead.
        h.strand([[x,.255,.19],[x-.015,.228,.27],[x-.035,.16,.31],
                  [x-.04,.13+.037*(i%3),.285]], [.062,.055,.027],[.059,.045,.025],2+i%3,n=5)
    for s in (-1,1):
        for j in range(3):
            z=-.19+j*.102
            h.strand([[s*.21,.14,z],[s*.304,.065,z-.015],[s*.33,-.035,z-.025],
                      [s*.28,-.12+.024*j,z-.065]], [.071,.059,.031],[.071,.051,.031],1+j%3,n=5)
    m=h.mesh()
    m.apply_transform(trimesh.transformations.rotation_matrix(math.radians(-19),[1,0,0]))
    m.vertices+=np.array([0,140*.0082,65*.0082])
    return m

def build():
    models={'KillerBeeShippuden':_bee(),'SasoriMarionnette':_hiruko()}
    for key,m in models.items():
        assert m.is_watertight and m.is_winding_consistent and m.volume>0, key
        assert np.isfinite(m.vertices).all() and np.all(m.area_faces>1e-10),key
        assert len(np.unique(m.visual.face_colors,axis=0))>=9,key
    return models

if __name__=='__main__':
    for key,m in build().items(): print(key,len(m.faces),'triângulos',m.bounds.tolist())
