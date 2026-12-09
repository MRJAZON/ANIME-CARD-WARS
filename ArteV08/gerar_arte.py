# Arte original vetorial; exporta os mesmos traços usados no fallback do jogo.
from pathlib import Path
from PIL import Image, ImageDraw
import math, random
here=Path(__file__).resolve().parent
palettes=[('Dunas','#d8a75c','#b7753d','#f5cf82','#95613c'),('Pradaria','#86a946','#477c47','#b8cd68','#547a36'),('Inferno','#51444a','#302f3d','#74544b','#c96a40'),('Noite_Escura','#44465d','#303a4d','#60617b','#79919a'),('Bosque','#527f53','#345c4b','#79964d','#b29a57'),('Geleira','#96becd','#6996b4','#d8e7e3','#648cae'),('Ceu','#85b6cc','#6097b3','#d9e9e5','#b4a5cf'),('Rochoso','#89837a','#615f68','#b3aa90','#d5b66d')]
D=[]
for i,(name,bg,shadow,light,ink) in enumerate(palettes,1):
 r=random.Random(808+i); shapes=[]
 def ell(x,y,w,h,c,rot=0): shapes.append(('e',x,y,w,h,rot,c))
 def line(x,y,X,Y,w,c):
  ell((x+X)/2,(y+Y)/2,math.hypot(X-x,Y-y)+w*.45,w,c,math.degrees(math.atan2(Y-y,X-x)))
 def curve(x,y,w,h,c,th=4,phase=0):
  pts=[(x+w*j/8,y+h*math.sin(j/8*math.pi+phase)) for j in range(9)]
  for a,b in zip(pts,pts[1:]):line(*a,*b,th,c)
 def leaf(x,y,w,h,rot,c):
  ell(x,y,w,h,c,rot); a=math.radians(rot);line(x-math.cos(a)*w*.25,y-math.sin(a)*w*.25,x+math.cos(a)*w*.25,y+math.sin(a)*w*.25,2,bg)
 def tuft(x,y,c):
  for dx,dy in [(-11,-16),(1,-23),(13,-12)]:line(x,y,x+dx,y+dy,5,c)
 def star(x,y,c):
  line(x-8,y,x+8,y,3,c);line(x,y-9,x,y+9,3,c)
 # Massas de cor assimétricas: cada bioma usa um vocabulário próprio.
 if i==1:
  for x,y,w,h,rot in [(190,112,310,86,-24),(490,310,355,96,14),(230,590,340,100,-11)]:
   ell(x,y,w,h,shadow,rot);ell(x-10,y-18,w*.93,h*.86,light,rot)
  for x,y,w in [(58,250,210),(360,520,280),(480,100,190)]:curve(x,y,w,24,ink,5)
 elif i in (2,5,4):
  for x,y,w,h in [(90,95,150,90),(665,130,160,170),(110,560,130,200),(585,660,250,130)]:
   for k in range(4):ell(x+r.randint(-35,35),y+r.randint(-35,35),w*r.uniform(.5,1),h*r.uniform(.5,1),shadow,r.randint(-45,45))
  for x,y in [(165,185),(550,210),(340,410),(180,650),(610,535)]:
   for k in range(4):leaf(x+k*13,y+(k%2)*15,52,21,(-1)**k*36,light if i!=4 else ink)
  if i==5 or i==4:
   for x,y in [(80,150),(630,500),(130,620)]:
    for k in range(3):curve(x,y+k*13,95+k*13,-20+k*8,ink,6)
 elif i==3:
  for x,y,w,h in [(170,145,245,115),(535,290,245,100),(215,565,260,140),(625,640,160,100)]:
   for k in range(3):ell(x+r.randint(-35,35),y+r.randint(-30,30),w*r.uniform(.65,1),h*r.uniform(.6,1),shadow,r.randint(-55,55))
  for x,y in [(200,210),(480,370),(250,615)]:
   pts=[(x-62,y-20),(x-20,y+12),(x+12,y-5),(x+44,y+30),(x+78,y+15)]
   for a,b in zip(pts,pts[1:]):line(*a,*b,12,shadow);line(*a,*b,4,ink)
 elif i==6:
  for x,y in [(145,140),(550,245),(200,550),(610,630)]:
   ell(x,y,170,100,light,-20);ell(x+18,y+10,135,70,bg,-20)
   for k in range(3):line(x-45+k*29,y-30,x-15+k*29,y+20,3,ink)
 elif i==7:
  for x,y in [(145,140),(530,240),(170,540),(585,640)]:
   for k in range(5):ell(x+(k-2)*30,y-(k%2)*20,80,53,light)
   curve(x-85,y+34,170,11,shadow,4)
 else:
  for x,y in [(160,135),(550,235),(175,535),(600,620)]:
   for k in range(3):
    xx=x+(k-1)*44; yy=y+r.randint(-25,25);rot=r.randint(-45,45)
    ell(xx,yy,90,54,shadow,rot);ell(xx-3,yy-6,78,42,light,rot);line(xx-20,yy+4,xx+13,yy-9,4,ink)
 for j in range(15):
  x=r.randint(50,675);y=r.randint(48,720)
  if i==1:
   curve(x,y,min(r.randint(48,96),730-x),r.randint(-13,14),ink,4);ell(x+7,y+20,19,8,light,-13)
  elif i in (2,4,5):
   leaf(x,y,34,13,r.randint(-65,65),light if i!=4 else ink);tuft(x+18,y+14,shadow if i==2 else light)
   if j%3==0:
    if i==2:
     for a in range(5):ell(x+math.cos(a*math.tau/5)*7,y+math.sin(a*math.tau/5)*7,9,9,'#f3df9c')
     ell(x,y,7,7,ink)
    elif i==5:curve(x-15,y+17,39,-9,ink,5)
  elif i==3:
   pts=[(x,y),(x+12,y-15),(x+30,y-8),(x+39,y-30)]
   for a,b in zip(pts,pts[1:]):line(*a,*b,7,shadow);line(*a,*b,2,ink)
   ell(x-12,y+12,20,11,light,-25)
  elif i==6:
   line(x-18,y-11,x+3,y+8,4,ink);line(x+3,y+8,x+20,y-3,4,ink);line(x+3,y+8,x-4,y+24,3,ink);star(x+25,y+16,light)
  elif i==7:
   for k in range(3):ell(x+k*17,y+(k%2)*-8,32,20,light)
   if j%2==0:star(x-14,y+24,ink)
  else:
   ell(x,y,32,22,shadow,-30);ell(x-3,y-4,25,14,light,-30);line(x-8,y+5,x+12,y-2,3,ink)
 # detalhes maiores, de baixo relevo, específicos de cada terreno
 if i in (3,4,6,7):
  for x,y in [(115,350),(650,485)]:
   outer='#302c3a' if i==3 else shadow
   inner='#e5813e' if i==3 else ('#384e74' if i==4 else '#b1dce3')
   ell(x,y,119,74,outer,-17);ell(x,y-3,101,60,inner,-17);ell(x-12,y-9,54,9,light if i!=3 else '#f2bd64',-17)
 # Moldura desenhada descontínua, como borda de uma projeção mágica.
 for x,y,X,Y in [(24,40,24,728),(744,40,744,728),(40,24,728,24),(40,744,728,744)]:line(x,y,X,Y,4,light)
 for x,y in [(24,24),(744,24),(24,744),(744,744)]:ell(x,y,12,12,light)
 D.append((name,bg,shapes))
 im=Image.new('RGBA',(768,768),bg); scale=2
 im=im.resize((1536,1536))
 for _,x,y,w,h,rot,c in shapes:
  ww,hh=max(2,round(w*scale)),max(2,round(h*scale));a=Image.new('RGBA',(ww+4,hh+4));d=ImageDraw.Draw(a);d.ellipse((2,2,ww+1,hh+1),fill=c);a=a.rotate(-rot,resample=Image.Resampling.BICUBIC,expand=True);im.alpha_composite(a,(round(x*scale-a.width/2),round(y*scale-a.height/2)))
 im.resize((768,768),Image.Resampling.LANCZOS).convert('RGB').save(here/(name+'.png'))
# Dados de arte originais compartilhados entre PNG e SurfaceGui local.
def rgb(s):return ','.join(str(int(s[j:j+2],16)) for j in (1,3,5))
lines=['--!strict','-- Gerado por Arte/gerar_arte.py. Arte vetorial original, sem IDs de asset.','local A={}']
lines+=['A.colors={'+','.join('Color3.fromRGB('+rgb(bg)+')' for _,bg,_ in D)+'}']
lines+=['A.shapes={']
for _,_,shapes in D:
 lines.append(' {')
 for _,x,y,w,h,rot,c in shapes:lines.append(f'  {{{x:.2f},{y:.2f},{w:.2f},{h:.2f},{rot:.2f},{rgb(c)}}},')
 lines.append(' },')
lines+=['}','return A']
(here.parent/'Fonte'/'ArteTerreno.luau').write_text('\n'.join(lines)+'\n')
