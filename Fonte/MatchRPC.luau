--!strict
-- Adaptador autoritativo do duelo; sem dependências de Services/Player.
local R=require(script.Parent.Regras)
local T=require(script.Parent.Types)
local Config=require(script.Parent.Config)
local Bot=require(script.Parent.BotAI)
local History=require(script.Parent.HistoricoVisual)

type ReceiptCache={order:{string},seen:{[string]:boolean}}
type Last={actor:number,action:T.Action,event:T.Event?,rev:number,message:string,eventId:string}
type Session={id:string,g:T.Match,mode:string,botDifficulty:Bot.Difficulty?,users:{number},last:Last?,history:{[number]:History.Queue},receipts:{[number]:ReceiptCache},left:boolean}
local WINDOW=64
local PERIOD=.055
local commands:{[string]:boolean}={start=true,leave=true,state=true,select=true,action=true,bot=true}
local kinds:{[string]:boolean}={endTurn=true,fusion=true,power=true,support=true,banish=true,transform=true,attack=true,summon=true,swap=true,evolve=true}
local actionFields:{[string]:boolean}={kind=true,card=true,second=true,lane=true,uid=true,targetOwner=true,
 target=true,targetUid=true,target2=true,uid2=true,ally=true}
local function integer(v:any,lo:number,hi:number):boolean
 return type(v)=="number" and v>=lo and v<=hi and v%1==0
end
local function identifier(v:any):boolean
 return type(v)=="string" and #v>0 and #v<=64 and string.match(v,"^[%w_%-]+$")~=nil
end
local function seat(s:Session,userId:number):number
 return assert(table.find(s.users,userId),"Usuário fora da sessão")
end

local function snapshot(s:Session,userId:number):any
 local g=s.g
 local assigned=seat(s,userId)
 local last=s.last
 local data:any={
  matchId=s.id,botDifficulty=s.botDifficulty,choosing=g.choosing,players={},turn=g.turn,round=g.round,
  lanes=g.lanes,winner=g.winner,rev=g.rev,log={},cfg=table.clone(g.cfg),users=table.clone(s.users),
  last=last,endReason=if g.winner==0 then nil elseif s.left then "left" else "rules",
 }
 data.cfg.cap=if g.cfg.cap==math.huge then 1e15 else g.cfg.cap
 if s.mode=="online" and last and last.actor~=assigned and last.action.kind=="fusion" then
  data.last={actor=last.actor,action={kind="fusion"},rev=last.rev,eventId=last.eventId,message="O rival fundiu duas cartas."}
 end
 for i,side in ipairs(g.players) do
  local own=s.mode~="online" or i==assigned
  local field:{T.Unit}={}
  for lane=1,g.lanes do local u=side.field[lane];if u then table.insert(field,table.clone(u)) end end
  local away:{T.Unit}={}
  for _,u in pairs(side.away) do table.insert(away,table.clone(u)) end
  data.players[i]={
   away=away,
   worlds=table.clone(side.worlds),offered=if own then table.clone(side.offered) else {},
   unseen=if own then table.clone(side.unseen) else {},picks=if own then table.clone(side.picks) else {},
   hpAtual=side.hpAtual,hpMaximo=side.hpMaximo,mana=side.mana,granted=side.granted,
   entries=side.entries,spent=side.spent,
   power=if own or g.round>1 or g.choosing==0 then side.power else "",powerRound=side.powerRound,
   hand=if own then table.clone(side.hand) else {},deck={},field=field,
  }
 end
 for i=math.max(1,#g.log-35),#g.log do
  local e=g.log[i]
  if s.mode~="online" or e.name~="onFusion" or e.actor==assigned then table.insert(data.log,e) end
 end
 return data
end

local function newService(clock:()->number,newId:()->string,localScenario:((T.Match)->())?)
 local sessions:{[number]:Session}={}
 local waiting:number?=nil
 -- Uma partida nova não reaproveita revisões já emitidas pelo servidor.
 local highRevision=0
 local lastCall:{[number]:number}={}
 local lastState:{[number]:number}={}
 local function make(mode:string,users:{number},profile:string,luck:string,difficulty:Bot.Difficulty?):Session
  local s:Session={id=newId(),g=R.new(Config.make(profile,luck)),mode=mode,botDifficulty=difficulty,users=users,last=nil,history={},receipts={},left=false}
  if localScenario and mode=="local" and profile=="Arena" then localScenario(s.g) end
  highRevision+=1
  s.g.rev=highRevision
  for _,id in ipairs(users) do
   sessions[id]=s;s.history[id]={};s.receipts[id]={order={},seen={}}
  end
  return s
 end
 local function detach(userId:number)
  if waiting==userId then waiting=nil end
  local s=sessions[userId]
  sessions[userId]=nil
  if not s then return end
  if s.mode=="online" and s.g.winner==0 then
   s.g.winner=3-seat(s,userId);s.g.rev+=1;s.left=true;s.last=nil
   highRevision=math.max(highRevision,s.g.rev)
   table.clear(s.history)
  end
  s.history[userId]=nil;s.receipts[userId]=nil
 end
 local function disconnect(userId:number)
  detach(userId);lastCall[userId]=nil;lastState[userId]=nil
 end
 local function reply(s:Session,userId:number,ok:boolean,msg:string):(boolean,string,any,number?)
  return ok,msg,snapshot(s,userId),seat(s,userId)
 end
 local function remember(cache:ReceiptCache,id:string)
  if #cache.order==WINDOW then
   local expired=table.remove(cache.order,1)
   if expired then cache.seen[expired]=nil end
  end
  table.insert(cache.order,id);cache.seen[id]=true
 end
 local function invoke(userId:number,cmd:any,args:any):(boolean,string,any?,number?)
  if type(cmd)~="string" or #cmd>12 or not commands[cmd] or type(args)~="table" then
   return false,"Pedido inválido."
  end
  local now=clock()
  local limit=if cmd=="state" then lastState else lastCall
  if now-(limit[userId] or -10)<PERIOD then return false,"Aguarde um instante." end
  limit[userId]=now
  local s=sessions[userId]
  if cmd~="start" and args.matchId~=nil then
   if not identifier(args.matchId) then return false,"Partida inválida." end
   if not s then return false,"Partida inexistente." end
   if args.matchId~=s.id then return reply(s,userId,false,"Partida expirada.") end
  end
  if cmd=="start" then
   local mode=args.mode
   if mode~="bot" and mode~="local" and mode~="online" then return false,"Modo inválido." end
   local requested=args.difficulty
   if requested~=nil and (mode~="bot" or (requested~="facil" and requested~="normal" and requested~="dificil")) then
    return false,"Dificuldade inválida."
   end
   if s and s.g.winner==0 then
    if s.mode==mode then return reply(s,userId,true,"Partida já iniciada.") end
    return false,"Saia da partida atual antes de trocar de modo."
   end
   if s then detach(userId) end
   local profile=if args.profile=="Referência" or args.profile=="Progressão" then args.profile else "Arena"
   local luck=if args.luck=="Semente" or args.luck=="Aleatória" then args.luck else "Desativada"
   if mode=="online" then
    if waiting and waiting~=userId then
     local other=waiting;waiting=nil;s=make(mode,{other,userId},"Arena","Desativada")
    else
     waiting=userId;return true,"Aguardando rival."
    end
   else
    if waiting==userId then waiting=nil end
    s=make(mode,{userId},profile,luck,if mode=="bot" then (requested or "normal") else nil)
   end
   return reply(s,userId,true,"")
  elseif cmd=="leave" then
   detach(userId);return true,"Saiu do duelo."
  end
  if not s then return false,"Aguardando rival ou partida inexistente." end
  local g=s.g;local assigned=seat(s,userId)
  if cmd=="state" then
   local latest=snapshot(s,userId)
   local queue=s.history[userId]
   if s.mode=="online" and queue and integer(args.since,0,g.rev) then
    latest=History.next(queue,args.since,latest)
   end
   return true,"",latest,assigned
  end

  local actionId=args.actionId
  local cache=s.receipts[userId]
  if actionId~=nil then
   if not identifier(actionId) or args.matchId==nil then return false,"Identificador de ação inválido." end
   if cache.seen[actionId] then return reply(s,userId,false,"Ação já processada.") end
  end
  if not integer(args.rev,0,1e12) then return false,"Revisão inválida." end
  if args.rev~=g.rev then return reply(s,userId,false,"A seleção expirou.") end

  local ok:boolean,msg:string
  if cmd=="select" then
   local actor=args.actor
   if not integer(actor,1,2) or not integer(args.a,1,8) or (args.b~=nil and not integer(args.b,1,8)) or (args.power~=nil and (type(args.power)~="string" or #args.power>32)) then
    return false,"Seleção inválida."
   end
   if s.mode=="online" and actor~=assigned then return false,"Não é sua seleção." end
   if s.mode=="bot" and actor==2 then return false,"Seleção do bot é automática." end
   ok,msg=R.selectWorlds(g,actor,args.rev,args.a,args.b,args.power)
   if ok then
    s.last=nil
    if s.mode=="bot" and g.choosing==2 then
     local o=g.players[2].offered
     R.selectWorlds(g,2,g.rev,o[#o],if g.round==1 then o[#o-1] else nil,"Meteoro")
    end
   end
  else
   local actor=if s.mode=="online" then assigned else g.turn
   local a:T.Action
   if cmd=="bot" then
    if s.mode~="bot" or g.turn~=2 or g.winner~=0 or g.choosing~=0 then return false,"Bot indisponível." end
    a=Bot.choose(g,s.botDifficulty)
   else
    if s.mode=="bot" and g.turn~=1 then return false,"Turno do bot." end
    local raw=args.action
    if type(raw)~="table" or type(raw.kind)~="string" or #raw.kind>12 or not kinds[raw.kind] then return false,"Ação inválida." end
    for key in pairs(raw) do if type(key)~="string" or not actionFields[key] then return false,"Campo de ação inválido." end end
    local slots=#g.players[actor].hand
    if (raw.lane~=nil and not integer(raw.lane,1,g.lanes)) or (raw.target~=nil and not integer(raw.target,1,g.lanes))
    or (raw.card~=nil and not integer(raw.card,1,slots)) or (raw.second~=nil and not integer(raw.second,1,slots)) then
     return false,"Índice inválido."
    end
    for _,k in ipairs({"uid","targetUid","uid2"}) do
     if raw[k]~=nil and not integer(raw[k],0,1e12) then return false,"Identidade inválida." end
    end
    if (raw.target2~=nil and not integer(raw.target2,1,g.lanes)) or (raw.targetOwner~=nil and not integer(raw.targetOwner,1,2))
     or (raw.ally~=nil and type(raw.ally)~="boolean") then return false,"Destino inválido." end
    local aimed=raw.kind=="attack" or raw.kind=="banish" or raw.kind=="support"
    if (aimed or raw.kind=="transform" or raw.kind=="swap" or raw.kind=="evolve") and not raw.uid then return false,"Identifique a origem." end
    if aimed and (not raw.targetOwner or not raw.targetUid or (raw.target2 and not raw.uid2)) then return false,"Identifique o destino." end
    if not aimed and (raw.target or raw.target2 or raw.targetUid or raw.uid2 or raw.targetOwner or raw.ally) then return false,"Destino inesperado." end
    a={kind=raw.kind,lane=raw.lane,target=raw.target,card=raw.card,second=raw.second,uid=raw.uid,
     targetOwner=raw.targetOwner,targetUid=raw.targetUid,target2=raw.target2,uid2=raw.uid2,ally=raw.ally}
   end
   ok,msg=R.apply(g,actor,args.rev,a)
   if ok then
    local event=assert(g.lastEvent)
    event.eventId=s.id..":"..g.rev
    s.last={actor=actor,action=a,event=event,rev=g.rev,message=msg,eventId=s.id..":"..g.rev}
   end
  end
  if ok then
   highRevision=math.max(highRevision,g.rev)
   if actionId~=nil then remember(cache,actionId) end
   if #g.log>300 then
    local retained:{T.Event}={}
    for i=#g.log-199,#g.log do table.insert(retained,g.log[i]) end
    g.log=retained
   end
   if s.mode=="online" then
    for _,viewer in ipairs(s.users) do local queue=s.history[viewer];if queue then History.push(queue,snapshot(s,viewer)) end end
   end
  end
  return reply(s,userId,ok,msg)
 end
 return {invoke=invoke,disconnect=disconnect}
end
return {new=newService}
