--!strict
-- Câmera local de ataque: plano próximo, arco lateral e acompanhamento de dois sujeitos.
local Framing=require(script.Parent.EnquadramentoCamera)
local Cine=require(script.Parent.Cinematica)
local V=Vector3.new
local C={}
export type Shot={close:CFrame,center:Vector3,lateral:Vector3,forward:Vector3,source:Vector3,dest:Vector3,viewport:Vector2,height:number}
local function box(points:{Vector3},center:Vector3,half:Vector3)
 for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do table.insert(points,center+V(half.X*x,half.Y*y,half.Z*z)) end end end
end
function C.travel(source:Vector3,dest:Vector3,t:number):Vector3
 local diff=V(dest.X-source.X,0,dest.Z-source.Z)
 if diff.Magnitude<.001 then return source end
 -- Arrancada real, contato fixo e salto de retorno independente.
 -- Câmera e figura continuam amostrando o mesmo percurso absoluto.
 local direction=diff.Unit
 local distance=math.max(0,diff.Magnitude-1.05)
 local target=source+direction*distance
 if t<Cine.hold then return source end
 if t<Cine.dash then
  local u=math.clamp((t-Cine.hold)/(Cine.dash-Cine.hold),0,1)
  local p=Cine.smooth(u)
  local lift=math.sin(math.pi*u)*math.min(2.10,.40+distance*.22)
  return source:Lerp(target,p)+V(0,lift,0)
 end
 if t<Cine.impactEnd then return target end
 if t<Cine.recover then
  local u=math.clamp((t-Cine.impactEnd)/(Cine.recover-Cine.impactEnd),0,1)
  local lift=math.sin(math.pi*u)*math.min(1.50,.32+distance*.19)
  return target:Lerp(source,Cine.smooth(u))+V(0,lift,0)
 end
 return source
end
function C.begin(model:Model,source:Vector3,dest:Vector3,viewport:Vector2,scene:Model,height:number,target:Model?):(Shot,{BasePart})
 local flat=V(dest.X-source.X,0,dest.Z-source.Z)
 local forward=if flat.Magnitude>.01 then flat.Unit else V(0,0,-1)
 local lateral=V(-forward.Z,0,forward.X)
 local extra:{Vector3}={}
 -- Reserva a extensão do braço e a esfera de chakra além da caixa da pose idle.
 box(extra,source+forward*height*.28,V(height*.54,height*.61,height*.62))
 local close,center,blockers=Framing.choose(model,(forward+lateral*.70).Unit,viewport,42,scene,{left=.16,right=.94,top=.16,bottom=.70},extra)
 local widePoints:{Vector3}={};box(widePoints,source,V(1.6,1.8,1.6));box(widePoints,dest,V(1.6,1.8,1.6))
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
 local exclude:{Instance}={model};if target then table.insert(exclude,target) end;ray.FilterDescendantsInstances=exclude
 local best=math.huge;local selected=lateral;local selectedDecor:{BasePart}={}
 for _,sign in ipairs({1,-1}) do
  for _,elevation in ipairs({.35,.60,.85}) do
   local direction=(lateral*sign+V(0,elevation,0)+forward*.15).Unit
   local wide,middle=Framing.fit(widePoints,direction,viewport,42,{left=.10,right=.93,top=.16,bottom=.70},.88)
   local hit=workspace:Raycast(middle,wide.Position-middle,ray)
   local decor=Framing.decorBetween(scene,middle,wide.Position)
   local score=(if hit then 1000 else 0)+#decor*10+elevation+(if sign==-1 then .1 else 0)
   if score<best then best=score;selected=direction;selectedDecor=decor end
  end
 end
 for _,p in ipairs(selectedDecor) do if not table.find(blockers,p) then table.insert(blockers,p) end end
 return {close=close,center=center,lateral=selected,forward=forward,source=source,dest=dest,viewport=viewport,height=height},blockers
end
function C.frame(shot:Shot,t:number,normal:CFrame):(CFrame,Vector3)
 local weights=Cine.sample(t);local close=shot.close
 -- Pequeno arco de três quartos durante a formação, sem reduzir a distância.
 if t>Cine.open and t<Cine.hold then
  local orbit=CFrame.fromAxisAngle(Vector3.yAxis,.14*Cine.ramp(t,Cine.open,Cine.hold))
  local pos=shot.center+orbit:VectorToWorldSpace(close.Position-shot.center)
  close=CFrame.fromMatrix(pos,orbit:VectorToWorldSpace(close.RightVector),orbit:VectorToWorldSpace(close.UpVector),(orbit:VectorToWorldSpace(close.ZVector)))
 end
 local moving=C.travel(shot.source,shot.dest,t)
 local points:{Vector3}={};local h=shot.height
 box(points,moving,V(h*.63,h*.66,h*.64));box(points,shot.dest+V(0,1.22,0),V(1.8,3.1,1.8))
 local wide,center=Framing.fit(points,shot.lateral,shot.viewport,42,{left=.10,right=.93,top=.16,bottom=.70},.86)
 local pose=normal:Lerp(close:Lerp(wide,weights.wide),weights.close)
 return pose,shot.center:Lerp(center,weights.wide)
end
return C
