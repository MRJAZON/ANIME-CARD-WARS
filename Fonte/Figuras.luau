--!strict
-- A mesma escultura articulada serve para a mão e para o campo. Nenhum asset externo obrigatório.
local Anime=require(script.Parent.TropasAnime)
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
export type Rig={model:Model,body:Model,head:Model,left:Model,right:Model,scale:number,phase:number,family:string,base:CFrame,anime:Anime.Rig?}
function F.make(parent:Instance,id:string,scale:number,hand:boolean):Rig
 local custom=Anime.make(parent,id,scale)
 if custom then
  local m=custom.model
  return {model=m,body=m,head=m,left=m,right=m,scale=scale,phase=0,family="NarutoSage",base=cf(),anime=custom}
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
  F.part(m,"Bota",V(.36,.72,.43),cf(sign*.23,.39,0),ink)
 end
 F.part(body,"Túnica",V(1.08,.98,.57),cf(0,.13,0),coat)
 F.part(body,"Cinto",V(1.10,.16,.59),cf(0,-.23,0),ink)
 F.part(body,"Gola",V(.92,.18,.60),cf(0,.58,.01),gold)
 for _,sign in ipairs({-1,1}) do
  F.part(body,"Placa de armadura",V(.34,.58,.12),cf(sign*.29,.17,.31)*rot(0,0,sign*.14),coat:Lerp(gold,.23))
  F.part(body,"Rebite",V(.095,.095,.07),cf(sign*.31,.31,.39),gold,Enum.PartType.Ball)
 end
 F.part(body,"Emblema",V(.19,.19,.10),cf(0,.36,.39)*rot(0,0,.78),gold)
 F.part(body,"Faixa",V(.14,.86,.06),cf(.15,.16,.31)*rot(0,0,-.45),gold)
 F.part(head,"Cabeça",V(.76,.73,.67),cf(),skin)
 F.part(head,"Cabelo",V(.85,.28,.77),cf(0,.34,-.015),ink)
 F.part(head,"Franja",V(.35,.19,.14),cf(-.22,.21,.32)*rot(0,0,-.28),ink)
 for _,sign in ipairs({-1,1}) do
  F.part(head,"Olho",V(.17,.09,.04),cf(sign*.18,.035,.346),rgb(248,244,232))
  F.part(head,"Íris",V(.075,.085,.04),cf(sign*.18,.035,.372),coat)
  F.part(head,"Sobrancelha",V(.19,.045,.04),cf(sign*.18,.12,.36)*rot(0,0,-sign*.16),ink)
  F.part(head,"Mecha",V(.18,.36,.19),cf(sign*.37,.14,.20)*rot(0,0,sign*.23),ink)
 end
 local function arm(model:Model,sign:number)
  F.part(model,"Ombreira",V(.4,.39,.49),cf(0,-.08,0),coat)
  F.part(model,"Manga",V(.29,.40,.34),cf(sign*.035,-.33,.05),ink)
  F.part(model,"Luva",V(.31,.27,.34),cf(sign*.04,-.52,.16),skin)
 end
 arm(left,-1);arm(right,1)
 if hand then
  for i=-1,1 do
   local pose=cf(i*.21,-.40,.36)*rot(-.15,0,-i*.25)
   F.part(right,"Carta física "..(i+2),V(.33,.52,.055),pose,rgb(241,219,171))
   F.part(right,"Verso",V(.28,.46,.02),pose*cf(0,0,.034),ink)
   F.part(right,"Selo",V(.12,.12,.02),pose*cf(0,0,.054)*rot(0,0,.78),gold)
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
 m:ScaleTo(scale)
 return {model=m,body=body,head=head,left=left,right=right,scale=scale,phase=#id*.79,family=family,base=cf()}
end
function F.pose(r:Rig,base:CFrame,t:number,gesture:number,recoil:number,lift:number,attackAge:number?)
 if r.anime then Anime.pose(r.anime,base,t,attackAge,recoil);r.base=base;return end
 local s=r.scale
 local breathe=math.sin(t*(if r.family=="Goro" then 1.65 else 2.15)+r.phase)
 local sway=math.sin(t*1.3+r.phase)
 -- Só reposiciona a raiz durante um deslocamento. Os membros têm pivôs independentes.
 if base~=r.base then r.model:PivotTo(base);r.base=base end
 local chest=base*cf(0,(1+.034*breathe+lift)*s,0)*rot(-recoil*.28,0,sway*.025)
 r.body:PivotTo(chest)
 r.head:PivotTo(chest*cf(0,.99*s,0)*rot(recoil*.18,.075*sway,.025*breathe))
 r.left:PivotTo(chest*cf(-.64*s,.44*s,0)*rot(-.34+.08*breathe-gesture*.28,0,-.19))
 r.right:PivotTo(chest*cf(.64*s,.44*s,0)*rot(-.52-.07*breathe-gesture*.95,0,.20-gesture*.27))
end
return F
