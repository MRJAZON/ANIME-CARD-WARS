"""Percurso pelas regras públicas e leitura de marcadores sem emulação de tela."""
from offline import run_luau
run_luau('''
local R=require("./Regras")
local A=require("./Alvos")
local C=require("./Config")
local M=require("./Movimentos")
local H=require("./Habilidades")
local g=R.new(C.make("Arena"))
local function play(a)
 local ok,msg=R.apply(g,g.turn,g.rev,a)
 assert(ok,msg)
end
local function pass() play({kind="endTurn"}) end
local function nextRound() pass();pass() end
local function pick(a,b)
 for owner=1,2 do assert(R.selectWorlds(g,owner,g.rev,a,b,"Meteoro")) end
end
pick(2,1)
assert(g.lanes==12 and g.turn==1)
local p=g.players[1]
print("Abertura",table.concat(p.hand,", "),p.mana)
play({kind="fusion",card=1,second=2})
local sage=assert(table.find(p.hand,"Akari@2:2"))
play({kind="summon",lane=1,card=sage})
local unit=p.field[1]
assert(p.mana==1 and not R.ready(g,unit))
local function hit(hp)
 local s,err=A.begin(g,1,1,"attack");assert(not err,err)
 assert(not A.toggle(s,g,1,2,1))
 assert(s.target==1 and A.action(s,g,1).target==1)
 assert(not A.toggle(s,g,1,2,2) and #s.selected==1)
 local a=assert(A.action(s,g,1));assert(a.target==2 and a.targetUid==0)
 play(a)
 assert(g.players[2].hpAtual==hp and not A.action(s,g,1))
 assert(not R.apply(g,1,g.rev-1,a) and g.players[2].hpAtual==hp)
end
nextRound();hit(7);nextRound();hit(2);nextRound();nextRound()
assert(g.round==5 and g.choosing==1)
pick(6)
assert(g.lanes==18 and p.field[1]==unit and p.worlds[3]==6)
hit(0)
assert(g.winner==1 and g.lastEvent.results[1].before==2)
print("R5, fusão, Sábio, mudança de destino, expansão, derrota do segundo lado e repetição recusada",g.rev)
g=R.new(C.make("Arena"))
pick(2,1)
for i=1,8 do
 nextRound()
 if g.round==5 then pick(6) elseif g.round==9 then pick(5) end
end
assert(g.lanes==24 and table.concat(g.players[2].worlds,"")=="2165")
local cases=0
for _,form in ipairs(require("./Elenco")) do
 local key=form.key
 local states=assert(M.states[key])
 assert(states.ATTACK==(form.atk>0) and states.HEAL==(form.heal~=nil))
 assert(states.SUMMON==(form.id~=H.shukaku))
 assert(states.TRANSFORM==(form.id==H.shukaku or form.id==H.beast))
 assert(states.SPECIAL==(form.id==H.baryon))
 for _,small in ipairs({false,true}) do
  for _,action in ipairs({"attack","support","transform","banish"}) do
   if (action=="attack" and not states.ATTACK) or (action=="support" and not states.HEAL)
    or (action=="transform" and form.id~=H.beast) or (action=="banish" and not states.SPECIAL) then continue end
   local clock=M.plan(key,action,if form.id==H.shukaku then 2 else 1,small,key=="NarutoSage")
   assert(clock.prepare<clock.contact and clock.contact<clock.release and clock.release<clock.duration)
   assert(M.sample(clock,clock.contact)=="IMPACT" and M.sample(clock,clock.duration)=="IDLE")
   if key=="NarutoSage" and not small then assert(clock.contact==3.2 and clock.duration==4.5) end
   cases+=1
  end
 end
end
print("Expansão R9 e sequências em movimento normal e reduzido",cases)
g=R.new(C.make("Arena","Semente"))
require("./CenarioLocal").prepare(g)
play({kind="transform",lane=7});nextRound()
local samples={0,1,0,.5}
g.rng=function() return assert(table.remove(samples,1)) end
play({kind="attack",lane=7,target=13,target2=19})
local pair=g.lastEvent.results
assert(#pair==2 and pair[1].dodged and not pair[1].crit and pair[1].before==pair[1].after)
assert(pair[2].crit and not pair[2].dodged and pair[2].after==0)
print("Shukaku, esquiva e crítico independentes no mesmo evento")
''')
