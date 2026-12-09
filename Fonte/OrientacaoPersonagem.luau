--!strict
-- Convenção histórica de Figuras: frente +Z, topo +Y, esquerda anatômica +X.
-- AnimeFront.LookVector aponta para a frente REAL na malha de origem.
local O={}
local V=Vector3.new
local function horizontal(v:Vector3):Vector3?
 local flat=V(v.X,0,v.Z)
 return if flat.Magnitude>.0001 then flat.Unit else nil
end
function O.yawFor(front:Vector3):number
 local f=horizontal(front);assert(f,"Frente sem componente horizontal")
 return -math.atan2(f.X,f.Z)
end
function O.forward(base:CFrame):Vector3 return base.ZVector end
function O.facing(position:Vector3,direction:Vector3):CFrame
 local f=horizontal(direction) or V(0,0,1)
 return CFrame.new(position)*CFrame.Angles(0,math.atan2(f.X,f.Z),0)
end
function O.resolve(model:Model):(CFrame,string)
 local pivot=model:GetPivot()
 local marker=model:FindFirstChild("AnimeFront",true)
 if marker and marker:IsA("Attachment") then
  local front=horizontal(pivot:VectorToObjectSpace(marker.WorldCFrame.LookVector))
  if front then return CFrame.Angles(0,O.yawFor(front),0),"AnimeFront" end
 end
 local yaw=model:GetAttribute("AnimeYawDegrees")
 if typeof(yaw)=="number" and yaw==yaw and math.abs(yaw)<1e6 then return CFrame.Angles(0,math.rad(yaw),0),"AnimeYawDegrees" end
 -- Referência anatômica explícita quando ambas as peças foram nomeadas.
 local scroll:BasePart?=nil;local chest:BasePart?=nil
 for _,obj in ipairs(model:GetDescendants()) do
  if obj:IsA("BasePart") then
   local name=string.lower(obj.Name)
   if string.find(name,"scroll") or string.find(name,"pergaminho") then scroll=obj end
   if name=="torso" or name=="chest" or obj:GetAttribute("AnimeJoint")=="Torso" and name~="body" then chest=obj end
  end
 end
 if scroll and chest then
  local front=horizontal(pivot:VectorToObjectSpace(chest.Position-scroll.Position))
  if front then return CFrame.Angles(0,O.yawFor(front),0),"Torso/pergaminho (inferido)" end
 end
 -- Captura v0.11: inspeção +Z mostrava as costas. Hipótese inicial, calibrável.
 return CFrame.Angles(0,math.pi,0),"180 graus provisórios (calibrar AnimeFront)"
end
return O
