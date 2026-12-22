--!strict
-- Testa o ProtocoloDuelo. run() usa o MatchRPC real do servidor, recebido como argumento (o pacote do
-- cliente não exige módulo do servidor); remote(), mais abaixo, usa o RemoteFunction no Play.
-- run() roda no modo Edição, pela barra de comandos:
--   local s=game.ServerScriptService.AnimeCarssServidorV111
--   local c=game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
--   print(table.concat(require(c.TestsProtocoloDuelo).run(require(s.MatchRPC)),"\n"))
-- Usa dois jogadores fictícios e um relógio falso (o servidor aceita uma chamada a cada 55 ms).
local P=require(script.Parent.ProtocoloDuelo)

local function run(RPC:any):{string}
 assert(type(RPC)=="table" and type(RPC.new)=="function","Passe o módulo do servidor: run(require(<servidor>.MatchRPC))")
 local passed:{string}={}
 local clock,ids,acts=0,0,0
 local server=(RPC.new :: any)(function() return clock end,function() ids+=1;return "partida-"..ids end)
 local function newId():string acts+=1;return "acao-"..acts end
 local function call(user:number,cmd:string,args:any):(boolean,string,any,number?)
  clock+=.1
  return server.invoke(user,cmd,args)
 end
 -- Pedido como o Duelo.client faz: o protocolo acrescenta matchId e actionId.
 local function must(s:P.State,user:number,cmd:string,args:{[string]:any}):any
  local ok,msg,data=call(user,cmd,P.request(s,cmd,args))
  assert(ok,cmd..": "..msg)
  return data
 end

 -- 1. Pedidos antes e depois de existir sessão.
 local A,B=P.new(newId),P.new(newId)
 for _,cmd in ipairs({"start","state","leave","action"}) do
  local args=P.request(A,cmd,{})
  assert(args.matchId==nil and args.actionId==nil,cmd.." sem sessão não leva matchId nem actionId")
 end
 assert(must(A,11,"start",{mode="online"})==nil,"o primeiro jogador fica na fila")
 local b=must(B,22,"start",{mode="online"})
 assert(P.classify(B,b)=="first");P.adopt(B,b)
 local a=must(A,11,"state",{})
 assert(P.classify(A,a)=="first");P.adopt(A,a)
 assert(A.match==b.matchId and B.match==b.matchId)
 local act=P.request(A,"action",{rev=1})
 local poll=P.request(A,"state",{since=1})
 local quit=P.request(A,"leave",{})
 assert(act.matchId==A.match and type(act.actionId)=="string" and string.match(act.actionId,"^[%w_%-]+$")~=nil and #act.actionId<=64)
 assert(P.request(A,"select",{}).actionId~=act.actionId,"cada intenção tem um actionId novo")
 assert(poll.matchId==A.match and poll.actionId==nil and quit.matchId==A.match and quit.actionId==nil)
 assert(P.request(A,"start",{mode="online"}).matchId==nil)
 table.insert(passed,"Pedidos: sem sessão saem como no v0.11.1; com sessão levam matchId, e só as intenções levam um actionId novo")

 -- 2. Reenvio da mesma intenção: o servidor rejeita sem reaplicar e devolve o estado atual.
 local pick=P.request(A,"select",{actor=1,rev=a.rev,a=1,b=2,power="Ruptura"})
 local ok,_,after=call(11,"select",pick)
 assert(ok and after.rev==a.rev+1)
 local again,_,dup=call(11,"select",pick)
 assert(not again and dup and dup.rev==after.rev and P.classify(A,dup)=="same","duplicata rejeitada sem nova revisão")
 b=must(B,22,"select",{actor=2,rev=after.rev,a=1,b=2,power="Aurora"})
 assert(b.choosing==0)
 table.insert(passed,"Reenvio do mesmo actionId: rejeitado sem reaplicar, com o estado atual da mesma sessão")

 -- 3. Evento contíguo do rival: encenado uma vez.
 a=must(A,11,"state",{})
 local fusionArgs=P.request(A,"action",{rev=a.rev,action={kind="fusion",card=1,second=4}})
 local fused,why,fusion=call(11,"action",fusionArgs)
 assert(fused,why)
 -- O mesmo actionId com a revisão atual e outra ação válida (a invocação da etapa 4): não é aplicado.
 local replay={rev=fusion.rev,matchId=A.match,actionId=fusionArgs.actionId,action={kind="summon",card=3,lane=1}}
 local replayed,_,kept=call(11,"action",replay)
 assert(not replayed and kept and kept.rev==fusion.rev,"actionId repetido não aplica outra ação")
 P.remember(A,fusion.last.eventId)
 assert(not P.fresh(A,a.rev,fusion),"o próprio evento, já registrado, não é encenado de novo")
 local seenRev=b.rev
 local view=must(B,22,"state",{since=seenRev})
 assert(view.rev==seenRev+1 and view.last.eventId==fusion.last.eventId)
 assert(P.fresh(B,seenRev,view),"evento contíguo inédito é encenado")
 P.remember(B,view.last.eventId)
 local repeated=must(B,22,"state",{since=seenRev})
 assert(not P.fresh(B,seenRev,repeated),"o mesmo evento não é encenado duas vezes")
 seenRev=view.rev
 table.insert(passed,"actionId repetido não aplica outra ação; evento contíguo do rival encenado uma vez; repetição e evento próprio não animam")

 -- 4. Lacuna: duas ações do rival e um estado não contíguo ressincronizam sem animação. A invocação,
 -- agora com actionId novo, é aceita: a recusa da etapa 3 veio do actionId repetido.
 local summon=must(A,11,"action",{rev=fusion.rev,action={kind="summon",card=3,lane=1}})
 local ended=must(A,11,"action",{rev=summon.rev,action={kind="endTurn"}})
 local jump=must(B,22,"state",{})
 assert(jump.rev==seenRev+2 and jump.rev==ended.rev)
 assert(not P.fresh(B,seenRev,jump),"lacuna: sem animação")
 local following=must(B,22,"state",{since=seenRev})
 assert(following.rev==seenRev+1 and P.fresh(B,seenRev,following),"o próximo contíguo continua encenável")
 table.insert(passed,"Lacuna de revisões: ressincroniza sem encenar ações omitidas")

 -- 5. Sessão diferente: "Partida expirada." traz o snapshot atual, que o cliente adota do zero.
 local stale=P.new(newId);stale.match="partida-antiga"
 local accepted,_,current=call(22,"action",P.request(stale,"action",{rev=ended.rev,action={kind="endTurn"}}))
 assert(not accepted and current and current.rev==ended.rev,"matchId antigo não aplica a ação")
 assert(P.classify(stale,current)=="other")
 P.remember(stale,"evento-antigo");P.adopt(stale,current)
 assert(stale.match==B.match and not stale.seen["evento-antigo"],"trocar de sessão esquece os eventos")
 table.insert(passed,"matchId antigo: ação não aplicada; o snapshot da sessão atual é tratado como troca de sessão")

 -- 6. Desistência: leave com matchId; o rival recebe W.O. sem evento para encenar.
 must(A,11,"leave",{})
 P.reset(A)
 local wo=must(B,22,"state",{since=jump.rev})
 assert(wo.winner==2 and wo.endReason=="left" and wo.last==nil and not P.fresh(B,jump.rev,wo))
 assert(not call(11,"state",P.request(A,"state",{})),"quem desistiu não tem mais sessão")
 table.insert(passed,"Desistir: leave com matchId dá W.O. (endReason left) ao rival, sem animação")

 -- 7. Fila: Cancelar sai sem matchId; com o matchId de uma sessão inexistente, o servidor recusa.
 assert(must(A,11,"start",{mode="online"})==nil)
 assert(P.request(A,"leave",{}).matchId==nil)
 assert(not call(11,"leave",{matchId="partida-antiga"}),"leave com matchId sem sessão é recusado")
 must(A,11,"leave",{})
 table.insert(passed,"Fila: Cancelar sai sem matchId (com matchId o servidor recusaria)")

 -- 8. Casos sintéticos: legado sem eventId, revisão do evento e janela de eventos.
 local legacy={rev=10,last={rev=10}}
 assert(P.fresh(P.new(newId),9,legacy) and not P.fresh(P.new(newId),8,legacy))
 assert(not P.fresh(P.new(newId),9,{rev=10,last={rev=9,eventId="x"}}))
 assert(P.classify(P.new(newId),{rev=1})=="same","snapshot sem matchId (servidor legado) é a mesma sessão")
 local w=P.new(newId)
 for i=1,P.window+1 do P.remember(w,"e"..i) end
 assert(not w.seen["e1"] and w.seen["e"..(P.window+1)] and #w.order==P.window)
 table.insert(passed,"Legado sem eventId, revisão do evento e janela de "..P.window.." eventos")
 return passed
end

-- No Play, na barra de comandos do cliente, antes de abrir o duelo:
--   print(table.concat(require(game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111.TestsProtocoloDuelo).remote(),"\n"))
-- Ida e volta pelo RemoteFunction real, com actionId de HttpService:GenerateGUID(false). Encerra a sessão
-- que o jogador local tiver e cria e encerra um treino contra bot.
local function remote():{string}
 local passed:{string}={}
 local found=game:GetService("ReplicatedStorage"):WaitForChild("AnimeCarssV11RPC",10)
 assert(found and found:IsA("RemoteFunction"),"RemoteFunction AnimeCarssV11RPC ausente")
 local rf=found :: RemoteFunction
 local HttpService=game:GetService("HttpService")
 local s=P.new(function() return HttpService:GenerateGUID(false) end)
 -- O servidor aceita uma chamada a cada 55 ms por jogador.
 local function send(cmd:string,args:{[string]:any}):(boolean,string,any,number?)
  task.wait(.08)
  return rf:InvokeServer(cmd,args)
 end
 local function call(cmd:string,args:{[string]:any}):(boolean,string,any,number?)
  return send(cmd,P.request(s,cmd,args))
 end

 call("leave",{})
 local ok,msg,data=call("start",{mode="bot",profile="Arena",luck="Desativada"})
 assert(ok and data,"start: "..msg)
 assert(P.classify(s,data)=="first");P.adopt(s,data)
 local offered=data.players[1].offered
 ok,msg,data=call("select",{actor=1,rev=data.rev,a=offered[1],b=offered[2],power="Meteoro"})
 assert(ok and data and data.choosing==0 and data.turn==1,"select: "..msg)
 table.insert(passed,"Treino contra bot pelo RemoteFunction: matchId adotado do primeiro snapshot; seleção com actionId aceita")

 local request=P.request(s,"action",{rev=data.rev,action={kind="endTurn"}})
 local id=request.actionId
 assert(type(id)=="string" and #id<=64 and string.match(id,"^[%w_%-]+$")~=nil,"GUID fora do formato aceito pelo servidor")
 local before=data.rev
 ok,msg,data=send("action",request)
 assert(ok and data.rev==before+1 and data.last and type(data.last.eventId)=="string","endTurn: "..msg)
 local again,_,same=send("action",request)
 assert(not again and same and same.rev==data.rev,"reenvio do mesmo actionId não pode aplicar")
 table.insert(passed,"actionId com GUID real ("..#id.." caracteres) aceito uma vez; o reenvio é recusado sem nova revisão")

 local fine,_,current=send("state",{matchId="partida-antiga"})
 assert(not fine and current and P.classify(s,current)=="same","matchId antigo recusado com o snapshot da sessão atual")
 ok,msg=call("leave",{})
 assert(ok,"leave: "..msg)
 P.reset(s)
 assert(not call("state",{}),"depois de desistir não há sessão")
 table.insert(passed,"matchId antigo recusado com o snapshot atual; leave com matchId encerra a sessão")
 return passed
end

return {run=run,remote=remote}
