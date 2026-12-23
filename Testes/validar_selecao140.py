"""Regressão offline de raios/caixas orientadas e marcadores. Sem motor Roblox."""
from bancada import run
print(run(r'''
local Sel=require("./SelecaoArena")
local P=require("./PosicoesArena")
local E=require("./EnquadramentoCamera")
local W=require("./Mundos")
local total,miss,selection=0,0,0
local scene=Instance.new("Model")
local targetPart=F.part(scene,"Cabeça",V(1.2,1.2,1.2),CFrame.new(0,2,0),Color3.new())
targetPart.CanQuery=false;targetPart.LocalTransparencyModifier=0
assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),100)~=nil,"Parte visível CanQuery=false precisa ser selecionável")
targetPart.Transparency=1;assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),100)==nil)
targetPart.Transparency=0;targetPart:SetAttribute("Auxiliar",true);assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),100)==nil)
targetPart:SetAttribute("Auxiliar",false)
targetPart.LocalTransparencyModifier=1;assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),100)==nil)
-- Uma parte frontal importada pode não participar do raycast nativo.
-- A consulta de recuperação é limitada pela distância do resultado real.
targetPart.LocalTransparencyModifier=0;targetPart.CanQuery=false
local front=Sel.parts(scene,V(0,2,8),V(0,0,-1),10,true)
assert(front and front<10)
targetPart.CanQuery=true;assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),10,true)==nil)
targetPart.CanQuery=false;assert(Sel.parts(scene,V(0,2,8),V(0,0,-1),2,true)==nil)
assert(Sel.box(V(0,0,7),V(0,0,-1),CFrame.Angles(0,math.rad(45),0),V(2,2,2),100)~=nil)
assert(Sel.box(V(5,5,7),V(0,0,-1),CFrame.identity,V(2,2,2),100)==nil)
for n=2,4 do
 local slots={}
 for world=1,n do for side=1,2 do for row=1,2 do for depth=1,3 do
  local x,z=P.offset(row,depth,side);local pos=V((world-(n+1)/2)*P.spacing+x,P.padY,z)
  local model=Instance.new("Model")
  local piece=F.part(model,"Cabeça",V(1.3,1.2,1.4),CFrame.new(pos+V(0,3.5,0)),Color3.new())
  piece.CanQuery=false;piece.LocalTransparencyModifier=0
  table.insert(slots,{pos=pos,part=piece,model=model,side=side,lane=W.pos((world-1)*2+row,depth)})
 end end end end
 for _,screen in {Vector2.new(1366,768),Vector2.new(844,390),Vector2.new(390,844)} do
  local pose=E.strategic(Vector3.zero,n*P.spacing*.5,P.halfDepth,{height=6.6,width=6.8,gap=1.8},screen,58)
  local function ray(p)
   local q=pose:PointToObjectSpace(p)
   local sy=math.tan(math.rad(21));local sx=sy*screen.X/screen.Y
   local x,y=.5-q.X/(q.Z*2*sx),.5+q.Y/(q.Z*2*sy)
   return pose.Position,pose:VectorToWorldSpace(V((x-.5)*2*sx,(.5-y)*2*sy,-1)).Unit
  end
  for i,slot in ipairs(slots) do
   local o,d=ray(slot.part.CFrame.Position);local best=math.huge;local winner=0
   for j,c in ipairs(slots) do
    local t=Sel.parts(c.model,o,d,best)
    if t and t<best then winner=j;best=t end
   end
   assert(winner==i, "Clique na cabeça da tropa não procurou a geometria não consultável")
   total+=1
   local center=slot.pos+V(0,P.ringY,0)
   o,d=ray(center);best=math.huge;winner=0
   for j,c in ipairs(slots) do
    local t=Sel.ring(o,d,c.pos+V(0,P.ringY,0),P.radius*1.05,best)
    if t and t<best then winner=j;best=t end
   end
   assert(winner==i,"O aro selecionável mudou de casa")
   selection+=1
   o,d=ray(center+V(0,0,P.radius*1.10))
   assert(not Sel.ring(o,d,center,P.radius*1.05,750),"Aceitou fora do aro")
   miss+=1
  end
 end
end
print(string.format("%d cliques em tropas com CanQuery=false, %d aros, %d rejeições fora do aro; 2/3/4 mundos, ambos lados, três telas e 48 tropas.",total,selection,miss))
'''))
