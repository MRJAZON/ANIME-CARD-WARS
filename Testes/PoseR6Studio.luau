--!nonstrict
-- Teste visual no Studio (modo Edição, barra de comandos): boneco R6 padrão passado pelo NarutoRig.
-- Uso: cole numa ModuleScript em ServerStorage e faça require; depois posicione a câmera em TesteR6Pose.
-- Imprime status do rig e a posição das peças em repouso e em instantes do Rasengan.
local A=game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
local N=require(A.NarutoRig)
local old=workspace:FindFirstChild("TesteR6Pose");if old then old:Destroy() end
local folder=Instance.new("Folder");folder.Name="TesteR6Pose";folder.Parent=workspace
local m=Instance.new("Model");m.Name="DummyR6"
local function part(name,size,pos,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(pos);p.Anchored=true;p.Color=color;p.TopSurface=Enum.SurfaceType.Smooth;p.Parent=m;return p
end
local torso=part("Torso",Vector3.new(2,2,1),Vector3.new(0,3,0),Color3.fromRGB(13,105,172))
part("Head",Vector3.new(2,1,1),Vector3.new(0,4.5,0),Color3.fromRGB(245,205,48))
part("Left Arm",Vector3.new(1,2,1),Vector3.new(-1.5,3,0),Color3.fromRGB(196,40,28))
part("Right Arm",Vector3.new(1,2,1),Vector3.new(1.5,3,0),Color3.fromRGB(40,127,71))
part("Left Leg",Vector3.new(1,2,1),Vector3.new(-.5,1,0),Color3.fromRGB(80,80,80))
part("Right Leg",Vector3.new(1,2,1),Vector3.new(.5,1,0),Color3.fromRGB(80,80,80))
-- Marca a frente real do boneco R6 (rosto em -Z).
local face=Instance.new("Decal");face.Face=Enum.NormalId.Front;face.Texture="rbxasset://textures/face.png";face.Parent=m.Head
m.PrimaryPart=torso
local r=N.make(folder,m,"TesteR6",2)
print("[R6] status:",r.model:GetAttribute("AnimeRigStatus"),"articulated:",r.model:GetAttribute("AnimeArticulated"),"rigid:",(r::any).rigid)
for _,j in ipairs({"Torso","Head","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftLeg","RightLeg","Root"}) do
 print("[R6] junta",j,r.model:GetAttribute("Joint_"..j))
end
local base=CFrame.new(0,0,0)
local function report(tag)
 local out={}
 for _,obj in ipairs(r.model:GetDescendants()) do
  if obj:IsA("BasePart") and obj:GetAttribute("Auxiliar")~=true then
   local c=base:PointToObjectSpace(obj.Position)
   table.insert(out,string.format("%s(%.2f,%.2f,%.2f)",obj.Name,c.X,c.Y,c.Z))
  end
 end
 table.sort(out);print("[R6]",tag,table.concat(out," "))
end
for _,age in ipairs({0.7,1.1,2.0,3.9,4.5}) do N.pose(r,base,0,age,0);report("age="..age) end
N.pose(r,base,0,nil,0);report("repouso")
print("[R6] frente do rig:",N.front(r))
_G.R6Rig=r
return true
