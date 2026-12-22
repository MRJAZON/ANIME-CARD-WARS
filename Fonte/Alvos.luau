--!strict
-- A seleção mantém as identidades vistas na prévia. Não reconstrói um alvo na confirmação.
local T=require(script.Parent.Types)
local R=require(script.Parent.Regras)
local A={}
export type State={attacker:number,target:number,revision:number,kind:string,selected:{T.Target},need:number,uid:number?}
function A.new():State return {attacker=0,target=0,revision=-1,kind="attack",selected={},need=1} end
function A.begin(g:T.Match,actor:number,lane:number,kind:string):(State,string?)
 local s=A.new()
 local _,need,err=R.options(g,actor,lane,kind)
 if err then return s,err end
 s.attacker=lane;s.revision=g.rev;s.kind=kind;s.need=need;s.uid=g.players[actor].field[lane].uid
 return s,nil
end
function A.toggle(s:State,g:T.Match,actor:number,owner:number,lane:number):(boolean,string)
 if s.revision~=g.rev then table.clear(s.selected);return false,"Seleção expirada." end
 local choices,need,err=R.options(g,actor,s.attacker,s.kind)
 if err or need~=s.need then table.clear(s.selected);return false,err or "Alvos alterados." end
 for _,d in ipairs(choices) do
  if d.owner~=owner or d.lane~=lane then continue end
  for i,old in ipairs(s.selected) do
   if old.owner==owner and old.lane==lane and old.uid==d.uid then
    if s.kind=="attack" and need==1 then return true,"" end
    table.remove(s.selected,i);s.target=0
    return false,"Selecione o destino."
   end
  end
  if #s.selected>=need then table.remove(s.selected,1) end
  table.insert(s.selected,d);s.target=lane
  if s.kind=="banish" and owner==actor then return false,"Banir uma aliada? Ela ficará ausente por duas rodadas." end
  if s.kind=="attack" and need==1 then return false,if d.direct then "Ataque direto · confirme ou toque novamente." else "Confirme ou toque novamente no alvo." end
  return false,if #s.selected==need then "Confirme os alvos marcados." else "Escolha mais um alvo."
 end
 return false,"Escolha um destino com aro dourado."
end
function A.action(s:State,g:T.Match,actor:number):T.Action?
 if s.revision~=g.rev or #s.selected~=s.need then return nil end
 local a:T.Action={kind=s.kind,lane=s.attacker,uid=s.uid}
 local d,b=s.selected[1],s.selected[2]
 if d then
  a.target=d.lane;a.targetOwner=d.owner;a.targetUid=d.uid
  if s.kind=="banish" and d.owner==actor then a.ally=true end
 end
 if b then a.target2=b.lane;a.uid2=b.uid end
 return if R.check(g,actor,a)==nil then a else nil
end
function A.choose(s:State,g:T.Match,actor:number,attacker:number,target:number):(boolean,string)
 if s.attacker~=attacker or s.revision~=g.rev then
  local fresh,problem=A.begin(g,actor,attacker,"attack")
  if problem then return false,problem end
  s.attacker=attacker;s.revision=g.rev;s.uid=fresh.uid;s.selected={};s.need=fresh.need
 end
 local yes,msg=A.toggle(s,g,actor,3-actor,target)
 if yes then s.target=0;s.revision=-1;table.clear(s.selected) end
 return yes,msg
end
return A
