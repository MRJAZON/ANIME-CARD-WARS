"""Gera patch RBXMX inerte e instalador curto com pré-validação equivalente ao TXT completo."""
import argparse,json,xml.etree.ElementTree as ET
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
root=Path(__file__).resolve().parents[1];out=a.out.resolve();old=a.base.resolve()
before=json.loads((old/'IMPORTS.json').read_text());now=json.loads((root/'IMPORTS.json').read_text())
def role(n):return 'server' if 'Servidor' in n else 'client'
def h(s):
 if s is None:return 'nil'
 x=0
 for b in s.encode():x=(x*31+b)%4294967296
 return str(x)
doc=ET.Element('roblox',version='4')
def item(parent,cls,name,ref,src=None):
 i=ET.SubElement(parent,'Item',{'class':cls,'referent':ref});props=ET.SubElement(i,'Properties')
 ET.SubElement(props,'string',name='Name').text=name
 if src is not None:ET.SubElement(props,'ProtectedString',name='Source').text=src
 return i
folder=item(doc,'Folder','ACW_PatchV144','RBXRoot');manifest=[]
for file,pack in now.items():
 scope=role(file);prior=next(v for k,v in before.items() if role(k)==scope)
 scripts={x['name']:x for x in prior['scripts']}
 container=item(folder,'Folder',scope,'RBX'+scope)
 for e in pack['scripts']:
  n=e['name'];source=(root/'Fonte'/e['source']).read_text()
  prev=(old/'Fonte'/scripts[n]['source']).read_text() if n in scripts else None
  if prev==source:continue
  assert len(source.encode("utf8"))<200000,(n,"Studio limita Source a menos de 200000 bytes")
  item(container,'ModuleScript',n,'RBX'+scope+n,source)
  manifest.append('{scope="%s",name="%s",cls="%s",before=%s,after=%s}'%(scope,n,e['class'],h(prev),h(source)))
ET.indent(doc,space='  ');ET.ElementTree(doc).write(out/'AnimeCarss-Patch-v144.rbxmx',encoding='utf-8')
script='''-- ACW v144: instalador curto da pasta ACW_PatchV144.
assert(not game:GetService("RunService"):IsRunning(),"Pare o Play antes de executar.")
local rs=game:GetService("ReplicatedStorage")
local patch=assert(rs:FindFirstChild("ACW_PatchV144"),"Insira AnimeCarss-Patch-v144.rbxmx em ReplicatedStorage.")
local sp=game.StarterPlayer:FindFirstChild("StarterPlayerScripts")
local client=sp and sp:FindFirstChild("AnimeCarssArenaV111")
local server=game:GetService("ServerScriptService"):FindFirstChild("AnimeCarssServidorV111")
assert(client and server,"Pastas ativas ausentes. Nada alterado.")
local roots={client=client,server=server}
local manifest={
'''+',\n'.join(manifest)+'''
}
local function source(m) return m.Source:gsub("\\r\\n","\\n") end
local function hash(s)
 local n=0;for i=1,#s do n=(n*31+string.byte(s,i))%4294967296 end;return n
end
local list={}
for _,e in ipairs(manifest) do
 local group=assert(patch:FindFirstChild(e.scope))
 local data=assert(group:FindFirstChild(e.name),"Patch incompleto "..e.name)
 assert(data:IsA("ModuleScript") and #source(data)<200000 and hash(source(data))==e.after,"Patch divergente "..e.name)
 local root=roots[e.scope];local live=root:FindFirstChild(e.name)
 if live then
  assert(live:IsA(e.cls),"Classe divergente "..e.name)
  local h=hash(source(live));if h==e.after then continue end
  assert(e.before and h==e.before,"Fonte divergente v143.3: "..e.name..". Nada alterado.")
 else assert(e.before==nil and e.cls=="ModuleScript","Fonte ausente "..e.name) end
 table.insert(list,{live=live,root=root,e=e,text=source(data),old=if live then live.Source else nil})
end
local undone={}
local history=game:GetService("ChangeHistoryService")
pcall(function() history:SetWaypoint("Antes v144") end)
local ok,err=pcall(function()
 for _,x in ipairs(list) do
  if x.live then table.insert(undone,{m=x.live,old=x.old});x.live.Source=x.text
  else
   local m=Instance.new("ModuleScript");table.insert(undone,{m=m});m.Name=x.e.name;m.Source=x.text;m.Parent=x.root;x.live=m
  end
  assert(hash(source(x.live))==x.e.after,x.e.name)
 end
end)
if not ok then
 for i=#undone,1,-1 do local x=undone[i];pcall(function() if x.old then x.m.Source=x.old else x.m:Destroy() end end) end
 error("Instalação interrompida: "..tostring(err))
end
pcall(function() history:SetWaypoint("Depois v144") end)
print("[ACW V144] Instalada! "..#list.." módulos atualizados. Pode apagar ReplicatedStorage/ACW_PatchV144.")
'''
(out/'APLICAR-V144-CURTO.txt').write_text(script)
print(len(manifest),"módulos inertes e instalador curto.")
