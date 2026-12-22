--!strict
local R=require(script.Parent.Regras)
local T=require(script.Parent.Types)
local Config=require(script.Parent.Config)
local C=require(script.Parent.CardCatalog)
local W=require(script.Parent.Mundos)
local Bot=require(script.Parent.BotAI)
local function run():{string}
 local passed:{string}={}
 local function act(g:T.Match,a:T.Action)
  local ok,msg=R.apply(g,g.turn,g.rev,a);assert(ok,msg)
 end
 local function selectWorlds(g:T.Match)
  local required=W.count(g.round)
  for actor=1,2 do
   local o=g.players[actor].offered
   local rev=g.rev
   assert(not R.selectWorlds(g,actor,rev,99,nil,"Meteoro"))
   if required==2 then assert(not R.selectWorlds(g,actor,rev,o[1],o[1],"Meteoro")) end
   assert(R.selectWorlds(g,actor,rev,o[1],if required==2 then o[2] else nil,if actor==1 then "Ruptura" else "Aurora"))
   assert(not R.selectWorlds(g,actor,rev,o[1],nil,"Meteoro"))
  end
 end
 local function fresh():T.Match
  local g=R.new(Config.make("Arena"));assert(g.lanes==0 and #g.players[1].hand==0);selectWorlds(g);return g
 end
 local function advance(g:T.Match)
  act(g,{kind="endTurn"});act(g,{kind="endTurn"});if g.choosing~=0 then selectWorlds(g) end
 end
 local g=fresh();local p=g.players[1]
 assert(g.lanes==12 and #p.hand==4 and p.mana==3 and p.power=="Ruptura")
 assert(not R.apply(g,2,g.rev,{kind="endTurn"}))
 assert(not R.apply(g,1,g.rev,{kind="summon",card=1,lane=7}))
 local keep=p.hand[4]
 act(g,{kind="summon",card=1,lane=6});assert(p.mana==2 and p.spent==1 and p.field[6])
 local unit=p.field[6];advance(g);assert(p.field[6]==unit and p.hand[3]==keep and p.mana==5 and #p.hand==6)
 table.insert(passed,"Abertura: 12 posições, afinidade, gasto, mão e unidade preservadas")
 g=fresh();p=g.players[1]
 local balance={3,6,9,12,17,20,27,30,39,42,45,48,51,54}
 for rd=1,14 do
  assert(g.round==rd and p.mana==balance[rd] and #p.hand==4+3*(rd-1))
  assert(#p.worlds==(if rd>=9 then 4 elseif rd>=5 then 3 else 2))
  assert(g.lanes==#p.worlds*6)
  local newTier=0
  for i,id in ipairs(p.hand) do
   local card=C.cards[id]
   assert(table.find(p.worlds,assert(card.world)) and card.cost<=C.maxTier(rd))
   if i>#p.hand-3 and card.cost==C.maxTier(rd) then newTier+=1 end
  end
  if rd==3 then assert(newTier==2) elseif rd==5 or rd==9 then assert(newTier==1) end
  if rd<14 then advance(g) end
 end
 assert(g.winner==0);table.insert(passed,"Rodadas 1–14: mana, três compras, tipos exatos, 2/3/4 mundos, sem fim automático")
 g=fresh();p=g.players[1]
 assert(not R.apply(g,1,g.rev,{kind="fusion",card=1,second=1}))
 p.hand={"Akari@1:1","Goro@1:1","Rei@2:1","Yuna@2:1"}
 local id=C.fusion(p.hand[1],p.hand[3]);assert(id)
 act(g,{kind="fusion",card=1,second=3});assert(#p.hand==3 and p.hand[3]==id and p.mana==3)
 assert(C.cards[id].cost==2 and C.cards[id].world==p.worlds[1])
 act(g,{kind="summon",card=3,lane=4});assert(p.mana==1)
 assert(not R.apply(g,1,g.rev,{kind="power"}))
 assert(C.fusion("Akari@1:2","Rei@2:2")=="Akari@1:3")
 assert(C.fusion("Akari@1:3","Rei@2:3")=="Akari@1:4")
 assert(not C.fusion("Akari@1:4","Goro@2:4"))
 assert(not C.fusion("Akari@1:1","Goro@2:2"))
 assert(not C.fusion("Akari@1:1","Goro@2:1"))
 table.insert(passed,"Fusão gratuita, consumo de duas cartas, preview, evolução antecipada e custo de invocação")
 g=fresh();p=g.players[1]
 for _=1,4 do advance(g) end
 local other=g.players[2];other.hpAtual=4
 act(g,{kind="power"});assert(g.winner==1 and other.hpAtual==0 and p.mana==7 and p.spent==10)
 assert(not R.apply(g,1,g.rev,{kind="endTurn"}));table.insert(passed,"Poder Base: custo, dano letal, bloqueio após vitória")
 g=fresh();p=g.players[1];p.power="Meteoro"
 for _=1,3 do advance(g) end
 local enemy=g.players[2];enemy.field[1]={id=enemy.hand[1],owner=2,lane=1,pv=2,born=1,acted=0,farmed=0}
 act(g,{kind="power"});assert(not enemy.field[1] and p.mana==4)
 p.mana=20;assert(not R.apply(g,1,g.rev,{kind="power"}))
 p.field[1]={id="Yuna@1:1",owner=1,lane=1,pv=5,born=1,acted=0,farmed=0}
 p.field[2]={id="Goro@1:1",owner=1,lane=2,pv=2,born=1,acted=0,farmed=0}
 act(g,{kind="support",lane=1,target=2});assert(p.field[2].pv==4 and not R.ready(g,p.field[1]))
 p.power="Aurora";p.powerRound=0;p.hpAtual=7;p.field[2].pv=1
 act(g,{kind="power"});assert(p.hpAtual==11 and p.field[2].pv==3 and p.mana==13)
 table.insert(passed,"Meteoro em área, Aurora, recarga e suporte de cura com consumo de ação")
 g=fresh();p=g.players[1];local e=g.players[2]
 p.field[4]={id="Akari@1:1",owner=1,lane=4,pv=2,born=0,acted=0,farmed=0}
 e.field[5]={id="Goro@1:1",owner=2,lane=5,pv=1,born=0,acted=0,farmed=0}
 e.field[6]={id="Goro@1:1",owner=2,lane=6,pv=6,born=0,acted=0,farmed=0}
 assert(R.defender(g,2,4)==5 and R.check(g,1,{kind="attack",lane=4,target=6}))
 act(g,{kind="attack",lane=4,target=5});assert(R.defender(g,2,4)==6 and e.hpAtual==12)
 table.insert(passed,"Fileiras independentes, defesa por profundidade e ataque validado")
 g=fresh();local actions=0
 while g.winner==0 and actions<1500 do
  if g.choosing~=0 then selectWorlds(g) end
  act(g,Bot.choose(g));actions+=1
 end
 assert(g.winner~=0 and g.players[3-g.winner].hpAtual==0)
 table.insert(passed,"Duelo de bots concluído por HP em "..actions.." ações")
 return passed
end
return {run=run}
