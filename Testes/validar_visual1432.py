"""Regressão de geometria e dos clones de retrato/campo. Não simula rasterização Roblox."""
from bancada import run
from pathlib import Path
from offline import ROOT
from collections import Counter
import json, math
code=r'''
local forms=require("./Elenco")
local A=require("./Originais")
local count=0
local marks={}
for _,v in forms do
 if not v.world then continue end
 local viewport=Instance.new("WorldModel")
 local battlefield=Instance.new("Folder")
 local portrait=F.make(viewport,v.id,1,false)
 local troop=F.make(battlefield,v.id,1,false)
 F.pose(portrait,home,0,0,0,0)
 F.pose(troop,CFrame.new(4,2,8),0,0,0,0)
 local p,t={},{}
 for _,x in portrait.model:GetDescendants() do if x:IsA("BasePart") then table.insert(p,x) end end
 for _,x in troop.model:GetDescendants() do if x:IsA("BasePart") then table.insert(t,x) end end
 assert(#p==#t and #p>30,v.key)
 for i,x in p do
  local y=t[i]
  assert(x.Name==y.Name and x.Color==y.Color and x.Size==y.Size,v.key.." "..x.Name)
  assert(x.Shape==y.Shape,v.key)
  local cf=CFrame.new(4,2,8):ToObjectSpace(y.CFrame)
  assert((cf.Position-x.CFrame.Position).Magnitude<.001 and (cf.LookVector-x.CFrame.LookVector).Magnitude<.001,v.key)
  if string.find(x.Name,"Nuvem",1,true) or string.find(x.Name,"nuvem",1,true) then
   assert(x.Shape~=Enum.PartType.Ball,v.key.." nuvem fina")
   marks[v.key]=(marks[v.key] or 0)+1
  end
 end
 assert(portrait.skeleton and troop.skeleton)
 count+=1;viewport:Destroy();battlefield:Destroy()
end
assert(count==12)
for _,name in {"SasoriMarionnette","Tobi","KonanShippuden"} do assert((marks[name] or 0)>=10,name) end
print(serde.encode("json",{clones=count,nuvens=marks}))
'''
if __name__=='__main__':
 print(run(code))
 # No approved motion, gameplay or other server source was modified.
 base=ROOT.parents[1]/'v143-recovered'/'Fontes'
 allowed={'Cabelos','Cabelos143DadosA','Cabelos143DadosB','Cabelos143DadosC','CharacterPreviewStudio','TropasAnime','ModelosWest143','ModelosRock143','ModelosSky143','ModelosDark143'}
 changed={p.stem for p in (ROOT/'Fonte').glob('*.luau') if p.read_bytes()!=(base/'Fonte'/p.name).read_bytes()}
 assert changed<=allowed,changed
 print('Somente os módulos visuais foram alterados:',', '.join(sorted(changed)))
