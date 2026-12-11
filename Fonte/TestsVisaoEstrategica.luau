--!strict
-- v0.11.2: presença do rival na visão estratégica. Executar na barra de comandos do CLIENTE durante o
-- Play, com a mesa do duelo fechada:
--   require(game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111.TestsVisaoEstrategica).run()
-- Parte 1 (só matemática): telas comuns, de um a quatro mundos, dois tamanhos de rival e duas alturas da
-- barra do Roblox. Tudo dentro da área livre, nada sob o placar nem sob a barra de ações, uma das direções
-- justa e a câmera nunca mais longe que no ajuste centrado (E.fit) com a mesma área.
-- Parte 2 (cena local, nada é enviado ao servidor): a mesa real, medida pela câmera do Roblox.
local E=require(script.Parent.EnquadramentoCamera)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local Scene=require(script.Parent.Mesa3D)
local P=require(script.Parent.PosicoesArena)
local Run=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local V=Vector3.new
local M={}

local FRONT=V(0,.64,1)
local FILL=.97

-- Ponto em frações da janela (x para a direita, y para baixo) e profundidade, pela pose e FOV vertical de 42°.
local function project(pose:CFrame,point:Vector3,viewport:Vector2):(number,number,number)
 local q=pose:PointToObjectSpace(point);local depth=-q.Z
 local sy=math.tan(math.rad(21));local sx=sy*math.max(.15,viewport.X/viewport.Y)
 return (1+q.X/(depth*sx))*.5,(1-q.Y/(depth*sy))*.5,depth
end

-- Caixa dos pontos na tela e a menor profundidade.
local function extent(pose:CFrame,points:{Vector3},viewport:Vector2):(number,number,number,number,number)
 local x0,x1,y0,y1,near=math.huge,-math.huge,math.huge,-math.huge,math.huge
 for _,point in ipairs(points) do
  local x,y,depth=project(pose,point,viewport)
  x0=math.min(x0,x);x1=math.max(x1,x);y0=math.min(y0,y);y1=math.max(y1,y);near=math.min(near,depth)
 end
 return x0,x1,y0,y1,near
end

-- Limites da área já com a margem do ajuste, em frações da janela.
local function limits(area:E.Area):(number,number,number,number)
 local cx,cy=(area.left+area.right)*.5,(area.top+area.bottom)*.5
 local hx,hy=(area.right-area.left)*.5*FILL,(area.bottom-area.top)*.5*FILL
 return cx-hx,cx+hx,cy-hy,cy+hy
end

local function mathCases():string
 local failures:{string}={}
 local total,closer,gain=0,0,0
 local rivals:{E.Duelist}={{height=6.6,width=6.8,gap=1.8},{height=5.2,width=4.4,gap=1.3}}
 local screens={Vector2.new(1068,411),Vector2.new(1280,720),Vector2.new(1366,768),Vector2.new(1920,1080),
  Vector2.new(1024,768),Vector2.new(2340,1080),Vector2.new(2732,2048)}
 for _,viewport in ipairs(screens) do
  for _,inset in ipairs({58,36}) do
   local area=E.strategicArea(viewport,inset)
   local left,right,top,bottom=limits(area)
   local counter=(inset+E.hud.top*(viewport.Y-inset))/viewport.Y
   local actions=(inset+E.hud.bottom*(viewport.Y-inset))/viewport.Y
   for bands=1,4 do
    for index,rival in ipairs(rivals) do
     total+=1
     local tag=string.format("%.0fx%.0f, barra %.0f, %d mundo(s), rival %d",viewport.X,viewport.Y,inset,bands,index)
     local half=bands*P.spacing*.5
     local points=E.strategicPoints(Vector3.zero,half,P.halfDepth,rival)
     local pose=E.strategic(Vector3.zero,half,P.halfDepth,rival,viewport,inset)
     local x0,x1,y0,y1,near=extent(pose,points,viewport)
     local eps=1e-3
     if near<.1 then table.insert(failures,tag..": ponto atrás da câmera") end
     if x0<left-eps or x1>right+eps or y0<top-eps or y1>bottom+eps then
      table.insert(failures,string.format("%s: fora da área (x %.3f..%.3f, y %.3f..%.3f)",tag,x0,x1,y0,y1))
     end
     if y0<counter then table.insert(failures,tag..": rival sob o placar") end
     if y1>actions then table.insert(failures,tag..": mesa sob a barra de ações") end
     local vertical=math.abs(y0-top)<2e-3 and math.abs(y1-bottom)<2e-3
     local horizontal=math.abs(x0-left)<2e-3 and math.abs(x1-right)<2e-3
     if not vertical and not horizontal then
      table.insert(failures,string.format("%s: nenhuma direção justa (x %.3f..%.3f, y %.3f..%.3f)",tag,x0,x1,y0,y1))
     end
     -- Mesma área no ajuste centrado: a nova câmera nunca fica mais longe e, se as laterais já limitavam
     -- o ajuste centrado, a pose é a mesma.
     local old=E.fit(points,FRONT,viewport,42,area,FILL)
     local _,_,newDepth=project(pose,points[#points],viewport)
     local _,_,oldDepth=project(old,points[#points],viewport)
     if newDepth>oldDepth+1e-3 then
      table.insert(failures,string.format("%s: mais longe que o ajuste centrado (%.2f > %.2f)",tag,newDepth,oldDepth))
     elseif newDepth<oldDepth-1e-3 then
      closer+=1;gain=math.max(gain,oldDepth/newDepth-1)
     end
     local ox0,ox1=extent(old,points,viewport)
     if math.abs(ox0-left)<2e-3 and math.abs(ox1-right)<2e-3 and (old.Position-pose.Position).Magnitude>1e-2 then
      table.insert(failures,tag..": pose diferente do ajuste centrado com as laterais justas")
     end
    end
   end
  end
 end
 assert(#failures==0,table.concat(failures," | "))
 return string.format("Matemática: %d casos dentro da área, sem invadir placar nem barra de ações; mais perto em %d (até %.0f%%), nunca mais longe",
  total,closer,gain*100)
end

-- Topo e base, na tela, das peças visíveis de um modelo (pixels da janela).
local function screenSpan(camera:Camera,root:Instance):(number,number)
 local top,bottom=math.huge,-math.huge
 for _,p in ipairs(root:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 and p.LocalTransparencyModifier<.5 and p.Name~="HumanoidRootPart" then
   local h=p.Size*.5
   for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
    local v=camera:WorldToViewportPoint(p.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z)))
    top=math.min(top,v.Y);bottom=math.max(bottom,v.Y)
   end end end
  end
 end
 return top,bottom
end

local function live():{string}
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
  -- O avatar do rival pode trocar de tamanho ao carregar; a câmera reajusta e depois assenta.
  task.wait(2.5)
  local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal")) :: Model
  local rival=assert(mesa:FindFirstChild("Rival_Avatar") or mesa:FindFirstChild("Rival"))
  local size=camera.ViewportSize
  local inset=GuiService:GetGuiInset().Y
  local counter=inset+E.hud.top*(size.Y-inset)
  local actions=inset+E.hud.bottom*(size.Y-inset)
  local failures:{string}={}
  local function check(tag:string,pads:boolean)
   local top,bottom=screenSpan(camera,rival)
   if top<counter then table.insert(failures,string.format("%s: rival sob o placar (topo %.0f px, placar até %.0f px)",tag,top,counter)) end
   local line=string.format("%s: rival y %.3f..%.3f da janela (placar até %.3f)",tag,top/size.Y,bottom/size.Y,counter/size.Y)
   if pads then
    local x0,x1,y0,y1=math.huge,-math.huge,math.huge,-math.huge
    for _,p in ipairs(mesa:GetDescendants()) do
     if p:IsA("BasePart") and p:GetAttribute("SlotArena")==true then
      local v=camera:WorldToViewportPoint(p.Position)
      x0=math.min(x0,v.X);x1=math.max(x1,v.X);y0=math.min(y0,v.Y);y1=math.max(y1,v.Y)
     end
    end
    if y1>actions then table.insert(failures,string.format("%s: posições sob a barra de ações (%.0f px > %.0f px)",tag,y1,actions)) end
    if x0<size.X*.06 or x1>size.X*.94 then table.insert(failures,tag..": posições fora das laterais") end
    line..=string.format("; posições y %.3f..%.3f (barra de ações em %.3f)",y0/size.Y,y1/size.Y,actions/size.Y)
   end
   table.insert(report,line)
  end
  check(string.format("Janela %.0fx%.0f, barra %.0f px",size.X,size.Y,inset),true)
  scene.frame(1);task.wait(1.5)
  check("Foco na primeira faixa",false)
  assert(#failures==0,table.concat(failures," | "))
 end)
 scene.close()
 assert(camera.CameraType==oldType and not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Mesa não foi descartada")
 assert(ok,tostring(err))
 return report
end

function M.run():{string}
 local report={mathCases()}
 for _,line in ipairs(live()) do table.insert(report,line) end
 return report
end

return M
