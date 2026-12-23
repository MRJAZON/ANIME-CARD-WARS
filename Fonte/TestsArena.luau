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
 for _,profile in ipairs({"Referência","Progressão"}) do
  local legacy=R.new(Config.make(profile))
  for _,side in ipairs(legacy.players) do assert(side.hpAtual==12 and side.hpMaximo==12) end
 end
 -- Alternância autoritativa em toda a partida, inclusive nas expansões.
 local initiative=fresh()
 local expected={1,2,2,1,1,2,2,1,1,2,2,1,1,2,2,1,1,2,2,1}
 for step,owner in ipairs(expected) do
  assert(initiative.turn==owner and initiative.round==math.ceil(step/2))
  local rev=initiative.rev
  assert(not R.apply(initiative,3-owner,rev,{kind="endTurn"}))
  local a,b=initiative.players[1],initiative.players[2]
  local mana,hand=a.mana,#a.hand
  act(initiative,{kind="endTurn"})
  assert(not R.apply(initiative,owner,rev,{kind="endTurn"}))
  if initiative.choosing~=0 then selectWorlds(initiative) end
  if step%2==1 then assert(a.mana==mana and #a.hand==hand and b.mana==mana and #b.hand==hand)
  else assert(a.mana==mana+a.granted and #a.hand==hand+3 and b.mana==a.mana and #b.hand==#a.hand) end
 end
 table.insert(passed,"Iniciativa R1–R10, turno exclusivo, uma compra e um ganho por rodada, expansão e replay")
 assert(C.cards["Sasuke@8:1"].atk==5 and C.cards["Sasuke@8:1"].pv==2)
 assert(C.cards["Yuna@5:1"].atk==0 and C.cards["Yuna@5:1"].pv==4 and C.cards["Yuna@5:1"].heal==3)
 assert(C.cards["Akari@1:4"].atk==7 and C.cards["Akari@1:4"].pv==7)
 assert(C.cards["Teuchi@2:1"].shieldAmount==3)
 table.insert(passed,"Sasuke 5/2, Tsunade 0/4, Gaara Beast 7/7, escudo Teuchi 3")
 local powers=fresh();local owner,foe=powers.players[1],powers.players[2]
 owner.power="Ruptura";owner.mana=20;foe.hpAtual=40
 act(powers,{kind="power"})
 assert(owner.mana==10 and foe.hpAtual==28 and powers.winner==0)
 assert(not R.apply(powers,1,powers.rev,{kind="power"}))
 local powerResult=assert(assert(powers.lastEvent).results)[1]
 assert(powerResult.before==40 and powerResult.after==28 and powerResult.direct)
 for _=1,3 do advance(powers) end
 if powers.turn==2 then act(powers,{kind="endTurn"}) end
 act(powers,{kind="power"});assert(foe.hpAtual==16)
 table.insert(passed,"Ruptura 12 HP por 10 mana, evento correto, recarga preservada")
 local fusionGame=fresh();local fusionSide=fusionGame.players[1]
 fusionSide.mana=0;fusionSide.hand={"Akari@1:1","Rei@2:1","Rei@2:2"}
 for i=1,2 do
  local rev=fusionGame.rev
  act(fusionGame,{kind="fusion",card=if i==1 then 1 else 2,second=if i==1 then 2 else 1})
  assert(fusionSide.mana==i and #fusionSide.hand==3-i)
  assert(not R.apply(fusionGame,1,rev,{kind="fusion",card=1,second=2}))
 end
 assert(fusionSide.hand[1]=="Akari@1:3" and fusionSide.spent==0)
 assert(not R.apply(fusionGame,1,fusionGame.rev,{kind="fusion",card=1,second=1}) and fusionSide.mana==2)
 table.insert(passed,"Fusão em cadeia concede +1 por fusão válida, sem gasto ou prêmio duplicado")
 local capGame=fresh()
 local healer=capGame.players[1]
 healer.power="Aurora";healer.mana=7;healer.hpAtual=39
 act(capGame,{kind="power"})
 assert(healer.hpAtual==40 and healer.hpMaximo==40)
 table.insert(passed,"Arena com teto de cura em 40 HP; perfis legados seguem em 12 HP")
 local novice=fresh()
 assert(Bot.choose(novice,"facil").kind=="summon")
 act(novice,Bot.choose(novice,"facil"));act(novice,Bot.choose(novice,"facil"))
 assert(novice.players[1].entries==2 and novice.players[1].mana==1)
 assert(Bot.choose(novice,"facil").kind=="endTurn")
 assert(Bot.choose(novice,"normal").kind=="summon")
 assert(R.check(novice,1,Bot.choose(novice,"normal"))==nil)
 table.insert(passed,"Fácil reduz o ritmo voluntariamente; terceira invocação continua legal pelas regras")
 local g=fresh();local p=g.players[1]
 assert(p.hpAtual==40 and p.hpMaximo==40 and g.players[2].hpAtual==40 and g.players[2].hpMaximo==40)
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
 act(g,{kind="fusion",card=1,second=3});assert(#p.hand==3 and p.hand[3]==id and p.mana==4)
 assert(C.cards[id].cost==2 and C.cards[id].world==p.worlds[1])
 act(g,{kind="summon",card=3,lane=4});assert(p.mana==2)
 assert(not R.apply(g,1,g.rev,{kind="power"}))
 assert(C.fusion("Akari@1:2","Rei@2:2")=="Akari@1:3")
 assert(C.fusion("Akari@1:3","Rei@2:3")=="Akari@1:4")
 assert(not C.fusion("Akari@1:4","Goro@2:4"))
 assert(not C.fusion("Akari@1:1","Goro@2:2"))
 assert(not C.fusion("Akari@1:1","Goro@2:1"))
 table.insert(passed,"Fusão +1 mana, consumo de duas cartas, preview, evolução antecipada e custo de invocação")
 g=fresh();p=g.players[1]
 for _=1,4 do advance(g) end
 local other=g.players[2];other.hpAtual=4
 act(g,{kind="power"});assert(g.winner==1 and other.hpAtual==0 and p.mana==7 and p.spent==10)
 assert(not R.apply(g,1,g.rev,{kind="endTurn"}));table.insert(passed,"Poder Base: custo, dano letal, bloqueio após vitória")
 g=fresh();p=g.players[1];p.power="Meteoro"
 for _=1,3 do advance(g) end
 assert(g.turn==2);act(g,{kind="endTurn"});assert(g.turn==1)
 local enemy=g.players[2];enemy.field[1]={id=enemy.hand[1],owner=2,lane=1,pv=2,born=1,acted=0,farmed=0}
 act(g,{kind="power"});assert(not enemy.field[1] and p.mana==4)
 p.mana=20;assert(not R.apply(g,1,g.rev,{kind="power"}))
 p.field[1]={id="Yuna@1:1",owner=1,lane=1,pv=5,born=1,acted=0,farmed=0}
 p.field[2]={id="Goro@1:1",owner=1,lane=2,pv=2,born=1,acted=0,farmed=0}
 act(g,{kind="support",lane=1,target=2});assert(p.field[2].pv==4 and not R.ready(g,p.field[1]))
 p.power="Aurora";p.powerRound=0;p.hpAtual=7;p.field[2].pv=1
 act(g,{kind="power"});assert(p.hpAtual==16 and p.field[2].pv==4 and p.mana==13)
 table.insert(passed,"Meteoro em área, Aurora, recarga e suporte de cura com consumo de ação")
 g=fresh();p=g.players[1];local e=g.players[2]
 p.field[4]={id="Akari@1:1",owner=1,lane=4,pv=2,born=0,acted=0,farmed=0}
 e.field[5]={id="Goro@1:1",owner=2,lane=5,pv=1,born=0,acted=0,farmed=0}
 e.field[6]={id="Goro@1:1",owner=2,lane=6,pv=6,born=0,acted=0,farmed=0}
 assert(R.defender(g,2,4)==5 and R.check(g,1,{kind="attack",lane=4,target=6}))
 act(g,{kind="attack",lane=4,target=5});assert(R.defender(g,2,4)==6 and e.hpAtual==e.hpMaximo)
 table.insert(passed,"Fileiras independentes, defesa por profundidade e ataque validado")
 g=fresh();local actions=0
 while g.winner==0 and actions<1500 do
  if g.choosing~=0 then selectWorlds(g) end
  act(g,Bot.choose(g));actions+=1
 end
 assert(g.winner~=0 and g.players[3-g.winner].hpAtual==0)
 table.insert(passed,"Duelo de bots concluído por HP em "..actions.." ações")
 local function key(a:T.Action):string
  return table.concat({a.kind,tostring(a.lane),tostring(a.card),tostring(a.second),tostring(a.target),tostring(a.target2),tostring(a.uid),tostring(a.targetUid),tostring(a.targetOwner),tostring(a.uid2)},":")
 end
 local levels:{Bot.Difficulty}={"facil","normal","dificil"}
 local function duel(left:Bot.Difficulty,right:Bot.Difficulty):(string,number,number)
  local game=fresh()
  local trace:{string}={}
  for n=1,600 do
   if game.choosing~=0 then selectWorlds(game) end
   local level=if game.turn==1 then left else right
   local selected=Bot.choose(game,level)
   local rival=game.players[3-game.turn]
   local hand,deck,offered,unseen,picks=rival.hand,rival.deck,rival.offered,rival.unseen,rival.picks
   rival.hand={"desconhecida"};rival.deck={"outra"};rival.offered={8};rival.unseen={7};rival.picks={6}
   assert(key(selected)==key(Bot.choose(game,level)),"Escolha depende de informação privada do rival")
   rival.hand,rival.deck,rival.offered,rival.unseen,rival.picks=hand,deck,offered,unseen,picks
   assert(R.check(game,game.turn,selected)==nil)
   trace[n]=key(selected)
   act(game,selected)
   if game.winner~=0 then
    assert(game.players[3-game.winner].hpAtual==0)
    return table.concat(trace,"|"),game.winner,n
   end
  end
  error("O duelo não terminou: "..left.."/"..right)
 end
 for i,left in ipairs(levels) do
  local right=levels[i%#levels+1]
  local trace,winner,steps=duel(left,right)
  assert(trace==duel(left,right),"Trajetória do bot não é reproduzível")
  table.insert(passed,left.." x "..right..": vencedor "..winner..", "..steps.." ações válidas e reproduzíveis")
  local reverse,reverseWinner,reverseSteps=duel(right,left)
  assert(reverse==duel(right,left),"Trajetória invertida não é reproduzível")
  table.insert(passed,right.." x "..left..": vencedor "..reverseWinner..", "..reverseSteps.." ações válidas e reproduzíveis")
 end
 local tactical=fresh()
 tactical.round=2
 local tacticalOwn,tacticalRival=tactical.players[1],tactical.players[2]
 tacticalOwn.hand={};tacticalOwn.mana=0
 tacticalOwn.field[1]={id="Akari@1:1",uid=1,owner=1,lane=1,pv=2,born=1,acted=0,farmed=0}
 tacticalOwn.field[2]={id="Goro@1:1",uid=2,owner=1,lane=2,pv=6,born=1,acted=0,farmed=0}
 tacticalRival.field[1]={id="Goro@1:1",uid=3,owner=2,lane=1,pv=1,born=1,acted=0,farmed=0}
 local ordinary=Bot.choose(tactical,"normal")
 local strategic=Bot.choose(tactical,"dificil")
 assert(ordinary.kind=="attack" and ordinary.lane==1)
 assert(strategic.kind=="attack" and strategic.lane==2)
 act(tactical,strategic)
 assert(not tacticalRival.field[1] and R.ready(tactical,tacticalOwn.field[1]))
 local follow=Bot.choose(tactical,"dificil")
 act(tactical,follow)
 assert(tacticalRival.hpAtual==tacticalRival.hpMaximo-4)
 table.insert(passed,"Difícil limpa a guarda com 1 ATK e preserva 4 ATK para o golpe direto")
 local crowded=fresh()
 for _=1,10000 do table.insert(crowded.players[1].hand,"Akari@1:1") end
 for _,level in ipairs(levels) do
  local action=Bot.choose(crowded,level)
  assert(R.check(crowded,1,action)==nil)
 end
 table.insert(passed,"Todos os níveis validam uma decisão mesmo com 10 mil cartas extras")
 return passed
end
return {run=run}
