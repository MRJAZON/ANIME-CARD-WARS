"""Testa a entrada ArteHUD.draw via Lune e compara arte legada/HD/nativa.
A composição final é aproximada por Python; render real ainda requer Studio.
"""
import json,math,re
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from offline import ROOT,run_luau

prefix='''
local rb=require("@lune/roblox")
local Instance,Enum,Vector2,Color3=rb.Instance,rb.Enum,rb.Vector2,rb.Color3
local UDim2,ColorSequence,ColorSequenceKeypoint=rb.UDim2,rb.ColorSequence,rb.ColorSequenceKeypoint
local NumberSequence,NumberSequenceKeypoint=rb.NumberSequence,rb.NumberSequenceKeypoint
local game={GetService=function(_,name) if name=="UserInputService" then return {TouchEnabled=false} end return Instance.new("Folder") end}
'''
names=("Letreiro","Dunas","Pradaria","Inferno","Noite_Escura","Bosque","Geleira","Ceu","Rochoso")
mock='''
local M={mode="blocked",calls=0,writes=0,bytes=0}
function M:CreateEditableImage(options)
 self.calls+=1
 local size=options.Size
 if self.mode=="blocked" or (self.mode=="budget" and size.X>360) then error("fake client image budget/permissions") end
 local image={width=size.X,height=size.Y}
 function image:WritePixelsBuffer(_,s,pixels)
  assert(s.X==self.width and s.Y==self.height and buffer.len(pixels)==s.X*s.Y*4)
  M.writes+=1;M.bytes+=buffer.len(pixels)
 end
 function image:Destroy() end
 return image
end
return M
'''
def simulate(mode,touch=False,preview=False):
    def prepare(name,src):
        if name=="ArteHUD":
            src=src.replace('local service=game:GetService("AssetService")','local service=require("./TestAssets")')
            src=src.replace('local touch=game:GetService("UserInputService").TouchEnabled','local touch='+str(touch).lower())
            # EditableImage/Content are engine objects unavailable in Lune.
            # All decode/allocation/caching calls and UI geometry remain real.
            src=src.replace('im.ImageContent=Content.fromObject(image);im.Parent=f','im:SetAttribute("TextureWidth",image.width);im:SetAttribute("TextureHeight",image.height);im.Parent=f')
        return src
    code='''local mock=require("./TestAssets")
mock.mode="'''+mode+'''"
local Art=require("./ArteHUD")
local serde=require("@lune/serde")
local root=Instance.new("Folder")
local entries={"Letreiro","Dunas","Pradaria","Inferno","Noite_Escura","Bosque","Geleira","Ceu","Rochoso"}
local old=require("./ArteDados").images
local out={}
local function rgb(c) return {c.R,c.G,c.B} end
for _,name in entries do
 assert(buffer.len(Art.decode(name))==old[name].w*old[name].h*4)
 local width=if name=="Letreiro" then 960 else 720
 local height=if name=="Letreiro" then 253 else 300
 assert(buffer.len(Art.decode(name,true))==width*height*4)
 local panel=Art.draw(root,name,0,0,1,1,nil,true)
 local children=panel:GetChildren()
 local row={name=name,n=#panel:GetDescendants(),width=children[1]:GetAttribute("TextureWidth"),height=children[1]:GetAttribute("TextureHeight")}
 if mock.mode=="blocked" then
  local strips={}
  for _,f in children[1]:GetChildren() do
   assert(f:IsA("Frame"))
   local strip={x=f.Position.X.Scale,y=f.Position.Y.Scale,w=f.Size.X.Scale,h=f.Size.Y.Scale,color=rgb(f.BackgroundColor3),a=1-f.BackgroundTransparency}
   local g=f:FindFirstChildWhichIsA("UIGradient")
   if g then
    local points={}
    for i,k in g.Color.Keypoints do
     table.insert(points,{k.Time,k.Value.R,k.Value.G,k.Value.B,1-g.Transparency.Keypoints[i].Value})
    end
    assert(#points<=20)
    strip.points=points
   end
   table.insert(strips,strip)
  end
  assert(#strips>0 and #strips<=(if name=="Letreiro" then 2000 else 640))
  if name=="Letreiro" then assert(not panel:FindFirstChildWhichIsA("UIGradient",true)) end
  row.strips=strips
 end
 local calls=mock.calls
 local other=Art.draw(root,name,0,0,1,1,nil,true)
 assert(#other:GetDescendants()==#panel:GetDescendants() and mock.calls==calls)
 other:Destroy();panel:Destroy()
 table.insert(out,row)
end
if mock.mode~="blocked" then
 assert(mock.writes==#entries)
else assert(mock.calls==2 and mock.writes==0) end
print(serde.encode("json",{images=out,calls=mock.calls,writes=mock.writes,bytes=mock.bytes}))
'''
    result=json.loads(run_luau(code,'lune',prefix,prepare,capture=True,fixtures={"TestAssets":mock}))
    for r in result['images']:
        if mode=="desktop":
            assert (r["width"],r["height"])==((720,190) if touch and r['name']=="Letreiro" else (576,240) if touch else (960,253) if r['name']=="Letreiro" else (720,300))
        elif mode=="budget":
            assert (r["width"],r["height"])==((360,95) if r['name']=="Letreiro" else (288,120))
        elif mode=="blocked":
            assert r['n']<=(2001 if r['name']=='Letreiro' else 641),r
    return result

def decode_modules(paths):
    key=re.search(r'A.keys="([^"]+)"',(ROOT/'Fonte/ArteDados.luau').read_text()).group(1)
    index={v:i for i,v in enumerate(key)}
    result={}
    for p in paths:
        for name,w,h,colors,runs in re.findall(r'\b(\w+)=\{w=(\d+),h=(\d+),colors="([^"]+)",runs="([^"]+)"\}',p.read_text()):
            pal=np.frombuffer(bytes.fromhex(colors),np.uint8).reshape(-1,4)
            px=np.repeat([index[k] for k in runs[::2]],[index[k]+1 for k in runs[1::2]])
            result[name]=Image.fromarray(pal[px].reshape(int(h),int(w),4),'RGBA')
    return result

def render_fallback(strips,size):
    w,h=size
    dest=np.zeros((h,w,4),np.float32)
    for s in strips:
        x0,y0,x1,y1=round(s['x']*w),round(s['y']*h),round((s['x']+s['w'])*w),round((s['y']+s['h'])*h)
        if x1<=x0 or y1<=y0:continue
        if "points" in s:
            pts=np.array(s["points"]);v=(np.arange(x1-x0)+.5)/(x1-x0)
            col=np.stack([np.interp(v,pts[:,0],pts[:,i]) for i in range(1,5)],1)
            dest[y0:y1,x0:x1]=col
        else:dest[y0:y1,x0:x1]=[*s['color'],s['a']]
    return Image.fromarray(np.rint(dest*255).astype(np.uint8),'RGBA')

def legacy_fallback(image,size,name):
    # The old 35/32 row, 8/3 stripe gradient fallback, same source samples.
    rows,cols=(35,8) if name=='Letreiro' else (32,3)
    sample=np.asarray(image)/255;h,w,_=sample.shape;strips=[]
    for y in range(rows):
        for x in range(cols):
            pts=[]
            for t in range(20):
                v=t/19
                pts.append([v,*sample[int(h*(y+.5)/rows),int((w-1)*(x+v)/cols)]])
            strips.append(dict(x=x/cols,y=y/rows,w=1/cols,h=1/rows,points=pts))
    return render_fallback(strips,size)
def composited(im):
    bg=Image.new("RGBA",im.size,"#0b1732");bg.alpha_composite(im);return bg.convert("RGB")
def mae(a,b):
    return np.mean(np.abs(np.asarray(composited(a),np.float32)-np.asarray(composited(b),np.float32)))
if __name__=="__main__":
    full=simulate("desktop")
    mobile=simulate("desktop",True)
    limited=simulate("budget")
    fallback=simulate("blocked")
    mobile_fb=simulate("blocked",True)
    print("EditableImage real entry, mocked allocator: desktop %.2f MiB; mobile %.2f MiB; legacy after memory denial %.2f MiB" % (full['bytes']/2**20,mobile['bytes']/2**20,limited['bytes']/2**20))
    print("Native desktop GUI nodes:",{r['name']:r['n'] for r in fallback['images']})
    print("Native mobile GUI nodes:",{r['name']:r['n'] for r in mobile_fb['images']})
    # Before/after at actual menu dimensions, using the buffer and fallback
    # generated by ArteHUD.draw above. Reference is unchanged original PNG.
    old=decode_modules([ROOT/'Fonte/ArteDados.luau'])
    hd=decode_modules(sorted((ROOT/'Fonte').glob('ArteDadosHD*139.luau')))
    labels=["Antes: nativo","Agora: nativo","Agora: HD","Original"]
    widths=[324]*4
    sheet=Image.new("RGB",(1296,8*150+2*120+40),"#0b1732")
    draw=ImageDraw.Draw(sheet)
    for i,t in enumerate(labels):
        draw.text((i*324+10,10),t,fill="white")
    y=38
    before_after=[]
    for r in fallback['images']:
        name=r['name'];size=(320,85) if name=='Letreiro' else (320,128)
        orig=Image.open(ROOT/'ArteArena'/(name+'.png')).convert('RGBA').resize(size,Image.Resampling.LANCZOS)
        old_fb=legacy_fallback(old[name],size,name)
        new_fb=render_fallback(r['strips'],size)
        new_hd=hd[name].resize(size,Image.Resampling.BILINEAR)
        old_mae,new_mae=mae(old_fb,orig),mae(new_fb,orig)
        before_after.append((name,old_mae,new_mae,mae(new_hd,orig)))
        for i,im in enumerate((old_fb,new_fb,new_hd,orig)):
            sheet.paste(composited(im),(i*324+2,y))
        draw.text((2,y+size[1]+1),name,fill="white")
        y+=size[1]+22
    out=ROOT/'ArteArena'/'Comparacao139.png'
    sheet.crop((0,0,1296,y)).save(out)
    for n,a,b,c in before_after: print(f"{n}: erro médio RGB antes nativo {a:.2f}; agora nativo {b:.2f}; HD {c:.2f}")
    assert np.mean([x[2] for x in before_after])<np.mean([x[1] for x in before_after])
    assert all(x[3]<x[1] for x in before_after)
    print("Comparação derivada dos buffers e da geometria nativa:",out)
