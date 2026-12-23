"""Executa o instalador v143.2 no Lune com limite de Source do Studio simulado."""
from pathlib import Path
import json, subprocess, tempfile
R=Path(__file__).resolve().parents[2]
BASE=R.parent/'v143-recovered'
q=lambda p:json.dumps(str(p))
installer=(R/'INSTALAR-V143.2.txt').read_text()
assert 'Fonte divergente v143.1' in installer
setup=f'''
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function open(path) return rb.deserializeModel(fs.readFile(path))[1] end
local sp=Instance.new("Folder");sp.Name="StarterPlayerScripts"
local sc=Instance.new("Folder");sc.Name="ServerScriptService"
local oldClient=open({q(BASE/'AnimeCarss-Arena3D-v143.rbxmx')});oldClient.Parent=sp
local oldServer=open({q(BASE/'AnimeCarss-Servidor-v143.rbxmx')});oldServer.Parent=sc
local expectedClient=open({q(R/'Fontes'/'AnimeCarss-Arena3D-v143.rbxmx')})
local expectedServer=open({q(R/'Fontes'/'AnimeCarss-Servidor-v143.rbxmx')})
local rs=Instance.new("Folder")
local patch=open({q(R/'AnimeCarss-Patch-v143.2.rbxmx')});patch.Parent=rs
local game={{StarterPlayer={{FindFirstChild=function(_,n) if n==sp.Name then return sp end end}},GetService=function(_,n)
 if n=="RunService" then return {{IsRunning=function() return false end}} end
 if n=="ServerScriptService" then return sc end
 if n=="ReplicatedStorage" then return rs end
 if n=="ChangeHistoryService" then return {{SetWaypoint=function() end}} end
 error(n)
end}}
local function compare(a,b)
 assert(#a:GetChildren()==#b:GetChildren())
 for _,want in b:GetChildren() do assert(a[want.Name].Source==want.Source,want.Name) end
end
local before={{}};for _,p in oldClient:GetChildren() do before[p.Name]=p.Source end
local function install()
'''
test=setup+installer+'''
end
local bad=oldClient.ModelosDark143
local original=bad.Source
bad.Source=original.."\n-- modificação incompatível"
local ok,err=pcall(install)
assert(not ok and tostring(err):find("Fonte divergente"))
bad.Source=original
for _,p in oldClient:GetChildren() do assert(p.Source==before[p.Name],p.Name) end
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
for _,p in oldClient:GetChildren() do p.Source=before[p.Name] end
local function short()
STAGED_CODE
end
short();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
short();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
for _,m in oldClient:GetChildren() do assert(#m.Source<200000,m.Name) end
print("Preflight, rollback sem alteração, limite Source, 10 módulos exatos, idempotência e servidor intacto.")
'''
# Python literal above needs a literal slash in Luau.
test=test.replace("STAGED_CODE",(R/'APLICAR-V143.2-CURTO.txt').read_text())
test=test.replace('.."\n-- modificação incompatível"', '.."\\n-- modificação incompatível"')
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'test.luau';p.write_text(test);subprocess.run(['lune','run',str(p)],check=True)
