"""Cabelos autorais dos três ninjas v143; coordenadas reais das cabeças."""
import numpy as np
from math import sin,cos,pi
from cabelos import Hair,color

CENTER=np.array([0.,263*.0082,0.])
PALETTES={
 'JirayaClassico':['77796f','8c8e82','9fa194','b0b1a3','c3c2b4','d0cebf','dedacb','e8e3d5','f0eadc','f4eee3','faf3e9','fff9f0'],
 'SasukeShippuden':['0b0c10','101116','14171c','181b21','1d2026','22252c','282b33','2e313a','343842','3c414b','454a54','515761'],
 'Tobi':['101416','1c2022','242a2d','303638','3b4142','454b4b','515858','606766','717977','808983','939a93','a3aba2'],
}
def make(key):
 h=Hair(PALETTES[key][5]);h.colors=[color(c).astype('uint8') for c in PALETTES[key]]
 return h

def jiraya():
 h=make('JirayaClassico')
 h.cap(front=.275,back=-.205,side=-.12,top=.328,wide=.365,deep=.326,rank=2)
 # Big spiky mane: several broad flowing locks grow from crown, swept backward.
 for i,(x,z,dx,dy,dz,w) in enumerate([
  (-.31,-.13,-.31,.18,-.12,.113),(-.20,-.22,-.25,.24,-.29,.124),
  (-.07,-.25,-.06,.37,-.29,.122),(.10,-.22,.15,.29,-.25,.11),(.26,-.16,.25,.22,-.22,.115),
  (-.28,.02,-.28,.28,-.06,.123),(-.19,.02,-.26,.40,-.12,.112),(-.03,.00,-.10,.48,-.15,.127),
  (.12,.06,.10,.40,-.10,.13),(.27,.02,.29,.29,-.08,.119),
  (-.22,.18,-.30,.28,.01,.123),(-.06,.21,-.17,.39,-.05,.116),(.10,.20,.11,.31,.035,.105),
  (.25,.16,.26,.20,.01,.122)
 ]):
  y=.25+.07*(1-abs(x)/.35)
  h.strand([[x,y,z],[x+dx*.20,y+dy*.50,z+dz*.22],[x+dx*.58,y+dy*.86,z+dz*.60],[x+dx,y+dy,z+dz]], [w,w*.79,w*.37],[w*.88,w*.65,w*.34],2+i%3,twist=.11*(-1 if i%2 else 1),n=6)
 # Long split sideburns framing face: roots are lateral, below top headband.
 for side in (-1,1):
  for j,(x,z,endx,endy,endz) in enumerate([(.27,.14,.48,-.36,.35),(.34,.04,.54,-.48,.16),(.29,-.10,.55,-.62,-.10),(.25,-.23,.51,-.71,-.33)]):
   h.strand([[side*x,.23,z],[side*(x+.10),.05,z+.035],[side*(endx-.035),endy*.55,endz+.045],[side*endx,endy,endz]],
    [.101,.116,.066],[.105,.093,.043],2+j%3,twist=side*.1,n=6)
 # Cascading back mane, three progressively longer, tapering overlapping levels.
 for row in range(3):
  for j in range(7):
   x=(j-3)*.092;z=-.21-row*.05
   w=.105+row*.015;endx=x*(1.55+row*.1)
   endy=-.24-.23*row+.06*abs(j-3)+.035*sin(j*2.3)
   endz=-.58-row*.10
   h.strand([[x,.24-row*.07,z],[x*1.2,.08-row*.12,z-.17],[endx*.86,endy*.65,endz+.08],[endx,endy,endz]],
    [w,w*.94,w*.55],[w*.85,w*.79,w*.38],1+(j+row)%3,twist=.12*sin(j),n=6)
 return h.mesh()

def sasuke():
 h=make('SasukeShippuden')
 # Sasuke: jet-black stepped silhouette with a rearward fan. The square
 # head is fully seated inside the cap, which never rises like a helmet.
 h.cap(front=.212,back=-.248,side=-.158,top=.322,wide=.412,deep=.372,rank=1)
 # Main crown locks, based in the scalp and visibly swept toward the rear.
 # Staggered tips make the silhouette recognizable from every camera angle.
 crown=[
  (-.31,-.09,-.15,.08,-.19,.115),(-.22,-.18,-.14,.12,-.26,.119),
  (-.09,-.24,-.045,.18,-.31,.117),(.07,-.24,.06,.16,-.30,.118),
  (.22,-.19,.15,.14,-.27,.115),(.31,-.12,.17,.09,-.22,.111),
  (-.30,.02,-.16,.125,-.27,.107),(-.15,.035,-.09,.20,-.34,.121),
  (.01,.025,.035,.24,-.36,.128),(.16,.015,.105,.18,-.33,.115),
  (.29,.055,.15,.115,-.23,.102),(-.24,.19,-.11,.115,-.22,.108),
  (-.065,.20,-.075,.165,-.27,.109),(.115,.21,.105,.136,-.24,.107),
  (.27,.19,.095,.07,-.17,.092)]
 for i,(x,z,dx,dy,dz,w) in enumerate(crown):
  root=.249+.05*(1-abs(x)/.34)
  h.strand([[x,root,z],[x+dx*.14,root+dy*.48,z+dz*.15],
    [x+dx*.51,root+dy*.78,z+dz*.50],[x+dx*.82,root+dy*.96,z+dz*.77],
    [x+dx,root+dy+.01,z+dz]], [w,w*.86,w*.61,w*.28],
    [w*.87,w*.79,w*.50,w*.18],1+i%3,twist=.1*(-1 if i%2 else 1),n=6)
 # Three smaller crown locks overlap the broad fan, providing knife-edged
 # glints without increasing total spike height.
 for i,(x,z,dx,dy,dz) in enumerate([(-.10,.17,-.12,.16,-.19),(.055,.09,.025,.205,-.255),(.21,.12,.13,.11,-.18)]):
  h.strand([[x,.29,z],[x+dx*.22,.36,z+dz*.21],[x+dx*.77,.29+dy*.78,z+dz*.72],[x+dx,.29+dy,z+dz]],
     [.074,.068,.031],[.082,.056,.025],2+i%2,twist=.08,n=5)
 # Lower nape lies over the head corners instead of exposing the skin cube.
 for i,x in enumerate([-.325,-.22,-.11,0,.11,.22,.325]):
  h.strand([[x*.95,.205,-.255],[x*1.08,.095,-.388],
    [x*1.10,-.10,-.403],[x*1.08,-.29+.025*(i%3),-.355]],
    [.108,.096,.041],[.103,.082,.035],1+i%2,twist=.07,n=6)
 # Profile silhouette: temple locks are layered, slightly asymmetrical,
 # hugging cheek edges instead of dangling as separate broad strips.
 for side in (-1,1):
  for j,(x,z,endx,endy,endz) in enumerate([
    (.265,.275,.373,-.26,.357),(.325,.20,.42,-.23,.25),(.34,.085,.417,-.154,.125)]):
   h.strand([[side*(x-.072),.286,z-.09],[side*(x+.015),.175,z+.035],
    [side*(x+.056),-.055,endz+.024],[side*endx,endy,endz]],
    [.085,.082,.041],[.093,.068,.034],1+j%2,twist=.07*side,n=6)
 # One distinct sweep across the left forehead, ending at the outside of
 # the cheek. A thin adjacent lock makes it layered, not an artificial eye.
 h.strand([[-.08,.302,.23],[-.17,.265,.33],[-.27,.138,.384],[-.351,-.06,.373]],
   [.105,.083,.047],[.085,.066,.038],2,twist=.095,n=6)
 h.strand([[-.16,.315,.20],[-.26,.245,.30],[-.345,.105,.369],[-.406,-.17,.34]],
   [.084,.074,.036],[.067,.058,.028],2,twist=.11,n=6)
 return h.mesh()

def tobi():
 h=make('Tobi')
 h.cap(front=.268,back=-.19,side=-.065,top=.317,wide=.360,deep=.324,rank=1)
 for i in range(15):
  a=i*2*pi/15
  x=.29*sin(a);z=.24*cos(a);y=.28
  dx=.10*sin(a);dz=.11*cos(a)-.06
  dy=.12+.04*sin(i*2.4)
  h.strand([[x,y,z],[x+dx*.25,y+dy*.46,z+dz*.26],[x+dx*.64,y+dy*.81,z+dz*.64],[x+dx,y+dy,z+dz]],
   [.072,.062,.032],[.077,.061,.029],1+i%3,twist=.12,n=5)
 for i in range(6):
  x=(i-2.5)*.103
  h.strand([[x,.22,-.18],[x,.11,-.34],[x*.98,-.08,-.37],[x*.9,-.19,-.32]],[.085,.071,.04],[.079,.065,.029],2+i%2,n=5)
 return h.mesh()

def build():
 result={key:fn() for key,fn in [('JirayaClassico',jiraya),('SasukeShippuden',sasuke),('Tobi',tobi)]}
 for key,m in result.items():
  m.vertices+=CENTER
  assert m.is_watertight and m.is_winding_consistent and np.isfinite(m.vertices).all()
  assert all(m.area_faces>1e-10)
 return result
if __name__=='__main__':
 for key,m in build().items():
  print(key,len(m.vertices),len(m.faces),m.bounds.tolist(),len(np.unique(m.visual.face_colors[:,:3],axis=0)))
