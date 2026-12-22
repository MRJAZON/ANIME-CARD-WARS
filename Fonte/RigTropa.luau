--!strict
-- Grupos rígidos, na escala da réplica. Cada amostra parte do repouso imutável.
local R={}
local V=Vector3.new
local cf=CFrame.new
type Item={part:BasePart,bind:CFrame}
type Joint={name:string,parent:string,pivot:Vector3,items:{Item},world:CFrame}
export type Rig={model:Model,height:number,nodes:{[string]:Joint},order:{Joint},sockets:{[string]:{name:string,point:Vector3}},authored:boolean}
export type Pose={[string]:CFrame}
local graph:{ {string} }={
 {"Root",""},{"LowerTorso","Root"},{"Torso","LowerTorso"},{"UpperTorso","Torso"},
 {"Neck","UpperTorso"},{"Head","Neck"},{"Hair","Head"},{"Mask","Head"},
 {"Cape","UpperTorso"},{"Clothing","UpperTorso"},{"Accessories","UpperTorso"},{"Bag","UpperTorso"},
}
for _,side in ipairs({"Right","Left"}) do
 for _,pair in ipairs({{"Shoulder","UpperTorso"},{"UpperArm","Shoulder"},{"LowerArm","UpperArm"},{"Hand","LowerArm"},
   {"Weapon","Hand"},{"Claw","Hand"},{"UpperLeg","Root"},{"LowerLeg","UpperLeg"},{"Foot","LowerLeg"}}) do
  table.insert(graph,{side..pair[1],if pair[2]=="UpperTorso" or pair[2]=="Root" then pair[2] else side..pair[2]})
 end
end
for i=1,9 do
 local tail="Tail"..i
 table.insert(graph,{tail,"LowerTorso"})
 for j=2,5 do table.insert(graph,{tail.."_"..j,if j==2 then tail else tail.."_"..(j-1)}) end
end
local names:{[string]:string}={chest="UpperTorso",headband="Head",hair="Hair",cabelo="Hair",cloak="Cape",scroll="Accessories",backpack="Bag",
 leftarm="LeftUpperArm",rightarm="RightUpperArm",leftleg="LeftUpperLeg",rightleg="RightUpperLeg",weapon="RightWeapon",weapons="RightWeapon",accessory="Accessories",
 lefthandweapon="LeftWeapon",righthandweapon="RightWeapon",tail="Tail1",cabeca="Head",["cabeça"]="Head",robe="Clothing",pelvis="LowerTorso"}
local function clean(s:string):string return (s:lower():gsub("[%s_%-]","")) end
for _,spec in ipairs(graph) do names[clean(spec[1])]=spec[1] end
local function identify(part:BasePart,m:Model):string
 local p:Instance?=part;local result="Root"
 while p and p~=m do
  local tag=p:GetAttribute("AnimeJoint")
  if typeof(tag)=="string" and names[clean(tag)] then return names[clean(tag)] end
  if result=="Root" then result=names[clean(p.Name)] or result end
  p=p.Parent
 end
 return result
end
local function anchor(m:Model,key:string,origin:CFrame):Vector3?
 local a=m:FindFirstChild("Anime"..key,true)
 if a and a:IsA("Attachment") then return (origin:PointToObjectSpace(a.WorldPosition)) end
 return nil
end
function R.bind(m:Model):Rig
 local origin=m:GetPivot()
 local h=math.max(.05,tonumber(m:GetAttribute("Altura")) or 2.6)
 local groups:{[string]:{Item}}={}
 local active:{[string]:boolean}={Root=true}
 local meta=m:FindFirstChildWhichIsA("Model") or m
 local total=0
 for _,item in ipairs(m:GetDescendants()) do
  if item:IsA("BasePart") and item.Anchored and item:GetAttribute("Auxiliar")~=true then
   local name=identify(item,m)
   local items=groups[name] or {};groups[name]=items
   table.insert(items,{part=item,bind=origin:ToObjectSpace(item.CFrame)})
   active[name]=true
   if item.Transparency<.95 then total+=1 end
  end
 end
 for i=#graph,2,-1 do
  local spec=graph[i];if active[spec[1]] then active[spec[2]]=true end
 end
 local nodes:{[string]:Joint}={};local order:{Joint}={}
 local sockets:{[string]:{name:string,point:Vector3}}={}
 local function pivot(key:string):Vector3
  local mark=anchor(m,key.."Pivot",origin)
  if mark then return mark end
  local items=groups[key]
  local side=key:sub(1,4)=="Left" and "Left" or "Right"
  if key==side.."Shoulder" then items=groups[side.."UpperArm"] or items end
  if items and #items>0 then
   local main=items[1]
   for _,item in ipairs(items) do
    if item.part.Size.Magnitude>main.part.Size.Magnitude then main=item end
   end
   local center=main.bind.Position;local half=main.part.Size*.5
   if key:match("Arm$") or key:match("Leg$") or key:match("Shoulder$") or key=="Cape" or key=="Clothing" then
    return (main.bind:PointToWorldSpace(if half.X>half.Y*1.18 and key:match("Arm") then V(if side=="Left" then -half.X else half.X,0,0) else V(0,half.Y,0)))
   elseif key:match("^Tail") then return (main.bind:PointToWorldSpace(V(0,-half.Y,0)))
   elseif key=="Head" or key=="UpperTorso" or key=="Torso" then return center-V(0,half.Y,0) end
   return center
  end
  return V(0,h*(if key=="Neck" then .68 elseif key=="Root" then 0 else .46),0)
 end
 for _,spec in ipairs(graph) do
  local key,parent=spec[1],spec[2]
  if not active[key] then continue end
  local joint:Joint={name=key,parent=parent,pivot=pivot(key),items=groups[key] or {},world=origin}
  nodes[key]=joint;table.insert(order,joint)
 end
 for _,side in ipairs({"Left","Right"}) do
  for _,suffix in ipairs({"Hand","Foot","Claw"}) do
   local key=side..suffix
   local chosen=key
   if not groups[key] and suffix=="Hand" then chosen=if groups[side.."LowerArm"] then side.."LowerArm" else side.."UpperArm" end
   local items=groups[chosen]
   if items and items[1] then
    local first=items[1]
    local point=anchor(m,key,origin) or first.bind:PointToWorldSpace(V(0,-first.part.Size.Y*.43,0))
    sockets[key]={name=chosen,point=point}
   end
  end
 end
 if groups.Bag then sockets.Bag={name="Bag",point=anchor(m,"Bag",origin) or nodes.Bag.pivot} end
 if total<=1 then
  for _,j in ipairs(order) do
   if j.name~="Root" then for _,item in ipairs(j.items) do table.insert(nodes.Root.items,item) end;j.items={} end
  end
  table.clear(sockets)
 end
 m:SetAttribute("AnimeRigStatus",if total<=1 or #order==1 then "Sem segmentos móveis" else "Grupos articulados: "..#order)
 return {model=m,height=h,nodes=nodes,order=order,sockets=sockets,authored=meta:GetAttribute("AnimePose")=="Origem"}
end
function R.apply(r:Rig,base:CFrame,pose:Pose)
 r.model.WorldPivot=base
 for _,joint in ipairs(r.order) do
  local parent=r.nodes[joint.parent]
  local world=if parent then parent.world else base
  local turn=pose[joint.name]
  if turn then world=world*cf(joint.pivot)*turn*cf(-joint.pivot) end
  joint.world=world
  for _,item in ipairs(joint.items) do item.part.CFrame=world*item.bind end
 end
end
function R.point(r:Rig,key:string):Vector3?
 local socket=r.sockets[key]
 return if socket then r.nodes[socket.name].world:PointToWorldSpace(socket.point) else nil
end
-- Ajusta a cadeia do ombro ao contato sem esticar segmentos.
function R.aim(r:Rig,side:string,goal:Vector3,weight:number)
 local upper=r.nodes[side.."UpperArm"];local grip=R.point(r,side.."Hand")
 if not upper or not grip or weight<=0 then return end
 local center=upper.world:PointToWorldSpace(upper.pivot)
 local a,b=grip-center,goal-center
 if a.Magnitude<.001 or b.Magnitude<.001 then return end
 local axis=a.Unit:Cross(b.Unit)
 if axis.Magnitude<.001 then return end
 local delta=cf(center)*CFrame.fromAxisAngle(axis.Unit,math.acos(math.clamp(a.Unit:Dot(b.Unit),-1,1))*math.clamp(weight,0,1))*cf(-center)
 for _,suffix in ipairs({"UpperArm","LowerArm","Hand","Claw","Weapon"}) do
  local joint=r.nodes[side..suffix];if not joint then continue end
  joint.world=delta*joint.world
  for _,item in ipairs(joint.items) do item.part.CFrame=joint.world*item.bind end
 end
end
return R
