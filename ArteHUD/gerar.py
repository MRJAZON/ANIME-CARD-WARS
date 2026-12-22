"""Vetores originais do HUD. Exporta SVG, PNG e paletas para a árvore cliente."""
import math,io
from pathlib import Path
import cairosvg
from PIL import Image
d=Path(__file__).resolve().parent
images={}
ink='#041129'
g='#f4c65d'
c='#51e5ff'
i='#eaf8ff'
b='#126bc4'
def path(commands,fill,stroke=None,w=3):
 return f'<path d="{commands}" fill="{fill}" stroke="{stroke or "none"}" stroke-width="{w}" stroke-linejoin="round"/>'
def grad(name,colors):
 return f'<linearGradient id="{name}" x2="0" y2="1">'+''.join(f'<stop offset="{n/(len(colors)-1)}" stop-color="{v}"/>' for n,v in enumerate(colors))+'</linearGradient>'
def save(name,w,h,content):
 svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{content}</svg>'
 (d/(name+'.svg')).write_text(svg)
 raw=cairosvg.svg2png(bytestring=svg.encode(),output_width=w*3,output_height=h*3)
 (d/(name+'.png')).write_bytes(raw)
 images[name]=Image.open(io.BytesIO(raw)).convert('RGBA')
def shape(m,r):
 return f'M{m+r} {m}H{96-m-r}L{96-m} {m+r}V{96-m-r}L{96-m-r} {96-m}H{m+r}L{m} {96-m-r}V{m+r}Z'
def plate(name,frost,metal,main,accent,panel=False,rich=False):
 # As arestas retas ficam no miolo de 12 pixels. Os demais pixels pertencem aos cantos.
 s=grad('metal',[frost,metal,accent,metal])+grad('body',main)
 s+=path(shape(1,17),ink)+path(shape(3,16),'url(#metal)')+path(shape(6,14),ink)
 s+=path(shape(8,13),'url(#body)',frost,1.5)
 for mirror in ['', 'translate(96 0) scale(-1 1)']:
  s+=f'<g transform="{mirror}">'
  s+=path('M3 19L19 3H42L28 6H20L6 20L3 37Z',frost)
  s+=path('M8 21L21 8H40L27 11H22L11 22L9 42Z',accent)
  s+=path('M3 77L19 93H40L29 90H20L6 76Z',accent)
  s+=path('M8 75L21 88H42L26 84H22L11 74L8 54Z',metal)
  if panel:
   s+=path('M2 35L2 18L18 2H35L21 7L7 21Z',g,ink,1)
   s+=path('M3 19L19 3H27L17 7L4 24Z','#fff0ad')
   s+=path('M2 66L8 78L23 90L31 94H17L2 79Z','#c27f27',ink,1)
   s+=path('M4 72L9 80L24 92L16 90L4 79Z',g)
  if rich:
   s+=path('M11 27L16 16L28 11L23 23Z',c,ink,2)+path('M13 24L17 17L24 13L21 20Z',i)
   s+=path('M13 26L21 20L25 14L22 22Z',b)
  s+='</g>'
 save(name,96,96,s)
plate('Painel',c,'#196bc0',['#154082','#0b2447','#07162e','#091c38'],'#317ab9',True)
plate('Botao','#89efff','#1061a9',['#1878ce','#14529c','#123e78','#092655'],'#199bff')
plate('Primario','#fff4bc','#9b621e',['#ffe488','#f4c65d','#efa336','#cb731e'],'#ffca4f')
plate('Inativo','#9caec3','#30425b',['#3a516a','#233753','#192e49'],'#405c78')
plate('Tipo1','#b7d5ed','#3a567c',['#274766','#0b2447','#07162e'],'#6588a4')
plate('Tipo2',c,'#126bc4',['#0866ac','#0b2447','#07162e'],'#199bff')
plate('Tipo3',c,b,['#135398','#0b2447','#07162e'],'#199bff',True,True)
plate('Tipo4','#ffe699','#bc7416',['#273e78','#10264c','#07162e'],g,True,True)
def icon(name,base,shadow,shine,color=c,dark=b):
 save(name,48,48,path(base,color,ink,4)+path(shadow,dark)+path(shine,i))
icon('Espada','M42 5L39 19L21 34L24 40L20 43L13 36L7 43L4 40L11 33L5 27L9 23L15 26L30 8Z','M14 31L39 9L37 18L19 33L21 39Z','M16 27L31 10L38 8L22 25Z','#ffe69a','#c58429')
icon('Escudo','M24 3L43 10L41 27Q39 36 24 45Q9 36 7 27L5 10Z','M24 7L40 12L38 26Q35 35 24 41Z','M10 13L22 8L20 13L14 16L12 25Z')
icon('Cura','M17 4H31V17H44V31H31V44H17V31H4V17H17Z','M8 25H25V9H29V19H41V29H29V41H19V28H8Z','M19 6H26L22 9V22L7 23V19H19Z','#39e6a0','#098461')
icon('Tempo','M8 4H40V10H36Q38 18 29 24Q38 30 36 38H40V44H8V38H12Q10 30 19 24Q10 18 12 10H8Z','M16 12H33L32 16L24 23L16 16ZM16 37L24 29L33 37Z','M11 6H35L27 9H11Z',g,'#9b621e')
icon('Fechar','M10 4L24 17L38 4L44 10L31 24L44 38L38 44L24 31L10 44L4 38L17 24L4 10Z','M8 38L38 8L41 11L28 24L41 38L38 41L24 28L11 41Z','M8 10L11 7L22 19L19 21Z',i,'#7ba9dc')
icon('Voltar','M4 24L24 4V15H44V33H24V44Z','M8 24H40V30H21V38Z','M11 20L21 10V16Z')
icon('Pronto','M3 24L11 16L20 25L37 6L45 14L20 43Z','M7 24L20 33L41 12L42 14L20 40Z','M8 21L11 19L18 26Z','#39e6a0','#109777')
icon('Mira','M20 3H28V8Q38 10 40 20H45V28H40Q38 38 28 40V45H20V40Q10 38 8 28H3V20H8Q10 10 20 8Z','M24 14L34 24L24 34L14 24Z','M10 21L14 14L21 11L16 17ZM21 24L24 21L27 24L24 27Z',g,'#98601b')
icon('Raio','M23 3H40L29 19H43L10 45L18 28H6Z','M10 26L34 8L25 22H36L16 39L23 26Z','M24 6H33L18 17Z')
icon('DunasI','M3 38L13 20L22 27L35 9L45 38Z','M12 34L35 13L41 35Z','M25 26L35 13L32 21Z',g,'#a65327')
icon('PradariaI','M5 7Q25 10 25 25Q28 10 44 6Q43 27 28 33L28 43H20V33Q6 30 5 7Z','M26 32L40 13L35 25L26 36L25 41L22 41L22 30L10 16Z','M9 11L19 17L21 23Z','#beed6e','#389364')
icon('InfernoI','M25 3Q44 24 40 33Q26 55 9 35Q4 28 12 15L17 22Z','M11 26Q18 41 38 29Q29 48 15 38Z','M22 24L25 11L30 18Z','#ffac4a','#ec3b27')
icon('NoiteI','M28 4Q16 25 44 30Q29 52 10 36Q-5 12 28 4Z','M7 25Q18 40 40 31Q19 54 7 25Z','M10 19L17 11L22 9Z','#f3edfc','#8a71d4')
icon('BosqueI','M24 3L40 22H34L45 36H29V44H19V36H3L14 22H8Z','M24 8L36 21H30L40 34H25Z','M14 19L22 9L20 16Z','#39e6a0','#168465')
icon('GeleiraI','M24 3L42 21L24 45L6 21Z','M24 7L38 21L24 40L17 22Z','M11 21L21 10L16 21Z')
icon('CeuI','M8 37Q-2 26 11 19Q13 3 28 9Q37 10 37 20Q50 23 41 37Z','M6 28L27 33L42 26L39 35H10Z','M14 20L17 13L25 11L19 17Z','#d3f8ff','#368ddd')
icon('RochaI','M4 40L11 13L25 4L37 10L44 40Z','M25 7L35 12L41 38H21Z','M12 16L23 9L17 19Z',g,'#8f4b2b')
# Mesmo codec de ArteArena. A tabela fica em um segundo ModuleScript para respeitar o limite do Studio.
alphabet=''.join(chr(n) for n in range(33,127) if chr(n) not in '"\\[]')
def encode(im):
 pal=im.resize((im.width//3,im.height//3),Image.Resampling.LANCZOS).quantize(colors=len(alphabet),method=Image.Quantize.FASTOCTREE)
 colors=bytes(pal.getpalette('RGBA')[:4*len(alphabet)]).hex()
 pixels=pal.tobytes();runs=[];at=0
 while at<len(pixels):
  end=at+1
  while end<len(pixels) and pixels[at]==pixels[end] and end-at<len(alphabet):end+=1
  runs.append(alphabet[pixels[at]]+alphabet[end-at-1]);at=end
 return f'{{w={pal.width},h={pal.height},colors="{colors}",runs="{"".join(runs)}"}}'
lines=['--!strict','-- Gerado em ArteHUD/gerar.py','return {']
lines.extend(' '+k+'='+encode(v)+',' for k,v in images.items())
lines.append('} :: {[string]:{w:number,h:number,colors:string,runs:string}}')
(d.parent/'Fonte'/'Simbolos.luau').write_text('\n'.join(lines)+'\n')
