--!strict
-- Painel lateral contextual, sem duplicar o modelo tridimensional.
local UI=require(script.Parent.AnimeUI)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local W=require(script.Parent.Mundos)
local R=require(script.Parent.Regras)
local I={}
function I.open(root:Frame,g:T.Match,owner:number,lane:number,seat:number,onClose:()->(),onAttack:()->()):Frame?
 local u=g.players[owner].field[lane];if not u then return nil end
 local c=C[u.id]
 local panel=UI.frame(root,.70,.16,.285,.49,UI.bg);panel.Name="Inspecao";panel.Active=true
 local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,12);round.Parent=panel
 local stroke=Instance.new("UIStroke");stroke.Color=Color3.fromRGB(216,186,119);stroke.Thickness=2;stroke.Parent=panel
 UI.tile(panel,"TIPO "..c.cost.."  ·  "..c.cost.." mana",.04,.025,.74,.09,UI.gold,nil)
 UI.tile(panel,"×",.80,.025,.16,.09,UI.enemy,onClose)
 UI.tile(panel,c.name,.04,.13,.92,.13,UI.roles[c.role] or UI.panel,nil)
 UI.tile(panel,(c.category or c.role).." · "..(if c.world then W.names[c.world] else "Livre"),.04,.28,.92,.09,UI.panel,nil)
 UI.tile(panel,"⚔ "..c.atk.." ATQ",.04,.39,.45,.13,UI.enemy,nil)
 UI.tile(panel,"♥ "..u.pv.."/"..c.pv.." PV",.51,.39,.45,.13,UI.ally,nil)
 local skill=if c.visual=="NarutoSage" then "Rasengan: apresentação visual do ataque normal (sem dano adicional)." elseif c.category=="Suporte" and g.cfg.profile=="Arena" then "Suporte: cura 2 PV de um aliado ferido." elseif c.producer then "Produção: +"..c.producer.." mana (conforme modo)." else "Sem habilidade ativa adicional."
 UI.tile(panel,skill.."\nEfeitos/bônus persistentes: não registrados neste sistema.",.04,.55,.92,.20,UI.panel,nil)
 local ready=R.ready(g,u) and g.turn==owner and g.winner==0 and g.choosing==0
 UI.tile(panel,if ready then "Pronto para atacar" else "Ataque indisponível",.04,.77,.92,.09,UI.panel,nil)
 if owner==seat and ready then UI.tile(panel,"⚔ Atacar",.04,.88,.92,.09,UI.gold,onAttack) end
 return panel
end
return I
