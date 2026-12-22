--!strict
local RPC=require(script.Parent.MatchRPC)
local C=require(script.Parent.CardCatalog).cards
local function run():{string}
 local passed:{string}={}
 local time,ids=0,0
 local rpc=RPC.new(function() return time end,function() ids+=1;return "match-"..ids end)
 local function call(user:number,cmd:string,args:any):(boolean,string,any,number?)
  time+=0.1
  return rpc.invoke(user,cmd,args)
 end
 local function ok(user:number,cmd:string,args:any):any
  local accepted,msg,data=call(user,cmd,args)
  assert(accepted,msg)
  return data
 end
 local function action(user:number,data:any,what:any,id:string?):any
  if what.kind=="attack" then
   local u=data.players[data.turn].field[1];what.uid=u.uid;what.targetOwner=3-data.turn;what.targetUid=0
  end
  return ok(user,"action",{rev=data.rev,action=what,matchId=if id then data.matchId else nil,actionId=id})
 end
 local function pair(a:number,b:number):(any,any)
  assert(ok(a,"start",{mode="online"})==nil)
  local second=ok(b,"start",{mode="online"})
  return ok(a,"state",{}),second
 end

 local first,second=pair(11,22)
 assert(first.matchId==second.matchId and first.rev==second.rev and first.choosing==1)
 assert(not call(33,"state",{}))
 assert(not call(11,"start",{mode="outro"}))
 assert(not call(11,"start",{mode="local"}))
 local same=ok(11,"start",{mode="online"})
 assert(same.matchId==first.matchId and same.rev==first.rev)
 assert(not rpc.invoke(11,"start",{mode="online"}))
 assert(not call(22,"select",{actor=1,rev=first.rev,a=1,b=2,power="Meteoro"}))
 first=ok(11,"select",{actor=1,rev=first.rev,a=1,b=2,power="Ruptura"})
 local afterPick=ok(22,"state",{since=first.rev-1})
 assert(#afterPick.players[1].picks==0 and afterPick.players[1].power=="")
 second=ok(22,"select",{actor=2,rev=first.rev,a=1,b=2,power="Aurora"})
 first=ok(11,"state",{})
 assert(first.players[1].mana==3 and #first.players[1].hand==4 and #first.players[2].hand==0)
 assert(#second.players[2].hand==4 and #second.players[1].hand==0 and #second.players[1].offered==0)
 assert(first.players[1].power=="Ruptura" and first.players[2].power=="Aurora")
 assert(not call(22,"action",{rev=first.rev,action={kind="endTurn"}}))
 assert(not call(11,"action",{rev=first.rev,action={kind="summon",lane=math.huge,card=1}}))
 local initial=first.rev
 table.insert(passed,"Fila e assentos, início idempotente, validação, privacidade e limite de chamadas")

 -- Dunas oferece Akari/Goro; Pradaria oferece Goro/Rei: Akari e Rei fundem.
 first=action(11,first,{kind="fusion",card=1,second=4},"act-fusion")
 assert(#first.players[1].hand==3 and first.players[1].mana==3)
 local rival=ok(22,"state",{since=initial})
 assert(rival.rev==initial+1 and rival.last.eventId==first.last.eventId)
 assert(rival.last.action.kind=="fusion" and rival.last.action.card==nil and rival.last.action.second==nil)
 for _,e in ipairs(rival.log :: {any}) do assert(e.name~="onFusion") end
 assert(not call(11,"action",{rev=first.rev,matchId=first.matchId,actionId="act-fusion",action={kind="endTurn"}}))
 assert(not call(11,"action",{rev=initial,action={kind="fusion",card=1,second=4}}))
 assert(not call(11,"action",{rev=first.rev,matchId="old-match",action={kind="endTurn"}}))
 assert(not call(11,"action",{rev=first.rev,action={kind="summon",card=3,lane=7}}))
 local damage=C[first.players[1].hand[3]].atk
 first=action(11,first,{kind="summon",card=3,lane=1})
 assert(first.players[1].mana==1 and #first.players[1].hand==2)
 assert(not call(11,"action",{rev=first.rev,action={kind="summon",card=1,lane=1}}))
 assert(not call(11,"action",{rev=first.rev,action={kind="attack",lane=1,target=1}}))
 table.insert(passed,"Fusão atômica e privada, duplicatas rejeitadas, afinidade e ação no turno correto")

 local hp=12
 for round=2,4 do
  first=action(11,first,{kind="endTurn"})
  first=action(22,first,{kind="endTurn"})
  assert(first.round==round)
  local source=first.players[1].field[1].uid
  assert(not call(11,"action",{rev=first.rev,action={kind="attack",lane=1,target=1,targetOwner=2,targetUid=0,uid=source+1}}))
  assert(not call(11,"action",{rev=first.rev,action={kind="attack",lane=1,target=1,targetOwner=2,targetUid=0,uid=source,target3=2}}))
  first=action(11,first,{kind="attack",lane=1,target=1})
  local received=ok(22,"state",{since=first.rev-1})
  local seen=received.last.event.results[1]
  assert(received.last.eventId==first.last.eventId and received.rev==first.rev and #received.players[1].hand==0)
  assert(seen.direct and seen.before==hp and seen.after==first.last.event.results[1].after and seen.owner==2)
  hp=math.max(0,hp-damage)
  assert(first.players[2].hpAtual==hp and first.last.event.final==damage and first.last.event.after==hp)
  assert(not call(11,"action",{rev=first.rev,action={kind="attack",lane=1,target=1}}))
 end
 assert(first.winner==1 and first.endReason=="rules" and first.players[2].hpAtual==0)
 assert(first.rev==ok(22,"state",{}).rev)
 assert(not call(11,"action",{rev=first.rev,action={kind="endTurn"}}))
 table.insert(passed,"Partida online lógica completa: seleção, invocação, turnos, dano, vitória e estado terminal")

 table.insert(passed,"Mesmo evento e perda de PV nos dois assentos, origem falsa e campo extra recusados")
 local final=first
 first,second=pair(11,22)
 assert(first.matchId~=final.matchId and first.rev>final.rev and first.rev==second.rev)
 assert(not call(11,"select",{actor=1,rev=final.rev,a=1,b=2,power="Meteoro"}))
 rpc.disconnect(22)
 first=ok(11,"state",{since=first.rev})
 assert(first.winner==1 and first.endReason=="left" and first.last==nil)
 assert(not call(22,"state",{}))
 ok(11,"leave",{matchId=first.matchId})
 assert(not call(11,"state",{}))

 assert(ok(44,"start",{mode="online"})==nil)
 rpc.disconnect(44)
 assert(ok(55,"start",{mode="online"})==nil)
 ok(55,"leave",{})
 assert(ok(66,"start",{mode="online"})==nil)
 rpc.disconnect(66)
 table.insert(passed,"Sessões sem revisão reaproveitada, W.O., desconexão e remoção da fila")

 local x,_=pair(101,102)
 x=ok(101,"select",{actor=1,rev=x.rev,a=1,b=2,power="Meteoro"})
 x=ok(102,"select",{actor=2,rev=x.rev,a=1,b=2,power="Meteoro"})
 local originalRevision=x.rev
 local lastEventId=""
 for _=1,30 do
  if x.choosing~=0 then
   for actor=1,2 do
    local who=100+actor
    local view=ok(who,"state",{})
    x=ok(who,"select",{actor=actor,rev=view.rev,a=view.players[actor].offered[1]})
   end
  end
  x=action(100+x.turn,x,{kind="endTurn"})
  assert(x.last.eventId~=lastEventId)
  lastEventId=x.last.eventId
 end
 local resumed=ok(101,"state",{since=originalRevision})
 assert(resumed.rev==x.rev and resumed.matchId==x.matchId and #resumed.players[2].hand==0)
 assert(ok(101,"state",{since=x.rev-2}).rev==x.rev-1)
 table.insert(passed,"Histórico contíguo e ressincronização após expirar a janela de 24 revisões")

 local bot=ok(88,"start",{mode="bot"})
 bot=ok(88,"select",{actor=1,rev=bot.rev,a=1,b=2,power="Meteoro"})
 assert(bot.choosing==0 and #bot.players[1].hand==4)
 assert(not call(88,"bot",{rev=bot.rev}))
 bot=action(88,bot,{kind="endTurn"})
 assert(not call(88,"action",{rev=bot.rev,action={kind="endTurn"}}))
 bot=ok(88,"bot",{rev=bot.rev})
 assert(bot.last.actor==2)
 local localGame=ok(99,"start",{mode="local"})
 localGame=ok(99,"select",{actor=1,rev=localGame.rev,a=1,b=2,power="Meteoro"})
 localGame=ok(99,"select",{actor=2,rev=localGame.rev,a=1,b=2,power="Meteoro"})
 localGame=action(99,localGame,{kind="endTurn"})
 localGame=action(99,localGame,{kind="endTurn"})
 assert(localGame.round==2 and localGame.turn==1)
 table.insert(passed,"Compatibilidade de entrada com treino contra bot e duelo local")
 return passed
end
return {run=run}
