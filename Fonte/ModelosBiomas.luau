--!strict
-- Esculturas nativas e alternativa de malhas GLB importadas pelo proprietário.
local Dados=require(script.Parent.ModelosDados) :: any
local Rep=game:GetService("ReplicatedStorage")
local M={}
local V=Vector3.new;local cf=CFrame.new;local rgb=Color3.fromRGB
local function configure(p:BasePart)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p:SetAttribute("Decoracao",true);p.CastShadow=true;p.Material=Enum.Material.SmoothPlastic
end
function M.make(parent:Instance,name:string,at:CFrame,scale:number):Model
 local model=Instance.new("Model");model.Name=name;model.WorldPivot=cf();model.Parent=parent
 local assets=Rep:FindFirstChild("AnimeCarssModelosV09")
 local asset=assets and assets:FindFirstChild(name)
 -- O GLB é opcional. Se estiver ausente, as mesmas formas são feitas de peças nativas.
 if asset and (asset:IsA("Model") or asset:IsA("BasePart")) then
  local clone=asset:Clone();clone.Parent=model
  for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") then configure(p) end end
  local bounds,size=model:GetBoundingBox()
  local hi=-math.huge;local lo=math.huge
  for _,d in ipairs(Dados[name]) do
   local o,s,r=d[3],d[4],d[6]
   local half=(math.abs(r[4])*s[1]+math.abs(r[5])*s[2]+math.abs(r[6])*s[3])*.5
   hi=math.max(hi,o[2]+half);lo=math.min(lo,o[2]-half)
  end
  if size.Y>.01 then
   model:ScaleTo((hi-lo)*scale/size.Y)
   bounds,size=model:GetBoundingBox()
   model:PivotTo(at*cf(0,size.Y*.5+lo*scale,0)*bounds:Inverse()*model:GetPivot())
   return model
  end
  clone:Destroy()
 end
 for _,d in ipairs(Dados[name]) do
  local o,s,c,r=d[3],d[4],d[5],d[6]
  local p:BasePart
  if d[2]=="wedge" then p=Instance.new("WedgePart") else
   local part=Instance.new("Part")
   part.Shape=if d[2]=="ball" then Enum.PartType.Ball elseif d[2]=="cylinder" then Enum.PartType.Cylinder else Enum.PartType.Block
   p=part
  end
  p.Name=d[1];p.Size=V(s[1],s[2],s[3])*scale
  p.CFrame=at*cf(o[1]*scale,o[2]*scale,o[3]*scale,r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8],r[9])
  p.Color=rgb(c[1],c[2],c[3]);p.Transparency=d[7];configure(p);p.Parent=model
 end
 return model
end
return M
