"""Cenografia do duelo: partes reais via Lune; raios sobre a área de jogo e export opcional para render externo."""
import argparse,json,subprocess
from pathlib import Path
from bancada import run
p=argparse.ArgumentParser()
p.add_argument('--export',type=Path,help='Geometria real para render externo (não Studio)')
args=p.parse_args()
code=r'''
local B=require("./CenarioDuelo")
local cf=CFrame.new
local E=require("./EnquadramentoCamera")
local P=require("./PosicoesArena")
local Sel=require("./SelecaoArena")
local root=Instance.new("Model")
local function coords(p)
 return {p.Name,p:IsA("Part") and p.Shape.Name or "Wedge",{p.Size.X,p.Size.Y,p.Size.Z},{p.CFrame:GetComponents()},{p.Color.R,p.Color.G,p.Color.B},p.Material.Name,p.Transparency}
end
local report={}
local function check(lite)
 local base=B.build(root,Vector3.zero,lite)
 local parts={}
 for _,v in base:GetDescendants() do
  if v:IsA("BasePart") then
   assert(v.Anchored and not v.CanCollide and not v.CanQuery and not v.CanTouch and not v.CastShadow,v.Name)
   assert(v:GetAttribute("CenarioDuelo")==true,v.Name)
   assert(v:GetAttribute("Lado")==nil and v:GetAttribute("Coluna")==nil and v:GetAttribute("Decoracao")==nil)
   table.insert(parts,v)
  end
 end
 assert(#parts==base:GetAttribute("Pecas"))
 assert(#parts<=(if lite then 240 else 370),#parts)
 local boxes={}
 for i,item in ipairs(parts) do
  local cf=item.CFrame;local h=item.Size*.5
  local x=math.abs(cf.XVector.X)*h.X+math.abs(cf.YVector.X)*h.Y+math.abs(cf.ZVector.X)*h.Z
  local y=math.abs(cf.XVector.Y)*h.X+math.abs(cf.YVector.Y)*h.Y+math.abs(cf.ZVector.Y)*h.Z
  local z=math.abs(cf.XVector.Z)*h.X+math.abs(cf.YVector.Z)*h.Y+math.abs(cf.ZVector.Z)*h.Z
  local p=cf.Position
  boxes[i]={p.X-x,p.X+x,p.Y-y,p.Y+y,p.Z-z,p.Z+z,cf,item.Size,item.Name}
 end
 local rays=0
 local maxCam=0
 for _,screen in {Vector2.new(400,860),Vector2.new(844,390),Vector2.new(1366,768),Vector2.new(1920,1080),Vector2.new(1024,768)} do
  for n=2,4 do
   for focus=0,n do
    local center=V(if focus==0 then 0 else (focus-(n+1)/2)*P.spacing,0,0)
    local half=if focus==0 then n*P.spacing*.5 else P.spacing*.5
    local pose=E.strategic(center,half,P.halfDepth,{height=6.6,width=6.8,gap=1.8},screen,58)
    maxCam=math.max(maxCam,pose.Position.Magnitude)
    assert(math.abs(pose.X)<700 and math.abs(pose.Z)<700 and pose.Y<309,"Camera saiu do pavilhão")
    local points=E.strategicPoints(center,half,P.halfDepth,{height=6.6,width=6.8,gap=1.8})
    -- Cada canto do tabuleiro, envelopes de tropa e rival visíveis deve
    -- estar entre a câmera e qualquer peça de cenário no raio.
    for _,point in ipairs(points) do
     local ray=point-pose.Position;local dist=ray.Magnitude
     local x0,x1=math.min(point.X,pose.X),math.max(point.X,pose.X)
     local y0,y1=math.min(point.Y,pose.Y),math.max(point.Y,pose.Y)
     local z0,z1=math.min(point.Z,pose.Z),math.max(point.Z,pose.Z)
     local dir=ray.Unit
     for _,box in ipairs(boxes) do
      if box[1]<=x1 and box[2]>=x0 and box[3]<=y1 and box[4]>=y0 and box[5]<=z1 and box[6]>=z0 then
       assert(Sel.box(pose.Position,dir,box[7],box[8],dist-.02)==nil,
        string.format("Cenário encobre mesa: %s / %d mundos / foco %d: cam %s / alvo %s",box[9],n,focus,tostring(pose.Position),tostring(point)))
      end
     end
     rays+=1
    end
   end
  end
 end
 -- Testa poses de close-up a partir de ambos os lados, evitando a cena distante.
 for _,at in {V(5,5,15),V(-9,4,3),V(18,8,-6),V(-16,5,8)} do
  local point=V(0,1.75,0);local ray=point-at
  for _,item in ipairs(parts) do assert(Sel.box(at,ray.Unit,item.CFrame,item.Size,ray.Magnitude-.02)==nil,item.Name) end
 end
 local data={}
 for _,item in ipairs(parts) do table.insert(data,coords(item)) end
 report[if lite then "mobile" else "desktop"]={parts=#parts,rays=rays,maxCamera=maxCam,geometry=data}
 base:Destroy();assert(#root:GetChildren()==0)
end
check(false);check(true)
local pose=E.strategic(V(0,0,0),P.spacing,P.halfDepth,{height=6.6,width=6.8,gap=1.8},Vector2.new(1366,768),58)
report.camera={pose:GetComponents()}
-- Exporte os quatro quadrantes com a verdadeira decoração dos biomas.
local Bm=require("./Biomas")
local RFoot=Instance.new("Model");RFoot.WorldPivot=CFrame.identity
local result={}
for band=1,2 do
 local x=(band-1.5)*P.spacing
 local body=F.part(RFoot,"Madeira de tabuleiro",V(P.width,1.4,P.halfDepth*2+1),cf(x,-.86,0),Color3.fromRGB(98,62,45))
 local rim=F.part(RFoot,"Friso",V(P.width-.12,.16,P.halfDepth*2+.64),cf(x,-.19,0),Color3.fromRGB(214,163,83))
 for side=1,2 do
  local sign=if side==1 then 1 else -1
  local world=if band==1 then (if side==1 then 1 else 8) else (if side==1 then 5 else 7)
  local temp=Instance.new("Model");temp.WorldPivot=CFrame.identity;temp.Parent=RFoot
  local floor=F.part(temp,"Projeção contínua",V(P.width-.55,.12,P.halfDepth-.3),cf(0,.18,sign*P.halfDepth*.5),Color3.fromRGB(100,140,100))
  Bm.paint(floor,world);Bm.decorate(temp,world,side,false);temp:PivotTo(cf(x,0,0))
 end
end
local function addFigure(id,x,z,side)
 local f=F.make(RFoot,id,P.troopScale,false)
 if not f.missing then F.pose(f,cf(x,P.baseY+P.padY,z)*CFrame.Angles(0,if side==1 then math.pi else 0,0),.9,0,0,0) end
end
addFigure("Akari@1:1",-12+3.9,10.5,1)
addFigure("Yuna@5:1",12-3.9,10.5,1)
addFigure("Yuna@5:3",12+3.9,17.4,1)
for _,item in ipairs(RFoot:GetDescendants()) do if item:IsA("BasePart") and item.Transparency<.95 then table.insert(result,coords(item)) end end
report.board=result
print(serde.encode("json",report))
'''
# Bm.decorate calls TweenService; use a minimal tween shim for the offline preview.
from bancada import init,env,adapt
from offline import run_luau
env=env+'''
local TweenInfo={new=function(...) return {} end}
game.GetService=function(_,key) if key=="TweenService" then return {Create=function(...) return {Play=function() end} end} end
 if key=="UserInputService" then return {TouchEnabled=false} end return workspace end
'''
# Lune 0.10.4 lookAt points the opposite direction of the Roblox API.
# Correct the service shim ONLY in tests using explicit orthonormal basis,
# so the tested strategic camera is above the table as in Studio.
def adapt_cenario(name,src):
    src=adapt(name,src)
    if name in ("CenarioDuelo","EnquadramentoCamera"):
        src="""local function robloxLookAt(at,target)
 local z=(at-target).Unit
 local right=Vector3.yAxis:Cross(z).Unit
 local up=z:Cross(right).Unit
 return CFrame.fromMatrix(at,right,up,z)
end
"""+src.replace("CFrame.lookAt(","robloxLookAt(")
    return src
try:s=run_luau(init+code,"lune",env,adapt_cenario,capture=True)
except subprocess.CalledProcessError as e:print(e.stderr);raise
r=json.loads(s)
for mode in ("desktop","mobile"):
 d=r[mode];print(f"{mode}: {d['parts']} peças; {d['rays']} raios sem obstrução; câmera máxima {d['maxCamera']:.1f} studs")
if args.export:args.export.write_text(json.dumps(r))
