--!strict
-- Executar no Studio: require(pasta.TestsInteracao).run()
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local A=require(script.Parent.Alvos)
local function run():{string}
 local g=R.new(Config.make("Arena"))
 for actor=1,2 do
  local offered=g.players[actor].offered
  assert(R.selectWorlds(g,actor,g.rev,offered[1],offered[2],"Meteoro"))
 end
 g.round=2
 local p,e=g.players[1],g.players[2]
 p.field[1]={id="Akari@1:1",owner=1,lane=1,pv=2,born=1,acted=0,farmed=0}
 e.field[2]={id="Goro@1:1",owner=2,lane=2,pv=6,born=1,acted=0,farmed=0}
 e.field[3]={id="Goro@1:1",owner=2,lane=3,pv=6,born=1,acted=0,farmed=0}
 local state=A.new();local rev=g.rev
 assert(not A.choose(state,g,1,1,3) and state.target==0)
 assert(not A.choose(state,g,1,1,2) and state.target==2 and g.rev==rev and e.field[2].pv==6)
 assert(A.choose(state,g,1,1,2))
 assert(R.apply(g,1,rev,{kind="attack",lane=1,target=2}))
 assert(e.field[2].pv==2 and not R.ready(g,p.field[1]))
 assert(not R.apply(g,1,rev,{kind="attack",lane=1,target=2}))
 assert(not A.choose(state,g,1,1,2))
 p.field[1].acted=0;e.field[2]=nil;e.field[3]=nil
 state=A.new();assert(not A.choose(state,g,1,1,1))
 assert(not A.choose(state,g,1,1,2) and state.target==2)
 g.rev+=1;assert(not A.choose(state,g,1,1,2))
 assert(A.choose(state,g,1,1,2))
 return {"Proteção de fileira e dois cliques sem dano antecipado","Ataque consumido e revisão antiga recusada","Troca de alvo direto e revisão invalidam a confirmação"}
end
return {run=run}
