"""Modelos articulados adaptados das imagens anexadas. Frente +Z, medidas em centésimos."""
from pathlib import Path
import math,json
from corpo_roblox import humanoid
D=Path(__file__).resolve().parent
designs=[
 ('NarutoBase','Naruto • Shippuden','n',1,'ffbb8b ffce23 ef741e 222a3c 309eff 2d364a'),
 ('NarutoKurama1','Naruto • Kurama 1','n',3,'fff3a0 ffd139 ffcf36 582b20 ff9d24 f4b63c'),
 ('NarutoBaryon','Naruto • Baryon','n',4,'f7b58b ffd255 d84b2a 211826 ff4820 b32c27'),
 ('GaaraShippuden','Gaara • Shippuden','g',1,'f1c6ad 9e1c31 782136 9499a9 7ee6d9 4d1c30'),
 ('GaaraFerido','Gaara • Ferido','g',2,'e5b797 831a2b 8a2c3b 7a7888 7ee6d9 481b28'),
 ('GaaraGuerra','Gaara • Guerra Ninja','g',3,'f5c4a8 b11e31 842b3d 9195a6 84eddd 716f57'),
 ('GaaraBeast','Gaara • Beast Mode','g',4,'efbe9b b61c30 9a2f47 989ba9 8bfdeb 776449'),
 ('Shukaku','Shukaku','s',5,'d2a46a f0cc93 c38e52 4d355c ffe189 624458'),
 ('HakuClassico','Haku • Clássico','h',1,'ffdbbd 201927 187b79 f7ebd5 775546 155c61'),
 ('HakuFerida','Haku • Ferida','h',2,'f3cdaf 211d26 286d7c d7d9d1 754e38 20515e'),
 ('HakuEdo','Haku • Edo Tensei','h',3,'ebd5b3 171822 117864 f8e7b7 9f8d56 125b4f'),
 ('TsunadeSenju','Tsunade • Senju','t',1,'ffd3b3 f5cd83 a9b0cb d6dbe8 b5742e 68778e'),
 ('TsunadeHokage','Tsunade • Hokage','t',2,'ffdab5 f7cf86 c6b6a4 46444d b57b2a 3f8056'),
 ('TsunadeGuerra','Tsunade • Guerra Ninja','t',3,'ffd6b1 f4c579 c9d0d9 383445 a7612a ffd6b1')]
ink='171521';ivory='fff9ea';sole='2b2a38';brass='d5ab65'
def sculpt(key,name,f,k,pal):
 skin,hair,coat,gold,glow,accent=pal.split()
 pieces=[];sockets={}
 def add(j,n,c,x,y,z,w,h,d,r=0,rx=0,ry=0,shape=0,lod=0):
  pieces.append([j,n,c,shape,*[round(t,3) for t in (x,y,z,w,h,d,rx,ry,r)],lod])
 def gem(j,c,x,y,z,r=11):add(j,'Gema',c,x,y,z,r,r,r*.56,45,lod=1)
 def ball(j,n,c,x,y,z,w,h,d,r=0):add(j,n,c,x,y,z,w,h,d,r,shape=1)
 def plate(j,n,c,x,y,z,w,h,d,r=0):add(j,n,c,x,y,z,d,h,w,r,ry=90,shape=2)
 def socket(j,*p):sockets[j]=p
 def finish():
  if f=="s":return dict(nome=name,p=pieces,a=sockets)
  p,a=humanoid(pieces,sockets)
  return dict(nome=name,p=p,a=a)
 H='Head';T='UpperTorso';B='LowerTorso';A='Hair'
 def spike(j,c,x,y,z,w,h,d,angle=0):
  # Duas cunhas rotacionadas no plano frontal. A ponta fica na aresta comum.
  a=math.radians(angle)
  for sign in (-1,1):
   add(j,'Ponta',c,x+sign*w*.25*math.cos(a),y+sign*w*.25*math.sin(a),z,d,h,w*.5,0,angle,-90*sign,3)
 def line(j,c,x,y,z,X,Y,w=3):
  add(j,'Traço',c,(x+X)/2,(y+Y)/2,z,math.hypot(X-x,Y-y)+1,w,2,math.degrees(math.atan2(Y-y,X-x)))
 def band():
  add(H,'Bandana',ink,0,269,3,106,26,96)
  add(H,'Placa','b3bfce',0,269,53,76,22,5)
  for s in [-1,1]:
   for h in [264,274]:ball(H,'Rebite',ink,s*33,h,56,3,3,2)
  plate(H,'Folha',ink,0,269,57,15,15,2)
  plate(H,'Interior','b3bfce',0,269,59,9,9,2)
  line(H,ink,-13,263,-0+60,-6,271,2);line(H,ink,-12,263,60,0,263,2);line(H,ink,4,274,60,10,278,2)
  line(H,ink,0,269,60,6,269,2)
 if f=='s':
  ball(T,'Barriga',skin,0,128,-9,194,190,161)
  ball(T,'Peito',hair,0,170,11,177,102,133)
  ball(H,'Head',skin,0,228,26,151,112,116)
  ball(H,'Focinho',hair,0,213,78,124,58,51)
  ball(H,'Nariz',ink,0,224,105,22,13,9)
  add(H,'Boca',ink,0,195,101,92,24,8)
  for i in range(-4,5):
   spike(H,ivory,i*10,202+abs(i),107,10,15,5,180)
   spike(H,ivory,i*10,188+abs(i),107,10,11,5)
  for s in [-1,1]:
   side='Left' if s==1 else 'Right';arm=side+'UpperArm';claw=side+'Claw'
   spike(A,hair,s*62,275,18,43,73,48,-s*23)
   spike(A,gold,s*62,274,44,24,46,6,-s*23)
   add(H,'Órbita',ink,s*33,246,85,57,23,9,s*20)
   plate(H,'Olho',glow,s*30,244,92,15,15,4)
   for r in [0,90]:add(H,'Pupila',ink,s*30,244,95,12,3,2,r)
   for i in range(3):
    spike(H,skin,s*(62+i*6),221-i*13,47,32,59,45,(-120+i*15)*s)
    line(T,gold,s*(26+i*15),140+i*10,73-i*4,s*(36+i*15),117+i*10,5)
    line(T,gold,s*(36+i*15),117+i*10,73-i*4,s*(18+i*15),104+i*10,4)
    line(H,gold,s*(8+i*12),276-i*4,65,s*(17+i*12),262-i*4,5)
   ball(arm,'Ombro',skin,s*98,161,8,76,95,81)
   ball(side+'LowerArm','Punho',hair,s*108,94,37,77,90,89)
   ball(claw,'Garra',skin,s*108,53,65,89,63,96)
   for i in [-1,0,1]:
    add(claw,'Unha',gold,s*108+25*i,31,102,17,28,55,0,-19)
    add(side+'LowerArm','Selo',gold,s*109+i*14,95,80-abs(i)*5,8,42,6,i*26)
   ball(side+'UpperLeg','Anca',skin,s*49,69,-23,92,96,109)
   add(side+'Foot','Pata',skin,s*49,22,4,71,44,102)
   for i in [-1,0,1]:add(side+'Foot','Unha',gold,s*49+i*20,11,62,13,20,31)
   socket(arm+'Pivot',s*94,190,11);socket(side+'ClawPivot',s*107,66,45);socket(side+'Claw',s*107,31,113)
  for i in range(5):
   j='Tail1'+('' if i==0 else '_'+str(i+1))
   ball(j,'Cauda',skin,18+i*25,103+i*28,-80-i*18,83-i*8,78-i*7,76-i*7)
   add(j,'Marca',gold,18+i*25,103+i*28,-80-i*18,86-i*8,14,78-i*7,-31)
   socket(j+'Pivot',7+i*25,90+i*28,-71-i*18)
  # Selos e estratos de cor na criatura, sem alterar sua anatomia.
  for sign in (-1,1):
   for i in range(4):
    x=sign*(15+15*i);y=150-12*i
    line(T,gold,x,y,-80+3*i,x+sign*12,y-9,5)
    line(T,accent,x+sign*12,y-9,-79+3*i,x+sign*5,y-19,4)
   for i in range(3):
    add('Clothing','Marcas de areia escura',accent,sign*(34+11*i),88+i*17,62-i*3,9,5,3,sign*23)
  for i in range(5):
   j='Tail1'+('' if i==0 else '_'+str(i+1))
   add(j,'Selo da cauda',accent,18+i*25,110+i*28,-111-i*16,36-i*3,6,6,-31)
  socket('HeadPivot',0,191,31);socket('UpperTorsoPivot',0,104,0)
  return finish()
 light=f=='n' and k==3
 pants=coat if f=='n' and k!=4 else '242432'
 sleeve=accent if f!='g' else coat
 # Cintura, gola, costuras e botas. Geometria em pose de vinculação.
 add(B,'Quadril',ink,0,106,0,73,32,47)
 add(T,'Colete',coat,0,154,0,82,77,48)
 add(T,'Cinto',ink,0,124,0,88,15,54)
 add(T,'Fivela',gold,0,125,29,23,13,7)
 add(T,'Gola',accent,0,187,0,89,18,55)
 add('Neck','Pescoço',skin,0,199,0,34,32,34)
 add(H,'Head',skin,0,241,0,94,84,78)
 add(H,'Queixo',skin,0,202,1,72,12,69)
 add(A,'Copa',hair,0,277,-3,105,35,92)
 add(A,'Nuca',hair,0,240,-35,99,72,32)
 add(H,'Boca',ink,0,214,40,16,3,3,4 if k==1 else -2)
 add(H,'Nariz',skin,0,226,40,6,7,5,18)
 socket('UpperTorsoPivot',0,120,0);socket('TorsoPivot',0,120,0)
 socket('NeckPivot',0,195,0);socket('HeadPivot',0,203,0);socket('HairPivot',0,256,0)
 socket('CapePivot',0,181,-24)
 for s in [-1,1]:
  side='Right' if s<0 else 'Left'
  x=s*56;l=s*21
  arm=side+'UpperArm';lo=side+'LowerArm';hand=side+'Hand'
  socket(arm+'Pivot',x,178,0);socket(side+'ShoulderPivot',x,178,0)
  socket(lo+'Pivot',x,137,0);socket(hand+'Pivot',x,99,0);socket(hand,x,83,4)
  socket(side+'UpperLegPivot',l,107,0);socket(side+'LowerLegPivot',l,59,0)
  socket(side+'FootPivot',l,23,0)
  leg=side+'LowerLeg';foot=side+'Foot'
  add(side+'UpperLeg','Calça',pants,l,83,0,36,51,43)
  add(leg,'Perneira',pants,l,44,0,35,46,42)
  add(leg,'Tornozeleira',gold if light else ink,l,28,0,36,24,45)
  add(foot,'Sandália',coat if light else ink,l,12,7,37,24,59)
  add(foot,'Dedos',skin,l,11,33,32,11,14)
  add(foot,'Sola',gold if light else ink,l,3,8,38,6,66)
  add(arm,'Manga',sleeve,x,157,0,30,46,38)
  ball(arm,'Ombro',sleeve,x,175,0,33,32,39)
  add(lo,'Antebraço',sleeve if f!='h' else '3c3436',x,118,0,27,40,32)
  add(lo,'Punho',gold if light else ink,x,103,0,29,7,34)
  add(hand,'Mão',skin,x,89,1,24,24,26)
  add(hand,'Dedo',skin,x-s*11,92,8,9,13,12)
  add(H,'Olho',ivory,s*22,235,40,23,13,3,s*6)
  add(H,'Íris',ink,s*20,235,42,12,14,3)
  add(H,'Reflexo',glow,s*20,232,44,8,6,2)
  add(H,'Luz',ivory,s*20-2,238,44,4,4,2)
  add(H,'Cílios',ink,s*23,242,44,26,4,3,s*7)
  add(H,'Sobrancelha',ink,s*23,251,41,24,5,4,s*(9+k*2))
  add(A,'Têmpora',hair,s*47,255,5,14,49,77,s*4)
  add(H,'Orelha',skin,s*48,231,6,12,22,15)
  if f=='g':
   add(H,'Kohl',ink,s*22,234,39,34,21,3,s*7)
   add(H,'Olhar',glow,s*21,235,44,10,10,2)
   add(H,'Pupila',ink,s*21,235,46,4,8,2)
   add('Clothing','Túnica',coat,s*32,82 if k!=2 else 92,-8,37,89 if k!=2 else 68,56,s*(9 if k<3 else 18))
   add(T,'Ombreira',accent,s*45,188,0,38,12,60,-s*18)
   spike(A,hair,s*45,264,34,26,52,23,150*s)
   if k==2:
    for i in range(3):spike('Clothing',coat,s*(21+15*i),56-i*3,13,18,27,12,180)
  if f=='h':
   add(A,'Mecha',hair,s*41,215,43,10,113,10,s*4)
   add(arm,'Barra',gold,x,143,0,39,11,45)
   add(T,'Gola',gold,s*17,166,28,12,77,9,24*s)
   add('Clothing','Túnica',coat,s*23,99,2,48,61 if k!=2 or s>0 else 46,54,s*6)
   add('Cape','Faixa',ink,s*13,91,-38,23,101,14,-s*11)
   add('Cape','Lis­tra',gold,s*19,67,-30,22,5,6,-s*11)
   if k!=2:
    add('RightWeapon','Agulha','9ffbff',-56+s*9,113,16,4,79,5,-s*18)
  if f=='t':
   add(A,'Franja',hair,s*39,239,45,15,100,14,-s*6)
   add(A,'Franja',hair,s*24,279,45,47,21,17,-s*25)
   ball(A,'Rabo de cabelo',hair,s*41,191,-41,38,117,39,-s*13)
   add(A,'Elástico','773b39',s*36,219,-38,35,9,36)
   if k==1:
    add(arm,'Proteção',gold,x,177,2,42,19,52,-s*20)
    add(lo,'Armadura',coat,x,122,15,31,38,16)
    add(T,'Forro','45675b',s*37,161,13,15,73,33)
   else:
    add(T,'Lapela','ded3c1',s*18,166,29,12,67,6,-s*32)
    if k==2:
     add('Cape','Casaco',accent,s*30,121,-32,56,138,15,s*8)
     add(T,'Casaco',accent,s*37,162,27,18,64,10)
    else:
     line(H,ink,s*8,263,46,s*36,241,4);line(H,ink,s*35,225,46,s*23,208,4)
     for j,y in [(arm,156),(lo,120)]:add(j,'Marca',ink,x,y,20,33,6,4,32*s)
     line(T,ink,s*11,183,35,s*32,142,4)
  if f=='n':
   for i in range(3):
    line(H,ink,s*26,226-i*7,43,s*45,229-i*8,3 if k!=4 else 5)
   if k==4:
    line(H,ink,s*13,240,47,s*43,268,8)
    ear='d82023'
    spike(A,ear,s*42,300,5,28,85,34,-s*17)
    for j in range(4):
     idx=(4 if s>0 else 0)+j+1
     angle=math.radians(-52+40*j)
     for i in range(3):
      node='Tail'+str(idx)+('' if not i else '_'+str(i+1))
      dist=24+i*43
      u=s*(17+dist*math.cos(angle));v=166+dist*math.sin(angle)
      ball(node,'Cauda',ear if i!=1 else 'fd392c',u,v,-48-i*13,62,33-i*5,21,s*math.degrees(angle))
      socket(node+'Pivot',u-s*19*math.cos(angle),v-19*math.sin(angle),-40-i*13)
 if f=='g':
  for i in range(-4,5):spike(A,hair,i*13,293-abs(i)*7,-2,34,62-(i%3)*5,75,-i*16)
  for i in range(4):spike(A,'83172b',-44+i*13,270+i*2,46,19,47-i*3,12,155)
  for x,y,X,Y in [(16,271,33,274),(14,266,36,266),(18,272,23,264),(31,272,27,260),(18,260,33,260),(20,259,33,250),(31,259,16,250)]:
   line(H,'9a1320',x,y,49,X,Y,2)
  if k==2:
   for i in range(4):line(H,'552924',-37+i%2*7,257-12*i,47,-30-i%2*7,245-12*i,2)
  add(T,'Colete',gold,0,156,26,71,63,9)
  add(T,'Alça',accent,6,164,32,24,96,6,-34)
  for y in [142,160]:add(T,'Fivela',ink,0,y,36,24,9,5);add(T,'Metal','bab7af',0,y,40,15,5,4)
  add(T,'Faixa',gold,0,118,0,96,12,62,-5)
  for i in range(2):
   u=-35+75*i;v=113+76*i;d=119-i*24
   ball('Bag','Cabaça','dbb27c',u,v,-71,d,d,d)
   add('Bag','Selo',ink,u,v,-71,d+2,15,d+2,-45,0,90,2)
   for j in range(3):add('Bag','Inscrição','ecd099',u+(j-1)*7,v-(j-1)*7,-72-d/2,4,10,3,-45)
  add('Bag','Corda','734c37',8,156,-71,77,19,77,-45)
  add('Bag','Rolha','754c32',76,225,-71,31,34,31,-45)
  socket('Bag',89,238,-71)
  if k==4:
   for i in range(9):ball('Bag','Areia','d39042',86+i*2,236-i*9,-67+i*7,9+i%3*3,12,10)
 elif f=='h':
  socket('RightWeaponPivot',-56,88,16)
  if k!=2:add('RightWeapon','Agulha','aeffff',-56,113,16,4,80,5)
  ball(A,'Coque',hair,0,302,-11,68,54,63)
  add(A,'Fita',ivory,0,288,-8,75,13,68)
  for s in [-1,1]:add(A,'Grampo',gold,s*34,298,-16,71,4,5,s*21)
  add(T,'Obi','35303a' if k<3 else '75512e',0,128,0,98,28,65)
  if k>1:
   j='Mask' if k==2 else 'LeftWeapon';x,y,z=(-21,237,52) if k==2 else (56,85,24)
   add(j,'Máscara',ivory,x,y,z,40 if k==2 else 60,59,13)
   if k==2:spike(j,ivory,x+21,y+16,z,36,29,13,130)
   for sign in ([-1] if k==2 else [-1,1]):
    add(j,'Fenda',ink,x+sign*(5 if k==2 else 14),y+6,z+8,16,4,3,sign*15)
    line(j,'ae2639',x+sign*15,y-6,z+8,x+sign*7,y-19,6)
   add(j,'Pintura','ae2639',x,y-20,z+9,16,5,3)
   for i in range(3):add(j,'Traço',ink,x+i*5-5,y+19,z+8,2,5,2,-30)
 elif f=='t':
  if k==1:
   band();add(T,'Peitoral',gold,0,157,28,70,59,16)
  else:
   add(H,'Selo','603391',0,259,43,10,10,4,45)
   add(T,'Obi','253348',0,127,0,93,25,63)
   if k==2:
    for s in [-1,1]:
     add(A,'Véu',ivory,s*55,228,5,13,111,75)
     add(A,'Chapéu','a53b31',s*35,304,0,80,12,102,-s*18)
    spike(A,ivory,0,306,64,68,29,4)
    for a in [-36,36,0]:add(A,'Fogo','b52b28',0,302,68,3,14,3,a)
 else:
  for i in range(-4,5):spike(A,hair,i*14,295-abs(i)*8,-1,38,70-(i%2)*12,74,-i*17)
  if k!=4:band()
  if k==1:
   add(T,'Blusão',ink,0,180,0,85,34,54)
   add(T,'Zíper',ink,0,153,29,8,75,4)
   add('RightUpperLeg','Bandagem',ivory,-21,79,1,38,17,45)
   j='RightWeapon';socket(j+'Pivot',-56,88,9)
   add(j,'Cabo',ink,-56,88,9,10,10,54)
   add(j,'Guarda',ink,-56,88,35,29,9,9)
   spike(j,'444452',-56,88,59,25,49,9,0)
   pieces[-1][10]=pieces[-2][10]=90
  elif k==3:
   for s in [-1,1]:
    for i in range(3):plate(T,'Magatama',gold,s*(8+12*i),176+i*3,30,8,9,4)
   plate(T,'Selo',gold,0,141,31,42,42,5);plate(T,'Centro',skin,0,141,35,32,32,5)
   plate(T,'Espiral',gold,0,141,38,16,16,4)
  else:
   add('Cape','Manto','da201c',0,173,-31,101,62,11)
   for s in [-1,1]:add(T,'Gola','da201c',s*22,189,31,56,26,12,s*28)
   for i in range(4):add('RightHand','Faixa',ivory,-56,82+i*6,2,27,5,28)
   for i in range(3):add(T,'Linha',ink,0,124+i*11,28,85,4,5)
 # Costuras e lapelas volumétricas discretas. Não são decals da face.
 def tone(h,factor):
  return ''.join(f'{max(0,min(255,round(int(h[i:i+2],16)*factor))):02x}' for i in (0,2,4))
 shadow=tone(coat,.72);highlight=tone(coat,1.20)
 if f=='n' and k==1:
  for sign in (-1,1):
   add(T,'Lapela do bolso',shadow,sign*23,145,31,23,8,5,sign*9)
   add(T,'Costura do bolso',highlight,sign*23,149,34,24,2,2,sign*9,lod=1)
   add(T,'Dobra do tecido',shadow,sign*38,160,26,3,30,3,-sign*4,lod=1)
  for i in range(4):add(T,'Dente do zíper','c1c2c7',0,139+i*11,34,4,2,2,lod=1)
 elif f=='g':
  for sign in (-1,1):
   add(T,'Costura da túnica',shadow,sign*39,152,29,4,50,3,sign*3,lod=1)
   add(T,'Dobra do colete',tone(gold,.79),sign*20,145,32,20,3,2,sign*9,lod=1)
 elif f=='h':
  for sign in (-1,1):
   add(T,'Costura da gola',tone(gold,.8),sign*23,167,32,3,47,3,-sign*25,lod=1)
   add('Clothing','Dobra',shadow,sign*28,92,33,3,43,3,sign*6,lod=1)
 elif f=='t':
  if k==1:
   for y in (143,158,173):
    add(T,'Junta da armadura',tone(gold,.76),0,y,38,61,3,3,lod=1)
    add(T,'Friso',tone(gold,1.15),0,y+3,38,59,2,2,lod=1)
  else:
   for sign in (-1,1):
    add(T,'Costura da lapela',shadow,sign*21,157,34,3,41,3,-sign*28,lod=1)
    add(T,'Dobra da cintura',tone(coat,.78),sign*24,135,33,24,3,3,sign*12,lod=1)
 for sign in (-1,1):
  side='Left' if sign>0 else 'Right';x=sign*56;l=sign*21
  add(side+'UpperArm','Costura da manga',tone(sleeve,.78),x,153,20,21,3,3,sign*6,lod=1)
  add(side+'UpperLeg','Prega da calça',tone(pants,.72),l,86,24,3,34,2,sign*3,lod=1)
 # Silhueta de costas também tem camadas; os bordados e costuras
 # acompanham a roupa, em vez de pintar uma única caixa.
 for sign in (-1,1):
  side='Left' if sign>0 else 'Right';x=sign*56;l=sign*21
  add(T,'Costura traseira',shadow,sign*35,155,-27,3,65,3,sign*4,lod=1)
  add(side+'UpperArm','Barra traseira',tone(sleeve,.82),x,149,-27,25,4,2,sign*8,lod=1)
  add(side+'LowerArm','Prega do punho',tone(sleeve,1.15),x,117,-27,20,3,2,lod=1)
  add(side+'UpperLeg','Costura traseira da calça',tone(pants,.72),l,81,-23,3,41,2,lod=1)
  add(side+'LowerLeg','Dobra da calça',tone(pants,1.25),l,48,-23,22,3,2,lod=1)
  if f=='n':
   add(T,'Painel traseiro',tone(coat,.80 if k==1 else 1.15),sign*21,157,-28,27,35,4,sign*4)
   add(T,'Friso traseiro',tone(coat,1.19),sign*21,170,-32,27,3,2,sign*4,lod=1)
  elif f=='g':
   add('Clothing','Bainha da túnica',tone(coat,.66),sign*32,53,-37,29,5,4,sign*9)
  elif f=='h':
   add('Clothing','Bainha de tecido',tone(coat,.72),sign*23,79,-27,33,5,3,sign*6)
  elif f=='t':
   if k==1:
    add(T,'Painel de armadura traseiro',tone(gold,.82),sign*20,154,-29,32,43,5)
    for y in [143,158,174]:add(T,'Friso da placa traseira',tone(gold,1.12),sign*20,y,-32,30,3,3,lod=1)
   elif k==2:
    add('Cape','Filete do casaco',tone(accent,.71),sign*30,114,-41,4,86,3,sign*8)
   else:
    add(T,'Dobra traseira',tone(coat,.75),sign*25,150,-29,3,52,3,sign*9)
 return finish()
def main():
 data={d[0]:sculpt(*d) for d in designs}
 lines=['--!strict','-- Gerado em Originais3D/esculpir.py. Medidas em centésimos de stud.','return {']
 for key,m in data.items():
  lines.append(key+'={nome="'+m['nome']+'",p={')
  lines.extend('{'+json.dumps(it,ensure_ascii=False,separators=(',',':'))[1:-1]+'},' for it in m['p'])
  lines.append('},a={')
  lines.extend(n+'={'+','.join(map(str,v))+'},' for n,v in m['a'].items())
  lines.append('}},')
 lines.append('} :: {[string]:{nome:string,p:{{any}},a:{[string]:{number}}}}')
 code='\n'.join(lines)+'\n'
 assert len(code.encode())<180000
 (D.parent/'Fonte'/'OriginaisDados.luau').write_text(code)
 print(len(data),'modelos nativos,',sum(len(m['p']) for m in data.values()),'peças,',len(code.encode()),'bytes')
if __name__=='__main__':main()
