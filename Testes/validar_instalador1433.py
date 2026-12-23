"""Executa os dois instaladores com fontes reais v143.2 e importação simulada Lune."""
from pathlib import Path
import json,subprocess,tempfile
R=Path(__file__).resolve().parents[2];B=R.parent/'v1432'/'Fontes'
q=lambda p:json.dumps(str(p))
meta=json.loads((R/'Fontes'/'Originais3D'/'Cabelos143'/'manifesto.json').read_text())
entries=[(f'ACW1433_Hair_{k}',r['layout']) for k,r in meta.items() if r['importar']]
entries += [('ACW1433_Origin',[0,0,10]),('ACW1433_Front',[0,0,12]),('ACW1433_Up',[0,2,10]),('ACW1433_Right',[2,0,10])]
fixture='{'+','.join('{'+q(n)+',rb.Vector3.new('+','.join(map(str,p))+')}' for n,p in entries)+'}'
setup=f'''
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function open(path) return rb.deserializeModel(fs.readFile(path))[1] end
local sp=Instance.new("Folder");sp.Name="StarterPlayerScripts"
local sc=Instance.new("Folder");sc.Name="ServerScriptService"
local rs=Instance.new("Folder");local world=Instance.new("Folder")
local oldClient=open({q(B/'AnimeCarss-Arena3D-v143.rbxmx')});oldClient.Parent=sp
local oldServer=open({q(B/'AnimeCarss-Servidor-v143.rbxmx')});oldServer.Parent=sc
local expectedClient=open({q(R/'Fontes'/'AnimeCarss-Arena3D-v143.rbxmx')})
local expectedServer=open({q(R/'Fontes'/'AnimeCarss-Servidor-v143.rbxmx')})
local patch=open({q(R/'AnimeCarss-Patch-v143.3.rbxmx')});patch.Parent=rs
local game={{StarterPlayer={{FindFirstChild=function(_,n) if n==sp.Name then return sp end end}},GetService=function(_,n)
 if n=="RunService" then return {{IsRunning=function() return false end}} end
 if n=="ServerScriptService" then return sc end
 if n=="ReplicatedStorage" then return rs end
 if n=="Workspace" then return world end
 if n=="ChangeHistoryService" then return {{SetWaypoint=function() end}} end
 error(n)
end}}
local function compare(a,b)
 assert(#a:GetChildren()==#b:GetChildren())
 for _,want in b:GetChildren() do assert(a[want.Name].Source==want.Source,want.Name) end
end
local before={{}};for _,p in oldClient:GetChildren() do before[p.Name]=p.Source end
local function unchanged()
 for _,p in oldClient:GetChildren() do assert(p.Source==before[p.Name],p.Name) end
end
local function install()
'''
code=setup+(R/'INSTALAR-V143.3.txt').read_text()+'''
end
local function short()
'''+(R/'APLICAR-V143.3-CURTO.txt').read_text()+'''
end
-- Reproduz a situação confirmada pelo print: pacote antigo, nenhuma malha nova.
local old=Instance.new("Folder");old.Name="AnimeCarss-Cabelos-v143";old.Parent=rs
local ok,err=pcall(install);assert(not ok and tostring(err):find("Faltam:"),tostring(err));unchanged()
local ok2,err2=pcall(short);assert(not ok2 and tostring(err2):find("Faltam:"),tostring(err2));unchanged()
print("Importação ausente: ambos os instaladores abortam antes de modificar as fontes.")
-- Importador deixa o grupo no Workspace com nomes sufixados.
local group=Instance.new("Model");group.Name="Import sem renomear";group.Parent=world
for _,spec in ipairs('''+fixture+''') do
 local m=Instance.new("MeshPart");m.Name=spec[1].."_Mesh";m.CFrame=rb.CFrame.new(spec[2]);m.TextureID="rbxassetid://12345";m.Parent=group
end
-- Hash divergente deve abortar ANTES de mover o grupo.
local p=oldClient.Cabelos;local original=p.Source;p.Source=original.." -- divergente"
local ok3,err3=pcall(install);assert(not ok3 and tostring(err3):find("Fonte divergente"));p.Source=original;unchanged()
assert(#group:GetChildren()==13 and not rs:FindFirstChild("AnimeCarssCabelosV1433"))
local without=group:FindFirstChild("ACW1433_Hair_SasukeShippuden_Mesh");without.TextureID=""
local noTex,texErr=pcall(install);assert(not noTex and tostring(texErr):find("8/9 texturas"));unchanged();assert(#group:GetChildren()==13)
without.TextureID="rbxassetid://12345"
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
assert(#group:GetChildren()==0)
local active=assert(rs:FindFirstChild("AnimeCarssCabelosV1433"));assert(#active:GetChildren()==13)
for _,m in active:GetChildren() do assert(m.Anchored and not m.CanCollide and not m.CanQuery and m:IsA("MeshPart")) end
assert(old.Parent==rs)
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
for _,p in oldClient:GetChildren() do p.Source=before[p.Name] end
short();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
short();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
for _,m in oldClient:GetChildren() do assert(#m.Source<200000,m.Name) end
print("Instaladores direto/curto: 9 cabelos, 4 referências, organização automática, fontes idênticas e servidor intacto.")
'''
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'test.luau';p.write_text(code);subprocess.run(['lune','run',str(p)],check=True)
