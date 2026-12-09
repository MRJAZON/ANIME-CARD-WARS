--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local A={}
export type State={attacker:number,target:number,revision:number}
function A.new():State return {attacker=0,target=0,revision=-1} end
function A.choose(s:State,g:T.Match,actor:number,attacker:number,target:number):(boolean,string)
 local a:T.Action={kind="attack",lane=attacker,target=target}
 local err=R.check(g,actor,a)
 if err then return false,err end
 if s.attacker==attacker and s.target==target and s.revision==g.rev then
  s.target=0;s.revision=-1;return true,""
 end
 s.attacker=attacker;s.target=target;s.revision=g.rev
 return false,"Clique novamente no alvo para atacar."
end
return A
