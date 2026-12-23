--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local C=require(script.Parent.CardCatalog)
local Config=require(script.Parent.Config)
local Preview=require(script.Parent.PreviaCombate)
local Bot=require(script.Parent.BotAI)
local function fresh():T.Match
 local g=R.new(Config.make("Arena","Desativada"));for i=1,2 do assert(R.selectWorlds(g,i,g.rev,2,7,"Meteoro")) end
 g.round=3;return g
end
local function place(g:T.Match,owner:number,lane:number,id:string):T.Unit
 g.serial+=1;local card=C.cards[id]
 local u:T.Unit={id=id,owner=owner,lane=lane,pv=card.pv,born=1,acted=0,farmed=0,uid=g.serial}
 g.players[owner].field[lane]=u;return u
end
local function act(g:T.Match,a:T.Action)
 local ok,msg=R.apply(g,g.turn,g.rev,a);assert(ok,msg)
end
local function deny(g:T.Match,a:T.Action)
 local rev=g.rev;assert(not R.apply(g,g.turn,rev,a));assert(g.rev==rev)
end
local function pass(g:T.Match)
 act(g,{kind="endTurn"})
 if g.choosing~=0 then
  for actor=1,2 do assert(R.selectWorlds(g,actor,g.rev,g.players[actor].offered[1])) end
 end
end
local function round(g:T.Match) pass(g);pass(g) end
local function run():{string}
 local tests:{string}={}
 local defs={{"Teuchi@2:1",2,"Suporte",1,5},{"Sasori@1:1",1,"Defensiva",2,6},{"KillerBee@6:1",6,"Ofensiva",4,4},{"Jiraya@5:1",5,"Ofensiva",3,3},{"Sasuke@8:1",8,"Ofensiva",5,2},{"Tobi@8:1",8,"Ofensiva",4,3},{"Konan@7:1",7,"Ofensiva",4,3},{"Kaguya@7:1",7,"Suporte",0,4},{"Shikamaru@4:1",4,"Suporte",0,4},{"Hashirama@4:1",4,"Defensiva",1,6},{"Madara@3:1",3,"Ofensiva",5,2},{"Orochimaru@3:1",3,"Ofensiva",4,3}} :: {{any}}
 for _,d in ipairs(defs) do local c=C.cards[d[1]];assert(c and c.cost==1 and c.world==d[2] and c.category==d[3] and c.atk==d[4] and c.pv==d[5] and c.nextId==nil and not C.fusion(d[1],d[1])) end
 for world=1,8 do
  local g=fresh();local p=g.players[1];p.worlds={world};p.hand={};C.deal(p,1,0)
  assert(#p.hand==2 and p.hand[1]~=p.hand[2]);for _,id in ipairs(p.hand) do assert(C.cards[id].series=="Naruto" and C.cards[id].world==world) end
 end
 table.insert(tests,"12 fichas T1, afinidade, classes/atributos, sem evolução inventada; 2 famílias nomeadas de abertura em cada mundo")
 local g=fresh();local teuchi=place(g,1,1,"Teuchi@2:1");local ally=place(g,1,4,"Akari@2:1");local enemy=place(g,2,4,"Madara@3:1")
 act(g,{kind="attack",lane=1,target=1});assert(teuchi.acted==3)
 act(g,{kind="support",lane=1,target=4});assert(ally.shield==3 and teuchi.supportRound==3 and teuchi.acted==3 and ally.pv==3)
 deny(g,{kind="support",lane=1,target=4});deny(g,{kind="support",lane=1,target=4,targetOwner=2})
 pass(g);act(g,{kind="attack",lane=4,target=4});assert(ally.pv==1 and not ally.shield and enemy.acted==3)
 local r=assert(assert(g.lastEvent).results)[1];assert(r.absorbed==3 and r.before-r.after==2)
 pass(g);assert(g.round==4 and g.turn==2);pass(g);deny(g,{kind="support",lane=1,target=4});pass(g)
 act(g,{kind="support",lane=1,target=4});assert(ally.shield==3);assert(R.check(g,1,{kind="attack",lane=1,target=1})==nil)
 table.insert(tests,"Teuchi escudo 3, independente do ataque, recarga duas rodadas, absorção/excedente, sem duplicação")
 g=fresh();teuchi=place(g,1,1,"Teuchi@2:1");ally=place(g,1,4,"Akari@2:1");act(g,{kind="support",lane=1,target=4});pass(g)
 g.players[2].mana=8;act(g,{kind="power"});assert(ally.pv==3 and not ally.shield);local hit=assert(assert(g.lastEvent).results);local found=false
 for _,v in ipairs(hit) do if v.uid==ally.uid then assert(v.absorbed==3);found=true end end;assert(found)
 table.insert(tests,"Escudo absorve também o Poder Base Meteoro, sem cura indevida")
 g=fresh();local kaguya=place(g,1,7,"Kaguya@7:1");ally=place(g,1,4,"Akari@2:1")
 deny(g,{kind="attack",lane=7,target=7});act(g,{kind="support",lane=7,target=4});assert(ally.buffAttack==2 and ally.buffUntil==5 and kaguya.acted==3)
 local hp=g.players[2].hpAtual;act(g,{kind="attack",lane=4,target=4});assert(g.players[2].hpAtual==hp-5)
 round(g);pass(g);deny(g,{kind="support",lane=7,target=4});act(g,{kind="attack",lane=4,target=4});assert(g.players[2].hpAtual==hp-10)
 pass(g);assert(not ally.buffUntil and not ally.buffAttack);act(g,{kind="attack",lane=4,target=4});assert(g.players[2].hpAtual==hp-13)
 table.insert(tests,"Kaguya +2 ATK no round atual e seguinte, sem empilhar, expira, não ataca nem cura")
 g=fresh();local shika=place(g,1,7,"Shikamaru@4:1");enemy=place(g,2,4,"Madara@3:1");local other=place(g,2,1,"Sasuke@8:1")
 deny(g,{kind="attack",lane=7,target=7});deny(g,{kind="support",lane=7,target=4,targetOwner=1})
 act(g,{kind="support",lane=7,target=4,targetOwner=2});assert(enemy.blockedRound==4 and shika.channelUntil==5 and shika.channelTargetUid==enemy.uid)
 deny(g,{kind="support",lane=7,target=1,targetOwner=2});pass(g);act(g,{kind="attack",lane=4,target=4});pass(g)
 deny(g,{kind="attack",lane=4,target=4});act(g,{kind="attack",lane=1,target=1});assert(other.acted==4)
 pass(g);deny(g,{kind="support",lane=7,target=1,targetOwner=2});pass(g)
 assert(not enemy.blockedRound and not shika.channelUntil);act(g,{kind="support",lane=7,target=1,targetOwner=2});assert(other.blockedRound==6)
 table.insert(tests,"Shikamaru bloqueia apenas o ataque do alvo na rodada seguinte e não sustenta duas possessões")
 -- Bots and previews use the same authoritative targets, including enemy support.
 g=fresh();teuchi=place(g,1,1,"Teuchi@2:1");ally=place(g,1,4,"Akari@2:1");g.players[1].hand={};g.players[1].mana=0
 local options=R.options(g,1,1,"support");assert(#options==1 and options[1].uid==ally.uid)
 local estimate=assert(Preview.describe(g,1,1,"support",options[1]));assert(estimate.text=="+3 ESCUDO" and not estimate.uncertain)
 assert(R.check(g,1,Bot.choose(g,"normal"))==nil);act(g,{kind="support",lane=1,target=4});pass(g)
 enemy=place(g,2,4,"Madara@3:1");options=R.options(g,2,4,"attack");estimate=assert(Preview.describe(g,2,4,"attack",options[1]))
 assert(estimate.minimum==5 and estimate.maximum==5 and string.find(estimate.text,"escudo 3",1,true))
 g=fresh();shika=place(g,1,7,"Shikamaru@4:1");enemy=place(g,2,4,"Madara@3:1");g.players[1].hand={};g.players[1].mana=0
 local function botCheck(a:T.Action) assert(a.kind=="support" and a.targetOwner==2 and a.targetUid==enemy.uid and not R.check(g,1,a)) end
 botCheck(Bot.choose(g,"facil"));botCheck(Bot.choose(g,"normal"));botCheck(Bot.choose(g,"dificil"))
 table.insert(tests,"Prévia sem mutação respeita escudo; todos os bots podem escolher possessão inimiga legal")
 return tests
end
return {run=run}
