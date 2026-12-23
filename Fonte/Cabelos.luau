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
local extra143=require(script.Parent.Cabelos143Dados)
for key,record in pairs(extra143) do assert(not data[key],key);data[key]=record end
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
-- v136: malhas esculpidas e texturizadas em um pacote separado. A orientação
-- é medida por marcadores do próprio GLB após a importação, não adivinhada.
local finishData:{[string]:{center:Vector3,size:Vector3}}={
 NarutoBase={center=V(-0.008124,2.550937,-0.031704),size=V(1.091672,0.659040,0.996592)},
 NarutoKurama1={center=V(-0.008124,2.574470,-0.031704),size=V(1.091672,0.698582,0.996592)},
 NarutoBaryon={center=V(-0.008124,2.580687,-0.031704),size=V(1.091672,0.736091,0.996592)},
 GaaraShippuden={center=V(-0.004208,2.373397,0.018622),size=V(0.891584,0.716296,0.897040)},
 GaaraFerido={center=V(-0.004208,2.385097,0.018622),size=V(0.891584,0.739696,0.897040)},
 GaaraGuerra={center=V(-0.004208,2.373397,0.018622),size=V(0.891584,0.716296,0.897040)},
 GaaraBeast={center=V(-0.004208,2.385097,0.018622),size=V(0.891584,0.739696,0.897040)},
 HakuClassico={center=V(0.000000,2.148329,-0.035563),size=V(0.895482,1.199195,0.841394)},
 HakuFerida={center=V(0.000000,2.148329,-0.035563),size=V(0.895482,1.199195,0.841394)},
 HakuEdo={center=V(0.000000,2.148329,-0.035563),size=V(0.895482,1.199195,0.841394)},
 TsunadeSenju={center=V(-0.002786,1.933184,-0.018453),size=V(0.936257,1.408903,0.898893)},
 TsunadeHokage={center=V(-0.002786,1.933184,-0.018453),size=V(0.936257,1.408903,0.898893)},
 TsunadeGuerra={center=V(-0.002786,1.933184,-0.018453),size=V(0.936257,1.408903,0.898893)},
}
local paintPalette:{[string]:Color3}={
 SkinSage=Color3.fromHex("cf9d64"),
 SkinBaryon=Color3.fromHex("c78f5b"),
 SkinGaara=Color3.fromHex("c29b76"),
 SkinHaku=Color3.fromHex("c7ac90"),
 SkinTsunade=Color3.fromHex("c99e74"),
 SkinChakra=Color3.fromHex("e5b05d"),
 Ink=Color3.fromHex("201e2a"),
 Charcoal=Color3.fromHex("292834"),
 Navy=Color3.fromHex("28374e"),
 Orange=Color3.fromHex("d46919"),
 Gold=Color3.fromHex("c9982f"),
 ChakraGold=Color3.fromHex("e4b647"),
 Brown=Color3.fromHex("633422"),
 BaryonRed=Color3.fromHex("b23c28"),
 Carmine=Color3.fromHex("8b2631"),
 Wine=Color3.fromHex("722439"),
 WineLight=Color3.fromHex("8b3448"),
 Rusted=Color3.fromHex("65303c"),
 Teal=Color3.fromHex("26716a"),
 TealDark=Color3.fromHex("254a56"),
 BlueTeal=Color3.fromHex("2f626c"),
 Steel=Color3.fromHex("747789"),
 SteelLight=Color3.fromHex("9297a1"),
 Slate=Color3.fromHex("58677b"),
 Olive=Color3.fromHex("78947c"),
 ArmorBone=Color3.fromHex("afa99d"),
 Mauve=Color3.fromHex("4c434b"),
 WarmCloth=Color3.fromHex("b7a48a"),
}
local paintMap:{[string]:string}={
 ["ffbb8b"]="SkinSage",
 ["f7b58b"]="SkinBaryon",
 ["f1c6ad"]="SkinGaara",
 ["e5b797"]="SkinGaara",
 ["f5c4a8"]="SkinGaara",
 ["efbe9b"]="SkinGaara",
 ["ffdbbd"]="SkinHaku",
 ["f3cdaf"]="SkinHaku",
 ["ebd5b3"]="SkinHaku",
 ["ffd3b3"]="SkinTsunade",
 ["ffdab5"]="SkinTsunade",
 ["ffd6b1"]="SkinTsunade",
 ["fff3a0"]="SkinChakra",
 ["171521"]="Ink",
 ["242432"]="Charcoal",
 ["2d364a"]="Navy",
 ["ef741e"]="Orange",
 ["ffcf36"]="ChakraGold",
 ["f4b63c"]="Gold",
 ["582b20"]="Brown",
 ["d84b2a"]="BaryonRed",
 ["b32c27"]="Carmine",
 ["782136"]="Wine",
 ["8a2c3b"]="Rusted",
 ["842b3d"]="Wine",
 ["9a2f47"]="WineLight",
 ["187b79"]="Teal",
 ["117864"]="Teal",
 ["286d7c"]="BlueTeal",
 ["155c61"]="TealDark",
 ["20515e"]="TealDark",
 ["125b4f"]="TealDark",
 ["3c3436"]="Mauve",
 ["9499a9"]="Steel",
 ["7a7888"]="Slate",
 ["9195a6"]="Steel",
 ["989ba9"]="Steel",
 ["a9b0cb"]="SteelLight",
 ["68778e"]="Slate",
 ["3f8056"]="Olive",
 ["c6b6a4"]="ArmorBone",
 ["c9d0d9"]="SteelLight",
}
local function materialsPack():Instance?
 return RS:FindFirstChild("AnimeCarssMateriaisV137") or RS:FindFirstChild("AnimeCarss-Materiais-v137")
end
local function finishPack():Instance?
 return RS:FindFirstChild("AnimeCarssAcabamentoV136") or RS:FindFirstChild("AnimeCarss-Acabamento-v136")
end
local function node(root:Instance,name:string):MeshPart?
 for _,n in {name,name.."_Node",name.."_Mesh",name.."_Node_Mesh",name..".001"} do
  local x=root:FindFirstChild(n,true)
  if x and x:IsA("Model") then x=x:FindFirstChildWhichIsA("MeshPart",true) end
  if x and x:IsA("MeshPart") and x.Archivable then return x end
 end
 return nil
end
local calibratedCache:{[string]:{pack:Instance,source:MeshPart,rotation:CFrame}}={}
local function calibratedIn(pack:Instance?,key:string):(MeshPart?,CFrame?)
 if not pack then return nil,nil end
 local cacheKey=pack.Name..":"..key
 local cached=calibratedCache[cacheKey]
 if cached and cached.pack==pack and cached.source:IsDescendantOf(pack) then return cached.source,cached.rotation end
 local source=node(pack,"Hair_"..key)
 local origin=node(pack,"ACW_Origin");local front=node(pack,"ACW_Front")
 local up=node(pack,"ACW_Up");local right=node(pack,"ACW_Right")
 if not source or not origin or not front or not up or not right then return nil,nil end
 local x=source.CFrame:VectorToObjectSpace(right.CFrame.Position-origin.CFrame.Position)
 local y=source.CFrame:VectorToObjectSpace(up.CFrame.Position-origin.CFrame.Position)
 local z=source.CFrame:VectorToObjectSpace(front.CFrame.Position-origin.CFrame.Position)
 if math.min(x.Magnitude,y.Magnitude,z.Magnitude)<.001 then return nil,nil end
 x=x.Unit;y=y.Unit;z=z.Unit
 if math.abs(x:Dot(y))>.03 or math.abs(y:Dot(z))>.03 or math.abs(z:Dot(x))>.03 then return nil,nil end
 -- Garante uma base ortonormal direita. Frente e cima têm prioridade
 -- se o importador refletiu o eixo X.
 x=y:Cross(z).Unit
 local correction=CFrame.fromMatrix(Vector3.zero,x,y,z):Inverse()
 calibratedCache[cacheKey]={pack=pack,source=source,rotation=correction}
 return source,correction
end
-- v143.3: o nome de CADA malha contém a revisão. Não depende do nome
-- do grupo criado pelo importador nem de uma quinta peça minúscula.
local restored143:{[string]:boolean}={KillerBeeShippuden=true,JirayaClassico=true,KaguyaOtsutsuki=true}
local approvedNative:{[string]:boolean}={Tobi=true,SasoriMarionnette=true}
local solid143:{[string]:string}={
 KillerBeeShippuden="dbd3bb",JirayaClassico="d7d2c1",KaguyaOtsutsuki="aab0cc",
 SasukeShippuden="22252e",KonanShippuden="435475",ShikamaruShippuden="343139",
 Hashirama="252322",MadaraUchiha="242733",Orochimaru="25232d",
}
local function normalized(s:string):string return (string.lower(s):gsub("[^%w]","")) end
local function sameName(actual:string,wanted:string):boolean
 local a,w=normalized(actual),normalized(wanted)
 return a==w or a==w.."mesh" or a==w.."node" or a==w.."nodemesh" or a==w.."001" or a==w.."mesh001" or a==w.."node001"
end
local lastScan=-math.huge
local indexed:{[string]:BasePart}={}
local duplicate:{[string]:boolean}={}
local desiredNames: {string}={"ACW1433_Origin","ACW1433_Front","ACW1433_Up","ACW1433_Right"}
for key in pairs(extra143) do if not approvedNative[key] then table.insert(desiredNames,"ACW1433_Hair_"..key) end end
local function scan1433(force:boolean?)
 if not force and os.clock()-lastScan<.45 then return end
 lastScan=os.clock();table.clear(indexed);table.clear(duplicate)
 local root:Instance=RS:FindFirstChild("AnimeCarssCabelosV1433") or RS:FindFirstChild("AnimeCarss-Cabelos-v1433") or RS
 for _,item in ipairs(root:GetDescendants()) do
  if not item:IsA("BasePart") then continue end
  for _,name in ipairs(desiredNames) do
   if sameName(item.Name,name) or (item.Parent and item.Parent:IsA("Model") and sameName(item.Parent.Name,name)) then
    if indexed[name] and indexed[name]~=item then duplicate[name]=true else indexed[name]=item end
    break
   end
  end
 end
end
local function versioned(name:string):BasePart?
 local p=indexed[name]
 return if p and not duplicate[name] and p:IsDescendantOf(RS) then p else nil
end
-- Calibração pelas quatro referências, ou em caso de marcadores não
-- importados, pelo próprio layout 2D conhecido do GLB (três cabelos).
local function rotation1433(source:BasePart):(CFrame?,string)
 local function valid(x:Vector3,y:Vector3,z:Vector3):(CFrame?)
  if math.min(x.Magnitude,y.Magnitude,z.Magnitude)<.001 then return nil end
  x=x.Unit;y=y.Unit;z=z.Unit
  if math.abs(x:Dot(y))>.035 or math.abs(y:Dot(z))>.035 or math.abs(z:Dot(x))>.035 then return nil end
  x=y:Cross(z).Unit
  return CFrame.fromMatrix(Vector3.zero,x,y,z):Inverse()
 end
 local o,f,u,r=versioned("ACW1433_Origin"),versioned("ACW1433_Front"),versioned("ACW1433_Up"),versioned("ACW1433_Right")
 if o and f and u and r then
  local turn=valid(source.CFrame:VectorToObjectSpace(r.CFrame.Position-o.CFrame.Position),source.CFrame:VectorToObjectSpace(u.CFrame.Position-o.CFrame.Position),source.CFrame:VectorToObjectSpace(f.CFrame.Position-o.CFrame.Position))
  if turn then return turn,"marcadores" end
 end
 local a,b,c=versioned("ACW1433_Hair_KillerBeeShippuden"),versioned("ACW1433_Hair_JirayaClassico"),versioned("ACW1433_Hair_KonanShippuden")
 if a and b and c then
  local x=b.CFrame.Position-a.CFrame.Position;local z=c.CFrame.Position-a.CFrame.Position
  -- Distâncias do layout: Bee→Jiraya = 6, Bee→Konan = 3.
  if z.Magnitude>.001 and math.abs(x.Magnitude/z.Magnitude-2)<.16 then
   local y=z:Cross(x)
   local turn=valid(source.CFrame:VectorToObjectSpace(x),source.CFrame:VectorToObjectSpace(y),source.CFrame:VectorToObjectSpace(z))
   if turn then return turn,"layout" end
  end
 end
 return nil,"orientação ausente"
end
local function textured143(source:MeshPart):boolean
 if source.TextureID~="" then return true end
 local appearance=source:FindFirstChildWhichIsA("SurfaceAppearance",true)
 if not appearance then return false end
 local ok,map=pcall(function() return (appearance :: SurfaceAppearance).ColorMap end)
 return not ok or (typeof(map)=="string" and map~="")
end
local function revised1433(key:string):(MeshPart?,CFrame?,string)
 if approvedNative[key] then return nil,nil,"modelo preservado" end
 scan1433()
 local source=versioned("ACW1433_Hair_"..key)
 if source and source:IsA("MeshPart") and source.Archivable then
  local turn,method=rotation1433(source)
  if turn then return source,turn,"v143.3 "..method end
 end
 -- Os três modelos aprovados têm os MESMOS dados/medidas do pacote v143.
 -- Usa o pacote original se ainda estiver no mapa, nunca um arquivo antigo
 -- para os seis modelos efetivamente remodelados.
 if restored143[key] then
  local original=RS:FindFirstChild("AnimeCarssCabelosV143") or RS:FindFirstChild("AnimeCarss-Cabelos-v143")
  local old,turn=calibratedIn(original,key)
  if old and turn then return old,turn,"v143 original" end
 end
 return nil,nil,if source then "orientação ausente" else "malha não importada"
end
local function calibrated(key:string):(MeshPart?,CFrame?)
 if extra143[key] then
  local source,turn=revised1433(key)
  return source,turn
 end
 local source,rotation=calibratedIn(materialsPack(),key)
 if source and rotation then return source,rotation end
 return calibratedIn(finishPack(),key)
end
local function orientedSize(rotation:CFrame,size:Vector3):Vector3
 -- Se o importador trocou eixos, as dimensões acompanham a correção.
 local r,u,b=rotation.RightVector,rotation.UpVector,-rotation.LookVector
 return V(math.abs(r.X)*size.X+math.abs(r.Y)*size.Y+math.abs(r.Z)*size.Z,
  math.abs(u.X)*size.X+math.abs(u.Y)*size.Y+math.abs(u.Z)*size.Z,
  math.abs(b.X)*size.X+math.abs(b.Y)*size.Y+math.abs(b.Z)*size.Z)
end
local function finishReady(key:string):boolean
 local source,rotation=calibrated(key)
 return source~=nil and rotation~=nil
end
local function findSource(key:string):MeshPart?
 local revised=if finishData[key] or extra143[key] then calibrated(key) else nil
 if extra143[key] then return if approvedNative[key] then nil else revised or localParts[key] end
 return revised or packPart(key,135) or localParts[key] or packPart(key,134)
end
local function sourceVersion(key:string):string
 if extra143[key] then
  if approvedNative[key] then return "modelo preservado" end
  local source,turn,method=revised1433(key)
  if source and turn then return method..(if textured143(source) then " · textura OK" else " · SEM TEXTURA") end
  return if localParts[key] then "v143.3 local" else "mechas nativas · "..method
 end
 if finishData[key] and finishReady(key) then
  local source=calibratedIn(materialsPack(),key)
  return if source then "v137 calibrado" else "v136 calibrado"
 end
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
  for key,record in pairs(extra143) do
   if approvedNative[key] or finishReady(key) or localParts[key] then continue end
   local ok,why=pcall(build,key,record)
   if not ok then warn("[ACW] Cabelo "..key.." não carregado; importe o GLB v1433 com texturas. "..tostring(why)) end
  end
 end)
 task.spawn(function()
  local order={"HeadRoblox","VolumeBisel","SandWave","SandWall","SandSwirl","NarutoBase","GaaraShippuden","TsunadeSenju","HakuClassico","NarutoKurama1","NarutoBaryon","GaaraFerido","GaaraGuerra","GaaraBeast","HakuFerida","HakuEdo","TsunadeHokage","TsunadeGuerra","Legado"}
  for _,key in ipairs(order) do
   if (finishData[key] and finishReady(key)) or packPart(key,135) or localParts[key] then continue end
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
function H.diagnose1433():string
 scan1433(true)
 local lines={}
 for _,key in {"KillerBeeShippuden","JirayaClassico","KaguyaOtsutsuki","SasukeShippuden","KonanShippuden","ShikamaruShippuden","Hashirama","MadaraUchiha","Orochimaru"} do
  table.insert(lines,key..": "..sourceVersion(key))
 end
 return table.concat(lines,"\n")
end
local function style(key:string):string
 if extra143[key] then return if approvedNative[key] then "Modelo preservado" elseif findSource(key) then "Cabelo3D v143.3" else "Mechas nativas" end
 if key=="Shukaku" then return if finishReady("ShuBody") then "Areia3D" else "Areia nativa" end
 if not data[key] then return "" end
 return (if findSource(key) then "Cabelo3D" else "Nativo")..(if findSource("HeadRoblox") then "+Cabeca" else "")..(if findSource("VolumeBisel") then "+Bisel" else "")
end
function H.visualStatus(key:string):string return style(key) end
function H.effectTemplate(key:string):MeshPart?
 if key~="SandWave" and key~="SandWall" and key~="SandSwirl" then return nil end
 return findSource(key)
end
local function revision(key:string):string
 if extra143[key] then return sourceVersion(key) end
 if key=="Shukaku" then
  local flags={}
  for _,k in {"ShuBody","ShuHead","ShuLimb","ShuTail","ShuFeet"} do table.insert(flags,if finishReady(k) then "v136" else "nativo") end
  return table.concat(flags,"|")
 end
 return sourceVersion(key).."|"..sourceVersion("HeadRoblox").."|"..sourceVersion("VolumeBisel").."|"..(if finishReady("MatInk") then "materiais v137" else "cores nativas")
end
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
local function colorKey(c:Color3):string
 return string.format("%02x%02x%02x",math.round(c.R*255),math.round(c.G*255),math.round(c.B*255))
end
local function materialName(c:Color3,isHead:boolean):string?
 local name=paintMap[colorKey(c)]
 if not name then return nil end
 if isHead and not name:match("^Skin") then return nil end
 return (if isHead then "Head" else "Mat")..name
end
local function baseColor(c:Color3):Color3
 local name=paintMap[colorKey(c)]
 if name then local c=paintPalette[name];return Color3.new(c.R*.93,c.G*.93,c.B*.93) end
 local h,s,v=c:ToHSV()
 return Color3.fromHSV(h,s,math.max(0,v*(if v>.65 and s>.12 then .88 else .96)))
end
local function replace(p:BasePart,source:MeshPart):()
 local parent=p.Parent;if not parent then return end
 local key=materialName(p.Color,p.Name=="Head" or p.Name=="Cabeça")
 local painted:MeshPart?=nil
 local rotation:CFrame?=nil
 if key then painted,rotation=calibratedIn(materialsPack(),key) end
 local texture=false
 if painted then
  texture=painted.TextureID~="" or painted:FindFirstChildWhichIsA("SurfaceAppearance",true)~=nil
 end
 local chosen=if painted and rotation and texture then painted else source
 local turn=if chosen==painted and rotation then rotation else CFrame.identity
 local part=chosen:Clone()
 if not part then return end
 part.Name=p.Name;part.CFrame=p.CFrame*turn;part.Size=orientedSize(turn,p.Size)
 if chosen==painted and rotation and texture then
  -- A cor já está na própria textura, como no Sábio. Nunca multiplicar por tint.
  part.Color=Color3.new(1,1,1)
  part:SetAttribute("AnimeMaterialV137",key)
 else
  -- Fallback neutro sem bug branco; preserva material usando nova paleta.
  for _,a in ipairs(part:GetDescendants()) do if a:IsA("SurfaceAppearance") then a:Destroy() end end
  part.TextureID="";part.Color=baseColor(p.Color)
 end
 part.Material=p.Material;part.Transparency=p.Transparency
 part.Anchored=p.Anchored;part.CanCollide=p.CanCollide;part.CanTouch=p.CanTouch;part.CanQuery=p.CanQuery;part.CastShadow=p.CastShadow
 for name,value in pairs(p:GetAttributes()) do part:SetAttribute(name,value) end
 for _,child in ipairs(p:GetChildren()) do
  if child:IsA("Attachment") then local copy=child:Clone();copy.CFrame=turn:Inverse()*child.CFrame;copy.Parent=part end
 end
 part.Parent=parent;p:Destroy()
end
local function hair(parent:Instance,key:string,base:CFrame,scale:number):MeshPart?
 local record=data[key];local source=findSource(key)
 if not record or not source then return nil end
 local part=source:Clone()
 if not part then return nil end
 if extra143[key] and source:IsDescendantOf(RS) and not textured143(source) then
  -- Uma malha importada sem atlas ainda conserva a silhueta. Nunca fica branca.
  for _,a in part:GetDescendants() do if a:IsA("SurfaceAppearance") then a:Destroy() end end
  part.TextureID="";part.Color=Color3.fromHex(solid143[key] or "29252e")
 else tint(part,Color3.new(1,1,1)) end
 local yaw=0
 if source:IsDescendantOf(RS) then
  local pack:Instance?=source
  while pack and pack.Parent~=RS do pack=pack.Parent end
  yaw=tonumber(source:GetAttribute("AnimeHairYawDegrees")) or (if pack then tonumber(pack:GetAttribute("AnimeHairYawDegrees")) else nil) or 0
  if yaw~=yaw or math.abs(yaw)>360 then yaw=0 end
 end
 part.Name="Cabelo esculpido"
 local newSource,rotation=calibrated(key)
 local layout=finishData[key]
 if extra143[key] and newSource==source and rotation then
  part.CFrame=base*cf(vec(record.centro)*scale)*rotation
  part.Size=orientedSize(rotation,vec(record.size)*scale)
  part:SetAttribute("AnimeCalibradoV143",true)
 elseif layout and newSource==source and rotation then
  part.CFrame=base*cf(layout.center*scale)*rotation
  part.Size=orientedSize(rotation,layout.size*scale)
  part:SetAttribute("AnimeCalibradoV136",true)
  if source:IsDescendantOf(materialsPack() or RS) and materialsPack() then part:SetAttribute("AnimeMaterialV137",key) end
 else
  part.CFrame=base*cf(vec(record.centro)*scale)*CFrame.Angles(0,math.rad(yaw),0);part.Size=vec(record.size)*scale
 end
 part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false
 part:SetAttribute("AnimeJoint","Hair");part:SetAttribute("HairMesh",true);part.Parent=parent
 return part
end
-- Paleta inerente ao modelo, mesmo sem pacote. PBR de areia usa pigmentos
-- baked no GLB, não o tint das peças de cabeça/chanfro.
local sandColors:{[string]:Color3}={
 Barriga=Color3.fromHex("dbb77a"),Peito=Color3.fromHex("c28a4f"),Head=Color3.fromHex("d1a766"),
 Focinho=Color3.fromHex("eac88f"),Ombro=Color3.fromHex("c39459"),Punho=Color3.fromHex("b67c49"),
 Garra=Color3.fromHex("c89555"),Anca=Color3.fromHex("b07b46"),Pata=Color3.fromHex("b78248"),
 Cauda=Color3.fromHex("b17a49"),Unha=Color3.fromHex("eed1a1"),Marca=Color3.fromHex("383052"),
 ["Marcas de areia escura"]=Color3.fromHex("342a49"),["Selo da cauda"]=Color3.fromHex("403452"),
 ["Órbita"]=Color3.fromHex("251e32"), Selo=Color3.fromHex("392b50"), ["Traço"]=Color3.fromHex("483252"),
}
local function sandKey(p:BasePart):string?
 if p.Name=="Barriga" or p.Name=="Peito" then return "ShuBody" end
 if p.Name=="Head" or p.Name=="Focinho" then return "ShuHead" end
 if p.Name=="Cauda" then return "ShuTail" end
 if p.Name=="Pata" then return "ShuFeet" end
 if p.Name=="Ombro" or p.Name=="Punho" or p.Name=="Garra" or p.Name=="Anca" then return "ShuLimb" end
 return nil
end
local function hasTexture(source:MeshPart):boolean
 if source.TextureID~="" then return true end
 for _,obj in ipairs(source:GetDescendants()) do
  if obj:IsA("SurfaceAppearance") then return true end
 end
 return false
end
local function shukaku(model:Model)
 for _,p in ipairs(model:GetDescendants()) do
  if not p:IsA("BasePart") then continue end
  local fallback=sandColors[p.Name]
  if fallback then p.Color=fallback end
  local key=sandKey(p)
  if not key then continue end
  local source,rotation=calibrated(key)
  if not source or not rotation or not hasTexture(source) then continue end
  local parent=p.Parent
  if not parent then continue end
  local part=source:Clone()
  if not part then continue end
  part.Name=p.Name;part.CFrame=p.CFrame*rotation;part.Size=orientedSize(rotation,p.Size)
  part.Color=Color3.new(1,1,1);part.Material=p.Material;part.Transparency=p.Transparency
  part.Anchored=p.Anchored;part.CanCollide=p.CanCollide;part.CanTouch=p.CanTouch;part.CanQuery=p.CanQuery;part.CastShadow=p.CastShadow
  for name,value in pairs(p:GetAttributes()) do part:SetAttribute(name,value) end
  part:SetAttribute("AnimeSandMaterialV136",key)
  for _,child in ipairs(p:GetChildren()) do
   if child:IsA("Attachment") then
    local mark=child:Clone();mark.CFrame=rotation:Inverse()*child.CFrame;mark.Parent=part
   end
  end
  part.Parent=parent;p:Destroy()
 end
 model:SetAttribute("AnimeHairKey","Shukaku");model:SetAttribute("AnimeHairState",style("Shukaku"));model:SetAttribute("AnimeHairRevision",revision("Shukaku"))
end
-- Os modelos ficam na escala final da tropa, a raiz antes da primeira pose é o piso.
function H.apply(model:Model,key:string,scale:number)
 if extra143[key] then
  local copy=hair(model,key,model:GetPivot(),scale)
  if copy then
   for _,p in ipairs(model:GetDescendants()) do
    if not p:IsA("BasePart") or p==copy or p:GetAttribute("AnimeJoint")~="Hair" then continue end
    -- Acessórios de cabelo estão na malha esculpida ou nos grupos Head/Mask.
    for _,mark in ipairs(p:GetChildren()) do
     if mark:IsA("Attachment") then local a=mark:Clone();a.CFrame=copy.CFrame:ToObjectSpace(p.CFrame*mark.CFrame);a.Parent=copy end
    end
    p:Destroy()
   end
  end
  model:SetAttribute("AnimeHairKey",key);model:SetAttribute("AnimeHairState",style(key));model:SetAttribute("AnimeHairRevision",revision(key))
  return
 end
 if key=="Shukaku" then shukaku(model);return end
 if not data[key] or key=="NarutoSage" then return end
 local head=findSource("HeadRoblox");local volume=findSource("VolumeBisel")
 local copy=hair(model,key,model:GetPivot(),scale)
 for _,p in ipairs(model:GetDescendants()) do
  if not p:IsA("BasePart") or p==copy then continue end
  local j=p:GetAttribute("AnimeJoint")
  if copy and j=="Hair" and rawHair[p.Name] then p:Destroy()
  elseif j=="Head" and p.Name=="Head" and head then replace(p,head)
  elseif core[p.Name] and j~="Head" and j~="Hair" and j~="Mask" and volume and p:IsA("Part") and p.Shape==Enum.PartType.Block then replace(p,volume)
  elseif j~="Hair" and j~="Mask" and p.Material~=Enum.Material.Neon then
   -- Detalhes nativos conservam identidade; pele e tecido seguem as novas bases.
   p.Color=baseColor(p.Color)
  end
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
