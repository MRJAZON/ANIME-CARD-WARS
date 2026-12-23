"""Esculturas originais de Konan, Kaguya e Shikamaru, em unidades de OriginaisDados.
Todas as superfícies são peças articuladas, incluindo fallback de cabelo policromático."""
import math,json,pathlib
P={}
def new(key,nome):
    global m
    m={'nome':nome,'p':[],'a':{}}
    P[key]=m
def part(j,n,c,x,y,z,w,h,d,rx=0,ry=0,rz=0,shape=0,detail=0):
    m['p'].append([j,n,c,shape,x,y,z,w,h,d,rx,ry,rz,detail])
def block(j,n,c,pos,size,rot=(0,0,0),detail=0):
    part(j,n,c,*pos,*size,*rot,detail=detail)
def wedge(j,n,c,pos,size,rot=(0,0,0),detail=0):
    part(j,n,c,*pos,*size,*rot,shape=3,detail=detail)
def disk(j,n,c,pos,size,rot=(0,90,0),detail=1):
    part(j,n,c,*pos,*size,*rot,shape=2,detail=detail)
def pivots():
    a=m['a']
    a.update(UpperTorsoPivot=[0,125,0],TorsoPivot=[0,125,0],LowerTorsoPivot=[0,105,0],
             NeckPivot=[0,218,0],HeadPivot=[0,227,0],HairPivot=[0,277,0],
             CapePivot=[0,216,-30],ClothingPivot=[0,196,0],Front=[0,140,60])
    # +Z is facial direction, character's RIGHT is negative x.
    for label,s in [('Right',-1),('Left',1)]:
        for j,y in [('Shoulder',209),('UpperArm',209),('LowerArm',167),('Hand',128)]:
            a[label+j+'Pivot']=[s*79,y,0]
        a[label+'Hand']=[s*79,114,5]
        for j,y in [('UpperLeg',107),('LowerLeg',59),('Foot',23)]:
            a[label+j+'Pivot']=[s*27,y,0]
def base(skin,skinshade,shirt,pants,shoe,vest=None,head='default'):
    pivots()
    block('LowerTorso','Quadril',pants,(0,105,0),(96,47,56))
    block('UpperTorso','Colete',shirt,(0,174,0),(103,106,58))
    block('UpperTorso','Costura central',pants,(0,174,30),(3,98,2),detail=1)
    block('Neck','Pescoço',skinshade,(0,222,0),(38,23,35))
    block('Head','Head',skin,(0,262,0),(78,70,68))
    # facets as side panels; front smooth with no face features
    for s in (-1,1):
        block('Head','Lateral suave',skinshade,(s*38,258,-5),(5,63,52),detail=1)
    for label,s in [('Right',-1),('Left',1)]:
        block(label+'UpperLeg','Calça',pants,(s*27,83,0),(50,50,54))
        block(label+'LowerLeg','Perneira',pants,(s*27,42,0),(46,46,49))
        block(label+'Foot','Sandália',shoe,(s*27,12,8),(48,22,75))
        block(label+'Foot','Dedos',skinshade,(s*27,13,39),(39,12,19))
        block(label+'Foot','Sola','27252c',(s*27,3,9),(52,6,79))
        block(label+'UpperArm','Manga',shirt,(s*79,188,0),(47,45,50))
        block(label+'LowerArm','Antebraço',shirt,(s*79,147,0),(44,42,47))
        block(label+'Hand','Mão',skin,(s*79,117,2),(36,24,35))
        block(label+'Hand','Polegar',skinshade,(s*64,121,11),(11,15,14))
def seam(j,col,pos,size,rot=(0,0,0)):
    block(j,'Costura',col,pos,size,rot,detail=1)
def cloud(j,x,y,z,sz=1):
    # overlapping thin relief disks, cream outline completely covers exterior.
    lobes=[(-13,1,18,23),(1,8,23,23),(14,-2,20,17),(4,-8,19,12)]
    for col,depth,padding in [('d7baaa',z,3),('83313b',z+(2 if z>=0 else -2),0)]:
        for dx,dy,w,h in lobes:
            disk(j,'Nuvem Akatsuki',col,(x+dx*sz,y+dy*sz,depth),(2,(h+padding)*sz,(w+padding)*sz))
def konan():
    new('KonanShippuden','Konan • Shippuden')
    base('c6a38e','a88378','343632','292e31','31364a')
    # Akatsuki mantle with distinct shoulder, inside burgundy and angular folds.
    block('UpperTorso','Manto base','252831',(0,167,0),(108,102,66))
    block('UpperTorso','Colar alto','30333c',(0,215,0),(101,37,75))
    block('UpperTorso','Gola externa chanfrada','40444f',(0,228,-14),(94,10,49))
    block('UpperTorso','Gola interna vinho','642d39',(0,223,38),(90,20,4))
    block('UpperTorso','Fecho vermelho','873d42',(1,158,35),(6,88,4))
    for s in (-1,1):
        block('UpperTorso','Prega lateral','40443e',(s*50,158,30),(13,95,8),(0,s*18,0))
        wedge('UpperTorso','Ombro do manto','333740',(s*43,199,-1),(27,29,66),(0,s*90,s*8))
        wedge('UpperTorso','Dobra de tecido no peito','3a3d47',(s*37,182,34),(18,56,5),(0,0,-s*12))
        seam('UpperTorso','4c4b53',(s*47,159,36),(2,69,3),(0,0,s*4))
        block('Clothing','Saia do manto','2a2d37',(s*34,73,-1),(69,125,67),(0,0,-s*5))
        block('Clothing','Forro interior','622731',(s*18,74,35),(26,117,4),(0,0,-s*4))
        block('Clothing','Painel frontal escuro','292d36',(s*37,74,38),(43,122,7),(0,0,-s*5))
        wedge('Clothing','Prega inferior longa','3a3e47',(s*49,73,42),(17,108,8),(0,0,-s*7))
        seam('Clothing','4e4e59',(s*18,72,39),(3,104,4),(0,0,-s*5))
        seam('Clothing','54554b',(s*55,73,40),(4,112,6),(0,0,-s*5))
        block('Cape','Dobra costas','242730',(s*37,97,-38),(46,168,13),(0,s*8,-s*5))
        wedge('Cape','Prega longa do manto','343944',(s*26,92,-46),(31,154,6),(0,180,-s*4))
        seam('Cape','454953',(s*49,92,-45),(4,142,4),(0,180,-s*6))
        block('Clothing','Barra bordada','54443c',(s*42,15,4),(78,8,76),(0,0,-s*5))
        for lab in [('Right',-1),('Left',1)]:
            if lab[1]!=s: continue
            j=lab[0]
            block(j+'UpperArm','Tecido pesado','30343d',(s*79,188,0),(51,45,54))
            block(j+'LowerArm','Manga ampla','333740',(s*79,147,0),(57,43,59))
            block(j+'LowerArm','Punho do manto','6b303c',(s*79,129,0),(57,8,60))
            seam(j+'LowerArm','454852',(s*99,148,30),(3,30,3))
            wedge(j+'LowerArm','Prega de manga','464a55',(s*87,148,30),(15,28,5),(0,0,-s*15))
            block(j+'LowerArm','Costura vinho','91494d',(s*79,133,31),(56,2,2),detail=1)
    cloud('UpperTorso',-15,168,35,1.18);cloud('Clothing',41,42,46,1.05)
    cloud('Cape',26,164,-48,.88)
    # Fallback nativo: cobertura integral do topo e lados, mas coroa
    # chanfrada e mechas curvas em planos com pontas recortadas.
    block('Hair','Raiz do bob','38425e',(0,289,-2),(90,30,79))
    block('Hair','Coroa chanfrada','485675',(0,305,-3),(78,18,69))
    block('Hair','Raiz da nuca','37415d',(0,260,-33),(89,68,26))
    for sign in (-1,1):
        block('Hair','Raiz da têmpora','3d4764',(sign*43,270,-4),(12,54,70))
        wedge('Hair','Bob lateral longa','4b5878',(sign*43,259,7),(62,63,14),(0,sign*90,0))
        for i in range(5):
            z=-26+i*13
            wedge('Hair','Mecha lateral facetada',['4d5b7a','586584','424d6d'][i%3],(sign*44,259+i%2*2,z),(20,55-i%3*5,12),(0,sign*90,0))
    for i in range(9):
        x=-36+i*9
        wedge('Hair','Mecha de nuca longa',['4b597a','52607f','3d496b'][i%3],(x,260+i%3*3,-46),(16,70-i%3*4,12),(0,180,(i-4)*3))
    for i in range(7):
        # Franja nasce da risca deslocada e varia em tamanho, não fica reta.
        x=-32+i*10
        wedge('Hair','Franja em curva',['566589','627294','465575'][i%3],(x,285-i*2,40),(18,29+i%3*6,15),(5,90,-34+i*3))
    for i in range(7):
        z=-25+i*9
        wedge('Hair','Mecha de coroa curva',['4c5b80','596a8c','3e4b70'][i%3],(-8,306+2*math.cos(i),z),(70,16,14),(0,90,i*2-5))
        wedge('Hair','Crista de coroa','657393',(-9,314+math.sin(i),z+2),(52,7,7),(0,90,i*2-5),1)
    # polygonal paper flower in the hair, radial folded petals with pale light edges
    for ring,n,r,h,w,col in [(0,8,10,17,11,'adbed5'),(1,6,5,12,9,'c7d8e6')]:
        for i in range(n):
            a=2*math.pi*i/n + ring*.24
            wedge('Hair','Pétala origami',col,(36+r*math.cos(a),290+r*math.sin(a),35+ring*3),(w,h,7),(0,180,math.degrees(a)-90))
            wedge('Hair','Dobra de pétala','8096b6',(36+r*math.cos(a),290+r*math.sin(a),38+ring*3),(w*.44,h*.84,2),(0,180,math.degrees(a)-90),1)
    disk('Hair','Miolo','dbe4ee',(36,290,43),(5,8,8))
def kaguya():
    new('KaguyaOtsutsuki','Kaguya • Ōtsutsuki')
    base('d0c6c8','b5acb5','c6c6dc','5b476f','5c466b')
    # humanoid floating under layered bell-shaped pale robe with purple hem.
    block('UpperTorso','Kimono central','d3d0df',(0,168,0),(110,110,65))
    block('UpperTorso','Faixa do peito','b4b3ca',(0,145,34),(94,11,4))
    block('UpperTorso','Gola violeta','62436f',(0,217,0),(105,29,71))
    for s in (-1,1):
        block('UpperTorso','Gola cruzada','e2dce9',(s*19,210,37),(20,42,5),(0,0,s*26))
        seam('UpperTorso','886a9c',(s*22,211,40),(4,42,3),(0,0,s*26))
        wedge('Clothing','Panejamento lateral','b1b0c7',(s*61,72,0),(58,146,90),(0,s*90,-s*10))
        block('Clothing','Saia painel frontal','cfccd9',(s*25,72,33),(61,136,14),(0,0,-s*8))
        block('Clothing','Túnica costas','c0bed1',(s*22,74,-31),(58,137,24),(0,0,-s*6))
        seam('Clothing','aaa9c2',(s*54,61,40),(5,117,6),(0,0,-s*11))
        for j in range(2):
            block('Clothing','Barra púrpura' if j==0 else 'Linha dourada',
                  '63466d' if j==0 else 'c3a74b',(s*39,9+j*8,5),(85,10 if j==0 else 5,91),(0,0,-s*9))
        lab='Right' if s<0 else 'Left'
        block(lab+'UpperArm','Manga exterior','cbc9dc',(s*79,188,0),(63,46,69))
        block(lab+'LowerArm','Manga longa','b6b6d0',(s*79,148,0),(75,47,73))
        block(lab+'LowerArm','Interior escuro','362745',(s*79,124,0),(74,12,74))
        seam(lab+'LowerArm','8874a6',(s*79,129,0),(78,4,78))
        for j in range(3):
            disk(lab+'LowerArm','Marcas da manga','514166',(s*79,151+j*8,38),(2,6,6))
    block('Clothing','Saia centro','d5d0e1',(0,69,0),(125,134,72))
    # decorate robe front (six black tomoe and buttons) not face.
    for j in range(5):
        disk('UpperTorso','Magatama do kimono','35303e',(0,199-j*13,36),(4,10,9))
        wedge('UpperTorso','Cauda magatama','35303e',(3,195-j*13,38),(7,8,2),(0,0,-28),1)
    for x,y in [(-31,205),(31,205),(-42,190),(42,190)]:
        disk('UpperTorso','Selo preto','35303e',(x,y,36),(3,7,8))
    # crown and graduated white-lavender hair. Each lock is a folded ridge strip.
    block('Hair','Coroa clara','a5a5c5',(0,285,-3),(88,22,76))
    for i in range(9):
        x=(i-4)*9
        h=10+14*math.cos((i-4)*math.pi/10)
        wedge('Hair','Coroa arredondada',['c8c6dd','b8bad4','d5d4e4'][i%3],(x,298+h*.28,-7),(16,h,75),(0,180,(i-4)*6))
    for i in range(11):
        x=(i-5)*8.5
        wedge('Hair','Cabelo coroa',['c4c2db','b4b2d1','9c9bbc','d9d7e5'][i%4],(x,299+5*math.cos((i-5)*math.pi/11),-8),(15,18,73),(0,180,(i-5)*7))
    for i in range(15):
        x=(i-7)*11.5
        spread=x*.92
        # lock flows from scalp back and widens at tip.
        z=-45+abs(i-7)*1.4
        c=['8f92b7','a4a8cd','c0c3dd','b4b5d2'][i%4]
        block('Hair','Mecha longa dorsal',c,(spread*.41,214,z),(20,130,16),(8,0,spread*.27))
        block('Hair','Mecha longa inferior',c,(spread*.80,119,z-13),(21,115,18),(9,0,spread*.27))
        wedge('Hair','Ponta caudal',c,(spread*1.04,51,z-20),(20,40,19),(-10,90,spread*.27))
        seam('Hair',['d1d2e5','bbbddd','a2a6ca'][i%3],(spread*.49,190,z-10),(4,151,4),(8,0,spread*.27))
        seam('Hair',['b6bdd9','d0d2e6','9699bc'][i%3],(spread*.81,120,z-23),(4,100,4),(8,0,spread*.27))
    for s in (-1,1):
        for i in range(4):
            wedge('Hair','Mecha frontal', ['afb0d0','c4c2d8','d7d4e2','8e8fac'][i],(s*(36+i*6),255-i*23,24),(16,75+i*23,14),(12,180,s*9))
        # distinctive pale horn with gradient and inward curvature; face kept bare.
        wedge('Head','Chifre ósseo sombra','928b9d',(s*30,301,-4),(21,27,21),(0,0,s*8))
        wedge('Head','Chifre ósseo luz','d0c9d4',(s*34,315,-4),(17,31,19),(0,90*s,-s*11))
        wedge('Head','Chifre ponta facetada','e0d8dd',(s*31,331,-4),(9,23,11),(0,-90*s,s*20))
def shikamaru():
    new('ShikamaruShippuden','Shikamaru • Shippuden')
    base('c69d80','a87868','37323b','37343f','2b2d38')
    # Sage green tactical vest with pockets and mesh underlay
    block('UpperTorso','Colete tático','656e4e',(0,175,0),(108,103,67))
    block('UpperTorso','Colete peitoral','788261',(0,192,34),(87,51,10))
    block('UpperTorso','Trava do zíper','b4b79b',(0,204,44),(9,8,3),detail=1)
    block('UpperTorso','Colete abdominal','626d50',(0,150,34),(91,44,11))
    block('UpperTorso','Gola elevada','899174',(0,217,0),(104,27,68))
    block('UpperTorso','Fecho','35392f',(0,173,41),(6,91,3))
    for s in (-1,1):
        wedge('UpperTorso','Ombreira chanfrada','5c6849',(s*46,200,0),(26,38,68),(0,s*90,s*6))
        block('UpperTorso','Alça peitoral','626e50',(s*39,192,41),(12,48,6),(0,0,s*5))
        seam('UpperTorso','929b7a',(s*40,191,45),(2,42,2),(0,0,s*5))
        block('UpperTorso','Bolso alto do colete','4f5b42',(s*23,190,41),(24,21,6))
        block('UpperTorso','Tampa do bolso superior','919a76',(s*23,201,45),(25,6,3))
        disk('UpperTorso','Botão do bolso','abb398',(s*23,196,47),(2,5,5))
        for i in range(2):
            x=s*(18+i*20)
            block('UpperTorso','Bolso kunai','505d40',(x,157,42),(16,30,10))
            block('UpperTorso','Tampa do bolso','909774',(x,172,49),(19,7,5))
            seam('UpperTorso','b4b89a',(x,151,49),(2,17,1))
        block('UpperTorso','Ajuste lateral','424b35',(s*53,147,0),(8,38,65))
        block('UpperTorso','Costas de colete','536145',(s*27,175,-37),(53,98,12))
        seam('UpperTorso','7f8a64',(s*20,168,-45),(4,70,4))
        block('UpperTorso','Painel traseiro inferior','667854',(s*26,137,-42),(44,22,5))
        seam('UpperTorso','84906d',(s*33,191,-44),(2,47,3),(0,0,s*14))
        label='Right' if s<0 else 'Left'
        wedge(label+'UpperArm','Dobra da manga','474454',(s*80,187,27),(29,31,4),(0,0,s*12))
        if s<0:
            block(label+'UpperArm','Faixa da vila','5f625b',(s*79,180,0),(49,10,52))
            block(label+'UpperArm','Placa metálica','a8aca8',(s*80,180,27),(27,9,3))
            seam(label+'UpperArm','59645b',(s*80,180,29),(11,3,1))
        for j in range(3):
            block(label+'LowerArm','Faixa de malha',['686172','4f4859'][j%2],(s*79,132+j*6,1),(46,3,49))
        block(label+'UpperLeg','Bolsa ninja','4e4d53',(s*44,82,7),(25,31,45))
        block(label+'UpperLeg','Tampa bolsa','77747b',(s*46,93,28),(22,8,6))
        block(label+'UpperLeg','Correia da bolsa','50505a',(s*26,96,2),(51,5,57))
        wedge(label+'UpperLeg','Dobra joelho','484652',(s*27,66,29),(32,17,4),(0,0,s*12))
        wedge(label+'LowerLeg','Dobra canela','514e5b',(s*23,45,26),(22,21,4),(0,0,-s*9))
        for n in range(2):
            block(label+'LowerLeg','Faixa de perna',['b6b3aa','807e79'][n],(s*27,32+n*7,0),(50,5,51))
        for k in range(3):
            block(label+'Foot','Tira sandália','4d4e50',(s*27,16,18+k*9),(50,8,5))
        disk('Head','Brinco','a3a8b6',(s*43,244,2),(7,8,8),(0,0,0))
    # Fallback fechado e escuro, com volume penteado para o nó alto.
    block('Hair','Raiz puxada','282633',(0,287,-3),(88,30,78))
    block('Hair','Vértice penteado','343241',(0,303,-5),(76,17,68))
    block('Hair','Raiz de nuca','292734',(0,264,-31),(88,59,27))
    for sign in (-1,1):
        block('Hair','Raiz da têmpora','312f3e',(sign*42,272,-6),(10,39,70))
        wedge('Hair','Contorno de têmpora','383645',(sign*44,271,18),(10,42,26),(0,sign*90,sign*14))
        for i in range(5):
            z=-23+i*12
            wedge('Hair','Mecha penteada lateral',['383544','423e4b','302d3d'][i%3],(sign*47,282,z),(11,39,18),(0,sign*90,sign*(5+i*2)))
    for i in range(9):
        x=-34+i*8.5
        wedge('Hair','Mecha de coroa penteada',['393641','494450','312f3e'][i%3],(x,301,-1),(14,18,66),(0,180,(i-4)*3))
        wedge('Hair','Mecha de nuca penteada',['36333f','3f394a','2c2937'][i%3],(x,275,-44),(14,49,11),(7,180,(i-4)*3))
    block('Hair','Nó alto do rabo','34323f',(0,306,-24),(30,28,29),(12,0,0))
    disk('Hair','Elástico preto','211f2c',(0,312,-26),(7,29,30),(0,0,90))
    # Cunhas grandes arqueadas e sobrepostas, formando silhueta de abacaxi.
    for i,(x,y,z,twist,length) in enumerate([
        (-31,341,-27,32,44),(-22,355,-25,23,52),(-10,363,-25,12,60),
        (0,365,-23,0,65),(13,361,-26,-12,56),(25,351,-28,-25,53),
        (33,340,-28,-35,43),(-18,349,-5,22,46),(12,355,-7,-12,49),
        (19,350,-45,-16,50),(-19,346,-44,18,47)
    ]):
        wedge('Hair','Mecha principal do rabo',['3a3744','4a4451','302d3c'][i%3],(x*.80,y-14,z),(17,length,24),(-9-(i%3)*5,90 if x>=0 else -90,0))
        wedge('Hair','Crista facetada',['4c4755','564d5c','3b3746'][i%3],(x*.80,y-11,z+6),(7,length*.67,17),(-9-(i%3)*5,90 if x>=0 else -90,0),1)
konan(); kaguya(); shikamaru()
# v143.2: pigmento mais profundo, encaixe nativo reforçado e nuvens
# em alto-relevo legível em câmeras distantes. Não altera nenhum pivô.
def revise_konan(model):
    pieces=model['p']
    for v in pieces:
        j,n,c=v[:3]
        if n=='Nuvem Akatsuki':
            v[2]={'d7baaa':'e5c8b9','83313b':'ab3744'}.get(c,c)
            v[6]+=3 if v[6]>0 else -5
            v[7]=3
    curls=[]
    for joint,x,y,z,sign in [('UpperTorso',-35,151,40,1),('Clothing',25,28,51,1),('Cape',11,151,-55,-1)]:
        curls.append([joint,'Nuvem Akatsuki · cauda','e5c8b9',3,x,y,z,15,15,3,0,180 if sign<0 else 0,-28,0])
        curls.append([joint,'Nuvem Akatsuki · cauda interna','ab3744',3,x,y,z+sign*2,12,12,3,0,180 if sign<0 else 0,-28,0])
    at=next(i for i,v in enumerate(pieces) if v[1]=='Raiz do bob')
    pieces[at:at]=curls
revise_konan(P['KonanShippuden'])
def lua(v):
    if isinstance(v,list): return '{'+','.join(lua(e) for e in v)+'}'
    if isinstance(v,dict): return '{'+','.join(f'{k}={lua(val)}' for k,val in v.items())+'}'
    if isinstance(v,str): return json.dumps(v,ensure_ascii=False)
    return f'{v:.4f}'.rstrip('0').rstrip('.') if isinstance(v,float) else str(v)
out=['--!strict','-- Gerado por Originais3D/gerar_sky143.py. Frente +Z, partes articuladas e paletas próprias.','return {']
for key,m in P.items():
    out.extend([key+'={nome='+lua(m['nome'])+',p={']+[lua(p)+',' for p in m['p']]+['},a='+lua(m['a'])+'},'])
out.append('}')
pathlib.Path(__file__).resolve().parents[1].joinpath('Fonte/ModelosSky143.luau').write_text('\n'.join(out)+'\n')
print([(k,len(m['p'])) for k,m in P.items()])
