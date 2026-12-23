--!strict
-- Dados de teste privados, habilitados em Servidor.server somente em Studio + Duelo local.
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local roster=require(script.Parent.Elenco)
local H=require(script.Parent.Habilidades)
local M={}
function M.prepare(g:T.Match)
 assert(g.cfg.profile=="Arena")
 g.choosing=0;g.lanes=24;g.round=12;g.turn=1
 for owner,p in ipairs(g.players) do
  p.worlds={2,1,6,5};p.offered={};p.picks={};p.hand={};p.power="Aurora"
  p.mana=44;p.granted=44;p.entries=0;p.spent=0
  for _,v in ipairs(roster) do if not v.exclusive and not v.world then table.insert(p.hand,v.id) end end
  local function place(lane:number,id:string,hp:number?)
   g.serial+=1
   local c=C[id]
   p.field[lane]={uid=g.serial,owner=owner,lane=lane,id=id,form=c.form,pv=hp or c.pv,
    born=9,acted=0,farmed=0,charge=if id==H.baryon then H.charge else 0}
  end
  place(1,H.baryon);place(4,"Akari@2:2");place(7,H.beast);place(10,"Akari@1:3",3)
  place(13,"Goro@6:1");place(14,"Goro@6:3");place(19,"Yuna@5:3");place(22,"Yuna@5:1")
 end
end
return M
