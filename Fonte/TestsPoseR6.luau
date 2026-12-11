--!strict
-- Teste no motor da pose de braços rígidos (R6 clássico, sem antebraço).
-- Não depende do asset do Naruto: monta um boneco R6 sintético, passa pelo NarutoRig
-- e mede interpenetração entre caixas orientadas (SAT) em repouso e no Rasengan.
-- Roda no modo Edição (barra de comandos) ou no cliente de um Play.
local N=require(script.Parent.NarutoRig)
local V=Vector3.new
local M={}
type Box={cf:CFrame,half:Vector3}
-- Profundidade de interpenetração pelo eixo separador de menor sobreposição (0 = separados).
local function penetration(a:Box,b:Box):number
 local ax={a.cf.XVector,a.cf.YVector,a.cf.ZVector};local bx={b.cf.XVector,b.cf.YVector,b.cf.ZVector}
 local axes:{Vector3}={}
 for _,v in ipairs(ax) do table.insert(axes,v) end
 for _,v in ipairs(bx) do table.insert(axes,v) end
 for _,u in ipairs(ax) do for _,v in ipairs(bx) do table.insert(axes,u:Cross(v)) end end
 local d=b.cf.Position-a.cf.Position;local best=math.huge
 for _,axis in ipairs(axes) do
  if axis.Magnitude>1e-6 then
   local n=axis.Unit
   local ra=a.half.X*math.abs(n:Dot(ax[1]))+a.half.Y*math.abs(n:Dot(ax[2]))+a.half.Z*math.abs(n:Dot(ax[3]))
   local rb=b.half.X*math.abs(n:Dot(bx[1]))+b.half.Y*math.abs(n:Dot(bx[2]))+b.half.Z*math.abs(n:Dot(bx[3]))
   best=math.min(best,ra+rb-math.abs(d:Dot(n)))
  end
 end
 return math.max(0,best)
end
local function dummy():Model
 local m=Instance.new("Model");m.Name="BonecoR6"
 local function part(name:string,size:Vector3,pos:Vector3):BasePart
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(pos);p.Anchored=true;p.Parent=m;return p
 end
 -- R6 padrão do Roblox: frente em -Z, braço esquerdo em -X.
 m.PrimaryPart=part("Torso",V(2,2,1),V(0,3,0))
 part("Head",V(2,1,1),V(0,4.5,0));part("Left Arm",V(1,2,1),V(-1.5,3,0));part("Right Arm",V(1,2,1),V(1.5,3,0))
 part("Left Leg",V(1,2,1),V(-.5,1,0));part("Right Leg",V(1,2,1),V(.5,1,0))
 return m
end
function M.run():{string}
 local folder=Instance.new("Folder");folder.Name="TestePoseR6";folder.Parent=workspace
 local source=dummy()
 local ok,result=pcall(function()
  local r=N.make(folder,source,"TesteR6",1)
  assert(r.rigid and not r.articulated,"boneco R6 deveria cair no caminho de braços rígidos")
  assert(string.find(r.status,"BRAÇOS RÍGIDOS",1,true),"status inesperado: "..r.status)
  local parts:{[string]:BasePart}={}
  for _,obj in ipairs(r.model:GetDescendants()) do
   if obj:IsA("BasePart") and obj:GetAttribute("Auxiliar")~=true then parts[obj.Name]=obj end
  end
  for _,name in ipairs({"Torso","Head","Left Arm","Right Arm"}) do assert(parts[name],"peça ausente: "..name) end
  local function box(name:string):Box return {cf=parts[name].CFrame,half=parts[name].Size*.5} end
  -- Tolerância: 1% da altura do rig, para arredondamento e contato de faces.
  local tolerance=r.height*.01
  local function worst():(number,string)
   local w,where=0,""
   for _,arm in ipairs({"Left Arm","Right Arm"}) do
    for _,other in ipairs({"Torso","Head"}) do
     local p=penetration(box(arm),box(other));if p>w then w,where=p,arm.."×"..other end
    end
   end
   local p=penetration(box("Left Arm"),box("Right Arm"));if p>w then w,where=p,"braço×braço" end
   return w,where
  end
  local base=CFrame.new(0,100,0)
  N.pose(r,base,0,nil,0)
  local rest:{[string]:CFrame}={}
  for name,p in pairs(parts) do rest[name]=p.CFrame end
  local w,where=worst();assert(w<=tolerance,string.format("repouso: %s atravessa %.3f",where,w))
  -- A mão de cada braço passa da linha média do torso (braços de fato cruzados).
  for _,side in ipairs({"Left","Right"}) do
   local arm=parts[side.." Arm"];local hand=base:PointToObjectSpace(arm.CFrame:PointToWorldSpace(V(0,-arm.Size.Y*.5,0)))
   local sign=if side=="Left" then 1 else -1
   assert(sign*hand.X<0,string.format("%s: mão não cruza a linha média (x=%.2f)",side,hand.X))
  end
  local samples=0;local peak,peakAt,peakWhere=0,0,""
  for i=0,90 do
   local age=i*.05;N.pose(r,base,0,age,0);samples+=1
   local d,at=worst();if d>peak then peak,peakAt,peakWhere=d,age,at end
  end
  assert(peak<=tolerance,string.format("Rasengan: %s atravessa %.3f em t=%.2fs",peakWhere,peak,peakAt))
  N.pose(r,base,0,4.5,0)
  for name,p in pairs(parts) do
   assert((p.CFrame.Position-rest[name].Position).Magnitude<1e-4,"não voltou ao repouso: "..name)
  end
  return {"Boneco R6 no caminho de braços rígidos","Repouso sem interpenetração e mãos cruzando a linha média",
   string.format("Rasengan: %d amostras sem interpenetração",samples),"Volta exata ao repouso"}
 end)
 folder:Destroy();source:Destroy()
 if not ok then error(result) end
 return result
end
return M
