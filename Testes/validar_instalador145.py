"""Executa o instalador v145 no Lune com limite de Source do Studio simulado."""
from pathlib import Path
import argparse, json, subprocess, tempfile
R=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--base',type=Path,required=True,help='Diretório com XML de cliente e servidor da v144 entregue')
parser.add_argument('--lune',default='lune')
args=parser.parse_args();BASE=args.base.resolve()
def base_xml(kind):
 for version in ('v144','v143'):
  p=BASE/f'AnimeCarss-{kind}-{version}.rbxmx'
  if p.is_file():return p
 raise FileNotFoundError(f'XML {kind} da v144 em {BASE}')
q=lambda p:json.dumps(str(p))
installer=(R/'Patches'/'INSTALAR-BALANCEAMENTO-V145.txt').read_text()
assert 'Fonte divergente v144' in installer
setup=f'''
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function open(path) return rb.deserializeModel(fs.readFile(path))[1] end
local sp=Instance.new("Folder");sp.Name="StarterPlayerScripts"
local sc=Instance.new("Folder");sc.Name="ServerScriptService"
local oldClient=open({q(base_xml('Arena3D'))});oldClient.Parent=sp
local oldServer=open({q(base_xml('Servidor'))});oldServer.Parent=sc
local expectedClient=open({q(R/'AnimeCarss-Arena3D-v145.rbxmx')})
local expectedServer=open({q(R/'AnimeCarss-Servidor-v145.rbxmx')})
local rs=Instance.new("Folder")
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
local bad=oldClient.CardCatalog
local original=bad.Source
bad.Source=original.."\n-- modificação incompatível"
local ok,err=pcall(install)
assert(not ok and tostring(err):find("Fonte divergente"))
bad.Source=original
for _,p in oldClient:GetChildren() do assert(p.Source==before[p.Name],p.Name) end
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
install();compare(oldClient,expectedClient);compare(oldServer,expectedServer)
-- Verify unrelated changes by Codex remain byte-identical, and reruns don't change them.
local art=oldClient.Mesa3D
art.Source=art.Source.."\\n-- arena edit from Codex"
local preserved=art.Source
install();assert(art.Source==preserved)
for _,m in oldClient:GetChildren() do assert(#m.Source<200000,m.Name) end
print("Preflight, preservacao da arena, fontes exatas, limite Source e idempotencia.")
'''
test=test.replace('.."\n-- modificação incompatível"', '.."\\n-- modificação incompatível"')
with tempfile.TemporaryDirectory() as d:
 p=Path(d)/'test.luau';p.write_text(test);subprocess.run([args.lune,'run',str(p)],check=True)
