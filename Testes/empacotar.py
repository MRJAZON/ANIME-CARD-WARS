from pathlib import Path
import xml.etree.ElementTree as E, zipfile,re,shutil,subprocess
root=Path(__file__).resolve().parent.parent;base=root.parent;oldsrc=base/'v08'/'Fonte';src=root/'Fonte'
lines=[]
for name,kind,added in [('Arena3D','Arena',['ModelosDados','ModelosBiomas','CatalogoBiomas','PosicoesArena','SlotFeedback','TestsPosicoes']),('Servidor','Servidor',[])]:
 old=base/f'AnimeCarss-{name}-v08.rbxmx';new=root/f'AnimeCarss-{name}-v09.rbxmx';doc=E.parse(old);top=doc.getroot().find('Item');top.attrib['referent']=f'RBXAnimeCarss{kind}V09';top.find("Properties/string[@name='Name']").text=f'AnimeCarss{kind}V09'
 for module in added:
  item=E.SubElement(top,'Item',{'class':'ModuleScript','referent':'RBX'+module});props=E.SubElement(item,'Properties');E.SubElement(props,'string',{'name':'Name'}).text=module;E.SubElement(props,'ProtectedString',{'name':'Source'})
 seen=set()
 for i in top.findall('Item'):
  n=i.find("Properties/string[@name='Name']").text;c=i.attrib['class'];fname=n+('.client.luau' if c=='LocalScript' else '.server.luau' if c=='Script' else '.luau');s=(src/fname).read_text();assert s.startswith('--!strict');i.find("Properties/ProtectedString[@name='Source']").text=s;assert n not in seen;seen.add(n)
 for i in top.findall('Item'):
  s=i.find("Properties/ProtectedString[@name='Source']").text
  for dep in re.findall(r'require\(script\.Parent\.([A-Za-z0-9_]+)\)',s):assert dep in seen,(name,dep)
 E.indent(doc,space='  ');doc.write(new,encoding='utf-8',xml_declaration=True);shutil.copy2(new,base/new.name)
 for i in E.parse(new).getroot().find('Item').findall('Item'):
  n=i.find("Properties/string[@name='Name']").text;c=i.attrib['class'];fname=n+('.client.luau' if c=='LocalScript' else '.server.luau' if c=='Script' else '.luau');assert i.find("Properties/ProtectedString[@name='Source']").text==(src/fname).read_text()
 lines.append(f'{new.name}: {len(seen)} scripts; XML, dependências e correspondência das fontes verificados.')
created=sorted(x.name for x in src.glob('*.luau') if not (oldsrc/x.name).exists());changed=sorted(x.name for x in src.glob('*.luau') if (oldsrc/x.name).exists() and x.read_bytes()!=(oldsrc/x.name).read_bytes());same=sorted(x.name for x in src.glob('*.luau') if (oldsrc/x.name).exists() and x.read_bytes()==(oldsrc/x.name).read_bytes())
(root/'ALTERACOES.txt').write_text('NOVOS (%d)\n'%len(created)+'\n'.join(created)+'\n\nMODIFICADOS (%d)\n'%len(changed)+'\n'.join(changed)+'\n\nPRESERVADOS BYTE A BYTE (%d)\n'%len(same)+'\n'.join(same)+'\n\n20 GLB originais, catálogo, gerador, prévia e testes novos.\n',encoding='utf8')
report='VALIDAÇÃO LOCAL — V0.9\n\n'+subprocess.check_output(['python',str(root/'Testes/validar_v09.py')],text=True)+subprocess.check_output(['python',str(root/'Testes/validar_local.py')],text=True)+'\n'+'\n'.join(lines)+'\n\nPENDENTE: execução de TestsPosicoes, TestsVisuais, TestsArena, TestsFusao no Studio; compilação Luau estrita; clique e toque reais; qualidade gráfica, multiplayer e desempenho. Não houve motor Roblox neste ambiente.\n'
(root/'VALIDACAO.txt').write_text(report)
zipname=base/'Anime-Carss-Arena3D-v09-Fontes.zip'
with zipfile.ZipFile(zipname,'w',zipfile.ZIP_DEFLATED,compresslevel=8) as z:
 for f in sorted(root.rglob('*')):
  if f.is_file() and '__pycache__' not in f.parts:z.write(f, f.relative_to(root))
with zipfile.ZipFile(zipname) as z:assert z.testzip() is None;print('ZIP:',len(z.namelist()),'arquivos;',zipname.stat().st_size,'bytes')
print('\n'.join(lines));print('NOVOS',created,'MODIFICADOS',changed,'PRESERVADOS',len(same),sep='\n')
print(report)
