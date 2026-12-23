"""Bancada geométrica v139: Biomas.decorate real no Lune, sem motor visual."""
import argparse
import json
from pathlib import Path
from offline import run_luau
from fixture_r6 import prefix

CODE=r'''
local B=require("./Biomas")
local P=require("./PosicoesArena")
local model=Instance.new("Model")
model.WorldPivot=CFrame.identity
local serde=require("@lune/serde")
local worlds={}
local maxParts={0,0}
local total={0,0}
local maxHeight={0,0}
local totalPads=0
local minShadows=math.huge
for world=1,8 do
 for tier=1,2 do
  local reduced=tier==2
  local counts={}
  for side=1,2 do
   model:ClearAllChildren()
   local sign=if side==1 then 1 else -1
   local floor=Instance.new("Part")
   floor.Size=Vector3.new(P.width-.55,.12,P.halfDepth-.15*P.scale)
   floor.CFrame=CFrame.new(0,.18,sign*P.halfDepth*.5)
   B.paint(floor,world);floor.Parent=model
   assert(floor.Material~=nil and floor.Transparency<.1 and floor.Reflectance==0)
   B.decorate(model,world,side,reduced)
   local folder=assert(model:FindFirstChild("Bioma"..side))
   local parts=0;local shadows=0
   local models=0
   local export={}
   for _,child in folder:GetChildren() do if child:IsA("Model") then models+=1 end end
   assert(models==5,"mundo perdeu escultura")
   for _,part in ipairs(model:GetDescendants()) do
    if not part:IsA("BasePart") then continue end
    local c=part.CFrame;local p=part.Size*.5;local center=c.Position
    if part~=floor then
     parts+=1
     assert(part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery,"decoração física/clicável")
     assert(part:GetAttribute("Decoracao")==true,"sem identificação")
     if part.CastShadow then shadows+=1 end
     local x=math.abs(c.XVector.X)*p.X+math.abs(c.YVector.X)*p.Y+math.abs(c.ZVector.X)*p.Z
     local y=math.abs(c.XVector.Y)*p.X+math.abs(c.YVector.Y)*p.Y+math.abs(c.ZVector.Y)*p.Z
     local z=math.abs(c.XVector.Z)*p.X+math.abs(c.YVector.Z)*p.Y+math.abs(c.ZVector.Z)*p.Z
     local far=math.abs(center.X)+x
     assert(far<=P.width*.5+.035,("excede borda em %d: %s %.2f"):format(world,part.Name,far))
     assert(sign*center.Z-z>=-.035 and sign*center.Z+z<=P.halfDepth+.035,"excede profundidade")
     maxHeight[tier]=math.max(maxHeight[tier],center.Y+y)
     for row=1,2 do for depth=1,3 do
      local px,pz=P.offset(row,depth,side)
      assert(math.abs(center.X-px)>=x+P.slotWidth*.5-.035 or math.abs(center.Z-pz)>=z+P.slotDepth*.5-.035,
       ("decoração invade pad %d/%d/%d/%d: %s"):format(world,side,row,depth,part.Name))
     end end
    end
    if tier==1 and side==1 then
     table.insert(export,{name=part.Name,parent=part.Parent.Name,class=part.ClassName,shape=if part:IsA("Part") then part.Shape.Name else "Wedge",
         size={part.Size.X,part.Size.Y,part.Size.Z},cf={c:GetComponents()},rgb={part.Color.R,part.Color.G,part.Color.B},alpha=part.Transparency})
    end
   end
   assert(parts<=if reduced then 120 else 300,"orçamento geométrico")
   if reduced then assert(shadows==0,"decoração reduzida cria sombra") else minShadows=math.min(minShadows,shadows) end
   maxParts[tier]=math.max(maxParts[tier],parts);total[tier]+=parts;totalPads+=6;counts[side]=parts
   if tier==1 and side==1 then worlds[world]=export end
  end
  assert(counts[1]==counts[2],"geometria entre os lados não é equivalente")
 end
end
print(serde.encode("json",{worlds=worlds,maxParts=maxParts,total=total,maxHeight=maxHeight,totalPads=totalPads,minShadows=minShadows}))
'''
ENV=prefix+'''
game.GetService=function(_,key) return {Create=function(...) return {Play=function() end} end} end
local TweenInfo={new=function(...)return {} end}
'''

if __name__ == "__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--export",type=Path,help="Exporta primitivas reais desktop para uma prévia 3D externa")
    args=p.parse_args()
    raw=run_luau(CODE,"lune",ENV,capture=True)
    result=json.loads(raw)
    if args.export:
        args.export.parent.mkdir(parents=True,exist_ok=True)
        args.export.write_text(json.dumps(result["worlds"]),encoding="utf-8")
    print(f'Biomas v139: {result["totalPads"]} pads verificados por AABB (8 mundos × dois lados × duas qualidades); '
          f'máximo {result["maxParts"][0]} partes desktop / {result["maxParts"][1]} reduzido; '
          f'altura conservadora {result["maxHeight"][0]:.2f} / {result["maxHeight"][1]:.2f}; decoração não física/não clicável.')
