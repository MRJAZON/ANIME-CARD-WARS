--!strict
-- Autoridade de partida: nenhum saldo, dano ou carta é aceito do cliente.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local R=require(script.Parent.Regras)
local T=require(script.Parent.Types)
local Config=require(script.Parent.Config)
local Bot=require(script.Parent.BotAI)
local History=require(script.Parent.HistoricoVisual)
require(script.Parent.PrepararTropas).prepare()
local remote=Instance.new("RemoteFunction");remote.Name="AnimeCarssV11RPC";remote.Parent=RS
type Session={g:T.Match,mode:string,users:{Player},last:any,history:{[Player]:History.Queue}}
local sessions:{[Player]:Session}={}
local waiting:Player?=nil
local lastCall:{[Player]:number}={}
local lastState:{[Player]:number}={}
local function new(mode:string,users:{Player},profile:string,luck:string):Session
 local s:Session={g=R.new(Config.make(profile,luck)),mode=mode,users=users,last=nil,history={}}
 for _,p in ipairs(users) do sessions[p]=s;s.history[p]={} end
 return s
end
local function seat(s:Session,p:Player):number return table.find(s.users,p) or 1 end
local function snapshot(s:Session,p:Player):any
 local g=s.g
 local data:any={choosing=g.choosing,players={},turn=g.turn,round=g.round,lanes=g.lanes,winner=g.winner,rev=g.rev,log={},cfg=table.clone(g.cfg),users={},last=s.last}
 -- Somente dados serializáveis; campos esparsos são transmitidos como listas.
 data.cfg.cap=if g.cfg.cap==math.huge then 1e15 else g.cfg.cap
 if s.mode=="online" and s.last and s.last.actor~=seat(s,p) and s.last.action.kind=="fusion" then data.last={actor=s.last.actor,action={kind="fusion"},rev=s.last.rev,message="O rival fundiu duas cartas."} end
 for i,side in ipairs(g.players) do
  local q:any=table.clone(side);q.field={};q.deck={}
  for lane,u in pairs(side.field) do table.insert(q.field,table.clone(u)) end
  if s.mode=="online" and i~=seat(s,p) then q.hand={};q.picks={} end
  data.players[i]=q
 end
 for _,u in ipairs(s.users) do table.insert(data.users,u.UserId) end
 for i=math.max(1,#g.log-35),#g.log do
  local e=g.log[i]
  if s.mode~="online" or e.name~="onFusion" or e.actor==seat(s,p) then table.insert(data.log,e) end
 end
 return data
end
local function detach(p:Player)
 if waiting==p then waiting=nil end
 local s=sessions[p];sessions[p]=nil
 if s and s.mode=="online" and s.g.winner==0 then s.g.winner=3-seat(s,p);s.g.rev+=1;table.clear(s.history) end
end
Players.PlayerRemoving:Connect(function(p) detach(p);lastCall[p]=nil;lastState[p]=nil end)
local function integer(v:any,lo:number,hi:number):boolean return type(v)=="number" and v%1==0 and v>=lo and v<=hi end
remote.OnServerInvoke=function(p:Player,cmd:any,args:any)
 if type(cmd)~="string" or type(args)~="table" then return false,"Pedido inválido." end
 local now=os.clock()
 local limit=if cmd=="state" then lastState else lastCall
 if now-(limit[p] or -10)<.055 then return false,"Aguarde um instante." end;limit[p]=now
 if cmd=="start" then
  detach(p)
  local mode=args.mode
  if mode~="bot" and mode~="local" and mode~="online" then return false,"Modo inválido." end
  local profile=if args.profile=="Referência" or args.profile=="Progressão" then args.profile else "Arena"
  local luck=if args.luck=="Semente" or args.luck=="Aleatória" then args.luck else "Desativada"
  if mode=="online" then
   if waiting and waiting~=p and waiting.Parent==Players then local other=waiting;waiting=nil;new(mode,{other,p},"Arena","Desativada")
   else waiting=p;return true,"Aguardando rival." end
  else new(mode,{p},profile,luck) end
 elseif cmd=="leave" then detach(p);return true,"Saiu do duelo."
 end
 local s=sessions[p]
 if not s then return false,"Aguardando rival ou partida inexistente." end
 local g=s.g;local assigned=seat(s,p);local ok,msg=true,""
 if cmd=="select" then
  local actor=args.actor
  if not integer(actor,1,2) or not integer(args.rev,0,1e12) or not integer(args.a,1,8) or (args.b~=nil and not integer(args.b,1,8)) or (args.power~=nil and type(args.power)~="string") then return false,"Seleção inválida." end
  if s.mode=="online" and actor~=assigned then return false,"Não é sua seleção." end
  if s.mode=="bot" and actor==2 then return false,"Seleção do bot é automática." end
  ok,msg=R.selectWorlds(g,actor,args.rev,args.a,args.b,args.power)
  if ok and s.mode=="bot" and g.choosing==2 then
   local o=g.players[2].offered
   R.selectWorlds(g,2,g.rev,o[#o],if g.round==1 then o[#o-1] else nil,"Meteoro")
  end
 elseif cmd=="action" or cmd=="bot" then
  if not integer(args.rev,0,1e12) then return false,"Revisão inválida." end
  local actor=if s.mode=="online" then assigned else g.turn
  local a:T.Action
  if cmd=="bot" then
   if s.mode~="bot" or g.turn~=2 or args.rev~=g.rev then return false,"Bot indisponível." end
   a=Bot.choose(g)
  else
   if s.mode=="bot" and g.turn~=1 then return false,"Turno do bot." end
   local raw=args.action
   if type(raw)~="table" or type(raw.kind)~="string" then return false,"Ação inválida." end
   for _,key in ipairs({"lane","target","card","second"}) do if raw[key]~=nil and not integer(raw[key],1,1e9) then return false,"Índice inválido." end end
   a={kind=raw.kind,lane=raw.lane,target=raw.target,card=raw.card,second=raw.second}
  end
  local first=#g.log+1
  ok,msg=R.apply(g,actor,args.rev,a)
  if ok then
   local event:T.Event?=nil
   for i=first,#g.log do if g.log[i].name=="onAfterDamage" then event=g.log[i];break end end
   s.last={actor=actor,action=a,event=event,rev=g.rev,message=msg}
  end
  if #g.log>300 then local retained={} for i=#g.log-199,#g.log do table.insert(retained,g.log[i]) end;g.log=retained end
 elseif cmd~="start" and cmd~="state" then return false,"Comando desconhecido."
 end
 -- O cliente recebe revisões contíguas durante o duelo: um ataque por vez, mesmo após latência.
 if s.mode=="online" and ok and (cmd=="select" or cmd=="action") then
  for _,viewer in ipairs(s.users) do local queue=s.history[viewer];if queue then History.push(queue,snapshot(s,viewer)) end end
 end
 local latest=snapshot(s,p)
 if cmd=="state" and s.mode=="online" and integer(args.since,0,g.rev) then
  local queue=s.history[p];if queue then latest=History.next(queue,args.since,latest) end
 end
 return ok,msg,latest,assigned
end
