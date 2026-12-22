--!strict
-- Vetores no plano horizontal. Os traços pertencem à superfície, nunca ao raycast.
local M={}
local F=require(script.Parent.Figuras)
local cf=CFrame.new
local V=Vector3.new
local gold=Color3.fromRGB(255,214,98)
function M.circle(gui:SurfaceGui,size:number,width:number):UIStroke
 local ring=Instance.new("Frame");ring.Size=UDim2.fromScale(size,size);ring.AnchorPoint=Vector2.new(.5,.5)
 ring.BackgroundTransparency=1;ring.Position=UDim2.fromScale(.5,.5);ring.Parent=gui
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(1,0);corner.Parent=ring
 local ink=Instance.new("UIStroke");ink.Thickness=width;ink.Color=gold;ink.Parent=ring
 return ink
end
function M.tick(parent:Instance,x:number,y:number,rotation:number):Frame
 local dash=Instance.new("Frame");dash.AnchorPoint=Vector2.new(.5,.5);dash.Size=UDim2.fromScale(.022,.09)
 dash.Position=UDim2.fromScale(x,y);dash.Rotation=rotation;dash.BorderSizePixel=0;dash.BackgroundColor3=gold;dash.Parent=parent
 return dash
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
