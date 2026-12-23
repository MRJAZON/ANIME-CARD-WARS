"""Esculturas originais para v143, em centésimos de stud; frente +Z."""
from math import sin,cos,atan2,degrees,sqrt,pi
from pathlib import Path

class Model:
 def __init__(self,name):
  self.name=name;self.p=[];self.a={}
 def part(self,j,n,c,x,y,z,w,h,d,shape=0,rx=0,ry=0,rz=0,detail=0):
  self.p.append([j,n,c,shape,x,y,z,w,h,d,rx,ry,rz,detail])
 def line(self,j,n,c,a,b,w,d,shape=0,detail=0):
  x,y,z=[(a[i]+b[i])/2 for i in range(3)]
  dx,dy,dz=[b[i]-a[i] for i in range(3)]
  length=sqrt(dx*dx+dy*dy+dz*dz)
  if length<.01:return
  rx=degrees(atan2(dz,dy));rz=degrees(-atan2(dx,sqrt(dy*dy+dz*dz)))
  self.part(j,n,c,x,y,z,w,length,d,shape,rx,0,rz,detail)
 def lock(self,a,b,w,d,pal,index):
  # Volumes facetados: base de seção ampla, ponta assimétrica iluminada.
  def q(f):return tuple(a[i]+f*(b[i]-a[i]) for i in range(3))
  # Gradiente de espessura e de tom seguindo a direção da própria mecha;
  # o último prisma é estreito para não terminar em uma borda quadrada.
  self.line('Hair','Mecha · raiz',pal[index%len(pal)],q(0),q(.49),w,d,0)
  self.line('Hair','Mecha · facetada',pal[(index+1)%len(pal)],q(.39),q(.76),w*.72,d*.86,3)
  self.line('Hair','Mecha · ponta fina',pal[(index+2)%len(pal)],q(.68),q(1),w*.40,d*.46,3)
 def human(self,skin,skindark,top,topdark,toplight,pants,pantsdark,pantslight,foot, sleeve,arm_skin=False):
  p=self.part
  p('LowerTorso','Quadril',pantsdark,0,105,0,95,44,60)
  p('UpperTorso','Torso',top,0,174,0,108,108,62)
  p('UpperTorso','Costas',topdark,0,174,-31,104,102,7)
  p('Neck','Pescoço',skindark,0,225,0,39,22,40)
  p('Head','Head',skin,0,263,0,86,74,75)
  p('Head','Sombra da nuca',skindark,0,262,-36,81,68,5)
  p('Head','Orelha',skindark,-43,258,0,8,18,17)
  p('Head','Orelha',skindark,43,258,0,8,18,17)
  self.a.update(Front=(0,175,38),UpperTorsoPivot=(0,125,0),TorsoPivot=(0,125,0),NeckPivot=(0,219,0),HeadPivot=(0,227,0),HairPivot=(0,281,0),CapePivot=(0,216,-32),ClothingPivot=(0,132,0),AccessoriesPivot=(0,183,-32),BagPivot=(0,172,-33))
  for sg,side in [(-1,'Right'),(1,'Left')]:
   x=29*sg
   p(side+'UpperLeg','Calça',pants,x,82,0,55,49,58)
   p(side+'UpperLeg','Costura',pantslight,x+sg*25,82,0,5,47,47)
   p(side+'LowerLeg','Perneira',pantsdark,x,43,0,53,47,55)
   p(side+'LowerLeg','Vinco',pantslight,x,43,28,15,42,5,0,0,0,sg*8)
   p(side+'LowerLeg','Punho da calça',pantsdark,x,24,0,57,9,59)
   p(side+'Foot','Sola',foot,x,4,9,57,8,82)
   p(side+'Foot','Sandália',foot,x,12,8,53,17,75)
   p(side+'Foot','Dedos',skin,x,12,38,45,10,17)
   p(side+'Foot','Tira da sandália',pantsdark,x,20,19,53,8,22)
   ax=sg*81
   p(side+'UpperArm','Manga',sleeve,ax,188,0,55,46,58)
   p(side+'UpperArm','Ombro',topdark,ax,208,0,51,10,61)
   p(side+'LowerArm','Antebraço',skin if arm_skin else sleeve,ax,149,0,53,40,56)
   p(side+'LowerArm','Punho',topdark,ax,132,0,56,8,59)
   p(side+'Hand','Mão',skin,ax,116,1,48,24,50)
   p(side+'Hand','Polegar',skindark,ax-sg*23,119,8,12,15,24)
   for k,(xx,yy,zz) in {'UpperArmPivot':(ax,210,0),'ShoulderPivot':(ax,210,0),'LowerArmPivot':(ax,168,0),'HandPivot':(ax,129,0),'Hand':(ax,108,6),'UpperLegPivot':(x,106,0),'LowerLegPivot':(x,59,0),'FootPivot':(x,22,0)}.items():
    self.a[side+k]=(xx,yy,zz)

def jiraya():
 m=Model('Jiraya • Clássico');p=m.part
 m.human('d1a17a','ae7958','62694a','404b36','808466','59634b','424a35','7d8564','44362d','747c5e')
 # Colete verde oliva, robe vermelho com lapelas e gola aberta.
 p('UpperTorso','Peitoral inferior', '49513a',0,160,33,92,64,10)
 p('UpperTorso','Faixa marrom', '79543f',0,128,35,108,19,13)
 p('UpperTorso','Fivela de madeira', 'a6744b',0,128,44,24,17,5)
 for s in (-1,1):
  p('UpperTorso','Lapela interna', 'a7aa87',s*17,201,35,16,53,8,0,0,0,s*20)
  p('UpperTorso','Lapela carmesim', 'a62d2c',s*38,186,35,28,91,12,0,0,0,s*7)
  p('UpperTorso','Linha de costura', 'd15840',s*48,180,42,4,95,5,0,0,0,s*7)
  p('Cape','Painel lateral', '8d292b',s*54,151,-20,15,125,75,0,0,0,s*5)
  p('Cape','Painel posterior', '78272a',s*28,157,-39,56,135,14,0,0,0,s*7)
  p('Cape','Bainha do robe', '4d2529',s*27,91,-42,56,12,12)
  side='Right' if s<0 else 'Left'
  p(side+'UpperLeg','Saia do manto','ab352f',s*48,91,-2,23,46,62,0,0,0,s*-10)
  p(side+'LowerArm','Braçadeira protetora', '383b3d',s*81,149,1,60,27,63)
  for i in range(4):
   p(side+'LowerArm','Bandagem do bracelete', '9d9d88',s*81,136+i*7,33,49,3,6,0,0,0,s*3)
  for i in range(2):
   p(side+'Foot','Tira de couro', '936b48',s*29,23,6+i*15,55,6,9)
 # Pergaminho cilíndrico horizontal, enrolado, fitas e costura.
 p('Bag','Pergaminho', '6e6144',0,175,-62,145,51,51,2)
 p('Bag','Margem de papel', 'cfb98a',0,175,-62,124,54,54,2)
 for s in (-1,1):
  p('Bag','Tampa escura', '5b4034',s*61,175,-62,12,56,56,2)
  p('Bag','Disco exterior', 'bc946d',s*72,175,-62,4,48,48,2)
  for t in (21,35):
   p('Bag','Anel pintado','98513d',s*t,175,-62,9,57,57,2)
  p('UpperTorso','Alça do pergaminho', '514335',s*37,178,-33,11,95,8,0,0,0,-s*12)
 # Mechas brancas em 4 tons, crista em leque e longas mechas descendentes.
 hair=['a09e94','c0beb1','ddd8cb','f0e8d8']
 p('Hair','Massa da coroa','c7c2b4',0,289,-7,93,40,83)
 p('Hair','Massa posterior','a09e94',0,260,-36,86,61,24)
 for i in range(11):
  a=-1.30+2.60*i/10
  # Crista radial irregular, pontas isoladas (não uma coroa plana).
  m.lock((sin(a)*30,287,-9),(sin(a)*(83+7*(i%2)),341-20*abs(sin(a))+8*(i%3),-25-16*abs(sin(a))),26,25,hair,i)
 for s in (-1,1):
  for i in range(5):
   m.lock((s*(24+i*5),294-i*9,-18),(s*(61+i*3),252-i*13,-44-i*5),24,21,hair,i+1)
  for i in range(3):
   m.lock((s*(31+8*i),276-i*7,5),(s*(54-2*i),224-i*9,25),19,18,hair,i+2)
 for i in range(7):
  x=(i-3)*13
  m.lock((x,268,-33),(x*1.35,187+abs(i-3)*7,-67),25,26,hair,i)
 # Bandana e placa de metal com gravação geométrica.
 p('Head','Faixa da testa','843730',0,287,1,93,23,82)
 p('Head','Placa de metal escurecido','677475',0,287,45,69,19,6)
 p('Head','Luz da placa','9da9a6',0,293,49,64,5,2)
 p('Head','Insígnia','343a3c',0,287,49,7,13,2,0,0,0,15)
 for s in (-1,1):p('Head','Rebite','c5c9b7',s*28,287,49,5,5,3,1)
 return m

def sasuke():
 m=Model('Sasuke • Shippuden');p=m.part
 m.human('cda784','a88365','959da7','707987','b1b8be','31364b','22283a','4b5365','20242d','aaaeb5')
 # Kimono azulacinzentado, abertura em V, mangas largas e gola alta.
 # Triângulo de pele curto, em três degraus planos sob as lapelas.
 for y,w in [(219,43),(205,33),(191,23),(177,12)]:
  p('UpperTorso','Abertura do kimono','cda784',0,y,32.8,w,15,4.5)
 for s in (-1,1):
  p('UpperTorso','Lapela de tecido','b3b7bd',s*17.5,200,35.6,8,53,4.5,0,0,0,-s*22)
  p('UpperTorso','Sombra da lapela','747d8b',s*23,201,34.5,5,48,4.2,0,0,0,-s*22)
  p('UpperTorso','Gola levantada','a9b0ba',s*33,225,-11,17,24,45,0,s*7,0,s*11)
  p('UpperTorso','Pesponto da gola','737d8d',s*43,229,-10,3,18,42,0,s*7,0,s*11)
  p('UpperTorso','Dobra lateral','808a98',s*42,156,32.7,13,28,5,3,0,0,s*7)
  p('UpperTorso','Vinco do tecido','abb1b8',s*37,176,33.5,7,16,3,0,0,0,s*15)
  p('UpperTorso','Costura da barra','737d88',s*29,130,33,47,3,3)
  p('UpperTorso','Costura dorsal','666e7b',s*45,174,-36,3,89,3)
  side='Right' if s<0 else 'Left'
  p(side+'LowerArm','Manga ampla','a8afb8',s*83,151,0,63,45,65,0,0,0,s*5)
  p(side+'UpperArm','Dobra exterior da manga','c1c4c7',s*105,189,4,6,42,48,3,0,0,s*6)
  p(side+'LowerArm','Dobra da manga','7f8998',s*105,151,4,6,37,55,3,0,0,s*6)
  p(side+'LowerArm','Costura longitudinal','8f99a5',s*87,151,33,4,34,3,0,0,0,s*4)
  p(side+'LowerArm','Borda interna escura','555d73',s*85,130,0,61,7,61)
  p(side+'LowerArm','Bainha da manga','8e98a2',s*85,136,0,65,5,67)
  p(side+'UpperLeg','Vinco da calça','41495c',s*32,80,30,13,33,5,3,0,0,s*9)
  p(side+'LowerLeg','Perneira estreita','747b81',s*29,40,0,38,52,44)
  for k in range(3):p(side+'LowerLeg','Costura da perneira','9ba2a1',s*29,26+10*k,23,36,3,4)
 # Uchiha nas costas: impressão discreta e emblema em duas cores.
 p('UpperTorso','Insígnia Uchiha base','e4ded1',0,192,-37,3,20,20,2,0,90,0)
 p('UpperTorso','Insígnia Uchiha vermelho','a8443d',0,196.5,-39,16,9,2,0)
 p('UpperTorso','Insígnia Uchiha cabo','e4ded1',0,184,-38,4,10,3)
 # Faixa e corda roxa trançada, nós volumétricos e pontas.
 p('LowerTorso','Faixa azul-marinho','363f61',0,120,3,106,27,67)
 p('Clothing','Pano transpassado', '4b5374',-25,92,35,61,49,13,0,0,0,-15)
 p('Clothing','Ponta do pano','383f60',26,91,34,58,53,13,0,0,0,16)
 for row in range(3):
  for i in range(13):
   x=-49+i*8
   p('LowerTorso','Trança frontal', ['594777','705a8d','8b72a3'][(i+row)%3],x,123+row*7,39,11,10,10,2,0,0,30 if row%2==0 else -30)
 for i in range(7):
  x=-12+i*4
  p('LowerTorso','Nó da faixa', ['8b72a3','655181'][i%2],x,132,48,15,12,12,2,0,0,35 if i%2==0 else -35)
 for side in (-1,1):
  for i in range(6):
   p('Clothing','Ponta trançada', ['6e5791','8c70a9'][i%2],side*(11+i*1.8),117-i*8,50-i*1.2,13,10,10,2,0,0,-90-side*13)
 # Tranças laterais e posteriores preservam o perfil do cinto.
 for row in range(3):
  for side in (-1,1):
   for j in range(5):
    p('LowerTorso','Trança lateral',['5c4b7b','735d91','896fa1'][(row+j)%3],side*53,123+row*7,-25+j*15,14,9,9,2,0,90,0)
  for j in range(11):
   p('LowerTorso','Trança posterior',['56466d','6c5887','836a9a'][(row+j)%3],-48+j*9.6,123+row*7,-34,13,9,9,2,0,0,30 if row%2==0 else -30)
 # Kusanagi: bainha e corda no quadril esquerdo, cabo com losangos.
 m.line('Accessories','Bainha', '202633',(38,118,-10),(93,91,-87),15,15)
 m.line('Accessories','Faixa de bainha','5b5e70',(53,110,-33),(86,94,-79),17,16)
 m.line('Accessories','Punho da Kusanagi','373943',(38,118,-10),(17,130,12),12,11)
 p('Accessories','Tsuba','7d8290',38,118,-10,21,7,24,2,0,30,35)
 for i in range(4):
  p('Accessories','Losango do cabo','9d9ca0',21+i*4,127-i*2,8-i*4,6,6,9,0,45,0,32)
 # Fallback nativo: copa baixa e mechas facetadas escuras com direção.
 # O GLB substitui apenas este grupo quando disponível. Sem GLB, a
 # silhueta é reconhecível, com a cabeça encaixada e pontas finas.
 hair=['13151b','1a1d24','242730','30343d']
 p('Hair','Copa baixa','181b21',0,286,-4,92,30,80)
 p('Hair','Copa superior em camadas','20232a',0,301,-8,80,13,68)
 p('Hair','Nuca baixa','17191f',0,267,-36,84,52,22)
 # Nuca recortada e mechas sobrepostas encostadas nas têmporas.
 for sg in (-1,1):
  p('Hair','Têmpora assentada','1c1f25',sg*43,277,0,9,38,70,0,0,0)
  p('Hair','Têmpora afinada','17191e',sg*44,260,8,8,19,43,3,0,0,sg*4)
 for i,(x,z,dx,dy,dz,w) in enumerate([
  (-34,-13,-15,9,-24,17),(-22,-20,-14,15,-27,23),(-8,-22,-6,18,-30,22),
  (9,-22,7,17,-29,22),(23,-19,13,13,-26,21),(34,-10,15,7,-21,18),
  (-31,1,-14,12,-27,21),(-16,4,-10,21,-30,24),(1,3,3,22,-32,25),
  (18,3,11,17,-28,24),(31,5,13,11,-24,20),(-26,19,-10,10,-21,21),
  (-8,21,-7,13,-23,22),(13,20,11,13,-23,22),(27,19,10,7,-18,18)]):
  y=303-abs(x)*.10
  # As mechas principais emergem acima da capa e se estendem para trás.
  m.lock((x,y,z),(x+dx,y+dy+5,z+dz),w,20,hair,i)
 for side in (-1,1):
  # Mechas visíveis na superfície externa, sem esconder o centro da face:
  # raízes se sobrepõem à copa e à testa; as pontas descem junto às laterais.
  # Não usam pontas enterradas dentro da cabeça cúbica.
  m.line('Hair','Franja enraizada',hair[1],(side*23,300,38),(side*33,274,43),20,12)
  m.line('Hair','Franja em lâmina',hair[0],(side*31,278,43),(side*41,254,43),13,13)
  m.line('Hair','Franja ponta aguda',hair[2],(side*38,258,43),(side*45,240,41),8,10,3)
  m.line('Hair','Mecha de perfil',hair[0],(side*42,293,21),(side*48,266,24),14,18)
  m.line('Hair','Mecha de perfil fina',hair[2],(side*47,268,24),(side*45,245,28),8,13,3)
  m.line('Hair','Costeleta curta',hair[1],(side*42,289,-6),(side*47,259,-9),12,20)
  m.line('Hair','Costeleta afunilada',hair[0],(side*45,262,-9),(side*44,245,-7),8,12,3)
 for i in range(7):
  x=-36+i*12
  m.lock((x,284,-25),(x*1.1,236+4*(i%3),-41),18,19,hair,i)
 m.line('Hair','Franja assimétrica raiz',hair[2],(-11,302,39),(-24,282,45),17,10)
 m.line('Hair','Franja assimétrica longa',hair[1],(-22,285,44),(-39,264,45),13,11)
 m.line('Hair','Franja assimétrica ponta',hair[0],(-37,266,45),(-45,248,43),7,9,3)
 return m

def tobi():
 m=Model('Tobi');p=m.part
 m.human('be9571','986b4e','282c2b','1b2022','444643','303646','202735','485462','323740','303534')
 # Manto Akatsuki de gola em pé e barra aberta, recortes articulados por perna.
 p('UpperTorso','Manto frontal','343936',0,174,34,108,100,9)
 p('UpperTorso','Abertura carmesim','8a2825',0,175,40,7,96,4)
 p('UpperTorso','Costura externa','a33b32',0,175,43,2,96,2)
 p('UpperTorso','Gola traseira','552420',0,226,-31,110,33,17)
 for s in (-1,1):
  side='Right' if s<0 else 'Left'
  p('UpperTorso','Gola lateral','362c2a',s*47,225,4,19,34,69,0,0,0,s*-10)
  p('UpperTorso','Forro da gola','922d27',s*41,228,6,9,32,56,0,0,0,s*-10)
  p(side+'UpperArm','Manga larga','343a36',s*81,181,0,63,54,65)
  p(side+'LowerArm','Manga flare','2b312d',s*85,147,0,74,42,73,0,0,0,s*5)
  p(side+'LowerArm','Forro da manga','6d2827',s*87,129,2,72,9,69)
  p(side+'Hand','Luva','625c4a',s*81,115,2,51,28,51)
  p(side+'UpperLeg','Painel de manto','333934',s*32,83,9,69,51,75,0,0,0,s*-4)
  p(side+'LowerLeg','Painel de manto inferior','292f2b',s*33,42,10,72,44,76,0,0,0,s*-3)
  p(side+'LowerLeg','Bainha','1d2422',s*34,20,10,73,11,78,0,0,0,s*-3)
  p(side+'UpperLeg','Forro vermelho','732b27',s*2.5,82,10,7,50,72,0,0,0,s*-4)
  p(side+'LowerLeg','Forro vermelho','732b27',s*2.5,42,10,7,43,73,0,0,0,s*-3)
 # Nuvens: 5 lóbulos com contorno claro e preenchimento vermelho, discos elípticos +Z.
 def cloud(j,x,y,z,scale):
  for k,(dx,dy,w,h) in enumerate([(0,0,42,20),(-15,9,22,26),(0,15,25,27),(17,7,26,23),(0,-8,32,12)]):
   p(j,'Contorno da nuvem','dbd0bd',x+dx*scale,y+dy*scale,z,w*scale,h*scale,4,1)
  for k,(dx,dy,w,h) in enumerate([(0,0,39,17),(-15,9,19,23),(0,15,22,24),(17,7,23,20),(0,-8,29,9)]):
   p(j,'Nuvem Akatsuki', ['a43932','b74439','9c322e'][k%3],x+dx*scale,y+dy*scale,z+2,w*scale,h*scale,3,1)
 cloud('UpperTorso',-25,166,41,.86)
 cloud('LeftLowerLeg',34,48,50,.72)
 cloud('RightUpperLeg',-37,83,48,.81)
 # Cabelo curto arrepiado só acima da máscara, não há feições humanas.
 p('Hair','Coroa escura','1b2023',0,294,-11,86,30,75)
 for i in range(9):
  a=-1.15+2.30*i/8
  m.lock((sin(a)*33,297,-17),(sin(a)*49,323-8*abs(sin(a)),-26),20,18,['161a20','262a2e','394043','494e4d'],i)
 # Máscara oval convexa, sulcos espirais em relevo fisicamente finos.
 p('Mask','Máscara base', 'a14e1a',0,265,37,88,93,34,1)
 p('Mask','Máscara laranja', 'e28c31',0,265,47,80,87,20,1)
 p('Mask','Máscara luz superior', 'e7a447',0,281,49,72,54,16,1)
 p('Mask','Máscara luz inferior', 'ce7326',-6,245,49,65,42,15,1)
 # sulcos seguem superfície elipsoidal, rotação espiral em torno do único visor.
 cx,cy=-10,272
 for i in range(61):
  theta0=i*2*pi*2.25/61;theta1=(i+1)*2*pi*2.25/61
  def point(theta):
   rad=3+theta*2.37
   x=cx+rad*cos(theta);y=cy+rad*sin(theta)
   z=47+12*sqrt(max(.01,1-(x/44)**2-((y-265)/46.5)**2))+1.75
   return (x,y,z)
  m.line('Mask','Sulco espiral','824217',point(theta0),point(theta1),2.3,2.7)
 p('Mask','Orifício do visor','28211b',cx,cy,62,10,13,4,1)
 p('Mask','Borda visor','6c3218',cx-5,cy,61,3,9,3,1)
 return m
# Funções para a revisão 143.2: também aplicadas ao gerar a tabela Lua.
import math
def line(a,b,n,c,w=2.8,d=3.2):
 dx,dy,dz=[b[i]-a[i] for i in range(3)]
 ll=math.sqrt(dx*dx+dy*dy+dz*dz)
 rx=math.degrees(math.atan2(dz,dy));rz=math.degrees(-math.atan2(dx,math.sqrt(dy*dy+dz*dz)))
 return ['Mask',n,c,0,*[(a[i]+b[i])/2 for i in range(3)],w,ll+.35,d,rx,0,rz,0]
def facemask():
 out=[]
 # A base é uma placa contínua e sua silhueta resulta das faixas
 # horizontais. Cada célula se sobrepõe à próxima, sem esferas achatadas.
 for i in range(15):
  y=265+(i-7)*6.3
  radius=47.5*math.sqrt(max(.08,1-((y-265)/50)**2))
  out.append(['Mask','Carcaça contínua','98501f',0,0,y,42,2*radius+1.8,7.3,16,0,0,0,0])
  # Cinco faixas convexas no plano frontal. A superfície permanece
  # sólida mesmo se a iluminação do Studio estiver em qualidade mínima.
  for j in range(7):
   f=(j-3)/3.5
   x=f*radius
   depth=54+8*math.sqrt(max(.02,1-(x/48)**2-((y-265)/52)**2))
   col=['ba6423','d27b2c','df8c35','e09238','e29a41','d98a35','ba6423'][j]
   if i==0 or i==14: col='b36a27'
   out.append(['Mask','Painel esculpido',col,0,x,y,depth-6.4,2*radius/7+1.1,7.0,13.5,0,0,0,0])
 # Sulco baixo no material; largura ≥.026 stud, bem visível,
 # espiral no meio das placas. Coordenadas correspondem à placa frontal.
 cx,cy=-9,271
 def point(t):
  r=3.3+t*2.33
  x=cx+r*math.cos(t);y=cy+r*math.sin(t)
  z=54+8*math.sqrt(max(.02,1-(x/48)**2-((y-265)/52)**2))+1.45
  return (x,y,z)
 for j in range(69):
  a=j*2*math.pi*2.3/69;b=(j+1)*2*math.pi*2.3/69
  out.append(line(point(a),point(b),'Sulco espiral robusto','753b19',3.15,3.5))
 # Orifício circular sólido e pequeno: Cylinder X apontado em Z;
 # dimensões Y e Z iguais garantem contorno circular real.
 out.append(['Mask','Orifício do visor','252020',2,cx,cy,65,5,10.5,10.5,0,90,0,0])
 return out
def cylinder(row):
 j,n,c,_,x,y,z,w,h,d,*_=row
 # Os lobos ficam sobrepostos e inteiramente sólidos. O cilindro
 # não usa a dimensão fina em Y/Z e mantém a silhueta frontal.
 dia=min(w,h)
 return [[j,n,c,2,x,y,z,d,dia,dia,0,90,0,0]] if w/h<1.45 else [
  [j,n,c,0,x,y,z,w-dia,dia,d,0,0,0,0],
  [j,n,c,2,x-(w-dia)/2,y,z,d,dia,dia,0,90,0,0],
  [j,n,c,2,x+(w-dia)/2,y,z,d,dia,dia,0,90,0,0]]

def revisao1432(key, rows):
 out=[];done=False
 for raw in rows:
  r=[round(x,3) if isinstance(x,(int,float)) else x for x in raw]
  if key=='Tobi':
   if r[0] in ('Head','Neck') and r[1] in ('Head','Sombra da nuca','Orelha','Pescoço'):
    r[2]='292724' if r[1]=='Head' else '202225'
   if r[1] in ('Contorno da nuvem','Nuvem Akatsuki'):
    out.extend(cylinder(r));continue
   if r[0]=='Mask':
    if not done:
     out.extend(facemask());done=True
    continue
  out.append(r)
 return out

def emit():
 import json
 def q(a):
  if isinstance(a,str):return json.dumps(a,ensure_ascii=False)
  return str(round(a,3))
 out=['--!strict','-- Esculturas facetadas originais v143. Gerado por Originais3D/modelos_rock143.py.','return {']
 for key,model in [('JirayaClassico',jiraya()),('SasukeShippuden',sasuke()),('Tobi',tobi())]:
  out.append(key+'={nome='+q(model.name)+',p={')
  out.extend('{'+','.join(map(q,row))+'},' for row in revisao1432(key,model.p))
  out.append('},a={')
  out.extend(k+'={'+','.join(map(q,v))+'},' for k,v in model.a.items())
  out.append('}},')
 out.append('}')
 return '\n'.join(out)+'\n'
if __name__=='__main__':
 target=Path(__file__).resolve().parents[1]/'Fonte'/'ModelosRock143.luau'
 target.write_text(emit(),encoding='utf8')
