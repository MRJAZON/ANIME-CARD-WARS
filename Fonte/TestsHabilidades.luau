--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local D=require(script.Parent.CardCatalog)
local C=D.cards
local H=require(script.Parent.Habilidades)
local Scenario=require(script.Parent.CenarioLocal)
local F=require(script.Parent.Fusao)
local Bot=require(script.Parent.BotAI)
local RPC=require(script.Parent.MatchRPC)
local Skills=require(script.Parent.LuckAndSkills)
local function act(g:T.Match,a:T.Action)
 local ok,msg=R.apply(g,g.turn,g.rev,a);assert(ok,msg)
end
local function reject(g:T.Match,a:T.Action)
 local rev=g.rev;local mana=g.players[g.turn].mana;local ev=g.lastEvent
 assert(not R.apply(g,g.turn,g.rev,a),a.kind)
 assert(rev==g.rev and g.players[g.turn].mana==mana and g.lastEvent==ev)
end
local function pass(g:T.Match) act(g,{kind="endTurn"}) end
local function nextRoundFor(g:T.Match,owner:number)
 local r=g.round
 while g.round==r or g.turn~=owner do pass(g) end
end
local function test():T.Match
 local g=R.new(Config.make("Arena"));Scenario.prepare(g);g.round=11;return g
end
local function results(g:T.Match):{T.Result} return assert(assert(g.lastEvent).results) end
local function run():{string}
 local out:{string}={}
 local g=test();local p=g.players[1];local enemy=g.players[2]
 local ids:{[string]:boolean}={}
 for _,id in ipairs(p.hand) do
  local c=C[id];assert(c.visual and not ids[id] and not c.exclusive)
  ids[id]=true
  if c.cost>1 then
   local prior=string.sub(id,1,-2)..(c.cost-1)
   assert(D.fusion(prior,prior)==id and C[prior].world==c.world)
  end
  local state=test();local deck=state.players[1]
  local index=assert(table.find(deck.worlds,assert(c.world)))
  act(state,{kind="summon",lane=index*6,card=table.find(deck.hand,id)})
  assert(deck.field[index*6].id==id and deck.field[index*6].form==c.form)
 end
 assert(#p.hand==14 and not ids[H.shukaku])
 for _,id in ipairs({"Goro@6:3","Yuna@5:3",H.shukaku}) do
  p.hand={id,id};assert(not F.preview(p,1,2) and not F.apply(p,1,2) and #p.hand==2)
  reject(g,{kind="fusion",card=1,second=2})
 end
 reject(g,{kind="summon",card=1,lane=8})
 for w=1,8 do
  p.worlds={w};p.hand={}
  for r=1,13 do
   D.deal(p,r,0)
   if r==9 then assert(C[p.hand[#p.hand-2]].cost==4) end
  end
  for _,id in ipairs(p.hand) do assert(C[id].world==w and id~=H.shukaku) end
 end
 table.insert(out,"14 fichas invocáveis, cadeias, garantias, forma exclusiva e recusas sem perda")
 g=test();p=g.players[1];enemy=g.players[2]
 reject(g,{kind="attack",lane=22,target=22})
 reject(g,{kind="support",lane=19,target=19})
 reject(g,{kind="support",lane=19,target=10,targetOwner=2})
 reject(g,{kind="support",lane=19,target=4})
 act(g,{kind="support",lane=19,target=10})
 assert(p.field[10].pv==5 and results(g)[1].after-results(g)[1].before==2 and p.mana==44)
 reject(g,{kind="attack",lane=19,target=19})
 p.field[22].id="Yuna@5:2";p.field[10].pv=1
 act(g,{kind="support",lane=22,target=10})
 assert(p.field[10].pv==5)
 reject(g,{kind="attack",lane=22,target=22})
 table.insert(out,"T1 sem ataque, T2 só uma ação, cura T3 limitada a +2, rejeições de alvo")
 g=test();p=g.players[1];enemy=g.players[2];local uid=p.field[7].uid
 p.mana=5;reject(g,{kind="transform",lane=7})
 p.mana=6;reject(g,{kind="transform",lane=7,uid=999})
 act(g,{kind="transform",lane=7,uid=uid})
 assert(p.mana==0 and p.field[7].pv==14 and p.field[7].uid==uid and p.field[7].id==H.shukaku)
 reject(g,{kind="attack",lane=7,target=1,target2=4})
 reject(g,{kind="swap",lane=7,card=5})
 nextRoundFor(g,2);p.field[7].pv=1;act(g,{kind="attack",lane=7,target=7})
 assert(not p.field[7])
 table.insert(out,"Transformação 5/6, identidade, prontidão e morte definitiva")
 -- Três impactos visuais de Baryon levam a uma única perda, inclusive se Haku morrer.
 for owner=1,2 do
  g=test()
  if owner==2 then pass(g) end
  p=g.players[owner];enemy=g.players[3-owner]
  local haku=enemy.field[13]
  enemy.field[13]=nil;haku.lane=1;enemy.field[1]=haku
  p.field[1].charge=0
  act(g,{kind="attack",lane=1,target=1,uid=p.field[1].uid,targetUid=haku.uid,targetOwner=3-owner})
  local hit=results(g)[1]
  assert(#results(g)==1 and hit.removed and hit.before==5 and hit.after==0 and not enemy.field[1])
  assert(p.field[1].charge==1 and assert(hit.previous).pv==5 and hit.id=="Goro@6:1")
  local victim=enemy.field[19];victim.pv=2
  act(g,{kind="attack",lane=19,target=19})
  assert(#results(g)==1 and results(g)[1].before==2 and results(g)[1].after==0)
  local sage=p.field[4];local rival=enemy.field[4]
  act(g,{kind="attack",lane=4,target=4})
  assert(assert(g.lastEvent).card==sage.id and results(g)[1].before==4 and not enemy.field[4])
  assert(assert(results(g)[1].previous).uid==rival.uid)
  nextRoundFor(g,owner)
  act(g,{kind="attack",lane=4,target=4})
  assert(results(g)[1].direct and results(g)[1].after==enemy.hpMaximo-5 and results(g)[1].owner==3-owner)
 end
 table.insert(out,"Ambos os lados, Sábio contra tropa e jogador, três contatos contra Haku e dois socos limitados a 2 PV")
 for count=0,3 do
  g=test();p=g.players[1];enemy=g.players[2]
  act(g,{kind="transform",lane=7});nextRoundFor(g,1)
  for i=1,g.lanes do if i~=13 and i~=14 and i~=19 and i~=22 then enemy.field[i]=nil end end
  if count<3 then enemy.field[22]=nil end
  if count<2 then enemy.field[19]=nil end
  if count==0 then enemy.field[13]=nil;enemy.field[14]=nil end
  local a:T.Action={kind="attack",lane=7,target=if count==0 then 7 else 13,target2=if count>1 then 19 else nil}
  reject(g,{kind="attack",lane=7,target=13,target2=13})
  reject(g,{kind="attack",lane=7,target=7,target2=8})
  reject(g,{kind="attack",lane=7,target=14,target2=19})
  if count>1 then
   reject(g,{kind="attack",lane=7,target=13})
   reject(g,{kind="attack",lane=7,target=13,target2=19,uid2=123456})
   assert(enemy.field[13].pv==5 and R.ready(g,p.field[7]))
  end
  local inspected=0
  Skills.on(g,"onBeforeDamage",function(_e:T.Event):number?
   if count<2 or (enemy.field[13] and enemy.field[19]) then inspected+=1 end
   return 0
  end)
  assert(not R.apply(g,1,g.rev-1,a));act(g,a)
  assert(inspected==math.clamp(count,1,2) and #results(g)==inspected)
  if count==0 then assert(enemy.hpAtual==enemy.hpMaximo-6 and results(g)[1].direct)
  else
   assert(enemy.hpAtual==enemy.hpMaximo and not enemy.field[13] and enemy.field[14].pv==8)
   if count>1 then assert(not enemy.field[19] and results(g)[2].before==4) end
  end
 end
 table.insert(out,"Shukaku contra 0/1/2/3 frentes, simultaneidade, proteção, duplicatas e revisão")
 -- Trajeto real, sem injetar cartas, rodadas, mana ou ferimentos.
 g=R.new(Config.make("Arena"))
 for r=1,9 do
  if g.choosing~=0 then
   for actor=1,2 do
    assert(R.selectWorlds(g,actor,g.rev,if r==1 then 1 elseif r==5 then 5 else 2,if r==1 then 6 else nil,"Meteoro"))
   end
  end
  assert(g.round==r)
  if r<9 then pass(g);pass(g) end
 end
 p=g.players[1];enemy=g.players[2]
 act(g,{kind="summon",card=assert(table.find(p.hand,H.baryon)),lane=19})
 reject(g,{kind="attack",lane=19,target=19});pass(g)
 act(g,{kind="summon",card=assert(table.find(enemy.hand,H.baryon)),lane=20})
 act(g,{kind="summon",card=1,lane=1})
 pass(g)
 local victim=enemy.field[1]
 for r=10,11 do
  assert(g.round==r)
  if r==10 then
   assert(g.turn==2);act(g,{kind="attack",lane=20,target=19});pass(g)
  end
  assert(g.turn==1)
  local rev=g.rev;local a:T.Action={kind="attack",lane=19,target=20}
  act(g,a);assert(not R.apply(g,1,rev,a))
  assert(p.field[19].charge==r-9 and #results(g)==1)
  pass(g)
  if r==11 then pass(g) end
 end
 assert(g.round==12 and g.turn==2 and p.field[19].pv==1);pass(g)
 local mana=p.mana;local ban:T.Action={kind="banish",lane=19,targetOwner=2,target=1,targetUid=victim.uid}
 assert(R.check(g,1,ban)==nil and p.field[19].charge==2)
 reject(g,{kind="banish",lane=19,targetOwner=1,target=19,ally=true})
 act(g,ban)
 assert(p.mana==mana and p.field[19].charge==0 and enemy.away[1]==victim and not R.defender(g,2,1))
 assert(victim.returnRound==14 and results(g)[1].before==results(g)[1].after)
 pass(g);assert(g.round==13 and g.turn==1 and not enemy.field[1]);pass(g)
 reject(g,{kind="summon",card=1,lane=1});act(g,{kind="power"});assert(not p.field[19])
 pass(g)
 assert(g.round==14 and enemy.field[1]==victim and victim.pv==3 and victim.born==9 and not victim.returnRound)
 table.insert(out,"Partida normal R9 até R14, dois ataques, reserva, morte da origem e retorno sem reinvocação")
 g=test();p=g.players[1];enemy=g.players[2]
 reject(g,{kind="banish",lane=1,targetOwner=1,target=10})
 act(g,{kind="banish",lane=1,targetOwner=1,target=10,ally=true})
 reject(g,{kind="support",lane=19,target=10})
 act(g,{kind="power"});assert(p.away[10].pv==3)
 g=test();p=g.players[1];enemy=g.players[2]
 p.field[1].charge=0;enemy.field[1]=nil
 act(g,{kind="attack",lane=1,target=2});assert(p.field[1].charge==1 and enemy.hpAtual==enemy.hpMaximo-9)
 table.insert(out,"Aliada exige confirmação, ausência imune a cura e poder, ataque direto carrega")
 for _,kind in ipairs({"support","banish","transform","attack"}) do
  g=test();p=g.players[1];enemy=g.players[2]
  local lane=if kind=="support" then 22 elseif kind=="banish" then 1 else 7
  if kind=="attack" then act(g,{kind="transform",lane=7});nextRoundFor(g,1) end
  for i,u in pairs(p.field) do if i~=lane then u.acted=g.round end end
  p.hand={};p.power=""
  local a=Bot.choose(g)
  assert(a.kind==kind and (kind~="attack" or a.target2~=nil),a.kind.." esperado "..kind)
  act(g,a);assert(Bot.choose(g).kind=="endTurn")
 end
 table.insert(out,"Bot cura, bane, transforma, escolhe duas frentes e termina o turno")
 local t=0
 local server=RPC.new(function() t+=1;return t end,function() return "cenario" end,Scenario.prepare)
 local ok,_,data=server.invoke(101,"start",{mode="local"})
 assert(ok and data.round==12)
 local who=data.players[1].field[1].uid
 local request={matchId=data.matchId,actionId="one",rev=data.rev,action={kind="banish",uid=who,lane=1,targetOwner=2,target=1,targetUid=data.players[2].field[1].uid}}
 local correct=request.action.targetUid
 request.action.targetUid=who;assert(not server.invoke(101,"action",request))
 request.action.targetUid=correct
 local success,_,after=server.invoke(101,"action",request)
 assert(success and after.last.event.eventId==after.last.eventId and after.last.event.origin.uid==who)
 assert(#after.players[2].away==1)
 request.rev=after.rev;assert(not server.invoke(101,"action",request))
 local _,_,ordinary=server.invoke(102,"start",{mode="bot",scenario=true,mana=888})
 assert(ordinary.round==1 and ordinary.players[1].mana==0)
 table.insert(out,"RPC rejeita troca de UID e retransmissão, cenário não altera treino")
 return out
end
return {run=run}
