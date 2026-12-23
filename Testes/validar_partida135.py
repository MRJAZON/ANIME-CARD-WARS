"""Round trip XML -> preparação do servidor -> cópias do cliente em Lune."""
from bancada import init,env,adapt,run_luau
from fixture_r6 import script as r6
def prepare(name,s):
 s=adapt(name,s)
 if name in ('PrepararTropas','TropasAnime'):
  s=s.replace('local RS=game:GetService("ReplicatedStorage")','local RS=require("./RS")')
 return s
def test(code):
 run_luau(init.replace('p.Size*=factor;', 'for _,a in p:GetChildren() do if a:IsA("Attachment") then a.CFrame+=a.CFrame.Position*(factor-1) end end; p.Size*=factor;')+code,'lune',env,prepare,fixtures={'RS':setup})
setup='''
local rs=Instance.new("Folder")
local pack=rb.deserializeModel(require("@lune/fs").readFile("AnimeCarss-Modelos3D-v135.rbxmx"))[1]
pack.Parent=rs
return rs
'''
start='''
local rs=require("./RS")
local pack=rs.AnimeCarssModelosV135
local A=require("./TropasAnime")
local function check(entry,m)
 assert(m:IsA("Model") and m.Archivable and m:GetAttribute("AnimeKey")==entry.key)
 local src=require("./Originais").get(entry.key)
 local parts=src:GetChildren()
 assert(#parts==#m:GetChildren())
 for i,p in m:GetChildren() do
  local ref=parts[i]
  assert(p.Anchored and not p.CanCollide and not p.CanTouch and not p.CanQuery)
  assert(p.Name==ref.Name and p.Shape==ref.Shape and p.Material==ref.Material and p:GetAttribute("AnimeJoint")==ref:GetAttribute("AnimeJoint"))
  assert((p.Size-ref.Size).Magnitude<.0001 and (p.CFrame.Position-ref.CFrame.Position).Magnitude<.0001)
  assert((p.CFrame.UpVector-ref.CFrame.UpVector).Magnitude<.0001 and (p.CFrame.LookVector-ref.CFrame.LookVector).Magnitude<.0001,tostring(p.CFrame).." vs "..tostring(ref.CFrame))
  assert(p.Color:ToHex()==ref.Color:ToHex(),p.Color:ToHex().." "..ref.Color:ToHex())
  for _,a in ref:GetChildren() do assert((p[a.Name].CFrame.Position-a.CFrame.Position).Magnitude<.0001) end
 end
 return #parts
end
local entries=require("./Elenco")
print("Gaara",check(entries[5],pack.GaaraShippuden.Model.Gaara_Shippuden))
'''
test(start+'''
local function folder(parent,name)
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local troops=folder(folder(rs,"Assets"),"Troops")
local old=Instance.new("Model");old.Name=entries[5].model
Instance.new("Part").Parent=old
old.Parent=folder(folder(troops,entries[5].key),"Model")
assert(A.template(entries[5].id)~=old)
local displaced=pack.GaaraShippuden.Model.Gaara_Shippuden
displaced.WorldPivot=home
displaced:PivotTo(CFrame.new(32,14,-50)*CFrame.Angles(0,1.2,0))
local prepare=require("./PrepararTropas")
prepare.prepare();prepare.prepare()
assert(old.Parent==pack.Preservados)
-- No Lune, barrar uma placa e verificar o caminho prioritário com os volumes do GLB.
local dummy=Instance.new("Model");dummy.Name="Naruto_Sage_R6";dummy.Parent=troops.NarutoSage.Model
Instance.new("Part").Parent=dummy
assert(not A.template(entries[2].id))
dummy:Destroy()
''' + r6[r6.index("local L=require"):] + '''
model:SetAttribute("AnimeYawDegrees",0)
for _,part in parts do model[part.nome]:SetAttribute("AnimeJoint",part.junta) end
model.Name="Naruto_Sage_R6";model.Parent=troops.NarutoSage.Model
assert(A.template(entries[2].id)==model)
local sage=F.make(target,entries[2].id,1.25,false)
assert(sage.anime and sage.anime.available)
F.pose(sage,home,0,0,0,0)
local palm=F.emitter(sage,"RightHand")
F.pose(sage,home,1,0,0,0,require("./Cinematica").impact)
assert((F.emitter(sage,"RightHand")-palm).Magnitude>.1)
print("R6 em volumes de teste, 12 segmentos, 8456 triângulos decodificados e mão móvel")
local R=require("./Regras")
local config=require("./Config")
local C=require("./CardCatalog").cards
local stage=require("./Encenacao")
local function act(g,a)
 local ok,msg=R.apply(g,g.turn,g.rev,a);assert(ok,msg)
end
local function choose(g,a,b)
 for i=1,2 do assert(R.selectWorlds(g,i,g.rev,a,b,"Ruptura")) end
end
local g=R.new(config.make("Arena"))
choose(g,1,6)
for i=1,2 do
 local p=g.players[i]
 assert(p.hand[1]==entries[5].id)
 local hand=F.make(target,p.hand[1],1,true)
 F.pose(hand,home,0,0,0,0)
 local mana=p.mana
 act(g,{kind="summon",card=1,lane=1})
 assert(p.mana==mana-1 and #p.hand==3 and p.field[1].id==entries[5].id)
 local board=F.make(target,p.field[1].id,.74,false)
 assert(hand.model~=board.model and board.model:GetAttribute("AnimePack")==135)
 F.pose(board,home,0,0,0,0)
 hand.model:Destroy()
 act(g,{kind="endTurn"})
end
act(g,{kind="attack",lane=1,target=1})
assert(not g.players[2].field[1] and g.lastEvent.card==entries[5].id and #g.lastEvent.results==1)
print("Arena, turno dos dois lados, mão, invocação, gasto e abate",g.rev)
local seen={}
for _,world in {1,2,5,6} do
 for pos=1,2 do
  local match=R.new(config.make("Arena"))
  local other=if world==1 then 2 else 1
  choose(match,if pos==1 then world else other,if pos==1 then other else world)
  for round=1,13 do
   for i=1,2 do
    for _,id in match.players[i].hand do seen[id]=true end
    act(match,{kind="endTurn"})
   end
   if match.choosing~=0 then choose(match,if round==4 then 3 else 4,nil) end
  end
 end
end
local n=0
for _,entry in entries do
 assert(C[entry.id].visual==entry.key)
 assert(if entry.exclusive then not seen[entry.id] else seen[entry.id],entry.key)
 if entry.key=="NarutoSage" then
  for _,name in {"SageDados","SageLocal"} do
   assert(troops.NarutoSage.Model[name].Source==require("@lune/fs").readFile("Fonte/"..name..".luau"))
  end
  continue
 end
 local m=troops[entry.key].Model[entry.model]
 assert(A.template(entry.id)==m,entry.key)
 n+=check(entry,m)
 for _,sign in {-1,1} do
  local base=CFrame.new(4,2,sign*6)*CFrame.Angles(0,if sign==1 then math.pi else 0,0)
  local rig=F.make(target,entry.id,require("./PosicoesArena").troopScale*(1+.065*math.max(0,C[entry.id].cost-1)),false)
  F.pose(rig,base,0,0,0,0)
  local head=rig.skeleton.nodes.Head.items[1].part
  local begin=head.CFrame
  assert((begin.Position-base.Position).Magnitude<5)
  F.pose(rig,base,.91,0,0,0)
  assert(head.CFrame~=begin)
  local move=stage.new(entry.key,if entry.atk==0 then "support" else "attack",base.Position,V(4,2,-sign*6),V(0,0,-sign),if entry.exclusive then 2 else 1,false)
  for _,t in {0,move.plan.prepare,move.plan.contact,move.plan.duration} do
   local s=stage.stage(move,t);F.pose(rig,s.base,t,0,0,0,nil,s.act)
   assert(head.CFrame.Position.Magnitude<30)
  end
  F.pose(rig,base,0,0,0,0);assert((head.CFrame.Position-begin.Position).Magnitude<.0001)
  rig.model:Destroy()
 end
end
print("14 cartas vistas em rodadas normais, Shukaku exclusivo, peças conferidas",n)

local Bot=require("./BotAI")
local actions,animated=0,0
for _,worlds in {{1,6,5,2},{5,1,6,2},{6,5,1,2}} do
 local match=R.new(config.make("Arena"))
 choose(match,worlds[1],worlds[2])
 local scene=Instance.new("Folder")
 local active={}
 for step=1,500 do
  if match.winner~=0 then break end
  if match.choosing~=0 then choose(match,if match.round==5 then worlds[3] else worlds[4],nil) end
  local action=Bot.choose(match)
  local actor=match.turn
  local source=action.lane and match.players[actor].field[action.lane]
  local rig=source and active[source.uid]
  act(match,action);actions+=1
  if rig and (action.kind=="attack" or action.kind=="banish" or action.kind=="transform" or action.kind=="support") then
   local event=assert(match.lastEvent)
   local move=stage.new(rig.key,action.kind,V(0,0,0),V(0,0,5),Vector3.zAxis,#event.results,false)
   local s=stage.stage(move,move.plan.contact)
   F.pose(rig,s.base,step,0,0,0,nil,s.act);animated+=1
  end
  local keep={}
  for i,p in match.players do
   for lane,u in p.field do
    local k=C[u.id].visual
    if not k then continue end
    assert(k~="NarutoSage","Esta partida requer o R6 do lugar")
    local r=active[u.uid]
    if not r or r.model.Name~=u.id then
     if r then r.model:Destroy() end
     r=F.make(scene,u.id,1,false);active[u.uid]=r
    end
    assert(r.key==k and not r.missing)
    keep[u.uid]=true
    F.pose(r,CFrame.new(lane,0,i*5),step+.37*u.uid,0,0,0)
   end
  end
  for uid,r in active do if not keep[uid] then r.model:Destroy();active[uid]=nil end end
 end
 assert(match.winner~=0)
 scene:Destroy()
end
assert(animated>0)
print("Três partidas completas BotAI × BotAI",actions,"ações",animated,"contatos das esculturas")
''')
