--!strict
-- Malhas reais com faces coloridas, sem depender de assets publicados pelo autor.
-- A via opcional importada existe para jogos nos quais EditableMesh não está autorizado.
-- As matrizes nativas e o Sábio não são mutados.
local RS=game:GetService("ReplicatedStorage")
local assets=game:GetService("AssetService")
type Record={centro:{number},size:{number},n:number,cores:string,dados:string}
local data:{[string]:Record}={}
for _,family in ipairs({require(script.Parent.CabelosNaruto),require(script.Parent.CabelosGaara),
 require(script.Parent.CabelosHaku),require(script.Parent.CabelosTsunade),require(script.Parent.CabelosComum)}) do
 for key,record in pairs(family) do data[key]=record end
end
local H={}
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local decoder:{[number]:number}={}
for i=1,#alphabet do decoder[string.byte(alphabet,i)]=i-1 end
local function bytes(s:string):buffer
 local n=#s*3/4-(if s:sub(-2)=="==" then 2 elseif s:sub(-1)=="=" then 1 else 0)
 local b=buffer.create(n)
 for j=1,#s,4 do
  local a,c,d,e=string.byte(s,j,j+3)
  local z=decoder[a]*262144+decoder[c]*4096+(decoder[d] or 0)*64+(decoder[e] or 0)
  local k=(j-1)*.75
  for shift=0,2 do if k+shift<n then buffer.writeu8(b,k+shift,bit32.extract(z,16-shift*8,8)) end end
 end
 return b
end
local V=Vector3.new
local cf=CFrame.new
local function vec(arr:{number}):Vector3 return V(arr[1],arr[2],arr[3]) end
local localParts:{[string]:MeshPart}={}
local imported:{[string]:MeshPart}={}
local held:{EditableMesh}={}
local rawHair:{[string]:boolean}={Copa=true,Nuca=true,Ponta=true,["Têmpora"]=true,Mecha=true,Franja=true,["Rabo de cabelo"]=true,Coque=true,Fita=true,["Elástico"]=true}
local core:{[string]:boolean}={Head=true,["Cabeça"]=true,Quadril=true,Colete=true,Manga=true,["Antebraço"]=true,["Mão"]=true,["Calça"]=true,Perneira=true,["Sandália"]=true,Sola=true,Punho=true,Bota=true,["Túnica"]=true,Luva=true,Ombro=true}
local state="não iniciado"
local function packPart(key:string,version:number):MeshPart?
 local pack=RS:FindFirstChild("AnimeCarssCabelosV"..version) or RS:FindFirstChild("AnimeCarss-Cabelos-v"..version)
 if not pack then return nil end
 local cached=imported[key..":"..version]
 if cached and cached:IsDescendantOf(pack) then return cached end
 local base="Hair_"..key
 local part=pack:FindFirstChild(base,true) or pack:FindFirstChild(base.."_Node",true)
 if part and part:IsA("Model") then part=part:FindFirstChildWhichIsA("MeshPart",true) end
 if not part then
  for _,candidate in ipairs(pack:GetDescendants()) do
   if candidate:IsA("MeshPart") and (candidate.Name==base.."_Mesh" or candidate.Name==base.."_Node" or candidate.Name==base.."_Node_Mesh" or candidate.Name==base..".001") then part=candidate;break end
  end
 end
 if part and part:IsA("MeshPart") and part.Archivable then imported[key..":"..version]=part;return part end
 return nil
end
local function findSource(key:string):MeshPart?
 return packPart(key,135) or localParts[key] or packPart(key,134)
end
local function sourceVersion(key:string):string
 if packPart(key,135) then return "v135 importado" end
 if localParts[key] then return "v135 local" end
 if packPart(key,134) then return "v134 importado" end
 return "modelo de contingência"
end
local function build(key:string,r:Record):()
 local mesh=assert(assets:CreateEditableMesh(),"EditableMesh indisponível ou sem orçamento")
 -- O objeto é mantido enquanto as MeshParts clonadas estiverem em uso.
 local ok,err=pcall(function()
  local b=bytes(r.dados)
  local vertices:{number}={};local points:{Vector3}={};local colors:{[number]:number}={}
  for i=0,r.n-1 do
   local at=i*6
   local p=V(buffer.readi16(b,at),buffer.readi16(b,at+2),buffer.readi16(b,at+4))/8192
   points[i+1]=p;vertices[i+1]=mesh:AddVertex(p)
  end
  for i=r.n*6,buffer.len(b)-1,7 do
   local a,c,d=buffer.readu16(b,i)+1,buffer.readu16(b,i+2)+1,buffer.readu16(b,i+4)+1
   local index=buffer.readu8(b,i+6)
   if not colors[index] then colors[index]=mesh:AddColor(Color3.fromHex(r.cores:sub(index*6+1,index*6+6)),1) end
   local color=colors[index]
   local normal=mesh:AddNormal((points[c]-points[a]):Cross(points[d]-points[a]).Unit)
   local f=mesh:AddTriangle(vertices[a],vertices[c],vertices[d])
   mesh:SetFaceColors(f,{color,color,color});mesh:SetFaceNormals(f,{normal,normal,normal})
  end
  mesh:RemoveUnused()
  local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  part.Name="Hair_"..key;part.Color=Color3.new(1,1,1);part.Material=Enum.Material.SmoothPlastic
  part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
  part.Size=vec(r.size);part.CFrame=cf(vec(r.centro))
  localParts[key]=part;table.insert(held,mesh)
 end)
 if not ok then mesh:Destroy();error(err) end
end
-- Ensaio puramente numérico, útil sem permissão de EditableMesh.
function H.validateData():(number,number)
 local models,triangles=0,0
 for key,r in pairs(data) do
  local buf=bytes(r.dados)
  assert((buffer.len(buf)-r.n*6)%7==0 and r.n>0,key)
  local points:{Vector3}={}
  for i=0,r.n-1 do
   local at=i*6;points[i+1]=V(buffer.readi16(buf,at),buffer.readi16(buf,at+2),buffer.readi16(buf,at+4))/8192
  end
  for i=r.n*6,buffer.len(buf)-1,7 do
   local a,b,c=buffer.readu16(buf,i)+1,buffer.readu16(buf,i+2)+1,buffer.readu16(buf,i+4)+1
   local index=buffer.readu8(buf,i+6)
   assert(a<=r.n and b<=r.n and c<=r.n and index<#r.cores/6,key)
   assert((points[b]-points[a]):Cross(points[c]-points[a]).Magnitude>1e-10,key)
   triangles+=1
  end
  models+=1
 end
 return models,triangles
end
function H.preload()
 if state~="não iniciado" then return end
 state="carregando"
 task.spawn(function()
  local order={"HeadRoblox","VolumeBisel","SandWave","SandWall","SandSwirl","NarutoBase","GaaraShippuden","TsunadeSenju","HakuClassico","NarutoKurama1","NarutoBaryon","GaaraFerido","GaaraGuerra","GaaraBeast","HakuFerida","HakuEdo","TsunadeHokage","TsunadeGuerra","Legado"}
  for _,key in ipairs(order) do
   if packPart(key,135) or localParts[key] then continue end
   local ok,why=pcall(build,key,data[key])
   if not ok then
    state="restrito"
    warn("[ANIME] Malhas locais de cabelo indisponíveis. Importe Originais3D/Cabelos/AnimeCarss-Cabelos-v135.glb em ReplicatedStorage/AnimeCarssCabelosV135. "..tostring(why))
    return
   end
  end
  state="pronto"
 end)
end
function H.status():string return state end
local function style(key:string):string
 if not data[key] then return "" end
 return (if findSource(key) then "Cabelo3D" else "Nativo")..(if findSource("HeadRoblox") then "+Cabeca" else "")..(if findSource("VolumeBisel") then "+Bisel" else "")
end
function H.visualStatus(key:string):string return style(key) end
function H.effectTemplate(key:string):MeshPart?
 if key~="SandWave" and key~="SandWall" and key~="SandSwirl" then return nil end
 return findSource(key)
end
local function revision(key:string):string return sourceVersion(key).."|"..sourceVersion("HeadRoblox").."|"..sourceVersion("VolumeBisel") end
function H.sourceStatus(key:string):string return revision(key) end
function H.changed(model:Model):boolean
 local key=model:GetAttribute("AnimeHairKey")
 if typeof(key)~="string" then return false end
 if state=="carregando" and not findSource(key) then return false end
 return model:GetAttribute("AnimeHairState")~=style(key) or model:GetAttribute("AnimeHairRevision")~=revision(key)
end
function H.waiting(model:Model):boolean
 return typeof(model:GetAttribute("AnimeHairKey"))=="string" and state=="carregando"
end
local function tint(p:MeshPart,color:Color3)
 p.Color=color
 for _,a in ipairs(p:GetDescendants()) do
  if a:IsA("SurfaceAppearance") then
   -- Importação manual contém atlas neutro nos volumes compartilhados.
   a.Color=color;p.Color=Color3.new(1,1,1)
  end
 end
end
local function replace(p:BasePart,source:MeshPart):()
 local parent=p.Parent;if not parent then return end
 local part=source:Clone()
 if not part then return end
 part.Name=p.Name;part.CFrame=p.CFrame;part.Size=p.Size
 tint(part,p.Color);part.Material=p.Material;part.Transparency=p.Transparency
 part.Anchored=p.Anchored;part.CanCollide=p.CanCollide;part.CanTouch=p.CanTouch;part.CanQuery=p.CanQuery;part.CastShadow=p.CastShadow
 for name,value in pairs(p:GetAttributes()) do part:SetAttribute(name,value) end
 for _,child in ipairs(p:GetChildren()) do
  if child:IsA("Attachment") then child:Clone().Parent=part end
 end
 part.Parent=parent;p:Destroy()
end
local function hair(parent:Instance,key:string,base:CFrame,scale:number):MeshPart?
 local record=data[key];local source=findSource(key)
 if not record or not source then return nil end
 local part=source:Clone()
 if not part then return nil end
 tint(part,Color3.new(1,1,1))
 local yaw=0
 if source:IsDescendantOf(RS) then
  local pack:Instance?=source
  while pack and pack.Parent~=RS do pack=pack.Parent end
  yaw=tonumber(source:GetAttribute("AnimeHairYawDegrees")) or (if pack then tonumber(pack:GetAttribute("AnimeHairYawDegrees")) else nil) or 0
  if yaw~=yaw or math.abs(yaw)>360 then yaw=0 end
 end
 part.Name="Cabelo esculpido";part.CFrame=base*cf(vec(record.centro)*scale)*CFrame.Angles(0,math.rad(yaw),0);part.Size=vec(record.size)*scale
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
 part:SetAttribute("AnimeJoint","Hair");part:SetAttribute("HairMesh",true);part.Parent=parent
 return part
end
-- Os modelos ficam na escala final da tropa, a raiz antes da primeira pose é o piso.
function H.apply(model:Model,key:string,scale:number)
 if not data[key] or key=="Shukaku" or key=="NarutoSage" then return end
 local head=findSource("HeadRoblox");local volume=findSource("VolumeBisel")
 local copy=hair(model,key,model:GetPivot(),scale)
 for _,p in ipairs(model:GetDescendants()) do
  if not p:IsA("BasePart") or p==copy then continue end
  local j=p:GetAttribute("AnimeJoint")
  if copy and j=="Hair" and rawHair[p.Name] then p:Destroy()
  elseif j=="Head" and p.Name=="Head" and head then replace(p,head)
  elseif core[p.Name] and j~="Head" and j~="Hair" and j~="Mask" and volume and p:IsA("Part") and p.Shape==Enum.PartType.Block then replace(p,volume) end
 end
 model:SetAttribute("AnimeHairKey",key);model:SetAttribute("AnimeHairState",style(key));model:SetAttribute("AnimeHairRevision",revision(key))
end
-- As tropas genéricas partilham a base; o fallback do duelista (avatar) nunca chama esta função.
function H.legacy(model:Model,headGroup:Model)
 local p=headGroup:FindFirstChild("Cabeça")
 if p and p:IsA("BasePart") then
  local copy=hair(headGroup,"Legado",p.CFrame,p.Size.X/.7168)
  if copy then
   for _,old in ipairs(headGroup:GetChildren()) do
    if old:IsA("BasePart") and old~=copy and (old.Name=="Cabelo" or old.Name=="Franja" or old.Name=="Mecha") then old:Destroy() end
   end
  end
  local head=findSource("HeadRoblox");if head then replace(p,head) end
 end
 local vol=findSource("VolumeBisel")
 if vol then
  for _,part in ipairs(model:GetDescendants()) do
   if part:IsA("Part") and part.Shape==Enum.PartType.Block and part.Parent~=headGroup and core[part.Name] then replace(part,vol) end
  end
 end
 model:SetAttribute("AnimeHairKey","Legado");model:SetAttribute("AnimeHairState",style("Legado"));model:SetAttribute("AnimeHairRevision",revision("Legado"))
end
return H
