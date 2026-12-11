--!strict
-- Enquadramento a partir dos oito vértices de cada peça visível, com margem para idle.
local E={}
local V=Vector3.new
export type Area={left:number,right:number,top:number,bottom:number}
-- Coordenadas normalizadas da região livre (HUD superior, lateral e mão inferior).
function E.area():Area
 return {left=.16,right=.685,top=.22,bottom=.75}
end
function E.corners(model:Model):{Vector3}
 local points:{Vector3}={}
 for _,p in ipairs(model:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 and p.Name~="HumanoidRootPart" and p:GetAttribute("Auxiliar")~=true then
   local h=p.Size*.5
   for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
    table.insert(points,p.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z)))
   end end end
  end
 end
 return points
end
function E.fit(points:{Vector3},front:Vector3,viewport:Vector2,fov:number,area:Area,fill:number?):(CFrame,Vector3)
 local basis=CFrame.lookAt(Vector3.zero,-front.Unit)
 local low=V(math.huge,math.huge,math.huge);local high=-low
 for _,point in ipairs(points) do
  local q=basis:VectorToObjectSpace(point)
  low=V(math.min(low.X,q.X),math.min(low.Y,q.Y),math.min(low.Z,q.Z))
  high=V(math.max(high.X,q.X),math.max(high.Y,q.Y),math.max(high.Z,q.Z))
 end
 local middle=(low+high)*.5
 local half=(high-low)*.5
 local center=basis:VectorToWorldSpace(middle)
 local sy=math.tan(math.rad(fov*.5));local sx=sy*math.max(.15,viewport.X/math.max(1,viewport.Y))
 -- A área útil é assimétrica. O centro óptico é deslocado sem girar a câmera.
 local nx=area.left+area.right-1;local ny=1-area.top-area.bottom
 local margin=fill or .78
 local dx=(area.right-area.left)*sx*margin;local dy=(area.bottom-area.top)*sy*margin
 local distance=math.max(2.8,half.Z+math.max((half.X+math.abs(nx*sx)*half.Z+.13)/dx,(half.Y+math.abs(ny*sy)*half.Z+.16)/dy))
 -- Para o tabuleiro, resolve as restrições por vértice em vez de usar a caixa inteira.
 if fill then
  distance=2.8
  for _,point in ipairs(points) do
   local q=basis:VectorToObjectSpace(point)-middle
   distance=math.max(distance,q.Z+.12,q.Z+math.abs(q.X+nx*sx*q.Z)/dx,q.Z+math.abs(q.Y+ny*sy*q.Z)/dy)
  end
 end
 local cameraPos=center+basis:VectorToWorldSpace(V(-nx*sx*distance,-ny*sy*distance,distance))
 return CFrame.fromMatrix(cameraPos,basis.RightVector,basis.UpVector,basis.ZVector),center
end
-- Grupos (tropa inteira, objeto de decoração) que ficariam entre a câmera e o modelo enquadrado:
-- algum vértice dentro do quadro e mais perto que o vértice mais próximo do modelo, ou alguma peça
-- atravessando o plano da câmera. O que fica rente ao chão do modelo não encobre nada e é ignorado.
-- Trabalha no espaço da câmera, sem projetar pontos que estão atrás dela.
function E.foreground(pose:CFrame,fov:number,viewport:Vector2,model:Model,groups:{{BasePart}}):{BasePart}
 local result:{BasePart}={}
 local nearest,floor=math.huge,math.huge
 for _,point in ipairs(E.corners(model)) do
  nearest=math.min(nearest,-pose:PointToObjectSpace(point).Z);floor=math.min(floor,point.Y)
 end
 if nearest==math.huge then return result end
 local sy=math.tan(math.rad(fov*.5));local sx=sy*viewport.X/math.max(1,viewport.Y)
 for _,group in ipairs(groups) do
  local hide=false
  for _,part in ipairs(group) do
   local h=part.Size*.5;local top=-math.huge;local front,behind,ahead=false,false,false
   for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
    local world=part.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z));top=math.max(top,world.Y)
    local q=pose:PointToObjectSpace(world);local depth=-q.Z
    if depth<=.05 then behind=true
    else
     ahead=true
     if depth<nearest-.15 and math.abs(q.X)<=depth*sx and math.abs(q.Y)<=depth*sy then front=true end
    end
   end end end
   if top>floor+.5 and (front or (behind and ahead)) then hide=true;break end
  end
  if hide then for _,part in ipairs(group) do table.insert(result,part) end end
 end
 return result
end
-- Interseção segmento/caixa orientada: decoração não participa do raycast de cliques.
local function intersects(part:BasePart,a:Vector3,b:Vector3):boolean
 local x=part.CFrame:PointToObjectSpace(a);local y=part.CFrame:PointToObjectSpace(b);local d=y-x
 local half=part.Size*.5;local lo,hi=0,1
 local starts={x.X,x.Y,x.Z};local dirs={d.X,d.Y,d.Z};local limits={half.X+.10,half.Y+.10,half.Z+.10}
 for i=1,3 do
  local start,delta,h=starts[i],dirs[i],limits[i]
  if math.abs(delta)<1e-7 then if math.abs(start)>h then return false end
  else
   local t1,t2=(-h-start)/delta,(h-start)/delta
   lo=math.max(lo,math.min(t1,t2));hi=math.min(hi,math.max(t1,t2));if hi<lo then return false end
  end
 end
 return true
end
function E.decorBetween(scene:Model,a:Vector3,b:Vector3):{BasePart}
 local result:{BasePart}={}
 for _,p in ipairs(scene:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Decoracao")==true and intersects(p,a,b) then table.insert(result,p) end end
 return result
end
function E.choose(model:Model,front:Vector3,viewport:Vector2,fov:number,scene:Model,area:Area?,extra:{Vector3}?,frontOnly:boolean?):(CFrame,Vector3,{BasePart})
 local points=E.corners(model)
 if #points==0 then local cf=model:GetPivot();points={cf.Position-V(.5,.5,.5),cf.Position+V(.5,.5,.5)} end
 if extra then for _,p in ipairs(extra) do table.insert(points,p) end end
 local fallback:CFrame?=nil;local fallbackCenter=Vector3.zero;local fallbackDeco:{BasePart}={};local best=math.huge
 local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={model}
 local decor:{BasePart}={}
 for _,p in ipairs(scene:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("Decoracao")==true then table.insert(decor,p) end end
 for _,angle in ipairs(if frontOnly then {0,12,-12,24,-24} else {0,18,-18,34,-34,50,-50,70,-70}) do
  local dir=CFrame.Angles(0,math.rad(angle),0):VectorToWorldSpace(front)+V(0,.12+math.abs(angle)*.0015,0)
  local pose,center=E.fit(points,dir,viewport,fov,area or E.area())
  local toward=pose.Position-center
  local horizontal=V(toward.X,0,toward.Z);local frontal=V(front.X,0,front.Z)
  if frontOnly and horizontal.Magnitude>.001 and frontal.Magnitude>.001 and horizontal.Unit:Dot(frontal.Unit)<math.cos(math.rad(45)) then continue end
  local hit=workspace:Raycast(center,pose.Position-center,rp)
  local blocking:{BasePart}={}
  for _,p in ipairs(decor) do if intersects(p,center,pose.Position) then table.insert(blocking,p) end end
  local score=(if hit then 1000 else 0)+#blocking*10+math.abs(angle)*.1
  if score<best then best=score;fallback=pose;fallbackCenter=center;fallbackDeco=blocking end
  if not hit and #blocking==0 then return pose,center,blocking end
 end
 -- Não sacrifica enquadramento. Caso necessário, a decoração pode ser ocultada localmente.
 if fallback then return fallback,fallbackCenter,fallbackDeco end
 -- Caso extremo de área assimétrica: preserve frente e aumente margem; nunca retaguarda.
 local pose,center=E.fit(points,front+V(0,.12,0),viewport,fov,{left=.20,right=.64,top=.22,bottom=.75},.68)
 return pose,center,E.decorBetween(scene,center,pose.Position)
end
return E
