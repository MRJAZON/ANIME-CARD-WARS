"""Run actual command-bar script in Lune using Roblox model serialization and service shims."""
import json, subprocess, sys, tempfile
from pathlib import Path
root=Path(__file__).resolve().parents[1]
base=Path(sys.argv[1]).resolve(); out=Path(sys.argv[2]).resolve()
manifest=json.loads((out/'MANIFESTO-v139.json').read_text())
oldclient=next(base.glob('AnimeCarss-Arena3D-v138.rbxmx'))
stagefile=out/'AnimeCarss-Atualizacao-v139.rbxmx'
installer=(out/'APLICAR_v139.txt').read_text()
prefix=f'''local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function folder(name,parent)
 local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local starter=folder("StarterPlayer")
local sp=folder("StarterPlayerScripts",starter)
local root=rb.deserializeModel(fs.readFile({json.dumps(str(oldclient))}))[1];root.Parent=sp
local stage=rb.deserializeModel(fs.readFile({json.dumps(str(stagefile))}))[1];stage.Parent=root
local storage=folder("ServerStorage")
local workspace=folder("Workspace")
local rs=folder("ReplicatedStorage")
local services={{RunService={{IsRunning=function() return false end}},ServerStorage=storage,ReplicatedStorage=rs,ChangeHistoryService={{SetWaypoint=function() end}}}}
local game={{StarterPlayer=starter,GetService=function(_,n) return assert(services[n],n) end}}
local function apply()
{installer}
end
local manifest={{ {','.join('{name='+json.dumps(m['name'])+',existing='+('true' if m['old'] is not None else 'false')+'}' for m in manifest)} }}
local before={{}}
for _,v in root:GetChildren() do if v:IsA("LuaSourceContainer") then before[v.Name]=v.Source end end
local mismatch
for _,v in manifest do if v.existing then mismatch=root:FindFirstChild(v.name);break end end
assert(mismatch);local saved=mismatch.Source;mismatch.Source=saved.."\\n-- edição local"
assert(not pcall(apply),"deveria recusar fonte divergente")
assert(stage.Parent==root)
for k,s in before do if k~=mismatch.Name then assert(root[k].Source==s,k) end end
for _,v in manifest do if not v.existing then assert(root:FindFirstChild(v.name)==nil) end end
mismatch.Source=saved
apply()
assert(stage.Parent==storage)
for _,v in manifest do assert(root[v.name].Source==stage[v.name].Source,v.name) end
for k,s in before do
 local changed=false
 for _,v in manifest do if k==v.name then changed=true end end
 if not changed then assert(root[k].Source==s,k) end
end
apply()
print("Preflight, preservação das fontes, instalação e idempotência verificados")
'''
with tempfile.TemporaryDirectory() as td:
 p=Path(td)/'installer.luau';p.write_text(prefix)
 subprocess.run(['lune','run',str(p)],check=True,cwd=root)
