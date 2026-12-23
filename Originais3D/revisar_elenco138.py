"""Prancha externa de poses reais dos módulos v138; sem VFX ou câmera do jogo."""
from pathlib import Path
import numpy as np
import render
from exportar import record
from PIL import Image,ImageDraw,ImageFont
import acabamento136 as h136
import materiais137 as h137
D=Path(__file__).resolve().parent/'Previas'
data=record()
namekey={name:key for key,name in render.entries}
render.load=lambda name:data[namekey[name]]
old_hair=render.hair
render.hair=lambda key:h137.hair(key)[0] if key in ('NarutoBase','NarutoKurama1','NarutoBaryon') else h136.sculpt(key) if key in h136.HAIR_KEYS else old_hair(key)
old_make=render.make
render.make=lambda name,frame,extras=True:old_make(name,frame,False)
names=[v for v in render.entries if v[0] not in ('NarutoBase','NarutoSage','GaaraShippuden')]
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',20)
title=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',28)
for part in range(3):
 b=Image.new('RGBA',(1152,1265),(17,29,44));d=ImageDraw.Draw(b)
 d.text((22,20),f"ANIME CARD WARS • V138 • POSES {part+1}/3",font=title,fill=(240,247,255))
 for i,(key,name) in enumerate(names[part*4:part*4+4]):
  y=70+i*299
  d.text((22,y),name,font=title,fill=(247,202,117))
  obj=data[key]
  times=[obj['impact']*.22,obj['impact']*.68,obj['impact'],obj['impact']+(obj['duration']-obj['impact'])*.55]
  frames=obj['frames']
  for j,t in enumerate(times):
   visible=[k for k in range(62,len(frames)) if frames[k][3]<.62]
   index=min(visible or range(62,len(frames)),key=lambda k:abs(frames[k][0]-t))
   x=20+j*282
   d.rounded_rectangle((x,y+36,x+270,y+258),radius=12,fill=(26,46,67,255))
   im=render.render(name,266,220,index,37 if j in (1,3) else 12,'action')
   b.alpha_composite(im,(x+2,y+37))
   d.text((x+8,y+263),f"{frames[index][0]:.2f}s • "+["preparo","execução","contato","retorno"][j],font=font,fill=(188,213,230))
 b.convert('RGB').save(D/f'Elenco-v138-{part+1}.jpg',quality=93)
 print(f"Elenco v138 prancha {part+1}",flush=True)
