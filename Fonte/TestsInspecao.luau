--!strict
-- v0.11.2: inspeção sem obstrução. Executar na barra de comandos do CLIENTE durante o Play,
-- com a mesa do duelo fechada:
--   require(game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111.TestsInspecao).run()
-- A partida é local e só alimenta a cena; nada é enviado ao servidor.
-- Coloca três tropas na mesma fileira (profundidades 1, 2 e 3) dos dois lados e inspeciona
-- as de profundidade 2 e 3, os casos em que outras tropas ficam entre a câmera e o alvo.
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local Scene=require(script.Parent.Mesa3D)
local Cards=require(script.Parent.CardCatalog).cards
local T=require(script.Parent.Types)
local Run=game:GetService("RunService")
local V=Vector3.new
local M={}

local corners:{Vector3}={}
for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do table.insert(corners,V(x,y,z)) end end end

-- Vértices no espaço da câmera: X e Y laterais, Z = profundidade (positiva = à frente da câmera).
-- Não usa WorldToViewportPoint, que espelha pontos atrás da câmera.
local function view(cam:CFrame,part:BasePart):{Vector3}
 local out:{Vector3}={}
 local h=part.Size*.5
 for _,c in ipairs(corners) do
  local q=cam:PointToObjectSpace(part.CFrame:PointToWorldSpace(h*c))
  table.insert(out,V(q.X,q.Y,-q.Z))
 end
 return out
end

local function shown(p:BasePart):boolean
 return p.Transparency<.95 and p.LocalTransparencyModifier<.5
end

local function partsOf(root:Instance):{BasePart}
 local out:{BasePart}={}
 if root:IsA("BasePart") then table.insert(out,root) end
 for _,p in ipairs(root:GetDescendants()) do if p:IsA("BasePart") then table.insert(out,p) end end
 return out
end

-- Tropas: modelos da mesa cujo nome é o id de uma carta.
local function figureModels(mesa:Model):{Model}
 local out:{Model}={}
 for _,m in ipairs(mesa:GetChildren()) do if m:IsA("Model") and Cards[m.Name]~=nil then table.insert(out,m) end end
 return out
end

-- Lado e coluna gravados pela mesa em cada peça da tropa.
local function placeOf(m:Model):(number,number)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then
   local side,lane=p:GetAttribute("Lado"),p:GetAttribute("Coluna")
   if type(side)=="number" and type(lane)=="number" then return side,lane end
  end
 end
 return 0,0
end

-- Cada objeto de decoração inteiro (cacto, árvore, pedra) ou peça solta de bioma.
local function decorGroups(mesa:Model):{[Instance]:{BasePart}}
 local groups:{[Instance]:{BasePart}}={}
 for _,p in ipairs(mesa:GetDescendants()) do
  if p:IsA("BasePart") and p:GetAttribute("Decoracao")==true then
   local root:Instance=p
   while root.Parent and root.Parent~=mesa and not root.Parent:IsA("Folder") do root=root.Parent :: Instance end
   local list=groups[root];if not list then list={};groups[root]=list end
   table.insert(list,p)
  end
 end
 return groups
end

-- Nomes dos mundos do perfil Arena: placas sempre à frente (AlwaysOnTop) nas bordas da mesa.
local function worldLabels(mesa:Model):{TextLabel}
 local out:{TextLabel}={}
 for _,p in ipairs(mesa:GetDescendants()) do
  if p:IsA("BasePart") and p.Name=="Placa" then
   local gui=p:FindFirstChildWhichIsA("BillboardGui")
   local label=if gui then gui:FindFirstChildWhichIsA("TextLabel") else nil
   if label and label.Text~="" then table.insert(out,label) end
  end
 end
 return out
end

-- Requisito: nada visível e mais alto que o chão do alvo fica mais perto da câmera que o alvo
-- dentro do quadro, nada visível atravessa o plano da câmera e o alvo aparece inteiro.
local function problems(cam:Camera,mesa:Model,target:Model):{string}
 local pose=cam.CFrame
 local sy=math.tan(math.rad(cam.FieldOfView*.5));local sx=sy*cam.ViewportSize.X/math.max(1,cam.ViewportSize.Y)
 local function inside(d:Vector3):boolean return d.Z>.05 and math.abs(d.X)<=d.Z*sx and math.abs(d.Y)<=d.Z*sy end
 local out:{string}={}
 local nearest=math.huge;local floor=math.huge;local cut=false
 for _,p in ipairs(partsOf(target)) do
  if shown(p) and p.Name~="HumanoidRootPart" and p:GetAttribute("Auxiliar")~=true then
   local h=p.Size*.5
   for _,c in ipairs(corners) do floor=math.min(floor,p.CFrame:PointToWorldSpace(h*c).Y) end
   for _,d in ipairs(view(pose,p)) do
    nearest=math.min(nearest,d.Z)
    if not inside(d) then cut=true end
   end
  end
 end
 if cut then table.insert(out,"alvo cortado pelo quadro") end
 local function scan(label:string,parts:{BasePart})
  for _,p in ipairs(parts) do
   if shown(p) then
    local h=p.Size*.5;local top=-math.huge
    for _,c in ipairs(corners) do top=math.max(top,p.CFrame:PointToWorldSpace(h*c).Y) end
    if top>floor+.5 then
     local front,behind,ahead=false,false,false
     for _,d in ipairs(view(pose,p)) do
      if d.Z<=.05 then behind=true else ahead=true;if d.Z<nearest-.15 and inside(d) then front=true end end
     end
     if front or (behind and ahead) then
      table.insert(out,label..(if front then " na frente do alvo" else " atravessando o plano da câmera"));return
     end
    end
   end
  end
 end
 for _,m in ipairs(figureModels(mesa)) do if m~=target then scan("tropa "..m.Name,partsOf(m)) end end
 for root,parts in pairs(decorGroups(mesa)) do scan("decoração "..root.Name,parts) end
 for _,label in ipairs(worldLabels(mesa)) do if label.Visible then table.insert(out,"nome de mundo visível sobre a inspeção");break end end
 return out
end

-- Depois da inspeção: tropas e decoração voltam ao normal, e os nomes dos mundos reaparecem.
local function leftovers(mesa:Model):{string}
 local out:{string}={}
 for _,m in ipairs(figureModels(mesa)) do
  for _,p in ipairs(partsOf(m)) do if p.LocalTransparencyModifier~=0 then table.insert(out,"tropa "..m.Name.." continua oculta");break end end
 end
 for root,parts in pairs(decorGroups(mesa)) do
  for _,p in ipairs(parts) do if p.LocalTransparencyModifier~=0 then table.insert(out,"decoração "..root.Name.." continua oculta");break end end
 end
 for _,label in ipairs(worldLabels(mesa)) do if not label.Visible then table.insert(out,"nome de mundo continua oculto");break end end
 return out
end

-- Ids determinísticos de cartas comuns (sem evolução), para a cena ter três tropas distintas.
local function sampleIds():{string}
 local ids:{string}={}
 for id,c in pairs(Cards) do if c.from==nil and c.pv>0 then table.insert(ids,id) end end
 table.sort(ids)
 assert(#ids>=3,"Catálogo sem três cartas comuns")
 return {ids[1],ids[2],ids[3]}
end

function M.run():{string}
 assert(Run:IsClient(),"Use a barra de comandos do cliente durante o Play")
 assert(not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Feche a mesa antes de iniciar o teste")
 local camera=assert(workspace.CurrentCamera)
 local oldType=camera.CameraType
 local g=R.new(Config.make("Arena"))
 for actor=1,2 do
  local offer=g.players[actor].offered
  assert(R.selectWorlds(g,actor,g.rev,offer[1],offer[2],"Meteoro"))
 end
 local scene=Scene.open(g,1,function(_s:number,_i:number) end)
 local report:{string}={}
 local ok,err=pcall(function()
  local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal")) :: Model
  -- Faixas da primeira fileira do primeiro mundo, lidas dos atributos das posições.
  local lanes:{[number]:{[number]:number}}={{},{}}
  for _,p in ipairs(mesa:GetDescendants()) do
   if p:IsA("BasePart") and p:GetAttribute("SlotArena")==true and p:GetAttribute("Faixa")==1 then
    local side,depth,lane=p:GetAttribute("Lado"),p:GetAttribute("Profundidade"),p:GetAttribute("Coluna")
    if type(side)=="number" and type(depth)=="number" and type(lane)=="number" then lanes[side][depth]=lane end
   end
  end
  local ids=sampleIds()
  for owner=1,2 do
   for depth=1,3 do
    local lane=assert(lanes[owner][depth],"Posição sem atributos: lado "..owner.." profundidade "..depth)
    local unit:T.Unit={id=ids[depth],owner=owner,lane=lane,pv=Cards[ids[depth]].pv,born=g.round,acted=0,farmed=0}
    g.players[owner].field[lane]=unit
   end
  end
  scene.sync(1);task.wait(.4)
  local failures:{string}={}
  for owner=1,2 do
   for depth=2,3 do
    local lane=lanes[owner][depth]
    scene.inspect(owner,lane);task.wait(1.4)
    local target:Model?=nil
    for _,m in ipairs(figureModels(mesa)) do
     local side,column=placeOf(m)
     if side==owner and column==lane then target=m end
    end
    local tag="J"..owner.." profundidade "..depth
    if not target then table.insert(failures,tag..": tropa inspecionada não encontrada")
    else
     for _,problem in ipairs(problems(camera,mesa,target)) do table.insert(failures,tag..": "..problem) end
    end
    scene.inspect(0,0);task.wait(.9)
    for _,problem in ipairs(leftovers(mesa)) do table.insert(failures,tag.." (depois): "..problem) end
   end
  end
  assert(#failures==0,table.concat(failures," | "))
  report={"Inspeção sem obstrução nas profundidades 2 e 3, dos dois lados",
   "Nomes dos mundos ocultos durante a inspeção","Tropas, decoração e nomes restaurados ao sair"}
 end)
 scene.close()
 assert(camera.CameraType==oldType and not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Mesa não foi descartada")
 assert(ok,tostring(err))
 return report
end

return M
