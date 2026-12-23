"""Build a validated, minimal Studio update from the approved v138 tree."""
import argparse, hashlib, json, shutil, xml.etree.ElementTree as ET
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument('--base',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
args=parser.parse_args(); old=args.base.resolve(); out=args.output.resolve()
out.mkdir(parents=True,exist_ok=True)
def read(p): return p.read_text(encoding='utf-8')
def hash32(src):
    h=0
    for n in src.encode('utf-8'): h=(31*h+n)%4294967296
    return h
oldspec=json.loads(read(old/'IMPORTS.json')); spec=json.loads(read(root/'IMPORTS.json'))
server=next(k for k in spec if 'Servidor' in k)
assert spec[server]==oldspec[server]
for entry in spec[server]['scripts']:
    rel=Path('Fonte')/entry['source']; assert (old/rel).read_bytes()==(root/rel).read_bytes(),rel
client=next(k for k in spec if 'Arena3D' in k); oldclient=next(k for k in oldspec if 'Arena3D' in k)
previous={i['name']:i for i in oldspec[oldclient]['scripts']}
assert set(previous)<=set(x['name'] for x in spec[client]['scripts'])
changed=[]
tree=ET.Element('roblox',{'version':'4'})
top=ET.SubElement(tree,'Item',{'class':'Folder','referent':'RBXStage'})
props=ET.SubElement(top,'Properties'); ET.SubElement(props,'string',{'name':'Name'}).text='AnimeCarssAtualizacaoV139'
for entry in spec[client]['scripts']:
    name=entry['name']; src=read(root/'Fonte'/entry['source']); prior=previous.get(name)
    before=read(old/'Fonte'/prior['source']) if prior else None
    if before==src: continue
    assert not prior or prior['class']==entry['class']
    if prior is None: assert entry['class']=='ModuleScript'
    changed.append(dict(name=name, cls=entry['class'], old=hash32(before) if before is not None else None,new=hash32(src)))
    i=ET.SubElement(top,'Item',{'class':'ModuleScript','referent':'RBXStage'+name}); p=ET.SubElement(i,'Properties')
    ET.SubElement(p,'string',{'name':'Name'}).text=name
    ET.SubElement(p,'ProtectedString',{'name':'Source'}).text=src
ET.indent(tree,space='  '); ET.ElementTree(tree).write(out/'AnimeCarss-Atualizacao-v139.rbxmx',encoding='utf-8')
lines=[]
for e in changed:
    lines.append('{name="%s",cls="%s",old=%s,new=%s}'%(e['name'],e['cls'],e['old'] if e['old'] is not None else 'nil',e['new']))
script='''-- ANIME CARD WARS v139 — atualização somente do cliente.
assert(not game:GetService("RunService"):IsRunning(),"Pare o Play antes de executar")
local sp=game.StarterPlayer:FindFirstChild("StarterPlayerScripts")
assert(sp,"StarterPlayerScripts ausente")
local root=sp:FindFirstChild("AnimeCarssArenaV111")
assert(root,"AnimeCarssArenaV111 ausente")
local stage=root:FindFirstChild("AnimeCarssAtualizacaoV139") or sp:FindFirstChild("AnimeCarssAtualizacaoV139")
 or game:GetService("ReplicatedStorage"):FindFirstChild("AnimeCarssAtualizacaoV139")
 or workspace:FindFirstChild("AnimeCarssAtualizacaoV139")
local manifest={
'''+',\n'.join(lines)+'''
}
local function hash(s)
 local n=0
 for i=1,#s do n=(n*31+string.byte(s,i))%4294967296 end
 return n
end
local function sourceOf(m) return m.Source:gsub("\\r\\n","\\n") end
local additions,plan={},{}
for _,e in ipairs(manifest) do
 local live=root:FindFirstChild(e.name)
 if live then
  assert(live:IsA(e.cls),"Classe inesperada: "..e.name)
  local before=sourceOf(live)
  if hash(before)==e.new then continue end
  assert(e.old and hash(before)==e.old,"Fonte divergente da v138: "..e.name..". Nada alterado; envie a Saída.")
 else
  assert(e.old==nil,"Módulo obrigatório não encontrado: "..e.name)
 end
 assert(stage,"Importe primeiro AnimeCarss-Atualizacao-v139.rbxmx")
 local incoming=stage:FindFirstChild(e.name)
 assert(incoming and incoming:IsA("ModuleScript") and hash(sourceOf(incoming))==e.new,
  "Fonte importada ausente/incorreta: "..e.name)
 if live then table.insert(plan,{module=live,before=live.Source,after=sourceOf(incoming),expected=e.new})
 else table.insert(additions,{module=incoming,expected=e.new}) end
end
if #additions==0 and #plan==0 then print("[ACW V139] Já instalado.");return end
local hist=game:GetService("ChangeHistoryService")
pcall(function() hist:SetWaypoint("Antes v139") end)
local created,changed={},{}
local ok,err=pcall(function()
 for _,p in ipairs(additions) do
  local c=p.module:Clone();table.insert(created,c);c.Parent=root
  assert(hash(sourceOf(c))==p.expected)
 end
 for _,p in ipairs(plan) do
  table.insert(changed,p);p.module.Source=p.after
  assert(hash(sourceOf(p.module))==p.expected)
 end
end)
if not ok then
 for i=#changed,1,-1 do pcall(function() changed[i].module.Source=changed[i].before end) end
 for i=#created,1,-1 do pcall(function() created[i]:Destroy() end) end
 error("Instalação interrompida; restauração tentada. "..tostring(err))
end
if stage then pcall(function() stage.Name="AnimeCarssAtualizacaoV139_Importado";stage.Parent=game:GetService("ServerStorage") end) end
pcall(function() hist:SetWaypoint("Depois v139") end)
print("[ACW V139] Atualização instalada! "..#created.." módulos novos, "..#changed.." atualizados. Servidor e modelos preservados.")
'''
(out/'APLICAR_v139.txt').write_text(script,encoding='utf-8')
(out/'MANIFESTO-v139.json').write_text(json.dumps(changed,indent=2),encoding='utf-8')
# verify XML round trip and complete expected manifest
actual=ET.parse(out/'AnimeCarss-Atualizacao-v139.rbxmx').getroot().find('Item')
for item,e in zip(actual.findall('Item'),changed):
    assert item.find("Properties/string[@name='Name']").text==e['name']
    assert hash32(item.find("Properties/ProtectedString[@name='Source']").text)==e['new']
print(len(changed),'módulos / scripts em atualização incremental, servidor byte a byte preservado')
