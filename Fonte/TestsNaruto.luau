--!strict
-- Teste determinístico da carta real e do combate autoritativo. Execute no Studio.
local C=require(script.Parent.CardCatalog)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local function run():{string}
 local id="Akari@2:2";local c=C.cards[id]
 assert(c.name=="Naruto — Modo Sábio" and c.visual=="NarutoSage")
 assert(c.cost==2 and c.world==2 and c.atk==5 and c.pv==4 and c.category=="Ofensiva" and c.minRound==3)
 assert(C.cards["Rei@2:2"].name=="Rei Solar")
 assert(C.fusion("Akari@2:1","Rei@1:1")==id)
 assert(C.fusion(id,"Rei@1:2")=="Akari@2:3")
 assert(not C.fusion(id,"Goro@2:2"))
 local g=R.new(Config.make("Arena","Desativada"))
 for i=1,2 do assert(R.selectWorlds(g,i,g.rev,1,2,"Meteoro")) end
 local p=g.players[1];p.hand={"Akari@2:1","Rei@1:1"}
 assert(R.apply(g,1,g.rev,{kind="fusion",card=1,second=2}));assert(#p.hand==1 and p.hand[1]==id and p.mana==4)
 assert(not R.apply(g,1,g.rev,{kind="summon",card=1,lane=1}))
 assert(R.apply(g,1,g.rev,{kind="summon",card=1,lane=7}));assert(p.mana==2 and p.field[7].id==id and p.field[7].pv==4)
 assert(not R.ready(g,p.field[7]))
 assert(R.apply(g,1,g.rev,{kind="endTurn"}));assert(R.apply(g,2,g.rev,{kind="endTurn"}))
 assert(g.turn==2);assert(R.apply(g,2,g.rev,{kind="endTurn"}));assert(g.turn==1)
 local foe=g.players[2];foe.field[7]={id="Goro@2:1",owner=2,lane=7,pv=6,born=1,acted=0,farmed=0}
 local rev=g.rev;assert(R.apply(g,1,rev,{kind="attack",lane=7,target=7}));assert(foe.field[7].pv==1 and not R.ready(g,p.field[7]))
 assert(not R.apply(g,1,rev,{kind="attack",lane=7,target=7}));assert(foe.field[7].pv==1)
 return {"Identidade e atributos preservados", "Fusão antes/depois do T2", "Afinidade, custo, 5 de dano e rejeição de repetição"}
end
return {run=run}
