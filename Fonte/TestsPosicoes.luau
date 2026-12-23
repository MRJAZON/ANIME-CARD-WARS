--!strict
-- Teste de integração no CLIENTE real do Studio, sem usar o servidor de uma partida ativa.
local R=require(script.Parent.Regras)
local T=require(script.Parent.Types)
local Config=require(script.Parent.Config)
local Scene=require(script.Parent.Mesa3D)
local C=require(script.Parent.CardCatalog).cards
local Run=game:GetService("RunService")
local function run():{string}
 assert(Run:IsClient() and not workspace:FindFirstChild("AnimeCarss_MesaLocal"),"Feche a arena; execute no cliente")
 local cam=assert(workspace.CurrentCamera)
 local count=0
 for world=1,8,2 do
  local g=R.new(Config.make("Arena"))
  for actor=1,2 do assert(R.selectWorlds(g,actor,g.rev,world,world+1,"Meteoro")) end
  local s=Scene.open(g,1,function(_actor:number,_lane:number) end)
  local ok,err=pcall(function()
   for owner=1,2 do
    g.turn=owner;local p=g.players[owner];p.mana=20;p.entries=0;s.sync(owner);task.wait(1.2)
    for index=1,2 do
     local id="Akari@"..p.worlds[index]..":1";assert(C[id]);p.hand={id}
     for _,n in ipairs({0,1,2,5,6}) do
      table.clear(p.field)
      for i=1,n do local lane=(index-1)*6+i;p.field[lane]={id=id,owner=owner,lane=lane,pv=C[id].pv,born=g.round,acted=0,farmed=0} :: T.Unit end
      s.sync(owner);s.highlight(1,0,0);task.wait(.08)
      local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal"));local w=assert(mesa:FindFirstChild("Mundo "..index))
      local slots,valid=0,0
      for _,o in ipairs(w:GetDescendants()) do
       if o:IsA("BasePart") and o:GetAttribute("SlotArena")==true and o:GetAttribute("Lado")==1 then
        slots+=1
        local mark=assert(o:FindFirstChild("Indicador da posição"));local outer=assert(mark:FindFirstChild("Contorno"))
        local lane=o:GetAttribute("Coluna") :: number
        if outer:GetAttribute("Disponivel")==true then
         valid+=1;assert(not p.field[lane]);assert(R.check(g,owner,{kind="summon",card=1,lane=lane})==nil)
         local ring=outer:FindFirstChildWhichIsA("SurfaceGui")
         assert(ring and ring.Enabled and ring.AlwaysOnTop,"Aro de invocação não está na camada visível")
         local q,visible=cam:WorldToViewportPoint(o.Position+Vector3.new(0,.223,0));assert(visible and q.Y<cam.ViewportSize.Y*.73,"Slot fora da área útil")
         local hit=s.hitAt(Vector2.new(q.X,q.Y));assert(hit==o,"Clique em slot diferente")
        end
       end
      end
      assert(slots==6 and valid==6-n,"Contagem incorreta de slots")
      -- Nenhum indicador de invocação no segundo mundo, incompatível com a carta atual.
      local other=assert(mesa:FindFirstChild("Mundo "..(3-index)))
      for _,o in ipairs(other:GetDescendants()) do assert(o:GetAttribute("Disponivel")~=true,"Mundo incompatível") end
      count+=1
     end
     -- Regressão v140: clique na miniatura (não no aro), inclusive
     -- dianteira e traseira. Força CanQuery=false para simular acabamento
     -- importado; a geometria visível continua selecionável.
     for depthSlot=1,6 do
      table.clear(p.field)
      local lane=(index-1)*6+depthSlot
      p.field[lane]={id=id,owner=owner,lane=lane,pv=C[id].pv,born=g.round,acted=0,farmed=0} :: T.Unit
      s.sync(owner);s.highlight(0,0,0);task.wait(.95)
      local mesa=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal"))
      local figure:Model?=nil;local pad:BasePart?=nil
      for _,o in ipairs(mesa:GetDescendants()) do
       if o:IsA("Model") and o:GetAttribute("Dono")==owner and o:GetAttribute("Coluna")==lane then figure=o end
       if o:IsA("BasePart") and o:GetAttribute("SlotArena")==true and o:GetAttribute("Lado")==1 and o:GetAttribute("Coluna")==lane then pad=o end
      end
      assert(figure and pad,"Tropa ou casa ausente")
      local head:BasePart?=nil;local changed:{BasePart}={}
      for _,o in ipairs(figure:GetDescendants()) do
       if o:IsA("BasePart") and o.Transparency<.95 and not o:GetAttribute("Auxiliar") then
        if o:GetAttribute("AnimeJoint")=="Head" or o.Name=="Cabeça" or o.Name=="Head" then head=o end
        if o.CanQuery then table.insert(changed,o);o.CanQuery=false end
       end
      end
      assert(head,"Cabeça visível ausente")
      local screen,shown=cam:WorldToViewportPoint(head.Position)
      assert(shown and s.hitAt(Vector2.new(screen.X,screen.Y))==pad,"Tropa sem CanQuery não abriu a casa da ficha")
      for _,o in ipairs(changed) do o.CanQuery=true end
      count+=1
     end
    end
    table.clear(p.field)
   end
   g.turn=1
   while g.round<9 do
    assert(R.apply(g,g.turn,g.rev,{kind="endTurn"}))
    if g.choosing~=0 then
     for actor=1,2 do assert(R.selectWorlds(g,actor,g.rev,g.players[actor].offered[1],nil,"Meteoro")) end
     s.sync(1);task.wait(1.3)
     local p=g.players[1];local index=#p.worlds;p.mana=20;p.entries=0
     p.hand={"Akari@"..p.worlds[index]..":1"};s.highlight(1,0,0)
     local w=assert(assert(workspace:FindFirstChild("AnimeCarss_MesaLocal")):FindFirstChild("Mundo "..index))
     local n=0
     for _,o in ipairs(w:GetDescendants()) do if o:GetAttribute("Disponivel")==true then n+=1 end end
     assert(n==6,"Expansão não criou seis marcadores")
     count+=1
    end
   end
  end)
  s.close();assert(ok,tostring(err))
 end
 return {"Cenários de ocupação, oito biomas, dois lados e clique real: "..count}
end
-- Teste visual do guia pelo método Scene.highlight (Studio cliente).
-- Não faz solicitações RPC nem modifica a partida real.
local function guia():{string}
 assert(Run:IsClient() and not workspace:FindFirstChild("AnimeCarss_MesaLocal"))
 local Scenario=require(script.Parent.CenarioLocal)
 local H=require(script.Parent.Habilidades)
 local g=R.new(Config.make("Arena"));Scenario.prepare(g)
 local st=Scene.open(g,1,function(_owner:number,_lane:number) end)
 local ok,err=pcall(function()
  task.wait(1.1)
  local root=assert(workspace:FindFirstChild("AnimeCarss_MesaLocal"))
  local guide=assert(root:FindFirstChild("Guia de combate"))
  local function counts():(number,number)
   local beams,bills=0,0
   for _,o in ipairs(guide:GetDescendants()) do
    if o:IsA("Beam") then beams+=1 elseif o:IsA("BillboardGui") then bills+=1 end
    assert(not o:IsA("BasePart"),"Guia tem objeto consultável")
   end
   return beams,bills
  end
  st.highlight(0,4,0,"attack",{})
  local beams,bills=counts();assert(beams==3 and bills==1,"Um alvo deve mostrar uma prévia")
  local sources,valid=0,0
  for _,o in ipairs(root:GetDescendants()) do
   if o:GetAttribute("Origem")==true then sources+=1 end
   if o:GetAttribute("Disponivel")==true then valid+=1 end
  end
  assert(sources==1 and valid==1)
  st.highlight(0,0,0)
  beams,bills=counts();assert(beams==0 and bills==0)
  -- Todas as três casas vazias da faixa representam um mesmo ataque direto.
  for i=4,6 do g.players[2].field[i]=nil end
  st.sync(1);st.highlight(0,4,0,"attack",{})
  beams,bills=counts();assert(beams==3 and bills==1,"A faixa vazia deve mostrar só uma rota direta")
  st.highlight(0,0,0)
  g.players[1].field[7].id=H.shukaku
  st.sync(1)
  local choices,need=R.options(g,1,7,"attack");assert(need==2)
  st.highlight(0,7,0,"attack",{choices[1],choices[2]})
  beams,bills=counts();assert(beams==6 and bills==2)
  -- Simula revisão remota durante a escolha e observa a limpeza no RenderStepped.
  g.rev+=1;task.wait(.15)
  assert(#guide:GetChildren()==0)
  for _,o in ipairs(root:GetDescendants()) do assert(o:GetAttribute("Origem")~=true and o:GetAttribute("Disponivel")~=true,"Guia antigo após revisão") end
 end)
 st.close();assert(ok,tostring(err))
 return {"Guia de ação: alvo único, direto sem duplicatas, dois alvos, cancelamento e revisão."}
end
return {run=run,guia=guia}
