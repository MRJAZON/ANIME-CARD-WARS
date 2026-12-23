"""Run real v143 Command Bar installer against serialized v142 client/server in Lune."""
import argparse,json,subprocess,tempfile
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('--base',type=Path,required=True)
p.add_argument('--installer',type=Path,required=True)
p.add_argument('--stage',type=Path)
args=p.parse_args();base=args.base.resolve();root=Path(__file__).resolve().parents[1]
def find_pair(folder):
    spec=json.loads((folder/'IMPORTS.json').read_text())
    return [folder/next(k for k in spec if mode in k) for mode in ('Servidor','Arena3D')]
old_server,old_client=find_pair(base);new_server,new_client=find_pair(root)
stage=f'local patch=unfold({json.dumps(str(args.stage.resolve()))});patch.Parent=rs' if args.stage else ''
s=f'''
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function unfold(path) return rb.deserializeModel(fs.readFile(path))[1] end
local sp=Instance.new("Folder");sp.Name="StarterPlayerScripts"
local sc=Instance.new("Folder");sc.Name="ServerScriptService"
local client=unfold({json.dumps(str(old_client))});client.Parent=sp
local server=unfold({json.dumps(str(old_server))});server.Parent=sc
local desiredClient=unfold({json.dumps(str(new_client))})
local desiredServer=unfold({json.dumps(str(new_server))})
local rs=Instance.new("Folder")
{stage}
local history={{SetWaypoint=function() end}}
local services={{ReplicatedStorage=rs,ServerScriptService=sc,RunService={{IsRunning=function() return false end}},ChangeHistoryService=history}}
local game={{StarterPlayer={{FindFirstChild=function(_,name) if name==sp.Name then return sp end end}},GetService=function(_,name) return assert(services[name],name) end}}
local function install()
{args.installer.read_text()}
end
local bs=server.Config.Source
local bc=client.Config.Source
local before=client.Mesa3D.Source
client.Mesa3D.Source=before.."\\n-- edição local"
assert(not pcall(install))
assert(server.Config.Source==bs and client.Config.Source==bc and not client:FindFirstChild("ModelosWest143"))
client.Mesa3D.Source=before
install()
for _,pair in {{{{client,desiredClient}},{{server,desiredServer}}}} do
 local live,expected=pair[1],pair[2]
 assert(#live:GetChildren()==#expected:GetChildren())
 for _,module in expected:GetChildren() do
  assert(live[module.Name].Source==module.Source,module.Name)
 end
end
install()
print("Preflight em ambos destinos, recusa edição local sem alterações parciais, igualdade de todos os módulos e idempotência.")
'''
with tempfile.TemporaryDirectory() as td:
    run=Path(td)/'run.luau';run.write_text(s)
    subprocess.run(['lune','run',str(run)],check=True,cwd=root)
