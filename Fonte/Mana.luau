--!strict
local T=require(script.Parent.Types)
local P=require(script.Parent.Progressao)
local M={}
function M.begin(p:T.Side,c:T.Config,round:number)
 p.granted=if c.profile=="Arena" then P.grant(round) else c.grants[math.min(round,#c.grants)]
 p.mana=math.min(c.cap,(if c.carry then p.mana else 0)+p.granted)
 p.spent=0;p.entries=0
end
function M.spend(p:T.Side,cost:number):boolean
 if cost<0 or cost>p.mana then return false end
 p.mana-=cost;p.spent+=cost;return true
end
return M
