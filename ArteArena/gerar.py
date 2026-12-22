"""Geometria original em camadas. Python 3 + CairoSVG + Pillow. Não publica imagens."""
import io, math, random, re
from pathlib import Path
import cairosvg
from PIL import Image
d=Path(__file__).parent
palette=re.findall(r"\('([A-Za-z_]+)','(#[a-f0-9]+)','(#[a-f0-9]+)','(#[a-f0-9]+)','(#[a-f0-9]+)'\)",(d.parent/'ArteV08/gerar_arte.py').read_text())
assert len(palette)==8
def save(name,w,h,body,scale=1):
 s=f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">\n{body}\n</svg>'
 (d/f'{name}.svg').write_text(s)
 raw=cairosvg.svg2png(bytestring=s.encode(),output_width=int(w*scale),output_height=int(h*scale))
 (d/f'{name}.png').write_bytes(raw)
 return Image.open(io.BytesIO(raw)).convert('RGBA')
def path(data,c,more=''):return f'<path d="{data}" fill="{c}" {more}/>\n'
def rect(x,y,w,h,c,more=''):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}" {more}/>\n'
def oval(x,y,w,h,c,more=''):return f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" fill="{c}" {more}/>\n'
def grad(name,a,b):return f'<linearGradient id="{name}" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>\n'
# Letras em unidades de 60 × 84. Furos e cortes pertencem aos glifos.
letters={
 'A':'M0 84L16 0H44L51 37L35 44L30 17L24 51H53L60 84H41L38 68H21L18 84Z',
 'N':'M0 84V0H19L42 46V0H60V84H42L18 38V84Z',
 'I':'M0 0H22V84H0Z',
 'M':'M0 84V0H22L36 39L49 0H72V84H54V34L41 72H30L18 34V84Z',
 'E':'M0 0H57L54 17H20V33H48V50H20V66H57L54 84H0Z',
 'C':'M13 0H49L60 11V29H40V18H20V66H40V55H60V73L49 84H12L0 72V12Z',
 'R':'M0 0H49L60 11V42L49 53L63 84H41L30 56H20V84H0ZM20 17V39H40V17Z',
 'D':'M0 0H45L60 15V69L45 84H0ZM20 18V66H39V18Z',
 'W':'M0 0H20L26 48L36 0H53L59 31L43 38L44 32L34 84H12ZM46 43L62 36L65 48L71 0H91L79 84H55Z',
 'S':'M13 0H49L60 11V26H40V17H20V30L60 45V72L48 84H11L0 73V57H20V67H40V56L0 40V12Z'}
def line(word,y,k,space):
 widths=[{'M':72,'I':22,'W':91,' ':21,'R':63}.get(c,60) for c in word]
 x=(720-k*(sum(widths)+space*(len(word)-1)))/2+6
 out=f'<g transform="translate({x:.2f} {y}) scale({k}) skewX(-9)">'
 for ch,width in zip(word,widths):
  if ch!=' ':out+=f'<path transform="translate(0)" d="{letters[ch]}"/>'
  out+=f'<g transform="translate({width+space})">'
 return out+'</g>'*(len(word)+1)
glyphs=line('ANIME',10,.55,29)+line('CARD WARS',70,1.17,5)
logo=f'<g fill-rule="evenodd"><title>ANIME CARD WARS</title><g transform="translate(3 9)" fill="#05122c" stroke="#05122c" stroke-width="7">{glyphs}</g><g fill="#fff5d9">{glyphs}</g></g>'
brand=save('Letreiro',720,190,logo,2)
mana=grad('s','#254072','#071632')+oval(118,143,84,87,'url(#s)')
mana+=path('M164 10Q151 43 182 75C213 106 226 173 173 212C127 246 61 227 39 187Q86 234 146 201C184 179 192 126 148 95L114 74Q124 37 164 10Z','#1199e8','stroke="#86f6ff" stroke-width="7"')
mana+=path('M163 17Q118 94 174 120L143 87L119 76Z','#5feeff')+path('M180 196L200 123L191 93Q228 163 180 196Z','#63ecff')
mana+=path('M200 178Q177 239 99 232C-5 219 9 107 67 73L131 26Q129 52 81 102C36 149 83 243 200 178Z','#1973c8','stroke="#86f6ff" stroke-width="7"')
mana+=path('M32 167L49 95L120 40L67 105Z','#41eaff')+path('M50 107L66 84L104 58L75 92Z','#fffef2')+path('M137 54L154 28L146 55L149 72Z','#ffffff')
orb=save('Mana',240,248,mana,3)
def bevel(x,y,w,h,b,c,extra=''):
 return path(f'M{x+b} {y}H{x+w-b}l{b} {b}V{y+h-b}l-{b} {b}H{x+b}l-{b} -{b}V{y+b}Z',c,extra)
back=grad('b','#20418e','#0a2057')+bevel(0,0,500,700,33,'#051635')+bevel(6,6,488,688,30,'#62b3ef')+bevel(11,11,478,678,28,'url(#b)')+bevel(24,24,452,652,21,'none','stroke="#457cc3" stroke-width="3"')
for i in range(12):
 back+=path(f'M30 {125+i*45}l433 -60l-35 9Z','#619ffa','opacity=".17"')
back+='<g transform="translate(27 289) scale(.62)">'+logo+'</g>'
blue=save('Verso',500,700,back,2)
def group(x,y,k,s):return f'<g transform="translate({x} {y}) scale({k})">{s}</g>\n'
def tree(x,y,k,base,shade,light):
 a=path('M-18 0L-7 -38L-11 -96L-58 -137L-42 -131L-9 -109L6 -166L8 -96L43 -116L9 -81L12 -19L25 0Z',shade)
 for i,j,w in [(-65,-148,53),(48,-148,60),(-12,-169,76),(-5,-133,49)]:
  a+=oval(i,j,w,w*.5,shade)+oval(i-5,j-11,w-4,w*.44,base)+oval(i-15,j-21,w*.62,w*.23,light)
 return group(x,y,k,a)
def rock(x,y,k,base,shadow,tip):
 return group(x,y,k,path('M-45 0L-33 -169L-13 -192L19 -197L36 -161L49 0Z',base)+path('M-33 -169L-6 -163L19 -197L-13 -192Z',tip)+path('M-6 -163L19 -197L36 -161L49 0H-14Z',shadow)+path('M-33 -169L-24 -153L-37 -51Z',tip))
def cloud(x,y,k,hi,lo):
 a=''
 for t,c in [(10,lo),(0,hi)]:
  for i,j,w in [(0,0,112),(-61,-14,38),(44,-22,42),(-2,-34,46)]:
   a+=oval(i,j+t,w,w*(.28 if not j else .9),c)
 return group(x,y,k,a)
def lamp(x,y,k):
 return group(x,y,k,oval(0,-30,54,51,'#ffd880','opacity=".14"')+rect(-7,-60,14,67,'#212339')+rect(-17,-44,34,29,'#ff9e3b')+rect(-11,-40,22,22,'#fff4b2')+path('M-32 -44L0 -66L32 -44Z M-22 -15H22L15 -8H-15Z','#272535'))
def world(i):
 name,b,s,l,e=palette[i]
 rng=random.Random(516+i)
 sky,haze,sun,far,near=[('#2863a1','#ffd790','#fff0b4','#db8a56','#a95345'),('#4190a0','#ffe69c','#fff4b7','#b3b65c','#58915b'),('#441836','#fb5935','#ffbc46','#8e2a32','#502336'),('#10173e','#6964ac','#e3faff','#454080','#24265d'),('#143d42','#b1d66f','#fcffbc','#46805a','#205340'),('#337acf','#baf7fc','#edfcfe','#7ac2eb','#3b84b6'),('#3867d6','#94e6f6','#fff0ce','#77b6eb','#5a96d8'),('#302c54','#f5ad77','#ffde90','#965975','#503858')][i]
 a=grad('sky',sky,haze)+rect(0,0,720,190,'url(#sky)')+rect(0,184,720,116,b)
 cx=240 if i in (0,1,4,5,7) else 448
 for r,opacity in [(93,.08),(72,.13),(52,1)]:a+=oval(cx,95,r,r,sun,f'opacity="{opacity}"')
 for _ in range(20):
  x=rng.randint(0,720);y=rng.randint(18,158);w=rng.randint(12,126)
  a+=path(f'M{x} {y}l{w} -3l-{w*.52} 4Z',sun,'opacity=".42"')
 for y,col in [(134,far),(162,near)]:
  pts=[(x,rng.randint(y-34,y+33)) for x in range(0,760,40)]
  if i==5:pts=[(x,rng.randint(y-88,y+23)) for x in range(0,800,72)]
  a+=path('M0 210' + ''.join(f'L{x} {v}' for x,v in pts)+'V212Z',col)
  if i==5:
   for n,(x,v) in enumerate(pts[:-1]):
    if v<pts[n+1][1]:a+=path(f'M{x} {v}l72 {pts[n+1][1]-v}l-45 -11l-14 5Z','#eeffff')
 if i==0:
  a+=path('M0 186Q155 182 330 113Q521 197 720 146V300H0Z','#ffdd85')+path('M330 113Q366 182 180 230H720V146Q516 195 330 113Z','#ce6940')
  a+=path('M0 231Q206 223 470 156Q570 202 720 201V300H0Z','#ffba57')+path('M470 156Q423 211 205 278L720 300V193Z','#aa4942')
  a+=path('M0 292Q482 230 720 182V300H0Z','#522942')
  for x,y,k in [(126,221,.45),(628,220,.53),(523,241,1.15)]:
   c='M0 0V-135M0 -64Q-37 -61 -37 -83V-101M0 -47Q35 -46 35 -65V-92'
   a+=group(x,y,k,path(c,'none','stroke="#113d44" stroke-width="23" stroke-linecap="round"')+path(c,'none','stroke="#397665" stroke-width="11" stroke-linecap="round"')+oval(-7,-135,7,6,'#ff6941'))
 elif i==1:
  a+=path('M0 179Q150 142 350 188T720 172V300H0Z','#e9db68')+path('M0 219Q440 148 720 181V300H0Z','#9dbc47')+path('M0 256Q307 200 720 222V300H0Z','#287051')
  a+=oval(550,213,128,10,'#4e813e')+tree(493,211,.94,'#376c32','#1b4437','#afd743')
  for _ in range(140):
   x,y=rng.randint(0,720),rng.randint(214,310)
   a+=path(f'M{x} {y}l8 -13l-4 16Z',rng.choice([l,'#fbd94b','#145843']))
   if x%3==0:a+=oval(x+6,y-13,4,3,'#fff0be')
 elif i==2:
  a+=path('M0 169H720V300H0Z','#f44721')+path('M0 195L487 178L211 222L644 209L367 300H0Z','#ffb927')
  for x,y,k in [(60,181,.71),(105,189,.57),(632,190,.80),(680,202,1),(575,188,.49),(192,173,.44)]:a+=rock(x,y,k,'#752637','#31172b','#ff6138')
  for x,y,w in [(5,203,168),(340,193,84),(600,205,152),(183,239,94),(560,273,158),(290,304,100),(8,281,118)]:
   a+=path(f'M{x-w} {y}l{w} -18l{w} 15l-20 42h-{w*1.9}Z','#29172c')+path(f'M{x-w} {y}l{w} -18l{w} 15l-{w} 17Z','#653048')+path(f'M{x} {y+14}l{w} -17l-5 7Z','#fd7045')
  for _ in range(95):a+=oval(rng.randrange(720),rng.randrange(225),rng.choice([1,2,3]),2,'#ffe384')
 elif i==3:
  a+=grad('lake','#687ede','#16173d')+rect(0,169,720,131,'url(#lake)')
  for _ in range(65):
   y=rng.randrange(170,300);x=cx+rng.randint(-1,1)*(y-140)*.36
   a+=oval(x,y,rng.randrange(5,61),1.4,'#7ffcf5','opacity=".64"')
  a+=path('M0 166Q164 231 354 273L720 227V300H0Z','#141e42')+tree(110,209,1.14,'#272956','#110f36','#44408d')
  for x,y,k in [(212,241,.66),(130,266,1.35),(287,250,.48),(620,245,1),(559,262,.67)]:
   a+=group(x,y,k,oval(0,-62,64,60,'#559eff','opacity=".14"')+path('M-13 0L-4 -55H9L13 0Z','#caacff')+path('M-43 -50Q-8 -118 43 -50Q0 -27 -43 -50Z','#626bfd')+oval(0,-51,43,9,'#73fff6')+oval(-13,-67,8,5,'#92ffef'))
  for _ in range(75):a+=oval(rng.randrange(720),rng.randrange(185),1.4,1.5,'#a1fcff')
 elif i==4:
  a+=rect(0,187,720,113,'#5f9944')
  for x in [92,173,273,345,481,573,633,678]:
   a+=tree(x,rng.randrange(193,238),rng.choice([1.12,1.22,1.4]),'#184f37','#143937','#3b7836')
  for x in [0,112,416,520,714]:a+=tree(x,273,1.73,'#103c36','#102b36','#498433')
  for x in [136,248,498,528]:a+=path(f'M{x} 0h36l-204 260h-98Z','#fcff99','opacity=".22"')
  for _ in range(40):
   x=rng.randrange(720);y=rng.randrange(229,327)
   a+=oval(x,y,61,26,'#163f38')+oval(x-8,y-17,42,12,'#619d34')
  for _ in range(48):a+=oval(rng.randrange(720),rng.randrange(240),2,2,'#f8ff93')
 elif i==5:
  a+=path('M0 207L215 178L465 194L720 167V300H0Z','#f1ffff')+path('M0 231L220 196L580 216L720 178V300H0Z','#90dff8')+path('M282 300L391 230L337 210L500 199L363 211L409 231L367 259L551 253L361 266L334 300Z','#287dae')
  for x,y,k,ang in [(131,218,.59,-22),(591,225,.75,25),(537,213,1.06,8),(506,222,.7,-21),(547,238,.48,39)]:
   a+=group(x,y,k,f'<g transform="rotate({ang})">'+path('M-29 0L-34 -116L0 -177L29 -130L31 0Z','#0972cb')+path('M-34 -116L0 -177L-5 -108L0 0L-29 0Z','#58f6ff')+path('M0 -177L29 -130L-5 -108Z','#f4ffff')+path('M-5 -108L29 -130L0 0Z','#1baced')+'</g>')
 elif i==6:
  a+=rect(0,129,720,171,'#7ec5f6')
  for x,y,k in [(194,128,.44),(647,85,.76),(74,220,1.11),(321,251,1.65),(665,272,1.99)]:
   a+=cloud(x,y,k,'#fffbef','#a3beeb')
  for x,y,k in [(190,169,.68),(491,132,1.13),(365,102,.39)]:
   a+=group(x,y,k,path('M-79 0L0 78L78 0Z','#35547c')+path('M-79 0L0 78L-16 6Z','#61849d')+oval(0,0,80,18,'#78be7f')+tree(21,-6,.36,'#219b77','#245962','#ace87e')+cloud(3,26,.77,'#fffffc','#b9d9fa'))
 else:
  a+=rect(0,195,720,105,'#433450')
  for x,y,k in [(107,214,.84),(380,216,.55),(565,200,.94),(484,209,.7),(680,240,1.16),(4,227,1.27)]:a+=rock(x,y,k,'#735670','#302b49','#fbb879')
  a+=path('M215 300L338 198H410L488 300Z','#b87f76')
  for x,y,k in [(303,223,.47),(440,225,.49),(522,252,1.24),(143,264,1.49),(633,272,1.82)]:a+=lamp(x,y,k)
 return save(name,720,300,a,2)
images={name:world(i) for i,(name,*_) in enumerate(palette)}
images.update(Mana=orb,Verso=blue,Letreiro=brand)
# Paleta por arquivo, sequências de até 90 pixels. Uma chave de um byte por cor.
alphabet=''.join(chr(i) for i in range(33,127) if chr(i) not in '"\\[]')
def encode(im,size):
 small=im.resize(size,Image.Resampling.LANCZOS)
 pal=small.quantize(colors=len(alphabet),method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE)
 palette_bytes=pal.getpalette('RGBA')
 colors=bytes(palette_bytes[:4*len(alphabet)]).hex()
 pixels=pal.tobytes()
 runs=[];i=0
 while i<len(pixels):
  j=i+1
  while j<len(pixels) and pixels[i]==pixels[j] and j-i<len(alphabet):j+=1
  runs.append(alphabet[pixels[i]]+alphabet[j-i-1]);i=j
 return f'{{w={size[0]},h={size[1]},colors="{colors}",runs="{"".join(runs)}"}}'
out=['--!strict','-- Dados gerados por ArteArena/gerar.py.','local A={}',f'A.keys="{alphabet}"','A.images={']
for name,im in images.items():
 size={'Mana':(96,100),'Verso':(200,280),'Letreiro':(360,95)}.get(name,(288,120))
 out.append(f' {name}={encode(im,size)},')
out+=['} :: {[string]:{w:number,h:number,colors:string,runs:string}}','return A']
(d.parent/'Fonte/ArteDados.luau').write_text('\n'.join(out)+'\n')
sheet=Image.new('RGB',(1440,920),'#0b1732')
sheet.paste(blue.resize((200,280)),(29,20),blue.resize((200,280)))
sheet.paste(orb.resize((240,248)),(1120,30),orb.resize((240,248)))
sheet.paste(brand.resize((720,190)),(343,56),brand.resize((720,190)))
for i,im in enumerate(list(images.values())[:8]):sheet.paste(im.resize((360,150)),((i%4)*360,320+(i//4)*150))
sheet.crop((0,0,1440,620)).save(d/'Prancha.png')
