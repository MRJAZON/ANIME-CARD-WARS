"""Geometria/foco offline da arena v139, com modelos procedurais e caixas do Sábio.
Não substitui o teste do cliente real, do MeshPart importado ou de clique físico."""
from pathlib import Path
from bancada import run
from offline import ROOT
src=r'''
local P=require("./PosicoesArena")
local E=require("./EnquadramentoCamera")
local W=require("./Mundos")
local C=require("./CardCatalog").cards
local N=require("./NarutoRig")
local maxX,maxY,maxZ=0,0,0
local measureCount=0
local function measure(model)
 for _,p in ipairs(E.corners(model)) do
  maxX=math.max(maxX,math.abs(p.X));maxY=math.max(maxY,p.Y);maxZ=math.max(maxZ,math.abs(p.Z))
 end
end
for id,card in C do
 local scale=P.troopScale*(1+.065*math.max(0,card.cost-1))
 local r=F.make(target,id,scale,false)
 if not r.missing then
  for _,t in {0,.75,1.5,2.25,3} do F.pose(r,home,t,0,0,0);measure(r.model);measureCount+=1 end
 end
 r.model:Destroy()
end
-- O EditableMesh não existe no Lune: as caixas são as medidas reais do GLB
-- por junta (Sage_Juntas.json), ligadas ao NarutoRig original para a pose.
local info=serde.decode("json",require("@lune/fs").readFile("ModelosTropa/Sage_Juntas.json"))
local sage=Instance.new("Model");sage.WorldPivot=home
sage:SetAttribute("AnimeCapeClearance",true)
sage:SetAttribute("AnimeYawDegrees",0) -- torso em +Z do pergaminho no GLB
for name,b in pairs(info) do
 local part=Instance.new("Part");part.Name=name;part.Size=V(table.unpack(b.dimensoes))
 part.CFrame=CFrame.new(table.unpack(b.centro));part.Parent=sage
end
local sr=N.make(target,sage,"Sage",P.troopScale*1.065)
assert(sr.available)
for _,t in {0,.75,1.5,2.25,3} do N.pose(sr,home,t,nil,0);measure(sr.model);measureCount+=1 end
local gapX=P.x*2-maxX*2
local gapZ=math.min(P.step,P.first*2)-maxZ*2
assert(gapX>=2.8 and gapZ>=2.8, "Folga insuficiente")
assert(P.height>=maxY+P.baseY+P.padY+.1)
assert(P.slotWidth>maxX*2 and P.slotDepth>maxZ*2)
assert(P.troopScale==1.25)
local function project(pose,point,screen)
 local q=pose:PointToObjectSpace(point);local depth=-q.Z
 local sy=math.tan(math.rad(21));local sx=sy*math.max(.15,screen.X/screen.Y)
 return (1+q.X/(depth*sx))*.5,(1-q.Y/(depth*sy))*.5,depth
end
local function overlaps(a,b,hx,hz)
 return math.abs(a.X-b.X)<hx and math.abs(a.Z-b.Z)<hz
end
local total,occupied=0,0
local worldCards={"Akari@1:4","Akari@2:4","Yuna@5:3","Goro@6:3"}
for _,n in {2,3,4} do
 local slots={};local seen={};local models={};local boxes={}
 for i=1,n do for side=1,2 do for row=1,2 do for depth=1,3 do
  local lane=W.pos((i-1)*2+row,depth)
  assert(lane==(i-1)*6+tonumber(P.name(row,depth)) and W.world(lane)==i)
  local key=side*24+lane;assert(not seen[key]);seen[key]=true
  local x,z=P.offset(row,depth,side)
  assert(math.abs(x)+P.slotWidth/2<P.width/2)
  assert(math.abs(z)+P.slotDepth/2<P.halfDepth)
  local worldX=(i-(n+1)/2)*P.spacing
  local at=V(worldX+x,P.padY,z)
  for _,prev in slots do assert(not overlaps(at,prev,P.slotWidth,P.slotDepth),"Slots sobrepostos") end
  table.insert(slots,at)
  -- Constrói a arena lotada com as próprias esculturas nos dois sentidos,
  -- não apenas com um retângulo abstrato por posição.
  local id=if i==1 and row==2 and depth==3 then "FormaShukaku" else worldCards[i]
  local rig=F.make(target,id,P.troopScale*(1+.065*math.max(0,C[id].cost-1)),false)
  assert(not rig.missing)
  F.pose(rig,CFrame.new(at+V(0,P.baseY,0))*CFrame.Angles(0,if side==1 then math.pi else 0,0),lane*.37,0,0,0)
  local lo,hi=V(math.huge,math.huge,math.huge),V(-math.huge,-math.huge,-math.huge)
  for _,p in ipairs(E.corners(rig.model)) do
   lo=V(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z));hi=V(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
  end
  assert(lo.X>=at.X-P.slotWidth*.5 and hi.X<=at.X+P.slotWidth*.5)
  assert(lo.Z>=at.Z-P.slotDepth*.5 and hi.Z<=at.Z+P.slotDepth*.5)
  for _,b in ipairs(boxes) do
   assert(not (hi.X>b[1].X and lo.X<b[2].X and hi.Z>b[1].Z and lo.Z<b[2].Z),"Sobreposição de tropas")
  end
  table.insert(boxes,{lo,hi});table.insert(models,rig.model);occupied+=1
 end end end end
 assert(#slots==n*12 and #models==n*12)
 local rival={height=6.6,width=6.8,gap=1.8}
 for _,screen in {Vector2.new(390,844),Vector2.new(844,390),Vector2.new(1366,768),Vector2.new(1920,1080),Vector2.new(1024,768)} do
  local area=E.strategicArea(screen,58)
  for focus=0,n do
   local half=if focus==0 then n*P.spacing*.5 else P.spacing*.5
   local center=V(if focus==0 then 0 else (focus-(n+1)/2)*P.spacing,0,0)
   local pose=E.strategic(center,half,P.halfDepth,rival,screen,58)
   for _,v in slots do if math.abs(v.X-center.X)<half then
    for _,x in {-maxX,maxX} do for _,y in {0,maxY+P.baseY} do for _,z in {-maxZ,maxZ} do
     local u,w,depth=project(pose,v+V(x,y,z),screen)
     assert(depth>.1 and u>=area.left-.001 and u<=area.right+.001 and w>=area.top-.001 and w<=area.bottom+.001,"Canto de tropa fora da área")
    end end end
    total+=1
   end end
  end
 end
 for _,model in ipairs(models) do model:Destroy() end
end
print(string.format("Geometria: %d poses medidas, sem sobrepor slots em 2/3/4 mundos (24/36/48 tropas), folga lateral %.2f e longitudinal %.2f studs; %d posições com enquadramento de caixa total/foco em cinco telas e %d tropas reais simultaneamente por lotes 24/36/48",measureCount,gapX,gapZ,total,occupied))
'''
print(run(src))
# Executa os 288 casos matemáticos que precedem o cenário manual no Studio.
s=(ROOT/'Fonte'/'TestsVisaoEstrategica.luau').read_text(encoding='utf8')
print(run('local E=require("./EnquadramentoCamera")\nlocal P=require("./PosicoesArena")\n'+s[s.index('local FILL=.97'):s.index('local function cornersOf')]+'print(mathCases())'))
