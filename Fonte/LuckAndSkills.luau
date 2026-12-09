--!strict
local T=require(script.Parent.Types)
local M={}
function M.event(g:T.Match,name:string,actor:number,lane:number,id:string):T.Event
 return {name=name,round=g.round,actor=actor,lane=lane,card=id,old="",target="",base=0,
 factor=1,bonus=0,crit=false,dodged=false,final=0,before=0,after=0,revision=g.rev}
end
function M.on(g:T.Match,name:string,handler:T.Handler)
 local list=g.hooks[name] or {}
 table.insert(list,handler)
 g.hooks[name]=list
end
function M.emit(g:T.Match,name:string,e:T.Event)
 local entry=table.clone(e)
 entry.name=name
 for _,handler in ipairs(g.hooks[name] or {}) do
  -- Cada ouvinte recebe uma cópia. Só o retorno de onBeforeDamage altera o golpe.
  local ok,v=pcall(handler,table.clone(entry))
  if ok and name=="onBeforeDamage" and type(v)=="number" and v==v and math.abs(v)<math.huge then
   entry.bonus+=v
  end
 end
 e.bonus=entry.bonus
 table.insert(g.log,entry)
end
function M.damage(g:T.Match,e:T.Event)
 M.emit(g,"onBeforeDamage",e)
 if g.cfg.luck~="Desativada" then
  e.dodged=g.rng()<g.cfg.dodge
  if not e.dodged then
   e.crit=g.rng()<g.cfg.critical
   e.factor=(1+(2*g.rng()-1)*g.cfg.variation)*(if e.crit then g.cfg.multiplier else 1)
  end
 end
 e.final=if e.dodged then 0 else math.max(0,math.floor((e.base+e.bonus)*e.factor+0.5))
end
return M
