"""Extrai as caixas reais de Rei em repouso para estudo offline do HUD."""
import json
from offline import ROOT,run_luau
prefix='''
local rb=require("@lune/roblox")
local Vector3,CFrame,Color3,Instance,Enum=rb.Vector3,rb.CFrame,rb.Color3,rb.Instance,rb.Enum
'''
def prepare(name,s):
    if name=='Figuras':
        s=s[s.index('local F={}'):].replace('local custom=Anime.make(parent,id,scale)','local custom=nil')
        s='local cards={}\n'+s
    return s
code='''
rb.implementMethod("Model","ScaleTo",function(m,n) assert(n==1) end)
rb.implementMethod("Model","PivotTo",function(m,cf)
 local delta=cf*m.WorldPivot:Inverse()
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end end
 m.WorldPivot=cf
end)
local F=require("./Figuras")
local r=F.make(Instance.new("Folder"),"Rei@2:1",1,false)
F.pose(r,CFrame.identity,1.45,0,0,0)
for _,p in r.model:GetDescendants() do
 if p:IsA("BasePart") then
  print(require("@lune/serde").encode("json",{name=p.Name,size={p.Size.X,p.Size.Y,p.Size.Z},cf={p.CFrame:GetComponents()},rgb={p.Color.R,p.Color.G,p.Color.B}}))
 end
end
'''
parts=[json.loads(line) for line in run_luau(code,'lune',prefix,prepare,capture=True).splitlines()]
assert any(p['name']=='Cabeça' for p in parts)
(ROOT/'ArteHUD'/'Rei.json').write_text(json.dumps(parts,indent=2,ensure_ascii=False)+'\n')
