--!strict
-- Modelos adaptados. A chave é o vínculo lógico da carta, o nome artístico é separado.
local data:{[string]:any}=table.clone(require(script.Parent.OriginaisDados))
for _,family in {require(script.Parent.ModelosWest143),require(script.Parent.ModelosRock143),require(script.Parent.ModelosSky143),require(script.Parent.ModelosDark143)} do
 for key,v in pairs(family) do assert(not data[key],key);data[key]=v end
end
local cache:{[string]:Model}={}
local O={}
local cf=CFrame.new
local V=Vector3.new
local rad=math.rad
function O.name(key:string):string?
 local d=data[key];return if d then d.nome else nil
end
function O.get(key:string):Model?
 if cache[key] then return cache[key] end
 local d=data[key];if not d then return nil end
 local m=Instance.new("Model")
 m.Name="Adaptado · "..d.nome;m.WorldPivot=cf()
 m:SetAttribute("AnimeOriginal",d.nome);m:SetAttribute("AnimeYawDegrees",0)
 m:SetAttribute("AnimePortraitSpan",if key=="Shukaku" then .88 elseif key=="TsunadeHokage" then .74 elseif key=="NarutoBase" then .69 else .66)
 m:SetAttribute("AnimePortraitFocus",if key=="GaaraFerido" then .348 elseif key=="Shukaku" then .37 else .356)
 local k=if key=="Shukaku" then .008 elseif key=="KillerBeeShippuden" then .0095 else .0082
 local first:BasePart?=nil
 local top=0
 local bodyTop=0
 for _,v in ipairs(d.p) do
  local p=Instance.new("Part")
  p.Name=v[2];p:SetAttribute("AnimeJoint",v[1])
  if v[14]==1 then p:SetAttribute("Detalhe",true) end
  p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
  p.Shape=if v[4]==1 then Enum.PartType.Ball elseif v[4]==2 then Enum.PartType.Cylinder elseif v[4]==3 then Enum.PartType.Wedge else Enum.PartType.Block
  p.Material=Enum.Material.SmoothPlastic;p.Color=Color3.fromHex(v[3])
  p.Size=V(v[8],v[9],v[10])*k
  local c=cf(V(v[5],v[6],v[7])*k)*CFrame.Angles(rad(v[11]),rad(v[12]),rad(v[13]))
  if v[4]==3 and v[2]=="Ponta" and v[1]~="RightWeapon" then c=cf(c.Position)*CFrame.Angles(0,0,rad(v[11]))*CFrame.Angles(0,rad(v[12]),0) end
  p.CFrame=c;p.Parent=m
  top=math.max(top,c.Y+.5*(math.abs(c.RightVector.Y)*p.Size.X+math.abs(c.UpVector.Y)*p.Size.Y+math.abs(c.ZVector.Y)*p.Size.Z))
  if v[1]=="Head" and v[2]=="Head" then bodyTop=c.Y+p.Size.Y*.5 end
  first=first or p
 end
 if first then
  for name,pos in pairs(d.a) do
   local mark=Instance.new("Attachment");mark.Name="Anime"..name
   local transform=cf(V(pos[1],pos[2],pos[3])*k)
   if name=="Front" and not require(script.Parent.OriginaisDados)[key] then transform*=CFrame.Angles(0,math.pi,0) end
   mark.CFrame=first.CFrame:ToObjectSpace(transform);mark.Parent=first
  end
 end
 if key=="TeuchiIchiraku" or key=="SasoriMarionnette" then m:SetAttribute("AnimePortraitFull",true);m:SetAttribute("AnimePortraitSpan",1.05);m:SetAttribute("AnimePortraitFocus",.5) end
 m:SetAttribute("AnimeEnvelopeHeight",top)
 m:SetAttribute("Altura",if key=="Shukaku" or key=="TeuchiIchiraku" or key=="SasoriMarionnette" or bodyTop<=0 then top else bodyTop)
 cache[key]=m
 return m
end
function O.copy(parent:Instance,source:Model,id:string,scale:number):Model
 local model=source:Clone();model.Name=id
 -- O pivô de um Model importado pode assumir o centro da caixa no primeiro acesso.
 model.WorldPivot=CFrame.identity
 if scale~=1 then model:ScaleTo(scale) end
 model:SetAttribute("Altura",(tonumber(source:GetAttribute("Altura")) or 2.6)*scale)
 local outline=Instance.new("Highlight");outline.Name="AnimeCardsOutline"
 outline.DepthMode=Enum.HighlightDepthMode.Occluded;outline.Adornee=model
 outline.FillTransparency=1;outline.OutlineTransparency=0;outline.OutlineColor=Color3.new();outline.Parent=model
 model.Parent=parent
 return model
end
return O
