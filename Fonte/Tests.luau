--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local S=require(script.Parent.Selection)
local B=require(script.Parent.BotAI)
local H=require(script.Parent.LuckAndSkills)
local function run():{string}
 local passed:{string}={}
 local function fresh(profile:string?):T.Match return R.new(Config.make(profile or "Referência")) end
 local function play(g:T.Match,a:T.Action)
  local ok,msg=R.apply(g,g.turn,g.rev,a)
  assert(ok,msg)
 end
 local function put(g:T.Match,card:number,lane:number)
  play(g,{kind="summon",card=card,lane=lane})
 end
 local function finish(g:T.Match) play(g,{kind="endTurn"}) end
 local function hit(g:T.Match,lane:number) play(g,{kind="attack",lane=lane,target=lane}) end
 local function pass(s:string) table.insert(passed,s) end
 local g=fresh()
 assert(#g.players[1].hand==4 and #g.players[2].hand==4 and g.lanes==4)
 put(g,1,1); put(g,1,2); put(g,1,3)
 assert(R.check(g,1,{kind="summon",card=1,lane=4}) and R.check(g,1,{kind="attack",lane=1,target=1}))
 assert(R.check(g,2,{kind="endTurn"}))
 finish(g);assert(g.round==1 and g.turn==2)
 finish(g);assert(g.round==2 and g.turn==1)
 assert(R.check(g,1,{kind="summon",card=1,lane=4}))
 pass("Abertura, alternância e limite global")
 g=fresh();put(g,1,1);put(g,3,3);finish(g);put(g,2,1);put(g,2,4);finish(g)
 assert(R.check(g,1,{kind="attack",lane=1,target=2}))
 hit(g,1)
 assert(g.players[2].field[1].pv==2 and g.players[1].field[1].pv==2)
 assert(R.check(g,1,{kind="attack",lane=1,target=1}))
 put(g,1,2)
 assert(R.check(g,1,{kind="attack",lane=2,target=2}))
 hit(g,3)
 assert(g.players[2].hpAtual==10 and g.winner==0)
 finish(g);finish(g);hit(g,1)
 assert(not g.players[2].field[1] and g.players[2].hpAtual==10)
 pass("Duelo do guia, alvo, intercalação, prontidão, sem revide e excesso")
 g.players[2].hpAtual=2
 hit(g,3)
 assert(g.winner==1 and g.players[2].hpAtual==0 and g.players[2].field[4])
 local revision=g.rev
 assert(not R.apply(g,1,revision,{kind="endTurn"}) and g.rev==revision)
 pass("Golpe letal e encerramento")
 g=fresh();put(g,1,1)
 local a:T.Action={kind="swap",card=1,lane=1}
 local preview=S.new()
 assert(not S.confirm(preview,g,a))
 preview=S.new()
 assert(g.players[1].entries==1 and g.players[1].field[1].id=="Akari" and #g.players[1].hand==3)
 assert(not S.confirm(preview,g,a) and S.confirm(preview,g,a))
 revision=g.rev
 play(g,a)
 assert(not R.apply(g,1,revision,a))
 assert(g.players[1].entries==2 and g.players[1].field[1].id=="Goro" and #g.players[1].hand==2)
 pass("Prévia, cancelamento, confirmação e repetição")
 g=fresh();put(g,1,4);finish(g)
 local decision=B.choose(g)
 assert(decision.lane==4 and decision.kind=="summon")
 play(g,decision);finish(g);finish(g)
 assert(R.check(g,2,{kind="attack",lane=4,target=4})==nil)
 pass("Bot cobre a quarta fileira")
 local function sample():string
  local c=Config.make("Referência","Semente")
  local v=R.new(c)
  put(v,1,4);finish(v);finish(v);hit(v,4)
  local line=v.log[#v.log]
  return string.format("%f/%d/%s/%s",line.factor,line.final,tostring(line.crit),tostring(line.dodged))
 end
 assert(sample()==sample())
 g=fresh();put(g,1,1);finish(g);finish(g)
 H.on(g,"onBeforeDamage",function(_e:T.Event):number? return 2 end)
 hit(g,1)
 assert(g.players[2].hpAtual==6)
 local cfg=Config.make("Referência","Semente")
 cfg.dodge=1
 g=R.new(cfg);put(g,1,1);finish(g);finish(g);hit(g,1)
 assert(g.players[2].hpAtual==12 and not R.ready(g,g.players[1].field[1]))
 pass("Semente, modificador e desvio consomem a ação corretamente")
 g=fresh("Progressão")
 put(g,1,1);put(g,3,3)
 assert(g.players[1].mana==1 and g.players[2].mana==3)
 finish(g);finish(g)
 assert(g.round==2 and g.lanes==4 and g.players[1].mana==4 and g.players[2].mana==6)
 assert(g.players[1].hand[3]=="AkariAsc")
 hit(g,1); play(g,{kind="evolve",lane=1,card=3})
 assert(g.players[1].field[1].pv==4 and not R.ready(g,g.players[1].field[1]))
 local pv=g.players[1].field[1].pv
 finish(g);assert(g.players[1].mana==3)
 finish(g)
 assert(g.round==3 and g.turn==1 and g.lanes==8 and g.players[1].mana==8 and g.players[2].mana==10)
 assert(g.players[1].field[1].pv==pv and R.ready(g,g.players[1].field[1]))
 put(g,1,8)
 assert(not R.ready(g,g.players[1].field[8]))
 pass("Mana, compra, evolução, produção e expansão")
 for _,profile in ipairs({"Referência","Progressão"}) do
  g=fresh(profile)
  local steps=0
  while g.winner==0 and steps<250 do
   play(g,B.choose(g))
   steps+=1
  end
  assert(g.winner~=0,"Bot não concluiu o duelo em "..profile)
 end
 pass("Dois duelos completos com agentes em ambos os lados")
 return passed
end
return {run=run}
