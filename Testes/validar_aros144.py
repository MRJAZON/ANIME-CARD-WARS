"""Regressão dos seis aros por bioma e por lado. Lune: regras e instâncias; não rasteriza o Studio."""
from offline import run_luau
from fixture_r6 import prefix
def prep(n,code):
 if n in ('SlotFeedback','Marcadores'):
  code=code.replace('local F=require("./Figuras")','''local F={}
function F.part(parent,name,size,pose,color)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=pose;p.Color=color
 p.CanQuery=false;p.CanCollide=false;p.CanTouch=false;p.Parent=parent;return p
end''')
 return code
print(run_luau(r'''
local R=require("./Regras")
local Config=require("./Config")
local W=require("./Mundos")
local C=require("./CardCatalog").cards
local P=require("./PosicoesArena")
local B=require("./Biomas")
local S=require("./SlotFeedback")
local count=0
for world=1,8 do
 for owner=1,2 do
  local g=R.new(Config.make("Arena"))
  g.choosing=0;g.lanes=24;g.turn=owner
  local p=g.players[owner];p.worlds={world};p.hand={"Akari@"..world..":1"};p.mana=20;p.entries=0
  p.field={};p.away={}
  assert(C[p.hand[1]].world==world)
  local floor=Instance.new("Part")
  B.paint(floor,world);assert(floor.Transparency==0,"Piso translúcido: "..world)
  local markers={}
  local positions={}
  for row=1,2 do for depth=1,3 do
   local lane=W.pos(row,depth)
   local pad=Instance.new("Part")
   local x,z=P.offset(row,depth,owner)
   pad.CFrame=CFrame.new(x,P.padY,z);pad.Size=Vector3.new(P.slotWidth,.23,P.slotDepth)
   local mark=S.make(pad)
   local ok=R.check(g,owner,{kind="summon",lane=lane,card=1})==nil
   assert(ok,"Casa vazia bloqueada: "..world..":"..lane)
   S.set(mark,ok,false,false,false,true)
   assert(mark.gui.Enabled and mark.gui.AlwaysOnTop and mark.stroke.Enabled and not mark.outer.CanQuery)
   assert((mark.outer.CFrame.Position-pad.CFrame.Position).Y>P.top-P.padY)
   table.insert(markers,mark);positions[lane]=pad.CFrame.Position
   count+=1
  end end
  -- Todas as duas casas da primeira fileira (profundidade 1) estão presentes
  -- e com o mesmo atributo de camada das quatro da segunda/terceira.
  assert(#markers==6 and positions[1].Z==positions[4].Z)
  for i,m in ipairs(markers) do
   S.set(m,true,true,false,false,false)
   assert(m.gui.Enabled and not m.gui.AlwaysOnTop and m.second.Enabled)
   S.source(m,true);assert(not m.gui.AlwaysOnTop)
   S.set(m,false,false,false,false,true)
   assert(not m.gui.Enabled and not m.gui.AlwaysOnTop)
  end
 end
end
assert(count==96)
print("96 aros (8 biomas x 2 lados x 6 casas): regras, camada, piso opaco, sem colisão, seleção e cancelamento.")
''',cli='lune',prefix=prefix+'\nlocal UDim2,UDim=rb.UDim2,rb.UDim\n',prepare=prep,capture=True))
