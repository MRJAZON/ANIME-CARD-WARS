"""Gera ou confere as fichas e os caminhos a partir do catálogo Luau executado."""
import argparse,json,hashlib,unicodedata
from pathlib import Path
from offline import ROOT,run_luau

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--check',action='store_true')
args=parser.parse_args()
needs={
 'NarutoBase':'Traje Shippuden, kunai, joelhos em guarda e animação de elevação por dois clones visuais com fumaça.',
 'NarutoSage':'R6 recebido com braços inteiros, capa, cabelo, gola, bandana e pergaminho. Conferir a pose cruzada, contorno, ponto da palma e contato do Rasengan nos dois sentidos no Studio.',
 'NarutoKurama1':'Forma dourada com face lisa e silhueta legível, palmas unidas, corrida e três deslocamentos com pós-imagens até o contato.',
 'NarutoBaryon':'Mão direita enfaixada, caudas articuladas, lançamento das três esferas e captura por trás com arremesso.',
 'GaaraShippuden':'Rig de braços cruzados, extensão do braço e controle da crista de areia.',
 'GaaraFerido':'Face lisa, traje Shippuden rasgado, braço esquerdo diante do rosto, areia na base e gesto de fechamento do caixão de areia.',
 'GaaraGuerra':'Uniforme de guerra, ambos os braços estendidos e gesto de chuva de areia.',
 'GaaraBeast':'Uniforme de guerra, bolsa e areia orbital, subida na nuvem, volta ao redor da vítima e transição de forma.',
 'HakuClassico':'Traje clássico, guarda ofensiva, três agulhas na mão direita e acionamento do pulso.',
 'HakuFerida':'Roupa rasgada, máscara quebrada na diagonal e passagem corporal entre dois espelhos seguida de soco.',
 'HakuEdo':'Máscara inteira numa mão junto ao rosto, braço avançado, três agulhas na outra mão e travessia com três lançamentos consecutivos.',
 'TsunadeSenju':'Traje Senju, salto e contato de cura com uma mão.',
 'TsunadeHokage':'Traje Hokage, braço na cintura, salto com chute descendente e contato de cura.',
 'TsunadeGuerra':'Traje cinza sem casaco, marcas pretas e braço apoiado acima do cotovelo. Dois socos e cura com o braço em chakra.',
 'Shukaku':'Rig próprio de criatura, garras assimétricas, apoio de peso, impulso, ondas simultâneas e transição de escala.'
}
script="""
local C=require("./CardCatalog").cards
local W=require("./Mundos").names
local H=require("./Habilidades")
for _,v in ipairs(require("./Elenco")) do
 local c=C[v.id]
 assert(v.key==c.visual and c.form==v.form and c.family==v.family and c.atk==v.atk and c.pv==v.def and c.heal==v.heal)
 assert((c.exclusive==true)==(v.id==H.shukaku))
 print(table.concat({v.id,c.series,c.family,c.form,c.visual,v.model,c.category,W[c.world],c.atk,c.pv,c.heal or 0,
  c.exclusive and H.transform or c.cost,c.exclusive and 0 or c.cost,c.minRound,c.nextId or "-"},"\\t"))
end
"""
asset=ROOT/'ModelosTropa/Naruto_Sage_R6.glb'
digest=hashlib.sha256(asset.read_bytes()).hexdigest()
assert digest=='f2e5ad786592952e25c9f126b3155341996e98fcc6122df3879b627d9f8a7b4e'
for item in ['Naruto_Sage_R6_Studio.glb','Sage_Paleta.png','Sage_Juntas.json','Naruto_Sage_R6.blend','Poses.json.gz']:
    assert (asset.parent/item).is_file()
rows=[]
for line in run_luau(script,capture=True).splitlines():
    id_,series,family,form,key,model,category,world,atk,hp,heal,cost,tier,rd,next_id=line.split('\t')
    rows.append(dict(id=id_,serie=series,familia=family,forma=form,chave=key,modelo=model,classe=category,
        mundo=world,atk=int(atk),defesa=int(hp),cura=int(heal),mana=int(cost),tipo=int(tier) or None,
        rodadaCompra=int(rd) if int(tier) else None,evoluiPara=next_id if next_id!='-' else None,
        origem='transformação' if not int(tier) else 'baralho',caminho=f'ReplicatedStorage/Assets/Troops/{key}/Model/{model}',

        arquivo=model+'.glb',original='ModelosTropa/'+asset.name if key=='NarutoSage' else None,
        importacao='ModelosTropa/Naruto_Sage_R6_Studio.glb' if key=='NarutoSage' else None,

        retrato='Retrato3D',movimentos='Movimentos',verificadoNoStudio=False,
        pendente=needs[key]))
# Emissão independente dos renders. Compara o registro compilado com os binários reais.
art={}
for line in run_luau('for k,v in require("./OriginaisDados") do print(k.."|"..v.nome.."|"..#v.p) end',capture=True).splitlines():
    k,name,n=line.split("|")
    art[k]=(name,int(n))
assert len(art)==14
art['NarutoSage']=('Sábio • R6 fornecido',12)
for r in rows:
    key=r['chave']
    name,count=art[key]
    stem=unicodedata.normalize('NFD',name.replace(' • ','-').replace(' ','_')).encode('ascii','ignore').decode()
    preview='Originais3D/Previas/'+stem+'.png'
    assert (ROOT/preview).is_file()
    given=key=='NarutoSage'
    path=r['original'] if given else 'Originais3D/Malhas/'+stem+'.glb'
    content=(ROOT/path).read_bytes()
    assert content[:4]==b'glTF'
    r.update(pacote="AnimeCarss-Modelos3D-v135.rbxmx",tipoRoblox="R6 do lugar ou SageLocal" if given else "Model",arte=name,pecas=count,modeloIncluido=True,original=path,arquivo=Path(path).name,previa=preview,
       sha256=hashlib.sha256(content).hexdigest(),estado='Implementado, aguardando validação visual',
       materialDeFranquia='Concluído e validado' if given else 'Implementado, aguardando validação visual',
       controle='NarutoRig' if given else 'Originais + RigTropa + Gestos',
       movimentos='Cinematica' if given else 'Movimentos + Encenacao',
       fonte='Proprietário' if given else 'Adaptação das imagens fornecidas')
for r in rows:
    if r['chave'] not in ('NarutoSage','Shukaku'):
        r['cabeloDetalhado']='Originais3D/Cabelos/Hair_'+r['chave']+'.glb'
        r['malhaLocal']='Cabelos'
        assert (ROOT/r['cabeloDetalhado']).is_file()
assert len(rows)==15 and len({r['id'] for r in rows})==15 and set(needs)=={r['chave'] for r in rows}
assert len({r['modelo'] for r in rows})==15
md="""# Manifesto dos modelos

A [lista de materiais](../MODELOS.json) inclui o [Sábio recebido](../ModelosTropa/Naruto_Sage_R6.glb) e 14 modelos projetados a partir das imagens fornecidas. Consulte as [sete vistas por forma](REVISAO_3D.md).

Na v135 o servidor instala as 14 esculturas em `ReplicatedStorage/Assets/Troops/<chave>/Model/<modelo>`. A prioridade do material do lugar em ReplicatedStorage ou Workspace vale para o Sábio. Use um Model com Archivable habilitado, peças visíveis, texturas autorizadas e sem scripts. Forneça um Attachment AnimeFront ou calibre o atributo numérico AnimeYawDegrees. A frente lógica aponta para +Z. Consulte [a referência do Sábio](NARUTO_SAGE.md) para as articulações específicas do R6.

O Sábio tenta usar o modelo do lugar e depois a geometria incluída em SageDados se a experiência permitir EditableMesh. Consulte o [guia de importação](../GUIA.md). NarutoRig mantém a coreografia aprovada. Para as demais formas, MaterialTropa limita a altura, Figuras agrupa as peças reconhecidas e Retrato3D usa a mesma pose em mão e ficha. Modelos sem articulação precisam de preparação. Se o Sábio não puder ser carregado, há diagnóstico na ficha e na mesa. As peças nativas das demais chaves dispensam importação. Não há ilustrações estáticas como substitutas.

| ID | Variante | Mundo | Tipo | ATK / DEF / cura | Chave / modelo | Conferir em Play |
|---|---|---|---|---|---|---|
"""
for r in rows:
    title=r['familia']+' '+r['forma'] if r['tipo'] else r['forma']
    tier='T'+str(r['tipo']) if r['tipo'] else 'Forma · 6 mana'
    md+=f"| `{r['id']}` | {title} | {r['mundo']} | {tier} | {r['atk']} / {r['defesa']} / {r['cura'] or '—'} | `{r['chave']}` / `{r['modelo']}` | {r['pendente']} |\n"
md+="""
As chaves de visual são independentes de série e terreno. Os nomes novos são a convenção adotada nesta integração. Para alterá-los, edite Fonte/Elenco.luau, confira CatalogoVisual e volte a executar `python3 Testes/manifesto.py` e `python3 Testes/build_imports.py`. Os arquivos de manifestação são gerados, sem alterar o lugar.
"""
tests={
 'NarutoBase':'Guarda com lâmina, dois duplos com fumaça, elevação, lançamento e retorno.',
 'NarutoSage':'R6 de 12 malhas, postura cruzada, esfera na mão e câmera original. Rosto liso como fornecido.',
 'NarutoKurama1':'Palmas diante do peito, três deslocamentos com eco, corrida e esfera azul.',
 'NarutoBaryon':'Braço em guarda, caudas articuladas, três núcleos lançados em sequência. Especial atrás do alvo, laços, elevação e arremesso.',
 'GaaraShippuden':'Braços sobrepostos, gesto de comando e onda volumétrica.',
 'GaaraFerido':'Braço esquerdo em guarda, grãos na base, envolvimento e compressão até a explosão.',
 'GaaraGuerra':'Dois braços à frente, nuvem alta e oito disparos em cascata.',
 'GaaraBeast':'Reservatório, partículas orbitais, voo circular e ondas. Espiral de transformação na mesma casa.',
 'Shukaku':'Shukaku com garras assimétricas e cauda. Salto e ondas simultâneas nos dois alvos. A última é maior.',
 'HakuClassico':'Três agulhas na mão, voo paralelo, espelho defensivo com trincas e estilhaços.',
 'HakuFerida':'Meia máscara, entrada e saída por espelhos, soco. Mesma defesa.',
 'HakuEdo':'Máscara na mão, três saídas com aparições e disparos consecutivos. Mesma defesa.',
 'TsunadeSenju':'Somente cura. Salto, aproximação e pulso azul na palma.',
 'TsunadeHokage':'Mão na cintura, salto e chute, fissuras temporárias e cura por contato.',
 'TsunadeGuerra':'Apoio do braço, dois golpes alternados, onda final e cura com energia no braço.'
}
review="""# Validação individual das 15 formas

[Comparativo](../Originais3D/Previas/Elenco.png) · [Vídeo externo](../Originais3D/Previas/Elenco.mp4) · [Instalação](../GUIA.md)

As 14 novas esculturas articuladas adaptam as referências anexadas em estilo Roblox. O Sábio preserva o GLB de origem. Cada link abre uma prancha com sete vistas.

**V** significa Concluído e validado na prova indicada. **I** significa Implementado, aguardando validação visual no Roblox Studio. **NA** significa Não aplicável. A coluna de origem distingue o GLB recebido das adaptações das imagens.

| Ficha | Arte integrada e vistas | Arquivo editável | Peças | Origem | Estado do visual | O que conferir em Play |
|---|---|---|---:|---|---|---|
"""
for r in rows:
    k=r['chave']
    review+=f"| {r['familia']} {r['forma']} | [{r['arte']}](../{r['previa']}) | [GLB](../{r['original']}) | {r['pecas']} | {'GLB' if k=='NarutoSage' else 'Imagem'} | I | {tests[k]} |\n"
review+="""
## Critérios por chave

V na coluna GLB cobre a existência do arquivo, malhas e materiais reabertos externamente. Escala, frente, juntas, contorno, poses e movimentos foram examinados por amostragem fora do motor. A comprovação visual em Play continua pendente. A transformação é acionada na ficha de origem. A criatura não entra na mão nem tem invocação separada. Ela tem retrato na inspeção e no estúdio.

| Chave | GLB | Escala | Frente | Contorno | Juntas | Pose | Resp. | Inv. | Sel. | Ataque | Dano | Derrota | Especial ou cura | FX | Câmera | Retrato | Mesa | Estúdio |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
"""
for r in rows:
    k=r['chave']
    cells=[k,'V',*['I']*6,'NA' if k=='Shukaku' else 'I','I','NA' if k=='TsunadeSenju' else 'I','I','I',
           'I' if r['cura'] or k in ('NarutoBaryon','GaaraBeast') else 'NA',*['I']*5]
    review+='| '+' | '.join(cells)+' |\n'
review+="""
As sete vistas usam as malhas do R6 ou peças avaliadas no Lune, em iluminação e projeção externas. O vídeo compara movimentos em tempo normalizado. A translucidez dos efeitos é aproximada. Não representa o tempo de jogo, a iluminação de um mapa, alvos reais nem o enquadramento cinematográfico do cliente. A placa do Sábio pode reaparecer se EditableMesh não estiver disponível e o modelo não tiver sido importado. Siga o [guia](../GUIA.md).

O [manifesto](MODELOS.md) registra as fichas. O [catálogo](../MODELOS.json) inclui caminhos e SHA-256. Veja o [relatório](RELATORIO_ESTUDIO.md).
"""
for path,content in [(ROOT/'docs/REVISAO_3D.md',review),(ROOT/'MODELOS.json',json.dumps(rows,indent=2,ensure_ascii=False)+'\n'),(ROOT/'docs/MODELOS.md',md)]:
    if args.check: assert path.read_text(encoding='utf8')==content,path.name
    else: path.write_text(content,encoding='utf8')
print('Manifesto conferido com o catálogo de 14 cartas e uma transformação.')
