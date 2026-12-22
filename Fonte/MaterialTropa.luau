--!strict
-- A fachada TropasAnime escolhe a matriz antes da clonagem. Uma ficha de identificação no chão sinaliza a pendência.
-- Um esqueleto desconhecido nunca passa pelo sistema de articulações R6 do Sábio.
local Orientation=require(script.Parent.OrientacaoPersonagem)
local cards=require(script.Parent.CardCatalog).cards
local M={}
function M.make(parent:Instance,id:string,template:Model?,scale:number):Model
 local c=cards[id]
 if template and template:GetAttribute("AnimeOriginal") then
  local copy=require(script.Parent.Originais).copy(parent,template,id,scale)
  if c.visual then require(script.Parent.Cabelos).apply(copy,c.visual,scale) end
  copy:SetAttribute("Visual",c.visual);return copy
 end
 local root=Instance.new("Model");root.Name=id;root.WorldPivot=CFrame.identity;root.Parent=parent
 root:SetAttribute("Visual",c.visual)
 local model=if template and template.Archivable then template:Clone() else nil
 if model and model:FindFirstChildWhichIsA("BasePart",true) then
  for _,item in ipairs(model:GetDescendants()) do
   if item:IsA("LuaSourceContainer") or item:IsA("Humanoid") or item:IsA("JointInstance") or item:IsA("Constraint") or item:IsA("AnimationController") or item:IsA("Highlight") then item:Destroy()
   elseif (item:IsA("Decal") or item:IsA("Texture")) and item.Parent and item.Parent:IsA("BasePart") and
    (item.Name:lower()=="face" or item.Name:lower()=="rosto") and
    (item.Parent.Name:lower()=="head" or item.Parent:GetAttribute("AnimeJoint")=="Head") then item:Destroy()
   elseif item:IsA("BasePart") then item.Anchored=true;item.CanQuery=false;item.CanTouch=false;item.CanCollide=false end
  end
  local correction,method=Orientation.resolve(model)
  root:SetAttribute("Frente",method)
  model:PivotTo(if method=="AnimeFront" or method=="AnimeYawDegrees" or method:find("inferido")~=nil then correction else CFrame.identity)
  local size=model:GetExtentsSize()
  local ratio=math.min((if c.exclusive then 3.25 else 2.6)/math.max(.01,size.Y),2.32/math.max(size.X,size.Z,.01))
  model:ScaleTo(model:GetScale()*ratio*scale)
  local box,bounds=model:GetBoundingBox()
  local minY=math.huge
  for _,p in ipairs(model:GetDescendants()) do if p:IsA("BasePart") then
   local r=p.CFrame
   minY=math.min(minY,p.Position.Y-.5*(math.abs(r.RightVector.Y)*p.Size.X+math.abs(r.UpVector.Y)*p.Size.Y+math.abs(r.ZVector.Y)*p.Size.Z))
  end end
  model:PivotTo(CFrame.new(-box.X,-minY,-box.Z)*model:GetPivot());model.Parent=root
  local ink=Instance.new("Highlight");ink.Name="AnimeCardsOutline";ink.Adornee=root;ink.OutlineColor=Color3.new()
  ink.DepthMode=Enum.HighlightDepthMode.Occluded;ink.FillTransparency=1;ink.OutlineTransparency=0;ink.Parent=root
  root:SetAttribute("Altura",bounds.Y)
 else
  root:SetAttribute("Pendente",true)
  local p=Instance.new("Part");p.Name="Ficha técnica";p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
  p.Size=Vector3.new(1.67,.10,1.32)*scale;p.CFrame=CFrame.new(0,.105,0);p.Color=Color3.fromRGB(16,31,60);p.Parent=root
  local surf=Instance.new("SurfaceGui");surf.Face=Enum.NormalId.Top;surf.Active=false;surf.LightInfluence=0;surf.CanvasSize=Vector2.new(320,248);surf.Parent=p
  local info=Instance.new("TextLabel");info.Size=UDim2.fromScale(.93,.92);info.Position=UDim2.fromScale(.035,.04)
  info.BackgroundTransparency=1;info.Font=require(script.Parent.Tema).titulo;info.TextColor3=Color3.fromRGB(255,233,171)
  info.TextScaled=true;info.TextWrapped=true;info.Text=c.name.."\n"..(if c.exclusive then "Forma" else "T"..c.cost).." · sem modelo"
  info.Parent=surf
 end
 return root
end
return M
