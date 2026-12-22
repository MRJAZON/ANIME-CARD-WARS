--!strict
-- Réplicas locais sentadas. Não toca no Character real nem no mapa.
local Players=game:GetService("Players")
local F=require(script.Parent.Figuras)
local Art=require(script.Parent.ArteHUD)
local A={}
local V=Vector3.new
local cf=CFrame.new
local rot=CFrame.Angles
local rgb=Color3.fromRGB
local TARGET_HEIGHT=11.7 -- 4,5 vezes a tropa de 2,6 studs
local FLOOR_DEPTH=6.30
-- Folga para cabelo e chapéu em volta da cabeça, em studs (um quarto da altura do duelista). O contorno usado
-- pela câmera não passa disso: um acessório maior pode sair da área livre, mas não afasta a câmera da mesa.
A.HEADWEAR=2.9
export type Joint={motor:Motor6D,rest:CFrame,key:string}
export type Card={model:Model,angle:number,index:number}
export type Avatar={model:Model?,fallback:F.Rig,joints:{Joint},chair:Model,cards:{Card},hand:BasePart?,height:number,width:number,gap:number,visualScale:number,rootOffset:number,seatOffset:number,base:CFrame,disposed:boolean,hidden:boolean,kind:string}
local function normalize(s:string):string return (string.lower(s):gsub("[^%w]","")) end
local function chair(parent:Instance):Model
 local m=Instance.new("Model");m.Name="Cadeira de duelo";m.WorldPivot=cf();m.Parent=parent
 local wood=rgb(116,73,49);local edge=rgb(166,110,66)
 F.part(m,"Assento",V(2.65,.28,2.25),cf(0,0,0),edge)
 F.part(m,"Almofada",V(2.46,.23,2.02),cf(0,.19,0),rgb(118,66,71))
 for _,x in ipairs({-1.02,1.02}) do for _,z in ipairs({-.83,.83}) do F.part(m,"Pé",V(.30,1.42,.30),cf(x,-.84,z),wood) end end
 for _,x in ipairs({-.98,.98}) do F.part(m,"Montante",V(.23,2.85,.25),cf(x,1.25,-1.04),wood) end
 F.part(m,"Encosto",V(2.4,1.12,.32),cf(0,1.96,-1.04),edge)
 F.part(m,"Friso",V(2.5,.16,.36),cf(0,2.55,-1.04),rgb(216,163,94))
 return m
end
local function makeCards(parent:Instance):{Card}
 local result:{Card}={}
 for i=-1,1 do
  local m=Instance.new("Model");m.Name="Leque "..(i+2);m.WorldPivot=cf();m.Parent=parent
  local card=F.part(m,"Carta física "..(i+2),V(.54,.756,.055),cf(),rgb(23,53,120))
  Art.back(card)
  table.insert(result,{model=m,angle=-i*math.rad(19),index=i})
 end
 return result
end
local function setHidden(m:Model,value:boolean)
 for _,o in ipairs(m:GetDescendants()) do if o:IsA("BasePart") then o.LocalTransparencyModifier=if value then 1 else 0 elseif o:IsA("SurfaceGui") then o.Enabled=not value end end
end
function A.visible(a:Avatar,visible:boolean)
 local hidden=not visible;if hidden==a.hidden then return end;a.hidden=hidden
 setHidden(a.model or a.fallback.model,hidden);setHidden(a.chair,hidden)
end
function A.destroy(a:Avatar)
 a.disposed=true;if a.model then a.model:Destroy() end;a.fallback.model:Destroy();a.chair:Destroy()
end
local function seatedJoints(a:Avatar,t:number,gesture:number,recoil:number)
 local b=math.sin(t*2*math.pi/4)
 for _,j in ipairs(a.joints) do
  local k=j.key;local angles=CFrame.identity
  -- Eixos no espaço do membro pai, convertidos para o frame original da junta.
  if k=="lefthip" or k=="righthip" then angles=rot(math.rad(if a.kind=="R6" then 76 else 88),0,0)
  elseif k=="leftknee" or k=="rightknee" then angles=rot(-math.rad(90),0,0)
  elseif k=="rightshoulder" then angles=rot(math.rad(if a.kind=="R6" then 67 else 32)+gesture*.05,0,math.rad(-17)+b*.008)
  elseif k=="rightelbow" then angles=rot(math.rad(108)+b*.025,0,0)
  elseif k=="leftshoulder" then angles=rot(math.rad(42),0,math.rad(12))
  elseif k=="leftelbow" then angles=rot(math.rad(48),0,0)
  elseif k=="waist" then angles=rot(-.05+recoil*.08,0,b*.012)
  elseif k=="neck" then angles=rot(b*.012,-.035*math.sin(t*.7),0) end
  j.motor.C0=cf(j.rest.Position)*angles*j.rest.Rotation
 end
end
function A.make(parent:Instance,id:number?,name:string):Avatar
 local fallback=F.make(parent,name,4.5,true)
 local result:Avatar={model=nil,fallback=fallback,joints={},chair=chair(parent),cards={},hand=nil,height=6.6,width=6.8,gap=1.8,visualScale=TARGET_HEIGHT/4.8,rootOffset=.8,seatOffset=-1.8,base=cf(),disposed=false,hidden=false,kind="R6"}
 result.chair:ScaleTo(result.visualScale)
 task.spawn(function()
  local ok,m=pcall(function()
   if id and id>0 then return Players:CreateHumanoidModelFromUserIdAsync(id) end
   -- Bot próprio: rig R15 neutro, cores distintas, sem usar o UserId humano.
   local desc=Instance.new("HumanoidDescription");desc.HeadColor=rgb(117,172,202);desc.LeftArmColor=rgb(117,172,202);desc.RightArmColor=rgb(117,172,202);desc.TorsoColor=rgb(55,74,119);desc.LeftLegColor=rgb(45,53,81);desc.RightLegColor=rgb(45,53,81)
   local bot=Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15);desc:Destroy();return bot
  end)
  if not ok or not m then return end
  if result.disposed or not parent.Parent then m:Destroy();return end
  local root=m:FindFirstChild("HumanoidRootPart");if not root or not root:IsA("BasePart") then m:Destroy();return end
  local h=m:FindFirstChildOfClass("Humanoid")
  if h then h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.AutoRotate=false;result.kind=if h.RigType==Enum.HumanoidRigType.R6 then "R6" else "R15";h:ChangeState(Enum.HumanoidStateType.Physics) end
  for _,obj in ipairs(m:GetDescendants()) do
   if obj:IsA("BaseScript") or obj:IsA("Animator") then obj:Destroy()
   elseif obj:IsA("BasePart") then obj.Anchored=obj==root;obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false;obj.Massless=true
   elseif obj:IsA("Motor6D") then obj.Transform=CFrame.identity;table.insert(result.joints,{motor=obj,rest=obj.C0,key=normalize(obj.Name)})
   elseif obj:IsA("AnimationConstraint") then
    -- Avatares R15 atualizados podem usar AnimationConstraint. Converte apenas a réplica.
    local a0,a1=obj.Attachment0,obj.Attachment1
    local p0,p1=a0 and a0.Parent,a1 and a1.Parent
    if a0 and a1 and p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
     local joint=Instance.new("Motor6D");joint.Name=obj.Name;joint.Part0=p0;joint.Part1=p1;joint.C0=a0.CFrame;joint.C1=a1.CFrame;joint.Parent=p0
     table.insert(result.joints,{motor=joint,rest=joint.C0,key=normalize(joint.Name)})
    end
    obj:Destroy()
   elseif obj:IsA("BallSocketConstraint") then obj:Destroy() end
  end
  if #result.joints==0 then m:Destroy();warn("[ANIME] Avatar sem juntas utilizáveis; mantendo réplica procedural.");return end
  m.Name=name.."_Avatar";m.PrimaryPart=root
  -- Mede apenas o corpo (não reduz a escala por cabelo/acessório gigante).
  local lo,hi=math.huge,-math.huge
  for _,part in ipairs(m:GetChildren()) do
   if part:IsA("BasePart") and part~=root then
    local q=root.CFrame:PointToObjectSpace(part.Position);local half=part.Size*.5
    lo=math.min(lo,q.Y-half.Y);hi=math.max(hi,q.Y+half.Y)
   end
  end
  local _,size=m:GetBoundingBox()
  local bodyHeight=if hi>lo then hi-lo else size.Y
  m:ScaleTo(m:GetScale()*TARGET_HEIGHT/math.max(1,bodyHeight))
  -- ScaleTo ajusta as juntas; capture os C0 novamente na escala final.
  for _,j in ipairs(result.joints) do j.rest=j.motor.C0 end
  local torso=m:FindFirstChild("LowerTorso") or m:FindFirstChild("Torso")
  local head=m:FindFirstChild("Head")
  result.height=if head and head:IsA("BasePart") then head.Position.Y+head.Size.Y*.5-root.Position.Y else 4.8
  result.width=if torso and torso:IsA("BasePart") then torso.Size.X*2.2 else 7
  result.gap=if torso and torso:IsA("BasePart") then torso.Size.Z*.5+.55 else 1.8
  local hand=m:FindFirstChild("RightHand") or m:FindFirstChild("Right Arm")
  result.hand=if hand and hand:IsA("BasePart") then hand else nil
  result.cards=makeCards(m)
  result.visualScale=TARGET_HEIGHT/4.8
  for _,card in ipairs(result.cards) do card.model:ScaleTo(result.visualScale) end
  local waistOffset=if torso and torso:IsA("BasePart") then root.Position.Y-(torso.Position.Y-torso.Size.Y*.5) else .4
  result.rootOffset=waistOffset-.08
  result.height+=result.rootOffset
  local leg=m:FindFirstChild("LeftUpperLeg") or m:FindFirstChild("Left Leg")
  if leg and leg:IsA("BasePart") then
   for _,j in ipairs(result.joints) do if j.key=="lefthip" and j.motor.Part0 then
    local hip=(j.motor.Part0.CFrame*j.rest).Position
    result.seatOffset=math.clamp(hip.Y-root.Position.Y+result.rootOffset-leg.Size.Z*.5-.305*result.visualScale,-3.4,-.65)
   end end
  end
  m:PivotTo(result.base*cf(0,result.rootOffset,0)*rot(0,math.pi,0));m.Parent=parent
  result.model=m;seatedJoints(result,0,0,0);setHidden(m,result.hidden);fallback.model:Destroy()
 end)
 return result
end
function A.pose(a:Avatar,base:CFrame,t:number,gesture:number,recoil:number)
 if a.disposed then return end;a.base=base
 -- A base é a borda da mesa na altura da cintura, não o piso da arena.
 a.chair:PivotTo(base*cf(0,a.seatOffset,-.12*a.visualScale))
 -- Pernas da cadeira descem até o piso do pavilhão.
 for _,part in ipairs(a.chair:GetChildren()) do if part:IsA("BasePart") and part.Name=="Pé" then
  local length=math.max(.8,FLOOR_DEPTH+a.seatOffset-.14*a.visualScale);local q=a.chair:GetPivot():PointToObjectSpace(part.Position)
  part.Size=V(.30*a.visualScale,length,.30*a.visualScale);part.CFrame=a.chair:GetPivot()*cf(q.X,-.14*a.visualScale-length*.5,q.Z)
 end end
 local m=a.model
 if not m then
  local f=a.fallback;F.pose(f,base*cf(0,-3.7,0),t,.35+gesture*.25,recoil,0)
  -- Reserva procedural do bot enquanto o serviço de avatar carrega.
  local n=0
  for _,part in ipairs(f.model:GetChildren()) do
   if part:IsA("BasePart") and part.Name=="Bota" then n+=1;part.CFrame=base*cf((if n==1 then -.99 else .99),-2.63,.90)*rot(math.rad(78),0,0) end
  end
  return
 end
 local b=math.sin(t*2*math.pi/4);local root=m.PrimaryPart
 if not root then return end
 m:PivotTo(base*cf(0,a.rootOffset+b*.025,0)*rot(-recoil*.05,math.pi,b*.009))
 seatedJoints(a,t,gesture,recoil)
 local hand=a.hand
 if hand then
  -- Posição acompanha a mão a cada frame; verso voltado para o campo, sem revelar cartas reais.
  local grip=if a.kind=="R6" then hand.CFrame:PointToWorldSpace(V(0,-hand.Size.Y*.44,0)) else hand.Position
  local anchor=grip+base.UpVector*(hand.Size.Y*.10)+base.LookVector*(-.14*a.visualScale)
  local fan=cf(anchor)*base.Rotation
  for _,card in ipairs(a.cards) do
   card.model:PivotTo(fan*cf(card.index*.22*a.visualScale,.33*a.visualScale,card.index*.018*a.visualScale)*rot(0,0,card.angle))
  end
 end
end
-- Contorno do duelista como está agora (sentado, cartas na mão), em relação à base, para a câmera: cantos das
-- peças visíveis da metade de cima do corpo, das cartas e dos acessórios da cabeça (cabelo, chapéu, máscara).
-- Asas, capas e outros acessórios do corpo ficam de fora; os da cabeça ficam dentro da folga A.HEADWEAR.
-- Nil enquanto o avatar real não carregou.
function A.envelope(a:Avatar):{Vector3}?
 local m=a.model
 if not m or a.disposed then return nil end
 local head=m:FindFirstChild("Head")
 if not head or not head:IsA("BasePart") then return nil end
 local function corners(part:BasePart):{Vector3}
  local h=part.Size*.5;local out:{Vector3}={}
  for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
   table.insert(out,(a.base:PointToObjectSpace((part.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z))))))
  end end end
  return out
 end
 -- Caixa da cabeça na base. As costas do duelista ficam para -Z da base (rival e jogador).
 local left,right,chin,crown,back=math.huge,-math.huge,math.huge,-math.huge,math.huge
 for _,q in ipairs(corners(head)) do
  left=math.min(left,q.X);right=math.max(right,q.X);chin=math.min(chin,q.Y);crown=math.max(crown,q.Y);back=math.min(back,q.Z)
 end
 local waist=a.height*.5
 local points:{Vector3}={}
 for _,part in ipairs(m:GetDescendants()) do
  if part:IsA("BasePart") and part.Name~="HumanoidRootPart" and part.Transparency<.95 then
   local worn=part:FindFirstAncestorOfClass("Accessory")~=nil
   -- Acessório da cabeça: centro acima do queixo.
   if not worn or a.base:PointToObjectSpace(part.Position).Y>chin then
    for _,q in ipairs(corners(part)) do
     local p=if worn then V(math.clamp(q.X,left-A.HEADWEAR,right+A.HEADWEAR),math.min(q.Y,crown+A.HEADWEAR),math.max(q.Z,back-A.HEADWEAR)) else q
     if p.Y>waist then table.insert(points,p) end
    end
   end
  end
 end
 return points
end
return A
