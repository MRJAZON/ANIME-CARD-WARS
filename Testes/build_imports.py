"""Regenera os imports a partir da fonte canônica, preservando metadados dos XML atuais.
--check valida sem gravar. Novos módulos: cadastrar no IMPORTS.json.
"""
import argparse,json,re,xml.etree.ElementTree as E
from pathlib import Path
root=Path(__file__).resolve().parent.parent
ap=argparse.ArgumentParser();ap.add_argument('--check',action='store_true');args=ap.parse_args()
for file, spec in json.loads((root/'IMPORTS.json').read_text()).items():
    path=root/file
    doc=E.parse(path) if path.exists() else E.ElementTree(E.Element('roblox',{'version':'4'}))
    top=doc.getroot().find('Item')
    if top is None:
        top=E.SubElement(doc.getroot(),'Item',{'class':'Folder','referent':'RBXFolder'});E.SubElement(top,'Properties')
    props=top.find('Properties');name=props.find("string[@name='Name']")
    if name is None: name=E.SubElement(props,'string',{'name':'Name'})
    assert not args.check or name.text==spec['folder'],file
    name.text=spec['folder']
    existing={i.find("Properties/string[@name='Name']").text:i for i in top.findall('Item')}
    names={s['name'] for s in spec['scripts']};assert len(names)==len(spec['scripts'])
    if args.check: assert set(existing)==names and len(top.findall('Item'))==len(names),file
    for n,i in existing.items():
        if n not in names:top.remove(i)
    for s in spec['scripts']:
        n=s['name'];source=(root/'Fonte'/s['source']).read_text(encoding='utf-8')
        assert source.startswith('--!strict'),s['source']
        for dep in re.findall(r'require\(script\.Parent\.([A-Za-z0-9_]+)\)',source):assert dep in names,(file,n,dep)
        i=existing.get(n)
        if i is None:
            i=E.SubElement(top,'Item',{'class':s['class'],'referent':'RBX'+n});p=E.SubElement(i,'Properties');E.SubElement(p,'string',{'name':'Name'}).text=n;E.SubElement(p,'ProtectedString',{'name':'Source'})
        assert i.attrib['class']==s['class'],n
        p=i.find("Properties/ProtectedString[@name='Source']")
        if args.check:assert p.text==source,(file,n,'fonte divergente')
        p.text=source
    if not args.check:
        E.indent(doc,space='  ');doc.write(path,encoding='utf-8',xml_declaration=False)
    print(f'{file}: {len(names)} scripts verificados')
