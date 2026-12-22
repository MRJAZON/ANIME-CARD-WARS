"""Aciona os controles do módulo real. Somente os serviços, sinais e o layout são simulados."""
from bancada import run_luau,init,env,adapt
from fixture_r6 import script
import subprocess
shim=env+'''
local UDim,Vector2=rb.UDim,rb.Vector2
local function signal()
 local self={listeners={}}
 self.Connect=function(s,f)
  s.listeners[f]=true
  return {Disconnect=function() s.listeners[f]=nil end}
 end
 self.fire=function(s,...)
  local list=table.clone(s.listeners)
  for f in list do if s.listeners[f] then f(...) end end
 end
 return self
end
local render=signal()
local input={InputBegan=signal(),InputChanged=signal(),InputEnded=signal(),TouchEnabled=false}
local pg=Instance.new("PlayerGui")
local hud=Instance.new("ScreenGui");hud.Enabled=true;hud.Name="AnimeCarssHUD";hud.Parent=pg
local cam=Instance.new("Camera");cam.CFrame=CFrame.new(0,7,12);cam.FieldOfView=75
local pressed={}
local scene=Instance.new("Folder")
local destroy=signal()
local playing=true
game.GetService=function(_,k)
 if k=="RunService" then return {IsStudio=function() return playing end,IsClient=function() return true end,RenderStepped=render}
 elseif k=="Players" then return {LocalPlayer={WaitForChild=function() return pg end}}
 elseif k=="UserInputService" then return input end
 return workspace
end
'''
def replace(n,s):
 s=adapt(n,s)
 if n=='CharacterPreviewStudio':
  s=s.replace('b.Activated:Connect(function() fn() end)','pressed[name]=fn')
  s=s.replace('workspace.CurrentCamera','cam').replace('workspace:FindFirstChild','scene:FindFirstChild').replace('scene.Parent=workspace','scene.Parent=workspace')
  s=s.replace('gui.Destroying:Connect(clean)','destroy:Connect(clean)').replace('if running then running:Destroy()','if running then local gui=running;destroy:fire();gui:Destroy()')
  s=s.replace('camera.ViewportSize','Vector2.new(1366,768)').replace('warn("[ACW] Estúdio interrompido",err)','error(err)')
  s=s.replace('Anime.preload();selectForm(1)','selectForm(1)')
  s=s.replace('return controller\n','''controller.test={press=pressed,render=render,hud=hud,camera=cam,world=workspace,input=input,disable=function() playing=false end}
return controller
''')
 if n=='TropasAnime':
  fixture=script[script.index('local serde='):script.index('local N=require')]+'''
for _,part in parts do model[part.nome]:SetAttribute("AnimeJoint",part.junta) end
model:SetAttribute("AnimeYawDegrees",0)
'''
  s=s.replace('local function source(',fixture+'local function source(').replace(' local assets=RS:', ' if d.key=="NarutoSage" then return model,"Ensaio com caixas do GLB" end\n local assets=RS:')
 if n=='Retrato3D':
  s=s.replace('parent.Destroying:Connect(function() callbacks[parent]=nil;table.clear(copies) end)','').replace('vp.AbsoluteSize','Vector2.new(320,270)')
 return s
test=r'''
local lab=require("./CharacterPreviewStudio")
local t=lab.test
local home=t.camera.CFrame
lab.open()
assert(not t.hud.Enabled)
local function advance(n)
 for i=1,n do t.render:fire(.11) end
end
local function press(n) assert(t.press[n],n)() end
local forms=require("./Elenco")
local count=0
for i,f in forms do
 press(string.format("%02d   %s · %s",i,f.family,f.form))
 advance(1)
 if f.atk>0 then press("Ataque");advance(51) end
 if f.heal then press("Cura");advance(34) end
 if f.key=="GaaraBeast" then press("Transformar");advance(47);assert(t.world:FindFirstChild("FormaShukaku",true)) end
 if f.key=="NarutoBaryon" then press("Especial");advance(49) end
 for _,n in {"Dano","Dano crítico","Banir","Restaurar","Derrota","Selecionar"} do
  press(n);advance(7)
 end
 count+=1
end
for _,n in {"Frente","Lado","Costas","Livre","2º alvo","Pausar","Pausar","1×","2×","¼×","½×","Efeitos","Contorno","Reiniciar","Cine","Repetir","Aproximar","Afastar","Girar peça","Girar vista"} do press(n);advance(3) end
press("Fechar")
assert(t.hud.Enabled and t.camera.CFrame==home and t.camera.FieldOfView==75)
assert(not next(t.render.listeners) and not next(t.input.InputChanged.listeners) and not t.world:FindFirstChild("ACW · Estúdio local"))
t.disable();assert(not pcall(lab.open))
print("Controles com serviços de teste",count,"formas, troca, limpeza de cena, câmera, HUD, bloqueio fora de Studio")
'''
try:print(run_luau(init+test,'lune',shim,replace,capture=True))
except subprocess.CalledProcessError as e:print(e.stderr[:850]);raise
