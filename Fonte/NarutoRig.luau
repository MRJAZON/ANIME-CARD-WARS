--!strict
-- Articulação visual cinemática: malhas rígidas ancoradas, juntas hierárquicas e
-- transformações CFrame determinísticas também em WorldModel. Nenhuma física/asset de animação.
local N={}
local Cine=require(script.Parent.Cinematica)
local Motion=require(script.Parent.AcaoCorporal138)
local Orientation=require(script.Parent.OrientacaoPersonagem)
local V=Vector3.new
local cf=CFrame.new
local rot=CFrame.Angles
type Piece={part:BasePart,rest:CFrame}
type Joint={name:string,pivot:Vector3,pieces:{Piece},parent:string?,direction:Vector3,length:number,world:CFrame}
-- Pose cruzada de braço rígido: direção do braço e deslocamento do pivô do ombro, ambos no espaço do torso.
export type Cross={dir:Vector3,rot:CFrame,offset:Vector3,attackOffset:Vector3}
export type Rig={capeInhale:number?,model:Model,root:BasePart,joints:{[string]:Joint},scale:number,height:number,chestFront:number,status:string,available:boolean,base:CFrame,handPoint:Vector3,handAttachment:Attachment?,frontSource:string,articulated:boolean,rigid:boolean,cross:{[string]:Cross}}
local jointNames={"Torso","Head","LeftUpperArm","LeftLowerArm","RightUpperArm","RightLowerArm","LeftLeg","RightLeg","Cape","Root"}
local recognized:{[string]:boolean}={}
for _,name in ipairs(jointNames) do recognized[name]=true end
local function bounds(parts:{BasePart}):(Vector3,Vector3)
 local lo=V(math.huge,math.huge,math.huge);local hi=-lo
 for _,p in ipairs(parts) do
  local h=p.Size*.5
  for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
   local q=p.CFrame:PointToWorldSpace(V(h.X*x,h.Y*y,h.Z*z))
   lo=V(math.min(lo.X,q.X),math.min(lo.Y,q.Y),math.min(lo.Z,q.Z))
   hi=V(math.max(hi.X,q.X),math.max(hi.Y,q.Y),math.max(hi.Z,q.Z))
  end end end
 end
 return lo,hi
end
local function cleanName(s:string):string return (string.lower(s):gsub("[^%w]","")) end
local function tagged(part:BasePart,model:Model):string?
 local current:Instance?=part
 while current and current~=model do
  local tag=current:GetAttribute("AnimeJoint")
  if typeof(tag)=="string" then
   if recognized[tag] then return tag end
   if tag=="LeftHand" or tag=="RightHand" then return (string.gsub(tag,"Hand","LowerArm")) end
  end
  current=current.Parent
 end
 current=part
 while current and current~=(model :: Instance) do
  local n=cleanName(current.Name)
  local left=string.find(n,"left") or string.find(n,"esquerd") or string.match(n,"^larm") or string.match(n,"^lupperarm") or string.match(n,"^llowerarm") or string.match(n,"upperarml$") or string.match(n,"lowerarml$") or string.match(n,"arml$") or string.match(n,"^lforearm") or string.match(n,"^lhand") or string.match(n,"^lleg")
  local right=string.find(n,"right") or string.find(n,"direit") or string.match(n,"^rarm") or string.match(n,"^rupperarm") or string.match(n,"^rlowerarm") or string.match(n,"upperarmr$") or string.match(n,"lowerarmr$") or string.match(n,"armr$") or string.match(n,"^rforearm") or string.match(n,"^rhand") or string.match(n,"^rleg")
  local side=if left then "Left" elseif right then "Right" else nil
  if string.find(n,"cape") or string.find(n,"capa") or string.find(n,"cloak") or string.find(n,"mantle") then return "Cape" end
  if string.find(n,"hair") or string.find(n,"cabelo") or string.find(n,"headband") or string.find(n,"bandana") or string.find(n,"head") or string.find(n,"cabeca") then return "Head" end
  if string.find(n,"scroll") or string.find(n,"pergaminho") then return "Torso" end
  if side then
   if string.find(n,"forearm") or string.find(n,"lowerarm") or string.find(n,"hand") or string.find(n,"antebraco") or string.find(n,"mao") then return side.."LowerArm" end
   if string.find(n,"arm") or string.find(n,"braco") or string.find(n,"sleeve") or string.find(n,"manga") or string.find(n,"shoulder") then return side.."UpperArm" end
   if string.find(n,"leg") or string.find(n,"foot") or string.find(n,"boot") or string.find(n,"perna") or string.find(n,"bota") then return side.."Leg" end
  end
  if string.find(n,"torso") or string.find(n,"chest") or n=="body" then return "Torso" end
  current=current.Parent
 end
 return nil
end
local function classify(part:BasePart,model:Model,h:number,w:number):string
 local explicit=tagged(part,model);if explicit then return explicit end
 local lo,hi=bounds({part});local mid=(lo+hi)*.5;local size=hi-lo
 -- Inferência conservadora: não finge que uma malha fundida pode dobrar.
 if size.Y>h*.78 or (size.Y>h*.50 and size.X>w*.63) then return "Root" end
 if lo.Y>h*.71 then return "Head" end
 if hi.Y<h*.46 then return if mid.X>0 then "LeftLeg" else "RightLeg" end
 if math.abs(mid.X)>w*.30 and size.X<w*.40 and mid.Y>h*.39 and hi.Y<h*.83 and math.abs(mid.Z)<h*.26 then
  return if mid.X>0 then "LeftUpperArm" else "RightUpperArm"
 end
 return "Torso"
end
local function rootPart(m:Model):BasePart
 local p=Instance.new("Part");p.Name="AnimeRoot";p.Size=V(.15,.15,.15);p.Transparency=1;p.Anchored=true
 p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p:SetAttribute("Auxiliar",true);p.Parent=m;m.PrimaryPart=p;return p
end
local warned:{[string]:boolean}={}
local function warnOnce(key:string,message:string)
 if not warned[key] then warned[key]=true;warn("[ANIME] "..message) end
end
local function aim(a:Vector3,b:Vector3):CFrame
 local x,y=a.Unit,b.Unit;local dot=math.clamp(x:Dot(y),-1,1);local cross=x:Cross(y)
 if cross.Magnitude<1e-5 then
  if dot>0 then return cf() end
  local axis=x:Cross(if math.abs(x.Y)<.9 then V(0,1,0) else V(1,0,0));return CFrame.fromAxisAngle(axis.Unit,math.pi)
 end
 return CFrame.fromAxisAngle(cross.Unit,math.acos(dot))
end
-- Braços rígidos (padrão R6 clássico, sem cotovelo): cruza os braços somente pelo ombro.
-- Cada braço fica quase horizontal à frente do peito, apontando para o lado oposto.
-- O pivô avança o mínimo para a borda traseira do braço não atravessar o peito.
-- O braço esquerdo fica uma espessura acima do direito para não se interpenetrarem.
-- Calculado uma vez por clone; não depende do tempo. Valores candidatos: conferir no Studio.
function N.rigidCross(joints:{[string]:Joint},h:number,torsoHalf:number,chestFront:number,t:number):{[string]:Cross}
 local result:{[string]:Cross}={}
 for _,side in ipairs({"Left","Right"}) do
  local sign=if side=="Left" then 1 else -1
  local u=joints[side.."UpperArm"];local l=joints[side.."LowerArm"]
  local s=u.pivot
  -- Uma mão separada (não antebraço) acompanha o braço e soma ao alcance.
  local reach=math.max(.01,u.length+(if #l.pieces>0 then l.length*.5 else 0))
  local tilt=math.rad(if side=="Left" then 4 else 9)
  -- Seno do ângulo para dentro: a mão passa da linha média em 45% da meia largura do torso.
  local sinT=math.clamp((math.abs(s.X)+torsoHalf*.45)/(reach*math.cos(tilt)),.45,.96)
  local cosT=math.sqrt(1-sinT*sinT)
  local dir=V(-sign*sinT*math.cos(tilt),-math.sin(tilt),cosT*math.cos(tilt))
  -- Profundidade da borda traseira do braço onde ele entra na largura do torso.
  local edge=math.max(0,math.abs(s.X)-torsoHalf)
  local back=s.Z+edge*cosT/sinT-(t*.5)/sinT
  local forward=math.clamp(chestFront+t*.08-back,0,t*1.6)+(if side=="Left" then t*.12 else 0)
  local down=(if side=="Left" then t*.50 else t*1.54)+h*.01
  -- Rotação com faces alinhadas (não a rotação mínima, que gira o braço "de quina"):
  -- eixo do braço ao longo de dir, face frontal voltada para a frente, largura na vertical.
  local front=if sign>0 then V(dir.Z,0,-dir.X) else V(-dir.Z,0,dir.X)
  front=if front.Magnitude>1e-4 then front.Unit else V(0,0,1)
  local up=-dir
  local aligned=CFrame.fromMatrix(Vector3.zero,up:Cross(front),up,front)
  -- O repouso do braço pode não ser exatamente vertical: leva-o primeiro para baixo.
  -- No ataque o ombro fica um pouco para fora e para a frente: a pose de ataque gira o
  -- braço rígido em torno do topo e, sem isso, a quina interna entra no torso.
  result[side]={dir=dir,rot=aligned*aim(u.direction,V(0,-1,0)),offset=V(0,-down,forward),attackOffset=V(sign*t*.3,0,t*.3)}
 end
 return result
end
function N.make(parent:Instance,source:Model?,name:string,scale:number):Rig
 local m=if source then source:Clone() else Instance.new("Model")
 if not m then m=Instance.new("Model") end
 m.Name=name
 local parts:{BasePart}={}
 for _,obj in ipairs(m:GetDescendants()) do
  if obj:IsA("BaseScript") or obj:IsA("ModuleScript") or obj:IsA("JointInstance") or obj:IsA("Constraint") or obj:IsA("Humanoid") or obj:IsA("AnimationController") then obj:Destroy()
  elseif (obj:IsA("Decal") or obj:IsA("Texture")) and obj.Parent and obj.Parent:IsA("BasePart") and
    (cleanName(obj.Name)=="face" or cleanName(obj.Name)=="rosto") and tagged(obj.Parent,m)=="Head" then
   -- Não modifica o GLB ou o Model original. Remove só decalques faciais da réplica.
   obj:Destroy()
  elseif obj:IsA("BasePart") then
   obj.Anchored=true;obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false;obj.Massless=true
   if obj.Transparency<.95 and obj:GetAttribute("Auxiliar")~=true then table.insert(parts,obj) else obj:SetAttribute("Auxiliar",true) end
  end
 end
 local available=#parts>0;local h=2.6*scale;local w=1.9*scale
 local frontSource="modelo ausente"
 if available then
  local correction,method=Orientation.resolve(m);frontSource=method
  m:PivotTo(correction)
  m:SetAttribute("AnimeFrontSource",method)
  if string.find(method,"provisórios") then warnOnce(method,"Frente do Naruto provisória; calibre AnimeFront no Studio.") end
  local lo,hi=bounds(parts);local size=hi-lo
  local factor=math.min(h/math.max(.01,size.Y),2.48*scale/math.max(.01,size.X),2.30*scale/math.max(.01,size.Z))
  m:ScaleTo(m:GetScale()*factor)
  lo,hi=bounds(parts);local center=V((lo.X+hi.X)/2,lo.Y,(lo.Z+hi.Z)/2)
  m:PivotTo(m:GetPivot()-center);lo,hi=bounds(parts);h=hi.Y-lo.Y;w=hi.X-lo.X
 end
 local root=rootPart(m);root.CFrame=cf()
 local joints:{[string]:Joint}={};local grouped:{[string]:{BasePart}}={}
 for _,name2 in ipairs(jointNames) do grouped[name2]={} end
 for _,p in ipairs(parts) do table.insert(grouped[classify(p,m,h,w)],p) end
 -- Acessórios sem geometria visível ficam fora da pose e do enquadramento.
 local function joint(name2:string,pivot:Vector3,parentName:string?,direction:Vector3,length:number)
  local pieces:{Piece}={}
  for _,p in ipairs(grouped[name2]) do table.insert(pieces,{part=p,rest=cf(pivot):ToObjectSpace(p.CFrame)}) end
  joints[name2]={name=name2,pivot=pivot,parent=parentName,pieces=pieces,direction=direction,length=length,world=cf(pivot)}
 end
 joint("Root",V(0,0,0),nil,V(0,1,0),0)
 joint("Torso",V(0,h*.54,0),"Root",V(0,1,0),0)
 joint("Head",V(0,h*.76,0),"Torso",V(0,1,0),0)
 joint("Cape",V(0,h*.70,-h*.09),"Torso",V(0,-1,0),0)
 for _,side in ipairs({"Left","Right"}) do
  local sign=if side=="Left" then 1 else -1
  joint(side.."Leg",V(sign*w*.15,h*.40,0),"Root",V(0,-1,0),0)
  local upper=grouped[side.."UpperArm"];local lower=grouped[side.."LowerArm"]
  local shoulder=V(sign*w*.30,h*.71,0);local upperDirection=V(0,-1,0);local upperLength=h*.17
  local elbow=shoulder+upperDirection*upperLength
  if #upper>0 then
   local lo,hi=bounds(upper);local mid=(lo+hi)*.5;local size=hi-lo
   if size.X>size.Y*1.15 then shoulder=V(if sign>0 then lo.X else hi.X,mid.Y,mid.Z)
   else shoulder=V(mid.X,hi.Y,mid.Z) end
   if #lower>0 then
    local a,b=bounds(lower);local lm=(a+b)*.5;local delta=lm-mid
    local d=if delta.Magnitude>.001 then delta.Unit else V(0,-1,0)
    local half=math.abs(d.X)*size.X*.5+math.abs(d.Y)*size.Y*.5+math.abs(d.Z)*size.Z*.5
    shoulder=mid-d*half
    elbow=mid+d*half
   else elbow=mid+(mid-shoulder) end
   -- Attachments opcionais definidos no modelo aprovado; acompanham a normalização.
   local function marker(n:string):Vector3?
    local a=m:FindFirstChild(n,true);return if a and a:IsA("Attachment") then a.WorldPosition else nil
   end
   shoulder=marker("Anime"..side.."Shoulder") or shoulder
   elbow=marker("Anime"..side.."Elbow") or elbow
   local d=elbow-shoulder;if d.Magnitude>.001 then upperDirection=d.Unit;upperLength=d.Magnitude end
  end
  joint(side.."UpperArm",shoulder,"Torso",upperDirection,upperLength)
  local lowerDirection=upperDirection;local lowerLength=h*.16
  if #lower>0 then
   local a,b=bounds(lower);local mid=(a+b)*.5;local d=mid-elbow
   local wrist=m:FindFirstChild("Anime"..side.."Wrist",true)
   if wrist and wrist:IsA("Attachment") then d=wrist.WorldPosition-elbow end
   if d.Magnitude>.001 then lowerDirection=d.Unit;lowerLength=d.Magnitude*(if wrist and wrist:IsA("Attachment") then 1 else 1.8) end
  end
  joint(side.."LowerArm",elbow,side.."UpperArm",lowerDirection,lowerLength)
 end
 local chestFront=h*.12
 -- Não inclua o pergaminho nas dimensões do peito. Marcador tem precedência.
 local chestParts:{BasePart}={}
 for _,part in ipairs(grouped.Torso) do
  local n=cleanName(part.Name)
  if not string.find(n,"scroll") and not string.find(n,"pergaminho") then table.insert(chestParts,part) end
 end
 if #chestParts>0 then local _,upper=bounds(chestParts);chestFront=upper.Z end
 local chestMarker=m:FindFirstChild("AnimeChest",true)
 if chestMarker and chestMarker:IsA("Attachment") then chestFront=chestMarker.WorldPosition.Z end
 local function hasForearm(side:string):boolean
  for _,part in ipairs(grouped[side.."LowerArm"]) do
   local obj:Instance?=part
   while obj and obj~=m do
    local name=cleanName(obj.Name);local tag=obj:GetAttribute("AnimeJoint")
    if tag==side.."LowerArm" or string.find(name,"forearm") or string.find(name,"lowerarm") or string.find(name,"antebraco") then return true end
    obj=obj.Parent
   end
  end
  -- Elbow/wrist calibrated explicitly can establish the segment when generic mesh names are used.
  local e=m:FindFirstChild("Anime"..side.."Elbow",true);local w=m:FindFirstChild("Anime"..side.."Wrist",true)
  return #grouped[side.."LowerArm"]>0 and e~=nil and e:IsA("Attachment") and w~=nil and w:IsA("Attachment")
 end
 local articulated=#grouped.LeftUpperArm>0 and #grouped.RightUpperArm>0 and hasForearm("Left") and hasForearm("Right")
 -- Dois braços separados, porém sem antebraço confirmado: tratados como braços rígidos R6.
 local rigid=available and not articulated and #grouped.LeftUpperArm>0 and #grouped.RightUpperArm>0
 local cross:{[string]:Cross}={}
 if rigid then
  local torsoHalf=w*.25
  if #chestParts>0 then local lo2,hi2=bounds(chestParts);torsoHalf=math.max(.05,(hi2.X-lo2.X)*.5) end
  local thickness=h*.06
  for _,side in ipairs({"Left","Right"}) do
   local lo2,hi2=bounds(grouped[side.."UpperArm"]);local size2=hi2-lo2
   thickness=math.max(thickness,math.max(size2.X,size2.Z))
  end
  cross=N.rigidCross(joints,h,torsoHalf,chestFront,math.min(thickness,h*.24))
 end
 local status=if not available then "MODELO AUSENTE" elseif #grouped.LeftUpperArm==0 or #grouped.RightUpperArm==0 then "MALHAS SEM BRAÇOS SEPARADOS" elseif rigid then "BRAÇOS RÍGIDOS: CRUZADOS PELO OMBRO, CONFERIR POSE"..(if #grouped.LeftLowerArm>0 or #grouped.RightLowerArm>0 then "; PEÇAS DE ANTEBRAÇO/MÃO SEM MAPEAMENTO: MAPEAR PARA IK" else "") else "ARTICULADO: CONFERIR POSE"
 for _,jointName in ipairs(jointNames) do m:SetAttribute("Joint_"..jointName,#grouped[jointName]) end
 m:SetAttribute("AnimeRigStatus",status)
 m:SetAttribute("AnimeArticulated",articulated)
 if status~="ARTICULADO: CONFERIR POSE" then warnOnce(status,name..": "..status..". Consulte o guia de mapeamento de malhas.") end
 local keep:Highlight?=nil
 for _,obj in ipairs(m:GetDescendants()) do if obj:IsA("Highlight") then if not keep then keep=obj else obj:Destroy() end end end
 if available then
  local highlight=keep or Instance.new("Highlight");highlight.Name="AnimeCardsOutline";highlight.Adornee=m
  highlight.FillTransparency=1;highlight.OutlineColor=Color3.new(0,0,0);highlight.OutlineTransparency=0;highlight.DepthMode=Enum.HighlightDepthMode.Occluded;highlight.Parent=m
 else
  local gui=Instance.new("BillboardGui");gui.Name="AssetAusente";gui.Size=UDim2.fromOffset(106,34);gui.StudsOffsetWorldSpace=V(0,.9,0);gui.AlwaysOnTop=true;gui.Adornee=root;gui.Parent=root
  local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(48,41,48);label.TextColor3=Color3.fromRGB(255,212,160);label.TextScaled=true;label.Text="Naruto\nModelo ausente";label.Parent=gui
 end
 -- Preparado para futura animação publicada. Pose atual é cinemática sem IDs.
 local ac=Instance.new("AnimationController");ac.Name="NarutoSageAnimationController";ac.Parent=m;Instance.new("Animator").Parent=ac
 m.Parent=parent
 local grip=m:FindFirstChild("AnimeRightHand",true)
 local r:Rig={model=m,root=root,joints=joints,scale=scale,height=h,chestFront=chestFront,status=status,available=available,base=cf(),handPoint=V(-w*.25,h*.65,h*.15),handAttachment=if grip and grip:IsA("Attachment") then grip else nil,frontSource=frontSource,articulated=articulated,rigid=rigid,cross=cross}
 -- O GLB de 12 malhas tem uma dobra próxima ao punho. Outros rigs mantêm o curso original.
 if m:GetAttribute("AnimeCapeClearance")==true then r.capeInhale=.28 end
 N.pose(r,cf(),0,nil,0);return r
end
-- IK analítica de dois segmentos: cotovelo abaixo e à frente do peito,
-- punho dirigido ao braço oposto, com sobreposição em altura e profundidade.
local function crossed(r:Rig,side:string):(Vector3,Vector3)
 local sign=if side=="Left" then 1 else -1
 local u=r.joints[side.."UpperArm"];local l=r.joints[side.."LowerArm"]
 if not r.articulated or #u.pieces==0 or #l.pieces==0 then return V(-sign*.12,-.96,.18),V(-sign,.2,.1) end
 local other=r.joints[(if side=="Left" then "Right" else "Left").."UpperArm"].pivot
 local s=u.pivot;local h=r.height
 local target=V(other.X*.55,s.Y-h*(if side=="Left" then .105 else .150),r.chestFront+h*(if side=="Left" then .095 else .065))
 local delta=target-s
 if delta.Magnitude<.001 then delta=V(-sign,-.3,.4) end
 local axis=delta.Unit;local a=math.max(.015,u.length);local b=math.max(.015,l.length)
 local distance=math.clamp(delta.Magnitude,math.abs(a-b)+.001,a+b-.001)
 local along=(a*a-b*b+distance*distance)/(2*distance)
 local bend=V(sign*.12,-1,.65);bend-=axis*bend:Dot(axis)
 if bend.Magnitude<.001 then bend=axis:Cross(V(0,0,1)) end
 if bend.Magnitude<.001 then bend=axis:Cross(V(0,1,0)) end
 local elbow=axis*along+bend.Unit*math.sqrt(math.max(0,a*a-along*along))
 local wrist=axis*distance
 return elbow.Unit,(wrist-elbow).Unit
end
-- Coreografia do Sábio v139. O R6 original tem pernas e braços inteiros:
-- animamos quadril, apoio, ombros, cabeça e manto sem criar cotovelos/joelhos
-- fictícios, separar malhas ou alterar a geometria/cabelo de Yan.
-- Tempo, inclinação do tronco, giro, inclinação lateral, perna D/E em X,
-- abertura D/E em Z, oscilação da cabeça e do manto. Ângulos em graus.
local sageBody:Motion.Track={
 {0,0,0,0,0,0,0,0,0,0},
 {.30,2,0,0,0,0,0,0,0,0},
 {.45,5,-9,-3,-5,4,-3,3,2,4},
 {.66,-7,-19,7,-20,19,-6,5,3,-4},
 {.91,18,-26,-9,-26,24,-7,5,-5,15},
 {1.10,15,-21,-6,-25,23,-7,5,-4,7},
 {1.42,28,-30,-12,-25,23,-7,5,-5,11},
 {1.76,19,-14,5,-25,23,-7,5,-6,-4},
 {2.10,10,2,4,-25,23,-7,5,3,-3},
 {2.32,20,-13,-6,-25,23,-7,5,0,8},
 {2.52,32,-34,-11,-35,31,-8,8,-10,11},
 {2.65,40,-41,-12,-43,34,-9,8,-12,17},
 {2.76,47,-26,-7,-55,38,-7,7,-15,37},
 {2.89,56,-11,8,26,-53,-9,7,-13,44},
 {3.00,44,4,4,-46,35,-6,6,-9,39},
 {3.10,25,23,-5,-62,31,-8,6,-7,22},
 {3.20,35,24,-7,-35,28,-9,9,-5,22},
 {3.31,35,24,-7,-35,28,-9,9,-5,22},
 {3.45,41,34,-10,-35,28,-9,9,-9,29},
 {3.65,22,18,3,-35,28,-9,9,-4,9},
 {3.78,-17,-12,-9,27,-47,-7,8,5,-18},
 {3.93,-26,-20,12,-39,42,-9,8,8,-22},
 {4.08,18,11,-4,33,-38,-7,7,-4,12},
 {4.20,14,-6,7,-13,14,-5,3,-2,6},
 {4.25,19,0,0,-8,8,-4,4,-4,5},
 {4.36,8,0,0,-4,3,-2,2,-1,3},
 {4.50,0,0,0,0,0,0,0,0,0},
}
-- O braço da esfera permanece à frente e para fora do peito. O esquerdo
-- sai depois do direito, acompanha a formação e contrapõe a arrancada.
-- Componentes da direção desejada no espaço do tronco (antes de aim).
local sageRight:Motion.Track={
 {0,.28,-.37,.89},{.45,.28,-.37,.89},{.86,.43,-.48,.84},
 {1.10,.37,-.14,.93},{1.47,.30,.06,.96},{1.76,.21,.15,.97},
 {2.10,.32,.24,.92},{2.35,.25,.04,.96},{2.65,.19,-.17,.97},
 {2.80,.21,-.26,.94},{2.95,.25,.21,.94},{3.10,.13,.38,.93},
 {3.20,.13,.45,.90},{3.31,.13,.45,.90},{3.45,.20,.38,.91},
 {3.65,.28,.11,.95},{3.87,.11,-.21,.95},{4.12,.28,-.33,.89},
 {4.50,.28,-.37,.89},
}
local sageLeft:Motion.Track={
 {0,-.23,-.78,.54},{.45,-.23,-.78,.54},{.90,-.22,-.82,.51},
 {1.10,-.25,-.54,.81},{1.47,-.24,-.48,.84},{1.76,-.32,-.59,.75},
 {2.10,.20,-.74,.64},{2.35,.36,-.81,.36},{2.65,.45,-.79,-.16},
 {2.83,.51,-.72,-.43},{3.00,.42,-.73,-.55},{3.20,.54,-.66,-.52},
 {3.31,.54,-.66,-.52},{3.45,.58,-.69,-.44},{3.65,.47,-.79,-.33},
 {3.83,.22,-.65,.60},{4.10,-.12,-.82,.49},{4.50,-.23,-.78,.54},
}
local function direction(track:Motion.Track,age:number):Vector3
 local p=Motion.track(track,age)
 return V(p[1],p[2],p[3])
end
-- Limite de apoio independente da altura da arena/câmera. A base do rig
-- continua sendo a referência pública; só as malhas recebem a compensação.
local function lowestLeg(j:Joint,rotation:CFrame):number
 local low=math.huge
 for _,piece in ipairs(j.pieces) do
  local c=cf(j.pivot)*rotation*piece.rest;local half=piece.part.Size*.5
  local y=c.Position.Y-math.abs(c.RightVector.Y)*half.X-math.abs(c.UpVector.Y)*half.Y-math.abs(c.LookVector.Y)*half.Z
  low=math.min(low,y)
 end
 return low
end
function N.pose(r:Rig,base:CFrame,t:number,age:number?,hurt:number)
 if not r.model.Parent then return end
 r.root.CFrame=base;r.base=base
 if not r.available then return end
 local h=r.height;local frame=Cine.sample(age or Cine.duration)
 local breath=math.sin(t*2*math.pi/3.6)*(1-frame.arms*.9)
 local attack=frame.arms;local thrust=frame.thrust
 local j=r.joints
 local function place(name:string,rotation:CFrame,offset:Vector3?)
  local q=j[name];local p=if q.parent then j[q.parent] else nil
  local frame=if p then p.world*cf(q.pivot-p.pivot+(offset or Vector3.zero))*rotation else base*cf(q.pivot+(offset or Vector3.zero))*rotation
  q.world=frame
  for _,piece in ipairs(q.pieces) do if piece.part.Parent then piece.part.CFrame=frame*piece.rest end end
 end
 local sageAge=age or Cine.duration
 -- O pacote aprovado possui capa e ambos os membros mapeados. Para
 -- importações genéricas/fundidas, mantém a pose já segura do legado.
 local expressive=age~=nil and sageAge>0 and sageAge<Cine.duration and #j.Cape.pieces>0 and
   #j.LeftLeg.pieces>0 and #j.RightLeg.pieces>0 and (r.rigid or r.articulated)
 local body=if expressive then Motion.track(sageBody,sageAge) else {0,0,0,0,0,0,0,0,0}
 local rightLeg=if expressive then Motion.angles(body[4],0,body[6]) else cf()
 local leftLeg=if expressive then Motion.angles(body[5],0,body[7]) else cf()
 local compensate=0
 if expressive then
  local original=math.min(lowestLeg(j.LeftLeg,cf()),lowestLeg(j.RightLeg,cf()))
  local lowest=math.min(lowestLeg(j.LeftLeg,leftLeg),lowestLeg(j.RightLeg,rightLeg))
  -- Durante a abertura da base, breve salto de pressão, e aterrissagem
  -- antes da formação. Não há elevação genérica fora desta etapa.
  local step=Motion.pulse(sageAge,.68,.23)*h*.105
  compensate=original-lowest+step
 end
 place("Root",cf(),V(0,compensate,0))
 local torso=if expressive then Motion.angles(body[1],body[2],body[3]) else rot(-attack*.08,0,0)
 place("Torso",torso*rot(hurt*.08,0,breath*.009),V(0,.032*r.scale*breath,0))
 place("Head",if expressive then Motion.angles(body[8],-body[2]*.42,-body[3]*.46)*rot(breath*.012,0,-breath*.009) else rot(breath*.012,0,-breath*.009))
 local cloth=if breath<0 then breath*(r.capeInhale or 1) else breath
 place("Cape",if expressive then Motion.angles(-body[9]*.56,-body[2]*.22,-body[3]*.25)*rot(cloth*.030,0,0) else rot(cloth*.030+thrust*.10,0,0))
 place("LeftLeg",leftLeg);place("RightLeg",rightLeg)
 for _,side in ipairs({"Left","Right"}) do
  local upper=j[side.."UpperArm"];local lower=j[side.."LowerArm"]
  local two=r.articulated and #lower.pieces>0
  -- Cotovelos à frente do peito, mãos dirigidas ao braço oposto.
  -- Braço rígido (sem antebraço): cruza só pelo ombro, sem simular dobra inexistente.
  local crossUpper,crossLower=crossed(r,side)
  -- Braço rígido: usa a pose cruzada pelo ombro e um deslocamento próprio no ataque.
  local shoulderOffset=Vector3.zero
  local rigidPose=if r.rigid then r.cross[side] else nil
  -- Peso do ataque por braço. Braço rígido descruza em sequência: o direito (de baixo)
  -- sai primeiro e volta por último; o esquerdo (de cima) sai depois e volta primeiro.
  -- O deslocamento cruzado recua devagar (quarta potência) para não atravessar o peito.
  local armWeight=attack
  if rigidPose then
   armWeight=if side=="Right" then Cine.smooth(attack/.5) else Cine.smooth((attack-.5)/.5)
   shoulderOffset=rigidPose.offset*(1-armWeight^4)+rigidPose.attackOffset*armWeight
  end
  local attackUpper=if expressive then direction(if side=="Right" then sageRight else sageLeft,sageAge)
    else if side=="Right" then V(.28,-.37,.89):Lerp(V(.08,.02,1),thrust) else V(-.23,-.78,.54)
  local attackLower=if side=="Right" then V(.12,.34,.94):Lerp(V(0,0,1),thrust) else V(-.36,.2,.84)
  local armRot=if rigidPose then rigidPose.rot:Lerp(aim(upper.direction,attackUpper),armWeight) else aim(upper.direction,crossUpper:Lerp(attackUpper,attack))
  local uRot=armRot*rot(breath*.012,0,0)
  place(side.."UpperArm",uRot,shoulderOffset)
  -- Direção do antebraço em espaço do torso; pivô acompanha o cotovelo.
  local desired=aim(lower.direction,crossLower:Lerp(attackLower,attack))
  place(side.."LowerArm",if two then uRot:Inverse()*desired else cf())
  if side=="Right" then
   local q=if two then lower else upper
   local hand=q.world:PointToWorldSpace(q.direction*q.length)
   if not two and #lower.pieces>0 then hand=lower.world:PointToWorldSpace(lower.direction*lower.length) end
   if #upper.pieces==0 then hand=base:PointToWorldSpace(V(-h*.19,h*.62,h*.28)) end
   r.handPoint=if r.handAttachment then r.handAttachment.WorldPosition else hand
  end
 end
end
function N.hand(r:Rig):Vector3 return r.handPoint end
function N.front(r:Rig):Vector3 return Orientation.forward(r.base) end
return N
