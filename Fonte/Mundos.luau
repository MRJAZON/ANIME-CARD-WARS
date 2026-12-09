--!strict
local T=require(script.Parent.Types)
local Progress=require(script.Parent.Progressao)
local W={}
W.names={"Dunas","Pradaria","Inferno","Noite Escura","Bosque","Geleira","Céu","Rochoso"}
W.depth={"Frente","Meio","Retaguarda"}
function W.faixa(pos:number):number return math.ceil(pos/3) end
function W.pos(faixa:number,depth:number):number return (faixa-1)*3+depth end
function W.world(pos:number):number return math.ceil(pos/6) end
function W.count(round:number):number return Progress.worldPicks(round) end
function W.prepare(g:T.Match)
 g.choosing=1
 for _,p in ipairs(g.players) do
  table.clear(p.offered)
  for id=1,#W.names do if not table.find(p.worlds,id) then table.insert(p.offered,id) end end
 end
end
function W.commit(p:T.Side)
 for _,id in ipairs(p.picks) do
  table.insert(p.worlds,id)
  for i,v in ipairs(p.offered) do if v==id then table.remove(p.offered,i);break end end
 end
 table.clear(p.picks)
end
return W
