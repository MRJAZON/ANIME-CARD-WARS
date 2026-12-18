--!strict
-- Protocolo do cliente com o servidor v0.11.2 (docs/CONTRATO_CLIENTE_SERVIDOR.md): sessão (matchId),
-- identificador por intenção (actionId) e eventos já apresentados (eventId).
-- Não usa Services nem regras: o servidor continua autoritativo. Este módulo só decide o que acompanha
-- cada pedido, quando um snapshot é de outra sessão e se o "last" de um snapshot pode ser encenado.
local P={window=64}

export type State={match:string?,seen:{[string]:boolean},order:{string},newId:()->string}

-- newId gera um actionId: 1 a 64 caracteres alfanuméricos, hífen ou sublinhado (no jogo,
-- HttpService:GenerateGUID(false), sem chaves).
function P.new(newId:()->string):State
 return {match=nil,seen={},order={},newId=newId}
end

-- Comandos que representam uma intenção do jogador; cada pedido leva um actionId novo.
local intents:{[string]:boolean}={select=true,action=true,bot=true}

-- Acrescenta o matchId da sessão conhecida e, nas intenções, um actionId novo. Sem sessão conhecida
-- (fila, ou servidor sem matchId), o pedido sai como no cliente v0.11.1: o servidor rejeita matchId
-- sem sessão ("Partida inexistente") e actionId sem matchId.
function P.request(s:State,cmd:string,args:{[string]:any}):{[string]:any}
 local match=s.match
 if cmd=="start" or match==nil then return args end
 args.matchId=match
 if intents[cmd] then args.actionId=s.newId() end
 return args
end

local function matchOf(data:any):string?
 if type(data)~="table" then return nil end
 local id=data.matchId
 return if type(id)=="string" then id else nil
end

-- "first": primeira sessão conhecida (início ou fila pareada); "other": outra sessão, e a mesa
-- precisa recomeçar do zero; "same": mesma sessão, ou snapshot sem matchId (servidor legado).
function P.classify(s:State,data:any):string
 local id=matchOf(data)
 if id==nil then return "same" end
 if s.match==nil then return "first" end
 return if id==s.match then "same" else "other"
end

-- Esquece a sessão e os eventos (início, fila ou desistência).
function P.reset(s:State)
 s.match=nil;table.clear(s.seen);table.clear(s.order)
end

-- Adota a sessão do snapshot; trocar de sessão esquece os eventos da anterior.
function P.adopt(s:State,data:any)
 local id=matchOf(data)
 if id~=nil and id~=s.match then P.reset(s);s.match=id end
end

-- Registra um evento já apresentado ou já recebido; guarda os últimos P.window.
function P.remember(s:State,id:any)
 if type(id)~="string" or s.seen[id] then return end
 s.seen[id]=true;table.insert(s.order,id)
 if #s.order>P.window then
  local old=table.remove(s.order,1)
  if old then s.seen[old]=nil end
 end
end

-- O "last" só é encenado se o snapshot for o próximo contíguo (rev = previous + 1), se for o evento
-- que produziu essa revisão e se o eventId ainda não tiver sido visto. Numa lacuna (histórico do
-- servidor perdido) o cliente ressincroniza sem encenar as ações omitidas.
function P.fresh(s:State,previous:number,data:any):boolean
 if type(data)~="table" then return false end
 local last=data.last
 if type(last)~="table" or data.rev~=previous+1 or last.rev~=data.rev then return false end
 local id=last.eventId
 return type(id)~="string" or not s.seen[id]
end

return P
