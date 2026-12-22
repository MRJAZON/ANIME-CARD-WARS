--!strict
-- v0.11.2: presença do rival na visão estratégica. Executar na barra de comandos do CLIENTE durante o
-- Play, com a mesa do duelo fechada:
--   require(game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111.TestsVisaoEstrategica).run()
-- Parte 1 (só matemática): telas comuns, de um a quatro mundos, dois tamanhos de rival, com e sem contorno
-- de cabelo e cartas, e duas alturas da barra do Roblox. Tudo dentro da área livre: nada acima da linha dos
-- retratos, sob os blocos do HUD nos cantos (retratos, botões e placar da rodada) ou sob a barra de ações,
-- uma das direções justa e a câmera nunca mais longe que no ajuste centrado (E.fit) com a mesma área.
-- Parte 2 (cena local, nada é enviado ao servidor): a mesa real, medida pela câmera do Roblox, primeiro com o
-- rival bot e depois com o avatar do próprio jogador no lugar do rival (cabelo e acessórios reais). O rival é
-- medido em repouso, quadro a quadro nas poses de derrota e de vitória e com foco na primeira faixa.
local E=require(script.Parent.EnquadramentoCamera)
local A=require(script.Parent.Avatares)
local R=require(script.Parent.Regras)
local Config=require(script.Parent.Config)
local Scene=require(script.Parent.Mesa3D)
local P=require(script.Parent.PosicoesArena)
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local V=Vector3.new
local M={}

local FILL=.97

-- Blocos do HUD nos cantos (frações da ScreenGui, mesmas posições do duelHUD()). Nenhum ponto da mesa ou do
-- rival pode ficar embaixo deles.
type Block={name:string,x0:number,y0:number,x1:number,y1:number}
local BLOCKS:{Block}={
 {name="retrato do jogador",x0=.012,y0=.012,x1=.272,y1=.088},
 {name="retrato do rival",x0=.728,y0=.012,x1=.988,y1=.088},
 {name="botões da esquerda",x0=.012,y0=.098,x1=.127,y1=.293},
 {name="Desistir",x0=.115,y0=.098,x1=.212,y1=.144},
 {name="placar da rodada",x0=.381,y0=.006,x1=.619,y1=.086},
 {name="Aproximar",x0=.892,y0=.098,x1=.988,y1=.247},
}

-- Fração da ScreenGui (abaixo da barra do Roblox) para fração da janela.
local function windowY(y:number,height:number,inset:number):number
 return (inset+y*(height-inset))/height
end

-- Bloco do HUD que a caixa (frações da janela) cobre, se houver.
local function blockUnder(x0:number,x1:number,y0:number,y1:number,height:number,inset:number):string?
 for _,b in ipairs(BLOCKS) do
  if x1>b.x0 and x0<b.x1 and y1>windowY(b.y0,height,inset) and y0<windowY(b.y1,height,inset) then return b.name end
 end
 return nil
end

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

local function boxCorners(lo:Vector3,hi:Vector3):{Vector3}
 local out:{Vector3}={}
 for _,x in ipairs({lo.X,hi.X}) do for _,y in ipairs({lo.Y,hi.Y}) do for _,z in ipairs({lo.Z,hi.Z}) do
  table.insert(out,V(x,y,z))
 end end end
 return out
end

-- Contorno de um rival com cabelo alto e cartas na mão, em relação ao centro da mesa. Proporções do avatar
-- medido no Studio: cabelo 2,4 studs acima do topo da cabeça e 1,5 atrás dela.
local function sampleOutline(rival:E.Duelist,halfDepth:number):{Vector3}
 local seat=V(0,.05,-halfDepth-rival.gap);local h=rival.height
 local boxes:{{Vector3}}={{V(-1.4,h-2.7,-1.1),V(1.4,h,1.4)},{V(-2.4,h-1,-2.6),V(2.4,h+2.43,1)},{V(-3.6,3.6,.4),V(-1.4,6.2,1.6)}}
 local out:{Vector3}={}
 for _,box in ipairs(boxes) do
  for _,p in ipairs(boxCorners(box[1],box[2])) do table.insert(out,seat+p) end
 end
 return out
end

local function mathCases():string
 local failures:{string}={}
 local total,closer,gain=0,0,0
 local rivals:{E.Duelist}={{height=6.6,width=6.8,gap=1.8},{height=5.2,width=4.4,gap=1.3}}
 local screens={Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1068,411),Vector2.new(1280,720),Vector2.new(1366,768),Vector2.new(1920,1080),
  Vector2.new(1024,768),Vector2.new(2340,1080),Vector2.new(2732,2048)}
 for _,viewport in ipairs(screens) do
  for _,inset in ipairs({58,36}) do
   local area=E.strategicArea(viewport,inset)
   local left,right,top,bottom=limits(area)
   local roof=windowY(E.hud.top,viewport.Y,inset)
   local actions=windowY(E.hud.bottom,viewport.Y,inset)
   for bands=1,4 do
    for index,rival in ipairs(rivals) do
     for _,hair in ipairs({false,true}) do
      total+=1
      local tag=string.format("%.0fx%.0f, barra %.0f, %d mundo(s), rival %d%s",viewport.X,viewport.Y,inset,bands,index,if hair then " com cabelo" else "")
      local half=bands*P.spacing*.5
      local outline=if hair then sampleOutline(rival,P.halfDepth) else nil
      local points=E.strategicPoints(Vector3.zero,half,P.halfDepth,rival,outline)
      local pose=E.strategic(Vector3.zero,half,P.halfDepth,rival,viewport,inset,outline)
      local x0,x1,y0,y1,near=extent(pose,points,viewport)
      local eps=1e-3
      if near<.1 then table.insert(failures,tag..": ponto atrás da câmera") end
      if x0<left-eps or x1>right+eps or y0<top-eps or y1>bottom+eps then
       table.insert(failures,string.format("%s: fora da área (x %.3f..%.3f, y %.3f..%.3f)",tag,x0,x1,y0,y1))
      end
      if y0<roof then table.insert(failures,tag..": rival acima da linha dos retratos") end
      if y1>actions then table.insert(failures,tag..": mesa sob a barra de ações") end
      for _,point in ipairs(points) do
       local x,y=project(pose,point,viewport)
       local block=blockUnder(x,x,y,y,viewport.Y,inset)
       if block then table.insert(failures,string.format("%s: ponto sob %s (%.3f, %.3f)",tag,block,x,y));break end
      end
      local vertical=math.abs(y0-top)<2e-3 and math.abs(y1-bottom)<2e-3
      local horizontal=math.abs(x0-left)<2e-3 and math.abs(x1-right)<2e-3
      if not vertical and not horizontal then
       table.insert(failures,string.format("%s: nenhuma direção justa (x %.3f..%.3f, y %.3f..%.3f)",tag,x0,x1,y0,y1))
      end
      -- Mesma área no ajuste centrado: a nova câmera nunca fica mais longe e, se só as laterais limitavam
      -- o ajuste centrado (folga em cima e embaixo), a pose é a mesma.
      local old=E.fit(points,E.strategyFront(half,viewport),viewport,42,area,FILL)
      local _,_,newDepth=project(pose,points[#points],viewport)
      local _,_,oldDepth=project(old,points[#points],viewport)
      if newDepth>oldDepth+1e-3 then
       table.insert(failures,string.format("%s: mais longe que o ajuste centrado (%.2f > %.2f)",tag,newDepth,oldDepth))
      elseif newDepth<oldDepth-1e-3 then
       closer+=1;gain=math.max(gain,oldDepth/newDepth-1)
      end
      -- Com a base justa, o ajuste centrado pode ter as laterais quase justas (folga abaixo de 2e-3) e mesmo
      -- assim ser limitado na vertical; aí o ajuste pelas duas bordas fica mais perto, como deve.
      local ox0,ox1,oy0,oy1=extent(old,points,viewport)
      local sides=math.abs(ox0-left)<2e-3 and math.abs(ox1-right)<2e-3
      local free=oy0-top>2e-3 and bottom-oy1>2e-3
      if sides and free and (old.Position-pose.Position).Magnitude>1e-2 then
       table.insert(failures,tag..": pose diferente do ajuste centrado limitado só pelas laterais")
      end
     end
    end
   end
  end
 end
 assert(#failures==0,table.concat(failures," | "))
 -- A comparação é com o ajuste centrado na mesma área nova, não com o código anterior.
 return string.format("Matemática: %d casos dentro da área, abaixo da linha dos retratos, fora dos blocos do HUD e acima da barra de ações; distância da câmera menor que a do ajuste centrado na mesma área em %d casos (até %.0f%%), nunca maior",
  total,closer,gain*100)
end

local function cornersOf(part:BasePart):{Vector3}
 local h=part.Size*.5;local out:{Vector3}={}
 for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
  table.insert(out,(part.CFrame:PointToWorldSpace(V(x*h.X,y*h.Y,z*h.Z))))
 end end end
 return out
end

local function shown(p:Instance):boolean
 return p:IsA("BasePart") and p.Transparency<.95 and p.LocalTransparencyModifier<.5 and p.Name~="HumanoidRootPart"
end

-- Topo, na tela (pixels), das peças que a câmera enquadra: corpo, cartas e acessórios da cabeça dentro da
-- folga A.HEADWEAR, pela mesma regra do Avatares.envelope. Também devolve o topo de todas as peças visíveis,
-- o nome da mais alta e as laterais (pixels) das peças enquadradas. O rival olha para +Z; as costas dele
-- ficam para -Z.
local function rivalTops(camera:Camera,model:Model):(number,number,string,number,number)
 local chin,crown,back,left,right=math.huge,-math.huge,math.huge,math.huge,-math.huge
 local head=model:FindFirstChild("Head")
 if head and head:IsA("BasePart") then
  for _,c in ipairs(cornersOf(head)) do
   chin=math.min(chin,c.Y);crown=math.max(crown,c.Y);back=math.min(back,c.Z);left=math.min(left,c.X);right=math.max(right,c.X)
  end
 end
 local slack=A.HEADWEAR+1e-3
 local framed,all,name,x0,x1=math.huge,math.huge,"",math.huge,-math.huge
 for _,p in ipairs(model:GetDescendants()) do
  if shown(p) then
   local part=p :: BasePart
   local worn=part:FindFirstAncestorOfClass("Accessory")~=nil
   local counts=not worn or part.Position.Y>chin
   for _,c in ipairs(cornersOf(part)) do
    local v=camera:WorldToViewportPoint(c)
    if v.Y<all then all=v.Y;name=part.Name end
    local inside=not worn or (c.Y<=crown+slack and c.Z>=back-slack and c.X>=left-slack and c.X<=right+slack)
    if counts and inside then framed=math.min(framed,v.Y);x0=math.min(x0,v.X);x1=math.max(x1,v.X) end
   end
  end
 end
 return framed,all,name,x0,x1
end

-- Base do rival na tela (pixels), para a altura dele.
local function rivalBottom(camera:Camera,model:Model):number
 local bottom=-math.huge
 for _,p in ipairs(model:GetDescendants()) do
  if shown(p) then
   for _,c in ipairs(cornersOf(p :: BasePart)) do bottom=math.max(bottom,camera:WorldToViewportPoint(c).Y) end
  end
 end
 return bottom
end

local function scenario(label:string,userIds:{number}?):{string}
 local camera=assert(workspace.CurrentCamera)
 local oldType=camera.CameraType
 local g=R.new(Config.make("Arena"))
 for actor=1,2 do
  local offer=g.players[actor].offered
  assert(R.selectWorlds(g,actor,g.rev,offer[1],offer[2],"Meteoro"))
 end
 local scene=Scene.open(g,1,function(_s:number,_i:number) end,userIds)
 local report:{string}={}
 local ok,err=pcall(function()
  local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal")) :: Model
  -- O avatar real carrega aos poucos; a câmera reajusta pelo contorno dele e depois assenta.
  local started=os.clock()
  while not mesa:FindFirstChild("Rival_Avatar") and os.clock()-started<10 do task.wait(.2) end
  task.wait(1.5)
  local found=mesa:FindFirstChild("Rival_Avatar") or mesa:FindFirstChild("Rival")
  assert(found and found:IsA("Model"),label..": rival ausente")
  local rival=found :: Model
  local size=camera.ViewportSize
  local inset=GuiService:GetGuiInset().Y
  local roof=inset+E.hud.top*(size.Y-inset)
  local actions=inset+E.hud.bottom*(size.Y-inset)
  local failures:{string}={}
  -- Topo mais alto do rival na tela ao longo do intervalo, quadro a quadro.
  local function highest(tag:string,seconds:number):number
   local top=math.huge;local finish=os.clock()+seconds
   repeat
    top=math.min(top,(rivalTops(camera,rival)))
    Run.RenderStepped:Wait()
   until os.clock()>=finish
   if top<roof then
    table.insert(failures,string.format("%s, %s: rival acima da linha dos retratos (topo %.0f px, linha em %.0f px)",label,tag,top,roof))
   end
   return top/size.Y
  end
  local rest=highest("em repouso",.3)
  local framed,all,name,rx0,rx1=rivalTops(camera,rival)
  local bottom=rivalBottom(camera,rival)
  local height=(bottom-all)/size.Y
  local rivalBlock=blockUnder(rx0/size.X,rx1/size.X,framed/size.Y,bottom/size.Y,size.Y,inset)
  if rivalBlock then table.insert(failures,string.format("%s: rival sob %s",label,rivalBlock)) end
  local x0,x1,y0,y1=math.huge,-math.huge,math.huge,-math.huge
  local padBlock:string?=nil
  for _,p in ipairs(mesa:GetDescendants()) do
   if p:IsA("BasePart") and p:GetAttribute("SlotArena")==true then
    local v=camera:WorldToViewportPoint(p.Position)
    x0=math.min(x0,v.X);x1=math.max(x1,v.X);y0=math.min(y0,v.Y);y1=math.max(y1,v.Y)
    padBlock=padBlock or blockUnder(v.X/size.X,v.X/size.X,v.Y/size.Y,v.Y/size.Y,size.Y,inset)
   end
  end
  if y1>actions then table.insert(failures,string.format("%s: posições sob a barra de ações (%.0f px > %.0f px)",label,y1,actions)) end
  if x0<size.X*.06 or x1>size.X*.94 then table.insert(failures,label..": posições fora das laterais") end
  if padBlock then table.insert(failures,string.format("%s: posição sob %s",label,tostring(padBlock))) end
  -- Seat 1 vence: o rival perde e recua. Depois o rival vence e gesticula.
  scene.ending(1);local defeat=highest("na derrota",1.2)
  scene.ending(2);local victory=highest("na vitória",1.2)
  scene.ending(0)
  scene.frame(1);task.wait(1.5)
  local focused=highest("com foco na primeira faixa",.3)
  table.insert(report,string.format("%s (%s), janela %.0fx%.0f, barra %.0f px: topo do rival em y %.3f em repouso, %.3f na derrota, %.3f na vitória e %.3f com foco (linha dos retratos em %.3f); rival com %.3f da altura da janela, x %.3f..%.3f; posições x %.3f..%.3f, y %.3f..%.3f (barra de ações em %.3f)",
   label,if rival.Name=="Rival_Avatar" then "avatar carregado" else "boneco provisório",size.X,size.Y,inset,rest,defeat,victory,focused,roof/size.Y,height,rx0/size.X,rx1/size.X,x0/size.X,x1/size.X,y0/size.Y,y1/size.Y,actions/size.Y))
  if all<roof then
   table.insert(report,string.format("  Fora do contorno (acessório do corpo ou além da folga): %s chega a y %.3f, acima da linha dos retratos",name,all/size.Y))
  end
  assert(#failures==0,table.concat(failures," | "))
 end)
 scene.close()
 assert(camera.CameraType==oldType and not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Mesa não foi descartada")
 assert(ok,tostring(err))
 return report
end

function M.run():{string}
 assert(Run:IsClient(),"Use a barra de comandos do cliente durante o Play")
 assert(not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Feche a mesa antes de iniciar o teste")
 local report={mathCases()}
 for _,line in ipairs(scenario("Rival bot",nil)) do table.insert(report,line) end
 local uid=(Players.LocalPlayer :: Player).UserId
 if uid>0 then
  for _,line in ipairs(scenario("Avatar do jogador como rival",{uid,uid})) do table.insert(report,line) end
 else
  table.insert(report,"Avatar do jogador como rival: não testado (UserId de teste, sem avatar real)")
 end
 return report
end

return M
