--!strict
-- A mesma escultura articulada serve para a mão e para o campo. Nenhum asset externo obrigatório.
local Anime=require(script.Parent.TropasAnime)
local Art=require(script.Parent.ArteHUD)
local Material=require(script.Parent.MaterialTropa)
local cards=require(script.Parent.CardCatalog).cards
local Bind=require(script.Parent.RigTropa)
local Gestos=require(script.Parent.Gestos)
local F={}
local V=Vector3.new
local cf=CFrame.new
local rot=CFrame.Angles
local rgb=Color3.fromRGB
local ink=rgb(34,38,57)
local gold=rgb(255,209,112)
local skin=rgb(216,157,115)
local palettes={Akari=rgb(208,69,73),Goro=rgb(56,138,165),Rei=rgb(113,89,180),Yuna=rgb(60,153,108),Rival=rgb(45,70,106)}
function F.part(parent:Instance,name:string,size:Vector3,pos:CFrame,color:Color3,shape:Enum.PartType?):Part
 local p=Instance.new("Part")
 p.Name=name;p.Size=size;p.CFrame=pos;p.Color=color;p.Anchored=true
 p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
 p.Material=Enum.Material.SmoothPlastic
 if shape then p.Shape=shape end
 p.Parent=parent
 return p
end
local function group(parent:Instance,name:string):Model
 local m=Instance.new("Model");m.Name=name;m.Parent=parent
 m.WorldPivot=cf()
 return m
end
export type Rig={skeleton:Bind.Rig?,key:string?,model:Model,body:Model,head:Model,left:Model,right:Model,scale:number,phase:number,family:string,base:CFrame,anime:Anime.Rig?,imported:boolean?,missing:boolean?,duelist:boolean?}
function F.make(parent:Instance,id:string,scale:number,hand:boolean):Rig
 local custom=Anime.make(parent,id,scale)
 if custom then
  local m=custom.model;m.Name=id
  return {model=m,body=m,head=m,left=m,right=m,scale=scale,phase=0,family="NarutoSage",base=cf(),anime=custom}
 end
 if cards[id] and cards[id].visual then
  local m=Material.make(parent,id,Anime.template(id),scale)
  return {model=m,body=m,head=m,left=m,right=m,scale=scale,phase=0,family=cards[id].family or id,
   base=cf(),key=cards[id].visual,imported=true,missing=m:GetAttribute("Pendente")==true}
 end
 local family=string.match(id,"^%a+") or "Akari"
 if family=="AkariAsc" then family="Akari" end
 local coat=palettes[family] or palettes.Rival
 local m=group(parent,id)
 local body=group(m,"Casaco")
 local head=group(m,"Rosto")
 local left=group(m,"Braço E")
 local right=group(m,"Braço D")
 -- Frente do personagem em +Z.
 for _,sign in ipairs({-1,1}) do
  F.part(m,"Bota",(if hand then V(.36,.72,.43) else V(.53,.89,.59)),cf(sign*(if hand then .23 else .28),if hand then .39 else .445,0),ink)
 end
 F.part(body,"Túnica",(if hand then V(1.08,.98,.57) else V(1.08,1.15,.62)),cf(0,.13,0),coat)
 F.part(body,"Cinto",V(1.10,.16,.59),cf(0,-.23,0),ink)
 F.part(body,"Gola",V(.92,.18,.60),cf(0,.58,.01),gold)
 for _,sign in ipairs({-1,1}) do
  F.part(body,"Placa de armadura",V(.34,.58,.12),cf(sign*.29,.17,.31)*rot(0,0,sign*.14),coat:Lerp(gold,.23))
  F.part(body,"Rebite",V(.095,.095,.07),cf(sign*.31,.31,.39),gold,Enum.PartType.Ball)
 end
 F.part(body,"Emblema",V(.19,.19,.10),cf(0,.36,.39)*rot(0,0,.78),gold)
 F.part(body,"Faixa",V(.14,.86,.06),cf(.15,.16,.31)*rot(0,0,-.45),gold)
 F.part(head,"Cabeça",(if hand then V(.76,.73,.67) else V(.84,.69,.72)),cf(),skin)
 F.part(head,"Cabelo",V(.85,.28,.77),cf(0,.34,-.015),ink)
 F.part(head,"Franja",V(.35,.19,.14),cf(-.22,.21,.32)*rot(0,0,-.28),ink)
 for _,sign in ipairs({-1,1}) do
  if hand then -- Avatar substituto temporário, não é uma tropa.
   F.part(head,"Olho",V(.17,.09,.04),cf(sign*.18,.035,.346),rgb(248,244,232))
   F.part(head,"Íris",V(.075,.085,.04),cf(sign*.18,.035,.372),coat)
   F.part(head,"Sobrancelha",V(.19,.045,.04),cf(sign*.18,.12,.36)*rot(0,0,-sign*.16),ink)
  end
  F.part(head,"Mecha",V(.18,.36,.19),cf(sign*.37,.14,.20)*rot(0,0,sign*.23),ink)
 end
 local function arm(model:Model,sign:number)
  F.part(model,"Ombreira",(if hand then V(.4,.39,.49) else V(.54,.43,.59)),cf(0,-.08,0),coat)
  F.part(model,"Manga",(if hand then V(.29,.40,.34) else V(.53,.44,.56)),cf(sign*.035,-.33,.05),ink)
  F.part(model,"Luva",(if hand then V(.31,.27,.34) else V(.52,.28,.54)),cf(sign*.04,-.52,.16),skin)
 end
 arm(left,-1);arm(right,1)
 if hand then
  for i=-1,1 do
   local pose=cf(i*.21,-.40,.36)*rot(-.15,0,-i*.25)
   local card=F.part(right,"Carta física "..(i+2),V(.37,.518,.055),pose,rgb(23,53,120))
   Art.back(card)
  end
 elseif family=="Goro" then
  F.part(left,"Escudo",V(.82,.96,.18),cf(-.09,-.34,.32),gold)
  F.part(left,"Insígnia",V(.56,.65,.12),cf(-.09,-.34,.44),coat)
  F.part(left,"Núcleo",V(.23,.23,.15),cf(-.09,-.34,.54)*rot(0,0,.78),gold).Material=Enum.Material.Neon
 elseif family=="Rei" or family=="Akari" then
  F.part(right,"Lâmina",V(.16,1.32,.13),cf(.17,-.12,.27)*rot(0,0,-.32),rgb(213,231,242))
  F.part(right,"Guarda",V(.5,.12,.22),cf(.02,-.55,.27)*rot(0,0,-.32),gold)
  F.part(right,"Gume",V(.045,1.2,.15),cf(.25,-.1,.27)*rot(0,0,-.32),coat).Material=Enum.Material.Neon
 else
  F.part(right,"Cajado",V(.09,1.45,.11),cf(0,-.03,.26),gold)
  F.part(right,"Cristal",V(.27,.31,.27),cf(0,.74,.26),coat,Enum.PartType.Ball)
 end
 local tier=tonumber(string.match(id,"%d+$")) or 1
 if tier>=2 then
  F.part(body,"Ombreira dourada",V(.48,.20,.61),cf(-.48,.51,0)*rot(0,0,-.14),gold)
 end
 if tier>=3 then
  F.part(head,"Diadema",V(.88,.13,.78),cf(0,.29,0),coat:Lerp(gold,.48))
 end
 if tier>=4 then
  for _,sign in ipairs({-1,1}) do
   local horn=F.part(head,"Cristal dimensional",V(.16,.44,.20),cf(sign*.38,.54,0)*rot(0,0,-sign*.42),gold)
   horn.Material=Enum.Material.Neon
  end
 end
 local controller=Instance.new("AnimationController");controller.Parent=m
 Instance.new("Animator").Parent=controller -- preparado para clips publicados; o idle local é procedural.
 if not hand then
  local outline=Instance.new("Highlight");outline.Name="AnimeCardsOutline";outline.Adornee=m
  outline.DepthMode=Enum.HighlightDepthMode.Occluded;outline.FillTransparency=1;outline.OutlineColor=Color3.new();outline.OutlineTransparency=0;outline.Parent=m
 end
 if not hand then require(script.Parent.Cabelos).legacy(m,head) end
 m:ScaleTo(scale)
 return {model=m,body=body,head=head,left=left,right=right,scale=scale,phase=#id*.79,family=family,base=cf(),duelist=hand}
end
function F.training(parent:Instance,variant:number):Rig
 local m=require(script.Parent.AlvoTreino).make(parent,variant)
 return {model=m,body=m,head=m,left=m,right=m,scale=1,phase=0,base=cf(),family="Treino",key="Treino",imported=true,skeleton=Bind.bind(m)}
end
function F.emitter(r:Rig,name:string):Vector3
 if r.anime and name=="RightHand" then return Anime.hand(r.anime) end
 if r.skeleton then
  local pos=Bind.point(r.skeleton,name)
  if pos then return pos end
 end
 local sign=if name:sub(1,4)=="Left" then 1 else -1
 return (r.base:PointToWorldSpace(V(.42*sign,1.41,.34)*r.scale))
end
function F.pose(r:Rig,base:CFrame,t:number,gesture:number,recoil:number,lift:number,attackAge:number?,action:Gestos.Action?)
 if r.anime then
  local posed=if gesture>0 and not attackAge then base*rot(0,gesture*.16,0) else base
  Anime.pose(r.anime,posed,t,attackAge,recoil);r.base=posed;return
 end
 if r.imported then
  if r.missing then
   if base~=r.base then r.model:PivotTo(base) end
  else
   local skeleton=r.skeleton or Bind.bind(r.model);r.skeleton=skeleton
   Gestos.pose(skeleton,r.key or "",base,t,gesture,recoil,action)
  end
  r.base=base;return
 end
 local s=r.scale
 local breathe=math.sin(t*(if r.duelist then (if r.family=="Goro" then 1.65 else 2.04) else math.pi*2/(if r.family=="Goro" then 4.4 else 4.0))+r.phase)
 local sway=math.sin(t*1.3+r.phase)
 -- Só reposiciona a raiz durante um deslocamento. Os membros têm pivôs independentes.
 if base~=r.base then r.model:PivotTo(base);r.base=base end
 local chest=base*cf(0,((if r.duelist then 1+.034*breathe else 1.29+.022*breathe)+lift)*s,0)*rot(-recoil*.28,0,sway*.025)
 r.body:PivotTo(chest)
 r.head:PivotTo(chest*cf(0,(if r.duelist then .99 else 1.03)*s,0)*rot(recoil*.18,.075*sway,.025*breathe))
 r.left:PivotTo(chest*cf(-(if r.duelist then .64 else .81)*s,.44*s,0)*rot(-.34+.08*breathe-gesture*.28,0,-.19))
 r.right:PivotTo(chest*cf((if r.duelist then .64 else .81)*s,.44*s,0)*rot(-.52-.07*breathe-gesture*.95,0,.20-gesture*.27))
end
return F
