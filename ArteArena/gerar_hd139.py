"""Texturas HD do desenho original: rasteriza os PNGs vetoriais existentes.
Não altera SVG, PNG, paleta artística, composição, nem imagens legadas.
"""
from pathlib import Path
from PIL import Image

root=Path(__file__).resolve().parent
alphabet=''.join(chr(i) for i in range(33,127) if chr(i) not in '"\\[]')
groups=(
    ('ArteDadosHD1139',('Letreiro','Dunas','Pradaria')),
    ('ArteDadosHD2139',('Inferno','Noite_Escura','Bosque')),
    ('ArteDadosHD3139',('Geleira','Ceu','Rochoso')),
)
def encode(name):
    target=(960,253) if name=='Letreiro' else (720,300)
    rgba=Image.open(root/(name+'.png')).convert('RGBA').resize(target,Image.Resampling.LANCZOS)
    # The landscape art is fully opaque. Median cut preserves its original
    # palette/gradient proportions better than octree RGBA quantization.
    if rgba.getextrema()[3]==(255,255):
        pal=rgba.convert('RGB').quantize(colors=len(alphabet),method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
        binary=pal.getpalette()
        colors=''.join(bytes(binary[i:i+3]+[255]).hex() for i in range(0,len(binary),3))
    else:
        pal=rgba.quantize(colors=len(alphabet),method=Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE)
        colors=bytes(pal.getpalette('RGBA')[:4*len(alphabet)]).hex()
    raw=pal.tobytes();runs=[];i=0
    while i<len(raw):
        j=i+1
        while j<len(raw) and raw[i]==raw[j] and j-i<len(alphabet):j+=1
        runs.append(alphabet[raw[i]]+alphabet[j-i-1]);i=j
    return f'{{w={target[0]},h={target[1]},colors="{colors}",runs="{"".join(runs)}"}}'
for module,names in groups:
    out=['--!strict','-- Gerado por ArteArena/gerar_hd139.py; desenho original preservado.','return {']
    out.extend(f' {name}={encode(name)},' for name in names)
    out.append('} :: {[string]:{w:number,h:number,colors:string,runs:string}}')
    code='\n'.join(out)+'\n'
    assert len(code)<196000,(module,len(code))
    (root.parent/'Fonte'/(module+'.luau')).write_text(code)
    print(module,len(code),'bytes')
