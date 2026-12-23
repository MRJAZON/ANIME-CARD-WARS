--!strict
-- Enquadramento a partir dos oito vértices de cada peça visível, com margem para idle.
local E={}
local P=require(script.Parent.PosicoesArena)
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
    table.insert(points,(p.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z))))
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
-- Escolhe o deslocamento preferido dentro do intervalo permitido. No limite exato os extremos podem se
-- cruzar por arredondamento; aí vale o meio (math.clamp daria erro com mínimo maior que máximo).
local function within(preferred:number,lo:number,hi:number):number
 if lo>hi then return (lo+hi)*.5 end
 return math.min(math.max(preferred,lo),hi)
end
-- Ajuste pelas duas bordas: mesma orientação de E.fit, mas o centro óptico também se desloca em X e Y.
-- Cada ponto limita esse deslocamento a um intervalo; a menor distância é aquela em que os intervalos
-- de todos os pontos ainda se cruzam (fórmula fechada, sem busca). Com perspectiva, o ajuste centrado
-- de E.fit deixa folga do lado mais distante; aqui essa folga vira aproximação. O deslocamento fica o
-- mais perto possível do centrado: quando a outra direção é a que limita, a pose coincide com a de E.fit.
function E.fitEdges(points:{Vector3},front:Vector3,viewport:Vector2,fov:number,area:Area,fill:number):(CFrame,Vector3)
 local basis=CFrame.lookAt(Vector3.zero,-front.Unit)
 local low=V(math.huge,math.huge,math.huge);local high=-low
 local projected:{Vector3}={}
 for _,point in ipairs(points) do
  local q=basis:VectorToObjectSpace(point);table.insert(projected,q)
  low=V(math.min(low.X,q.X),math.min(low.Y,q.Y),math.min(low.Z,q.Z))
  high=V(math.max(high.X,q.X),math.max(high.Y,q.Y),math.max(high.Z,q.Z))
 end
 local middle=(low+high)*.5
 local sy=math.tan(math.rad(fov*.5));local sx=sy*math.max(.15,viewport.X/math.max(1,viewport.Y))
 local nx=area.left+area.right-1;local ny=1-area.top-area.bottom
 -- Meia largura e meia altura do quadro útil em coordenadas normalizadas (-1..1), já com a margem.
 local hx=(area.right-area.left)*fill;local hy=(area.bottom-area.top)*fill
 local ax,bx,ay,by,deep=-math.huge,math.huge,-math.huge,math.huge,-math.huge
 for _,raw in ipairs(projected) do
  local q=raw-middle
  ax=math.max(ax,q.X+(nx+hx)*sx*q.Z);bx=math.min(bx,q.X+(nx-hx)*sx*q.Z)
  ay=math.max(ay,q.Y+(ny+hy)*sy*q.Z);by=math.min(by,q.Y+(ny-hy)*sy*q.Z)
  deep=math.max(deep,q.Z)
 end
 local distance=math.max(2.8,deep+.12,(ax-bx)/(2*hx*sx),(ay-by)/(2*hy*sy))
 local ox=within(-nx*sx*distance,ax-(nx+hx)*sx*distance,bx-(nx-hx)*sx*distance)
 local oy=within(-ny*sy*distance,ay-(ny+hy)*sy*distance,by-(ny-hy)*sy*distance)
 local cameraPos=basis:VectorToWorldSpace(middle+V(ox,oy,distance))
 -- Centro: ponto na profundidade do meio da caixa que cai no centro da área útil (o mesmo de E.fit
 -- quando o deslocamento é o centrado).
 local center=basis:VectorToWorldSpace(middle+V(ox+nx*sx*distance,oy+ny*sy*distance,0))
 return CFrame.fromMatrix(cameraPos,basis.RightVector,basis.UpVector,basis.ZVector),center
end
export type Duelist={height:number,width:number,gap:number}
-- Rodada central e retratos acima de .088, barra de ações a partir de .73.
E.hud={top=.088,bottom=.73}
-- Área livre da visão estratégica em frações da janela, que é a referência da câmera. A ScreenGui do HUD
-- respeita a barra do Roblox (inset no topo), então as frações dela são convertidas para a janela inteira.
function E.strategicArea(viewport:Vector2,inset:number):Area
 local height=math.max(1,viewport.Y);local inner=math.max(1,height-inset)
 return {left=.036,right=.964,top=(inset+(E.hud.top+.008)*inner)/height,bottom=(inset+E.hud.bottom*inner)/height}
end
-- Pontos da visão estratégica: cantos da mesa (ou da faixa em foco), com folga para as tropas, e o topo
-- mínimo do rival atrás dela. O contorno, opcional, são pontos do rival já sentado em relação ao centro
-- (Avatares.envelope): cabelo, chapéu e cartas que passem desse topo mínimo também ficam dentro da área.
function E.strategicPoints(center:Vector3,half:number,halfDepth:number,rival:Duelist,outline:{Vector3}?):{Vector3}
 local points:{Vector3}={}
 local rim=halfDepth+.25*P.scale
 for _,x in ipairs({-half,half}) do for _,z in ipairs({-rim,rim}) do
  table.insert(points,center+V(x,-1.56,z));table.insert(points,center+V(x,P.top,z))
 end end
 -- Enquadra a ocupação real das casas, não uma parede imaginária na extremidade
 -- da mesa. Volumes superiores só estão sobre casas/vegetação.
 local bands=math.max(1,math.floor(half*2/P.spacing+.5))
 for band=1,bands do for side=1,2 do for row=1,2 do for depth=1,3 do
  local x,z=P.offset(row,depth,side)
  local base=center+V((band-(bands+1)/2)*P.spacing+x,P.top,z)
  for _,dx in ipairs({-2.30,2.30}) do for _,dz in ipairs({-2.05,2.05}) do
   table.insert(points,base+V(dx,P.height-P.top,dz))
  end end
 end end end end
 -- Os ornamentos altos dos oito biomas ficam nas faixas laterais,
 -- nos dois pontos de composição (z≈7 e 15), não na borda extrema.
 -- Envelope conservador medido na arte v139 (até 5,91 studs).
 for band=1,bands do
  local wx=(band-(bands+1)/2)*P.spacing
  for _,side in ipairs({-1,1}) do for _,edge in ipairs({-1,1}) do
   for _,x in ipairs({7.6,11.45}) do for _,z in ipairs({4.9,9.5,12.2,18.15}) do
    table.insert(points,center+V(wx+edge*x,6.0,side*z))
   end end
  end end
 end
 local top=math.max(6.3,rival.height+.35)
 local halfAvatar=math.max(2.8,rival.width*.5)
 for _,x in ipairs({-halfAvatar,halfAvatar}) do table.insert(points,center+V(x,top,-halfDepth-rival.gap)) end
 for _,p in ipairs(outline or {}) do table.insert(points,center+p) end
 return points
end
-- Visão estratégica: mesa e rival entre a linha dos retratos e a barra de ações, ajustados pelas duas bordas.
function E.strategyFront(half:number,viewport:Vector2):Vector3
 -- Inclinação superior separa as três profundidades, sem trocar de FOV nem
 -- alterar as câmeras de inspeção/ataque. Em vertical, a largura já limita
 -- o enquadramento, portanto a elevação pode aumentar sem reduzir o tabuleiro.
 local aspect=viewport.X/math.max(viewport.Y,1)
 local bands=math.max(1,math.floor(half*2/P.spacing+.5))
 local slope=if bands==1 then .98 elseif bands==2 then .76 else .94
 return V(0,slope+.12*math.clamp((1.25-aspect)/.65,0,1),1)
end
-- Regiões do HUD que continuam ocupadas fora da faixa central. Não são
-- retângulos vazios permanentes: conserve toda a largura quando a mesa
-- projetada está abaixo dos botões. Coordenadas da ScreenGui, com margem.
local blockers={{.010,.096,.129,.295},{.113,.096,.214,.146},{.890,.096,.990,.249}}
local function strategicClear(pose:CFrame,points:{Vector3},viewport:Vector2,inset:number):boolean
 local sy=math.tan(math.rad(21));local sx=sy*math.max(.15,viewport.X/math.max(viewport.Y,1))
 local inner=math.max(1,viewport.Y-inset)
 for _,point in ipairs(points) do
  local q=pose:PointToObjectSpace(point);local depth=-q.Z
  if depth<.1 then return false end
  local x=.5+q.X/(depth*sx*2)
  local y=(viewport.Y*(.5-q.Y/(depth*sy*2))-inset)/inner
  for _,b in ipairs(blockers) do
   if x>b[1] and x<b[3] and y>b[2] and y<b[4] then return false end
  end
 end
 return true
end
function E.strategic(center:Vector3,half:number,halfDepth:number,rival:Duelist,viewport:Vector2,inset:number,outline:{Vector3}?):(CFrame,Vector3,Area)
 local points=E.strategicPoints(center,half,halfDepth,rival,outline)
 local front=E.strategyFront(half,viewport)
 local broad=E.strategicArea(viewport,inset)
 local checks=points
 local initial,middle=E.fitEdges(points,front,viewport,42,broad,.97)
 if strategicClear(initial,checks,viewport,inset) then return initial,middle,broad end
 -- As bordas da área livre impõem só as margens necessárias. Experimenta
 -- primeiro o topo largo e depois combinações simétricas, escolhe a menor
 -- distância axial válida. Cálculo somente quando troca resolução/faixa.
 local best,bestCenter,bestArea=initial,middle,broad
 local bestDistance=math.huge
 local height=math.max(1,viewport.Y);local inner=math.max(1,height-inset)
 for _,left in ipairs({.036,.06,.08,.10,.132}) do
  for _,top in ipairs({.096,.112,.134,.151,.180,.214,.250,.296}) do
   local area={left=left,right=1-left,top=(inset+top*inner)/height,bottom=broad.bottom}
   local pose,mid=E.fitEdges(points,front,viewport,42,area,.97)
   local dist=(pose.Position-center):Dot(front.Unit)
   if dist<bestDistance and strategicClear(pose,checks,viewport,inset) then
    best,bestCenter,bestArea=pose,mid,area;bestDistance=dist
   end
  end
 end
 -- A combinação .132/.151 nunca intersecta os blocos acima, e a parte
 -- superior também fica abaixo da linha de retratos.
 if bestDistance==math.huge then
  bestArea={left=.132,right=.868,top=(inset+.151*inner)/height,bottom=broad.bottom}
  best,bestCenter=E.fitEdges(points,front,viewport,42,bestArea,.97)
 end
 return best,bestCenter,bestArea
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
