--!strict
local F=require(script.Parent.Figuras)
local M={}
local V=Vector3.new
local cf=CFrame.new
function M.ring(parent:Instance,name:string):Model
 local model=Instance.new("Model");model.Name=name;model.WorldPivot=cf();model.Parent=parent
 local radius=1.02;local count=36
 for i=1,count do
  local a=2*math.pi*i/count
  local pos=cf(math.cos(a)*radius,0,math.sin(a)*radius)*CFrame.Angles(0,-a,0)
  local len=2*radius*math.tan(math.pi/count)+.025
  F.part(model,"Contorno",V(.20,.035,len+.025),pos,Color3.fromRGB(20,20,24))
  F.part(model,"Anel",V(.105,.037,len),pos*cf(0,.022,0),Color3.fromRGB(247,247,241))
 end
 return model
end
function M.sword(parent:Instance,side:number,lane:number):Model
 local model=Instance.new("Model");model.Name="Espada disponível";model.WorldPivot=cf();model.Parent=parent
 local function piece(n:string,size:Vector3,pos:CFrame,col:Color3)
  local p=F.part(model,n,size,pos,col);p.CanQuery=true;p:SetAttribute("Lado",side);p:SetAttribute("Coluna",lane);p:SetAttribute("Espada",true)
  return p
 end
 local ink=Color3.fromRGB(18,20,26);local white=Color3.fromRGB(250,250,242)
 piece("Contorno lâmina",V(.21,.61,.15),cf(0,.13,0),ink)
 piece("Lâmina",V(.12,.52,.16),cf(0,.15,0),white)
 piece("Guarda",V(.39,.14,.18),cf(0,-.17,0),ink)
 piece("Guarda clara",V(.30,.06,.19),cf(0,-.17,0),white)
 piece("Cabo",V(.12,.24,.14),cf(0,-.31,0),ink)
 local hit=piece("Área de clique",V(.75,.92,.52),cf(),ink);hit.Transparency=1
 return model
end
return M
