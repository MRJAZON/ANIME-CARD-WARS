"""Generate one transaction-like Command Bar installer for both client and server."""
from pathlib import Path
import argparse, difflib, json
root=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser()
p.add_argument('--base',type=Path,required=True)
p.add_argument('--output',type=Path,required=True)
args=p.parse_args();old=args.base.resolve();out=args.output.resolve()
spec=json.loads((root/'IMPORTS.json').read_text())
previous=json.loads((old/'IMPORTS.json').read_text())
def role(name):return 'server' if 'Servidor' in name else 'client'
def hash32(s):
    n=0
    for b in s.encode('utf8'):n=(31*n+b)%4294967296
    return n
def lua_long(s):
    # Lua strips a single initial newline following the opening bracket.
    # Prepend one even when the real source starts with a newline.
    marks='===='
    while ']'+marks+']' in s:marks+='='
    return '['+marks+'[\n'+s+']'+marks+']'
def get_changes(a,b):
    x=a.splitlines(keepends=True);y=b.splitlines(keepends=True)
    offsets=[0]
    for line in x:offsets.append(offsets[-1]+len(line.encode('utf8')))
    result=[]
    for typ,i,j,k,l in difflib.SequenceMatcher(None,x,y,autojunk=False).get_opcodes():
        if typ!='equal':
            result.append((offsets[i],offsets[j]-offsets[i],''.join(y[k:l])))
    # Applying patches in reverse byte-offset order leaves prior offsets unchanged.
    result.reverse()
    bytes_old=a.encode()
    for i,n,s in result:bytes_old=bytes_old[:i]+s.encode()+bytes_old[i+n:]
    assert bytes_old==b.encode()
    return result
manifest=[]
for fname,pack in spec.items():
    kind=role(fname)
    prev=next(v for k,v in previous.items() if role(k)==kind)
    prev_scripts={x['name']:x for x in prev['scripts']}
    assert set(prev_scripts)<=set(x['name'] for x in pack['scripts'])
    for ent in pack['scripts']:
        n=ent['name'];cls=ent['class'];now=(root/'Fonte'/ent['source']).read_text()
        before_ent=prev_scripts.get(n)
        before=(old/'Fonte'/before_ent['source']).read_text() if before_ent else None
        if before==now:continue
        assert len(now.encode("utf8"))<200000,(n,"Studio limita Source a menos de 200000 bytes")
        if before_ent:assert before_ent['class']==cls
        else:assert cls=='ModuleScript'
        rec={'role':kind,'name':n,'class':cls,'before':hash32(before) if before is not None else None,'after':hash32(now)}
        if before is not None:
            rec['edits']=get_changes(before,now)
        else:rec['source']=now
        manifest.append(rec)
lines=[]
for m in manifest:
    start='{scope="%s",name="%s",cls="%s",before=%s,after=%d,'%(m['role'],m['name'],m['class'],m['before'] if m['before'] is not None else 'nil',m['after'])
    if m['before'] is not None:
        lines.append(start+'edits={'+','.join('{'+str(a)+','+str(n)+','+lua_long(s)+'}' for a,n,s in m['edits'])+'}}')
    else:lines.append(start+'source='+lua_long(m['source'])+'}')
script='''-- ANIME CARD WARS v144: aros e indicadores, base v143.3.
assert(not game:GetService("RunService"):IsRunning(),"Pare o Play antes de executar")
local sp=game.StarterPlayer:FindFirstChild("StarterPlayerScripts")
local client=sp and sp:FindFirstChild("AnimeCarssArenaV111")
local server=game:GetService("ServerScriptService"):FindFirstChild("AnimeCarssServidorV111")
assert(client and server,"Cliente ou servidor ativo não encontrado. Nada alterado.")
local roots={client=client,server=server}
local manifest={
'''+',\n'.join(lines)+'''
}
local function source(m) return m.Source:gsub("\\r\\n","\\n") end
local function hash(s)
 local n=0
 for i=1,#s do n=(n*31+string.byte(s,i))%4294967296 end
 return n
end
local changes,additions={},{}
-- Preflight completo nas DUAS pastas. Nenhuma fonte é alterada se qualquer
-- versão estiver divergente; o estado final é verificado por hash.
for _,e in ipairs(manifest) do
 local root=roots[e.scope]
 local live=root:FindFirstChild(e.name)
 if live then
  assert(live:IsA(e.cls),"Classe incorreta: "..e.scope.."/"..e.name)
  local before=source(live)
  if hash(before)==e.after then continue end
  assert(e.before and hash(before)==e.before,"Fonte divergente v143.3: "..e.scope.."/"..e.name..". Nada alterado; envie a Saída.")
  local result=before
  for _,patch in ipairs(e.edits) do
   local offset,count,replacement=patch[1],patch[2],patch[3]
   result=result:sub(1,offset)..replacement..result:sub(offset+count+1)
  end
  assert(#result<200000,"Source acima do limite: "..e.name)
  assert(hash(result)==e.after,"Falha de verificação: "..e.scope.."/"..e.name)
  table.insert(changes,{module=live,before=live.Source,after=result,expected=e.after})
 else
  assert(e.before==nil and e.source and e.cls=="ModuleScript","Fonte ausente: "..e.scope.."/"..e.name)
  assert(#e.source<200000,"Source acima do limite: "..e.name)
  assert(hash(e.source)==e.after,"Fonte nova incompleta: "..e.name)
  table.insert(additions,{parent=root,name=e.name,source=e.source,expected=e.after})
 end
end
if #changes==0 and #additions==0 then print("[ACW V144] Já instalada.");return end
local history=game:GetService("ChangeHistoryService")
pcall(function() history:SetWaypoint("Antes v144") end)
local changed,created={},{}
local ok,err=pcall(function()
 for _,a in ipairs(additions) do
  local m=Instance.new("ModuleScript");table.insert(created,m)
  m.Name=a.name;m.Source=a.source;m.Parent=a.parent
  assert(hash(source(m))==a.expected)
 end
 for _,a in ipairs(changes) do
  table.insert(changed,a);a.module.Source=a.after
  assert(hash(source(a.module))==a.expected)
 end
end)
if not ok then
 for i=#changed,1,-1 do pcall(function() changed[i].module.Source=changed[i].before end) end
 for i=#created,1,-1 do pcall(function() created[i]:Destroy() end) end
 error("Instalação interrompida; restauração tentada: "..tostring(err))
end
pcall(function() history:SetWaypoint("Depois v144") end)
print("[ACW V144] Instalada! Aros e indicadores suspensos. Nenhuma importação 3D necessária. "..#changed.." fontes atualizadas; "..#created.." novas.")
'''
out.parent.mkdir(parents=True,exist_ok=True)
out.write_text(script)
print(len(manifest),'entradas,',sum(m['before'] is None for m in manifest),'novas.',len(script.encode()),'bytes de instalador.')
for m in manifest:print(m['role'],m['name'],m['before'],m['after'])
