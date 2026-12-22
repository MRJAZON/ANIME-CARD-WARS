"""Caixas de teste nas dimensões das malhas do GLB fornecido."""
prefix='''
local rb=require("@lune/roblox")
local Vector3,Vector2,Color3,CFrame,Instance,Enum=rb.Vector3,rb.Vector2,rb.Color3,rb.CFrame,rb.Instance,rb.Enum
local game={GetService=function() return {} end}
local warn=function() end
'''
script='''
rb.implementMethod("Model","GetPivot",function(m) return if m.PrimaryPart then m.PrimaryPart.CFrame else m.WorldPivot end)
rb.implementMethod("Model","PivotTo",function(m,dest)
 local delta=dest*m:GetPivot():Inverse()
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.CFrame=delta*p.CFrame end end
 m.WorldPivot=dest
end)
rb.implementMethod("Model","GetScale",function(m) return m:GetAttribute("EscalaTeste") or 1 end)
rb.implementMethod("Model","ScaleTo",function(m,value)
 local factor=value/m:GetScale()
 local center=m:GetPivot().Position
 for _,p in m:GetDescendants() do if p:IsA("BasePart") then
  p.Size*=factor;p.CFrame+= (p.CFrame.Position-center)*(factor-1)
 end end
 m:SetAttribute("EscalaTeste",value)
end)
local serde=require("@lune/serde")
local L=require("./SageLocal")
local boxes=serde.decode("json",require("@lune/fs").readFile("ModelosTropa/Sage_Juntas.json"))
local model=Instance.new("Model");model.WorldPivot=CFrame.identity;model:SetAttribute("AnimeCapeClearance",true)
local parts=require("./SageDados").partes
local count=0
for _,r in ipairs(parts) do
 local points,buf=L.geometry(r)
 local box=boxes[r.nome]
 assert(#points==box.vertices and buffer.len(buf)==r.n*6+box.triangulos*7)
 for k=r.n*6,buffer.len(buf)-1,7 do
  for o=0,4,2 do assert(buffer.readu16(buf,k+o)<#points) end
  assert(buffer.readu8(buf,k+6)<72);count+=1
 end
 local p=Instance.new("Part");p.Name=r.nome;p.Size=Vector3.new(table.unpack(box.dimensoes))
 p.Anchored=true;p.CFrame=CFrame.new(table.unpack(r.centro));p.Parent=model
end
assert(count==8456)
local N=require("./NarutoRig")
local test=Instance.new("Folder")
'''
