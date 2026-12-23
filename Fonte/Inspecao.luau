--!strict
local UI=require(script.Parent.AnimeUI)
local Art=require(script.Parent.ArteHUD)
local Theme=require(script.Parent.Tema)
local T=require(script.Parent.Types)
local C=require(script.Parent.CardCatalog).cards
local W=require(script.Parent.Mundos)
local R=require(script.Parent.Regras)
local H=require(script.Parent.Habilidades)
local Support=require(script.Parent.Suporte)
local Portrait=require(script.Parent.Retrato3D)
local I={}
type Args={id:string,phase:number,hp:number,atk:number?,shield:number?,ability:string,status:string,ready:boolean,actions:{string},close:()->(),choose:(string)->(),hand:boolean}
local names:{[string]:string}={attack="Atacar",support="Curar",transform="Transformar · "..H.transform,banish="Banir · 0 mana",back="Voltar à mão"}
local function actionName(c:T.Card,kind:string):string
 if kind~="support" then return names[kind] end
 return if c.special=="shield" then "Dar escudo" elseif c.special=="buff" then "Fortalecer" elseif c.special=="paralyze" then "Paralisar" else "Curar"
end
function I.instruction(c:T.Card):string
 return if c.special=="shield" then "Escolha uma aliada sem escudo." elseif c.special=="buff" then "Escolha uma aliada atacante sem bônus." elseif c.special=="paralyze" then "Escolha uma inimiga para bloquear seu próximo ataque." else "Escolha uma aliada ferida."
end
function I.extra(c:T.Card):string
 return if c.special=="shield" then " · +"..(c.shieldAmount or 0).." ESCUDO" elseif c.special=="buff" then " · +"..(c.buffAttack or 0).." ATK / "..(c.duration or 0).." R" elseif c.special=="paralyze" then " · PARALISA" elseif c.heal then " · +"..c.heal.." CURA" else ""
end
local function skill(id:string,charge:number):string
 local c=C[id]
 if id==H.baryon then return "Carga "..charge.."/"..H.charge.."  ·  Banir por "..H.absence.." rodadas sem gastar mana." end
 if id==H.beast then return "Por "..H.transform.." de mana, transforma-se em Shukaku com 14/14 DEF até morrer." end
 if id==H.shukaku then return "Transformada  ·  Atinge até duas frentes inimigas ao mesmo tempo." end
 if c.visual=="NarutoSage" then return "Rasengan  ·  Atinge a primeira tropa da faixa." end
 if c.special=="shield" then return "Ramen: escudo de "..(c.shieldAmount or 0).." DEF que absorve dano. Não acumula. A cada "..(c.cooldown or 0).." rodadas; não gasta o ataque." end
 if c.special=="buff" then return "+"..(c.buffAttack or 0).." ATK a outra aliada por "..(c.duration or 0).." rodadas. Não ataca." end
 if c.special=="paralyze" then return "Possessão das sombras: bloqueia o ataque inimigo da próxima rodada, uma tropa por vez. Não ataca." end
 if c.heal then return "Recupera até "..c.heal.." PV de outra aliada ferida." end
 if c.producer then return "Produz +"..c.producer.." de mana." end
 return "A primeira tropa protege a faixa."
end
function I.stats(parent:Instance,c:T.Card,hp:number,brief:boolean,attack:number?,shield:number?)
 local stats={{"Escudo","DEF",if brief then tostring(hp) else hp.."/"..c.pv}}
 if c.atk>0 then table.insert(stats,1,{"Espada","ATK",tostring(attack or c.atk)}) end
 if c.special=="shield" then table.insert(stats,{"Escudo","BÔNUS","+"..(c.shieldAmount or 0)})
 elseif c.special=="buff" then table.insert(stats,{"Espada","BÔNUS","+"..(c.buffAttack or 0)})
 elseif c.special=="paralyze" then table.insert(stats,{"Tempo","BLOQ.","1 R"})
 elseif c.heal then table.insert(stats,{"Cura","CURA","+"..c.heal}) end
 -- A proteção recebida é diferente da DEF base; jamais a soma ao PV.
 if not brief and shield and shield>0 and #stats==2 then table.insert(stats,{"Escudo","ATIVO","+"..shield}) end
 for n,item in ipairs(stats) do
  local w=1/#stats;local x=(n-1)*w
  if n>1 then
   local div=UI.frame(parent,x,.1,0,.80,Theme.luz);div.BackgroundTransparency=.69;div.Size=UDim2.new(0,1,.8,0)
  end
  UI.icon(parent,item[1],x+w*.235,.50,w*.36,.88)
  local left=x+w*.40
  if not brief then
   local category=UI.label(parent,item[2],left,0,w*.57,.36,13,Theme.muted,true)
   category.TextXAlignment=Enum.TextXAlignment.Left
  end
  local value=UI.label(parent,item[3],left,if brief then 0 else .33,w*.58,if brief then 1 else .67,22,if item[1]=="Cura" then Theme.cura else Theme.gelo)
  value.Font=Theme.numero;value.TextXAlignment=Enum.TextXAlignment.Left
 end
end
local function show(root:Frame,a:Args):Frame
 local c=C[a.id]
 -- Se a folha ocupar a base, o cristal do HUD acompanha a borda superior.
 local reserve=root:FindFirstChild("Mana")
 local saved=if reserve and reserve:IsA("Frame") then reserve.Position else UDim2.new()
 local panel=UI.shell(root,0,0,1,1);panel.Name=if a.hand then "Ficha da mão" else "Inspecao";panel.ZIndex=12
 local function region():Frame
  local area=UI.frame(panel,0,0,1,1,Theme.noite);area.BackgroundTransparency=1;return area
 end
 local header=region();local bust=region();local info=region();local actions=region()
 local badge=Art.draw(header,"Tipo"..(if c.exclusive then 4 else c.cost),0,.08,.14,.83,.43)
 UI.label(badge,if c.exclusive then "Forma" else "T"..c.cost,.1,.12,.8,.76,18,Theme.ouro)
 local title=UI.label(header,c.name,.165,.025,if c.exclusive then .675 else .54,.95,28)
 title.TextXAlignment=Enum.TextXAlignment.Left
 if not c.exclusive then
  local cost=Art.mana(header,.77,.5,.155,.95,c.cost);cost.AnchorPoint=Vector2.new(.5,.5)
  cost:SetAttribute("Descricao","Custo "..c.cost.." de mana")
 end
 local close=UI.tile(header,"",.856,.04,.144,.92,UI.panel,a.close)
 close.Name="Fechar";UI.icon(close,"Fechar",.5,.5,.58,.59)
 local stage=if c.world then Art.land(bust,c.world,0,0,1,1) else UI.frame(bust,0,0,1,1,Theme.metal)
 stage.ClipsDescendants=true
 local window=UI.frame(stage,.01,.015,.98,.91,Theme.metal);window.BackgroundTransparency=1
 Portrait.mount(window,a.id,a.phase)
 local caption=UI.frame(stage,0,.82,1,.18,Theme.tinta);caption.BackgroundTransparency=.12
 UI.icon(caption,if c.category=="Suporte" then "Cura" elseif c.category=="Defensiva" then "Escudo" else "Espada",.08,.5,.115,.82)
 UI.label(caption,c.category or c.role,.14,.05,.345,.9,16)
 if c.world then UI.icon(caption,Theme.mundos[c.world],.568,.5,.115,.82) end
 UI.label(caption,if c.world then W.names[c.world] else "Livre",.63,.05,.35,.9,16)
 local stats=UI.frame(info,0,.012,1,.325,Theme.metal);stats.BackgroundTransparency=1
 I.stats(stats,c,a.hp,false,a.atk,a.shield);UI.line(info,.39)
 local text=UI.label(info,a.ability,.026,.425,.95,.31,17,Theme.gelo,true)
 text.TextXAlignment=Enum.TextXAlignment.Left
 UI.icon(info,if a.ready then "Pronto" else "Tempo",.075,.86,.10,.23)
 local status=UI.label(info,a.status,.15,.74,.84,.24,17,if a.ready then Theme.cura else Theme.ouro)
 status.TextXAlignment=Enum.TextXAlignment.Left
 for i,kind in ipairs(a.actions) do
  local w=1/#a.actions
  local control=UI.tile(actions,actionName(c,kind),(i-1)*w+.008,0,w-.016,1,if i==#a.actions then UI.gold else UI.panel,function() a.choose(kind) end)
  if kind=="back" then UI.icon(control,"Voltar",.112,.50,.152,.63) end
 end
 if #a.actions==0 then
  UI.line(actions,.07)
  local back=UI.tile(actions,"Voltar",.17,.175,.66,.805,UI.panel,a.close)
  UI.icon(back,"Voltar",.142,.5,.173,.64)
 end
 local function rect(obj:GuiObject,x:number,y:number,w:number,h:number)
  obj.Position=UDim2.fromScale(x,y);obj.Size=UDim2.fromScale(w,h)
 end
 local function layout()
  local v=root.AbsoluteSize
  local mobile=v.Y<535 or v.X<800
  local wide=mobile and v.X>v.Y
  if reserve and reserve:IsA("Frame") then
   reserve.Position=if mobile then UDim2.fromScale(.296,.012) else saved
  end
  local height=if wide then math.min(315,v.Y*.84) else math.min(if mobile then 535 else 630,v.Y*.82)
  local width=if wide then math.min(v.X*.94,680) else math.min(v.X*.95,math.clamp(height*.655,282,414))
  if a.hand and not wide then
   height=math.min(height,v.X*.95*7/5);width=height*5/7
  end
  panel.Size=UDim2.fromOffset(math.floor(width),math.floor(height))
  if mobile then
   panel.AnchorPoint=Vector2.new(.5,1);panel.Position=UDim2.fromScale(.5,.994)
  else
   panel.AnchorPoint=Vector2.new(if a.hand then .5 else 1,.5);panel.Position=UDim2.fromScale(if a.hand then .5 else .987,.518)
  end
  if wide then
   rect(header,.435,.048,.536,.177);rect(bust,.027,.064,.384,.868)
   if a.hand then
    local ratio=math.min(.397,.865*height/width*5/7)
    rect(bust,.22-ratio*.5,.064,ratio,ratio*width/height*7/5)
   end
   rect(info,.435,.245,.536,.485);rect(actions,.435,.762,.536,.185)
  else
   rect(header,.049,.032,.90,.102);rect(bust,.05,.146,.9,.393)
   rect(info,.056,.55,.888,.29);rect(actions,.056,.854,.888,.104)
  end
 end
 layout()
 local change=root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 panel.Destroying:Connect(function()
  change:Disconnect()
  if reserve and reserve:IsA("Frame") and reserve.Parent then reserve.Position=saved end
 end)
 return panel
end
function I.card(root:Frame,id:string,phase:number,back:()->()):Frame
 return show(root,{id=id,phase=phase,hp=C[id].pv,ability=skill(id,0),status="Na mão",ready=false,actions={"back"},close=back,hand=true,choose=function() back() end})
end
function I.open(root:Frame,g:T.Match,owner:number,lane:number,seat:number,onClose:()->(),onAction:(string)->()):Frame?
 local u=g.players[owner].field[lane] or g.players[owner].away[lane];if not u then return nil end
 local c=C[u.id]
 local turnReady=g.turn==owner and g.winner==0 and g.choosing==0
 local attackReady=R.ready(g,u) and c.atk>0 and u.blockedRound~=g.round
 local supportReady=Support.ready(g,u)
 local ready=turnReady and (attackReady or supportReady or (R.ready(g,u) and (u.id==H.beast or u.id==H.baryon)))
 local status=if u.returnRound then "Banida até a rodada "..u.returnRound elseif u.born==g.round then "Aguardando próxima rodada" elseif not turnReady then "Aguarda o turno" elseif u.channelUntil and u.channelUntil>g.round then "Sombras em ação" elseif u.blockedRound==g.round and not supportReady then "Ataque paralisado" elseif u.id==H.baryon and (u.charge or 0)>=H.charge then "Especial pronto" elseif ready then "Pronta para agir" else "Já agiu"
 local actions:{string}={}
 if owner==seat and turnReady then
  local reason:string?=nil
  for _,kind in ipairs({"attack","support","transform","banish"}) do
   local _,_,err=R.options(g,seat,lane,kind)
   if not err then table.insert(actions,kind)
   elseif (kind=="support" and (c.heal or c.special) and g.cfg.profile=="Arena" and supportReady)
    or (kind=="transform" and u.id==H.beast) or (kind=="banish" and u.id==H.baryon and (u.charge or 0)>=H.charge) then reason=err end
  end
  if #actions==0 and reason then status=reason end
 end
 local active:{string}={}
 if (u.shield or 0)>0 then table.insert(active,"Escudo "..tostring(u.shield)) end
 if u.buffUntil and u.buffUntil>g.round then table.insert(active,"+"..(u.buffAttack or 0).." ATK · "..(u.buffUntil-g.round).." R") end
 if u.blockedRound and u.blockedRound>=g.round then table.insert(active,"Bloq. R"..u.blockedRound) end
 if c.special=="shield" and u.supportRound and g.round-u.supportRound<(c.cooldown or 0) then
  table.insert(active,"Ramen R"..(u.supportRound+(c.cooldown or 0)))
 end
 if #active>0 then status=status.." · "..table.concat(active," · ") end
 return show(root,{id=u.id,phase=(u.uid or lane)*.37,hp=u.pv,atk=Support.attack(g,u),shield=u.shield,ability=skill(u.id,u.charge or 0),status=status,ready=ready and (owner~=seat or #actions>0),actions=actions,close=onClose,hand=false,choose=onAction})
end
return I
