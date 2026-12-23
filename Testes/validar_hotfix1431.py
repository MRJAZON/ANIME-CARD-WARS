"""Regressão do limite Source relatado pelo Studio. Executa instaladores reais em Lune
com limite de 200.000 bytes simulado; modelo de recuperação mantém fontes já atualizadas
e remove todas as adições, reproduzindo a falha na fase de criação. Não é Studio."""
import json,re,zipfile,subprocess,tempfile
from pathlib import Path
R=Path(__file__).resolve().parents[2]
origzip=R.parent/'AnimeCarss-v143-Atualizacao.zip'
old=zipfile.ZipFile(origzip).read('INSTALAR-V143.txt').decode()
new=(R/'INSTALAR-V143.1.txt').read_text()
short=(R/'APLICAR-V143-CURTO.txt').read_text()
# The old edits and expected revisions are identical, apart from the replacement of the new mesh catalog.
pat=r'\{scope="(server|client)",name="([^"]+)",cls="([^"]+)",before=(nil|\d+),after=(\d+),'
entries=lambda x:{(a,b):(c,d,e) for a,b,c,d,e in re.findall(pat,x)}
prior,now=entries(old),entries(new)
assert len(prior)==52 and len(now)==55
for k,v in prior.items():
 if k!=('client','Cabelos143Dados'):assert now[k]==v,k
assert set(now)-set(prior)=={('client','Cabelos143Dados'+c) for c in 'ABC'}
added=[(s,n) for (s,n),v in now.items() if v[1]=='nil']
# Simulate exact Studio limit in the creation/write boundary, not by changing the module contents.
old=old.replace('m.Source=a.source','assert(#a.source<200000,"Studio Source length >= 200000");m.Source=a.source')
new=new.replace('m.Source=a.source','assert(#a.source<200000,"Studio Source length >= 200000");m.Source=a.source')
short=short.replace('m.Source=x.text','assert(#x.text<200000,"Studio Source length >= 200000");m.Source=x.text')
def L(s):return json.dumps(str(s))
setup=f'''
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local Instance=rb.Instance
local function unfold(path) return rb.deserializeModel(fs.readFile(path))[1] end
local sp=Instance.new("Folder");sp.Name="StarterPlayerScripts"
local sc=Instance.new("Folder");sc.Name="ServerScriptService"
local client=unfold({L(R/'AnimeCarss-Arena3D-v143.rbxmx')});client.Parent=sp
local server=unfold({L(R/'AnimeCarss-Servidor-v143.rbxmx')});server.Parent=sc
local desiredClient=unfold({L(R/'AnimeCarss-Arena3D-v143.rbxmx')})
local desiredServer=unfold({L(R/'AnimeCarss-Servidor-v143.rbxmx')})
local rs=Instance.new("Folder")
local patch=unfold({L(R/'AnimeCarss-Patch-v143.rbxmx')});patch.Parent=rs
local roots={{client=client,server=server}}
local added={{{','.join('{'+L(a)+','+L(b)+'}' for a,b in added)}}}
local function reset()
 for _,v in added do local m=roots[v[1]]:FindFirstChild(v[2]);if m then m:Destroy() end end
end
local function noAdds()
 for _,v in added do assert(not roots[v[1]]:FindFirstChild(v[2]),v[2]) end
end
local function exact()
 for _,pair in {{{{client,desiredClient}},{{server,desiredServer}}}} do
  assert(#pair[1]:GetChildren()==#pair[2]:GetChildren())
  for _,want in pair[2]:GetChildren() do assert(pair[1][want.Name].Source==want.Source,want.Name) end
 end
end
local history={{SetWaypoint=function() end}}
local services={{ReplicatedStorage=rs,ServerScriptService=sc,RunService={{IsRunning=function() return false end}},ChangeHistoryService=history}}
local game={{StarterPlayer={{FindFirstChild=function(_,name) if name==sp.Name then return sp end end}},GetService=function(_,name) return assert(services[name],name) end}}
'''
with tempfile.TemporaryDirectory() as tmp:
 p=Path(tmp)/'run.luau'
 p.write_text(setup+'\nlocal function original()\n'+old+'\nend\nlocal function fixed()\n'+new+'\nend\nlocal function staged()\n'+short+'''
end
reset()
local ok,err=pcall(original)
assert(not ok and tostring(err):find("Studio Source length"),tostring(err))
noAdds()
print("Falha original reproduzida; rollback remove todas as adições.")
fixed();exact();fixed();exact()
reset();noAdds()
staged();exact();staged();exact()
print("Instaladores corrigidos: limite simulado, 55 entradas, equivalência de fontes e idempotência.")
''')
 subprocess.run(['lune','run',str(p)],check=True)
# Evaluate original and split data modules through Luau; all data keys and strings identical.
with tempfile.TemporaryDirectory() as tmp:
 d=Path(tmp)
 (d/'original.luau').write_bytes(zipfile.ZipFile(origzip).read('Fontes/Fonte/Cabelos143Dados.luau'))
 for f in (R/'Fontes'/'Fonte').glob('Cabelos143Dados*.luau'):
  (d/f.name).write_text(re.sub(r'require\(script\.Parent\.(\w+)\)',r'require("./\1")',f.read_text()))
 (d/'go.luau').write_text('''
local a=require("./original")
local b=require("./Cabelos143Dados")
local n=0
for key,v in pairs(a) do
 local w=assert(b[key],key)
 assert(v.n==w.n and v.cores==w.cores and v.dados==w.dados,key)
 for i=1,3 do assert(v.centro[i]==w.centro[i] and v.size[i]==w.size[i],key) end
 n+=1
end
assert(n==11)
local count=0;for _ in pairs(b) do count+=1 end;assert(count==n)
print("11 cabelos, dados e cores byte a byte preservados.")
''')
 subprocess.run(['luau',str(d/'go.luau')],check=True)
