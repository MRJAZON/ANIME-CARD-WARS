--!strict
-- Barra de comandos, em modo edição (não Play). Modos: relatorio, frente,
-- marcar, junta, eixos, limpar. Metadados só são gravados nos modos explícitos.
local Run=game:GetService("RunService")
assert(not Run:IsRunning(),"Pare o Play antes de calibrar.")
local Selection=game:GetService("Selection")
local MODE="relatorio" -- mude para frente, marcar, junta, eixos ou limpar
local JOINT="LeftLowerArm" -- modo marcar: selecione uma ou mais malhas
local MARKER="AnimeLeftElbow" -- modo junta: selecione a parte que recebe o marcador
local OFFSET=Vector3.new(0,0,0) -- posição LOCAL na peça (studs); ajuste no Studio
local selected=Selection:Get()
local source=workspace:FindFirstChild("Naruto_Sage_R6",true)
assert(source and source:IsA("Model"),"Importe o Model Naruto_Sage_R6 no Workspace.")
local model=source
local root=model:GetPivot()
local function base():BasePart
 local torso=model:FindFirstChild("Torso",true) or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart",true)
 assert(torso and torso:IsA("BasePart"),"Sem peça de referência")
 return torso
end
local function attach(part:BasePart,name:string,world:CFrame):Attachment
 local old=model:FindFirstChild(name,true)
 if old and old:IsA("Attachment") then old:Destroy() end
 local a=Instance.new("Attachment");a.Name=name;a.CFrame=part.CFrame:ToObjectSpace(world);a.Parent=part;return a
end
if MODE=="frente" then
 -- Posicione a câmera do editor diante do rosto/peito (não diante do pergaminho).
 -- O eixo LookVector do marcador aponta para fora do peito.
 local box,_=model:GetBoundingBox();local camera=assert(workspace.CurrentCamera)
 local d=camera.CFrame.Position-box.Position;local flat=Vector3.new(d.X,0,d.Z)
 assert(flat.Magnitude>.001,"Posicione a câmera diante do modelo, não diretamente acima")
 local a=attach(base(),"AnimeFront",CFrame.lookAt(box.Position,box.Position+flat.Unit))
 print("Frente calibrada:",root:VectorToObjectSpace(a.WorldCFrame.LookVector));print("Salve o mapa e reinicie o Play.")
elseif MODE=="marcar" then
 local allowed={Torso=true,Head=true,LeftUpperArm=true,LeftLowerArm=true,LeftHand=true,RightUpperArm=true,RightLowerArm=true,RightHand=true,LeftLeg=true,RightLeg=true,Cape=true,Root=true}
 assert((allowed :: {[string]:boolean})[JOINT],"Nome de junta inválido")
 assert(#selected>0,"Selecione as malhas desejadas")
 for _,obj in ipairs(selected) do
  assert(obj:IsA("BasePart") and obj:IsDescendantOf(model),"Selecione somente peças do Naruto")
  obj:SetAttribute("AnimeJoint",JOINT);print(obj:GetFullName(),JOINT)
 end
elseif MODE=="junta" then
 local part=selected[1];assert(part and part:IsA("BasePart") and part:IsDescendantOf(model),"Selecione uma peça do Naruto")
 local allowed={AnimeLeftShoulder=true,AnimeLeftElbow=true,AnimeLeftWrist=true,AnimeRightShoulder=true,AnimeRightElbow=true,AnimeRightWrist=true,AnimeRightHand=true,AnimeLeftHand=true,AnimeChest=true}
 assert((allowed :: {[string]:boolean})[MARKER],"Marcador inválido")
 attach(part,MARKER,part.CFrame*CFrame.new(OFFSET));print("Marcador criado",MARKER,"ajuste Position nas propriedades se necessário")
elseif MODE=="eixos" or MODE=="limpar" then
 local old=workspace:FindFirstChild("AnimeRigDiagnostico");if old then old:Destroy() end
 if MODE=="eixos" then
  local f=Instance.new("Folder");f.Name="AnimeRigDiagnostico";f.Parent=workspace
  local marker=model:FindFirstChild("AnimeFront",true)
  local front=if marker and marker:IsA("Attachment") then marker.WorldCFrame.LookVector else root.ZVector
  local center,size=model:GetBoundingBox();local length=math.max(.4,size.Y*.65)
  local function axis(name:string,dir:Vector3,color:Color3)
   local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(.08,.08,length);p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Color=color;p.CFrame=CFrame.lookAt(center.Position+dir*length*.5,center.Position+dir*length);p.Parent=f
  end
  axis("Frente",front,Color3.fromRGB(50,140,255));axis("Topo",root.UpVector,Color3.fromRGB(55,200,85));axis("Lateral",root.RightVector,Color3.fromRGB(235,75,75))
  for _,obj in ipairs(model:GetDescendants()) do if obj:IsA("Attachment") and string.sub(obj.Name,1,5)=="Anime" then
   local p=Instance.new("Part");p.Name=obj.Name;p.Shape=Enum.PartType.Ball;p.Size=Vector3.one*.12;p.CFrame=CFrame.new(obj.WorldPosition);p.Color=Color3.fromRGB(255,185,55);p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=f
  end end
  print("Gizmos temporários. Execute modo limpar antes de salvar.")
 end
else
 print("Modelo:",model:GetFullName(),"Pivot:",root,"Yaw:",model:GetAttribute("AnimeYawDegrees"))
 local parts,bones,motors=0,0,0;local tags:{[string]:number}={}
 for _,obj in ipairs(model:GetDescendants()) do
  if obj:IsA("BasePart") then
   parts+=1;local tag=obj:GetAttribute("AnimeJoint");if typeof(tag)=="string" then tags[tag]=(tags[tag] or 0)+1 end
   print(obj:GetFullName(),obj.ClassName,"Size",obj.Size,"Local",root:ToObjectSpace(obj.CFrame),"AnimeJoint",tag)
  elseif obj:IsA("Bone") then bones+=1;print("Bone",obj:GetFullName(),obj.CFrame)
  elseif obj:IsA("Attachment") then print("Attachment",obj:GetFullName(),root:ToObjectSpace(obj.WorldCFrame))
  elseif obj:IsA("JointInstance") then motors+=1;print("Junta",obj:GetFullName(),obj.Part0,obj.Part1,obj.C0,obj.C1)
  elseif obj:IsA("Constraint") or obj:IsA("WeldConstraint") then print("Constraint",obj:GetFullName(),obj.ClassName) end
 end
 print("Resumo:",parts,"peças",bones,"bones",motors,"juntas")
 for _,name in ipairs({"Torso","Head","LeftUpperArm","LeftLowerArm","LeftHand","RightUpperArm","RightLowerArm","RightHand"}) do print("Mapeamento explícito",name,tags[name] or 0) end
 print("Zero tags não prova ausência da geometria: confira a lista. Braços rígidos exigem separação ou skinning. Nenhuma peça modificada.")
end
