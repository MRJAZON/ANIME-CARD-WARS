--!strict
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
export type Selection={slot:number,lane:number,revision:number}
local S={}
function S.new():Selection return {slot=0,lane=0,revision=-1} end
function S.confirm(s:Selection,g:T.Match,a:T.Action):(boolean,string)
 local err=R.check(g,g.turn,a)
 if err then return false,err end
 if s.revision==g.rev and s.slot==a.card and s.lane==a.lane then
  s.revision=-1
  return true,""
 end
 s.slot=a.card or 0
 s.lane=a.lane or 0
 s.revision=g.rev
 return false,"Confirme tocando no mesmo personagem."
end
return S
