--!strict
-- Usa o bot, a economia e o motor de produção. Limite do experimento não altera a partida.
local Config=require("./Config")
local R=require("./Regras")
local Bot=require("./BotAI")
local Scenario=require("./CenarioLocal")
local C=require("./CardCatalog").cards
local H=require("./Habilidades")
local function match(seed:number,inverted:boolean,scenario:boolean)
 local cfg=Config.make("Arena","Semente")
 cfg.seed=seed;cfg.drawOffset=seed%4
 local g=R.new(cfg)
 local a={1,6,2,5};local b={2,5,1,6}
 local worlds=if inverted then {b,a} else {a,b}
 if scenario then
  Scenario.prepare(g)
  -- Uma frente ferida e outra com carga. Trocar os dois lados preserva a mesma assimetria.
  g.players[if inverted then 2 else 1].field[1].charge=0
 end
 local first=g.round
 local damage,heal,ban,transform,double,attacks,loss,actions=0,0,0,0,0,0,0,0
 while g.winner==0 and actions<1500 do
  if g.choosing~=0 then
   for i=1,2 do
    local order=worlds[i]
    assert(R.selectWorlds(g,i,g.rev,order[#g.players[i].worlds+1],if g.round==1 then order[2] else nil,"Aurora"))
   end
  end
  local action=Bot.choose(g)
  local ok,msg=R.apply(g,g.turn,g.rev,action);assert(ok,msg)
  local e=assert(g.lastEvent)
  local results=assert(e.results)
  actions+=1
  if action.kind=="banish" then ban+=1 elseif action.kind=="transform" then transform+=1 end
  if e.card==H.shukaku and #results==2 then double+=1 end
  for _,r in ipairs(results) do
   if r.change=="damage" then damage+=r.before-r.after
    if action.kind=="attack" then attacks+=1;loss+=r.before-r.after end
   elseif r.change=="heal" and action.kind=="support" then heal+=r.after-r.before end
  end
 end
 local winner=if g.winner==0 then "-" elseif (g.winner==1)~=inverted then "A" else "B"
 print(table.concat({if scenario then "local" else "arena",seed,if inverted then 1 else 0,g.winner,winner,g.round-first+1,actions,damage,heal,ban,transform,double,attacks,loss},","))
end
assert(C[H.shukaku].atk==6)
print("grupo,semente,invertido,lado_vencedor,vencedor,rodadas,acoes,dano,cura_suporte,banimentos,transformacoes,duplos,alvos_ataque,dano_ataque")
for _,scenario in ipairs({false,true}) do
 for i=1,50 do for _,inverse in ipairs({false,true}) do match(990+i,inverse,scenario) end end
end
