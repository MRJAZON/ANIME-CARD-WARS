"""Base humanoide clássica proporcional ao Naruto_Sage_R6 (unidades do escultor).
Mapeia também os encaixes do rig: roupas/armas continuam na articulação original.
Shukaku não usa a base humana. A face exposta não tem detalhes desenhados.
"""
SAGE = {'head': (1.58,1.30,1.36), 'torso': (2.03,2.16,1.16),
        'arm': (1.04,1.91,1.06), 'leg': (1.03,1.99,1.20)}
FACE = {'Boca','Nariz','Olho','Íris','Reflexo','Luz','Cílios','Sobrancelha',
        'Kohl','Olhar','Pupila','Órbita','Queixo','Orelha','Selo'}

def zone(j):
    if j in ('Head','Hair','Mask','Neck'): return 'head'
    if j.startswith(('Left','Right')):
        if any(t in j for t in ('Leg','Foot')): return 'leg'
        return 'arm'
    if j=='Bag' or j.startswith('Tail'): return 'accessory'
    return 'torso'

def mapping(j):
    z=zone(j)
    s=-1 if j.startswith('Right') else 1
    if z=='head':
        # 94x84x78 -> 87x72x75. A origem fica acima do tronco.
        return (.93,.86,.96),(0,56,0)
    if z=='arm':
        # Centro 56 -> 81; comprimento conservado, espessura ~ metade do tronco.
        # Fica ao lado do torso, nunca se expande através dele.
        return (1.0,1.0,1.0),(25*s,31,0)
    if z=='leg':
        return (1.0,1.0,1.0),(8*s,0,0)
    if z=='accessory':
        return (1.0,1.0,1.0),(0,25,0)
    return (1.32,1.43,1.28),(0,-46.01,0)

def point(j,x,y,z):
    d,o=mapping(j)
    return [round(v*a+b,3) for v,a,b in zip((x,y,z),d,o)]

def humanoid(pieces,sockets):
    output=[]
    for p in pieces:
        j,n,c,shape,x,y,z,w,h,d,rx,ry,rz,lod=p
        if j=='Head' and (n in FACE or (n=='Traço' and not (z>=59 and y>=260))):
            continue
        sx,sy,sz=mapping(j)[0]
        at=point(j,x,y,z)
        family=zone(j)
        # As armas, máscaras e adereços mantêm suas proporções. A manga,
        # antebraço e mão ganham espessura sem afinar punho ou ombro.
        if family=='arm' and 'Weapon' not in j:
            sx,sz=1.65,1.48
            if n in ('Manga','Antebraço','Mão','Punho'):
                w=55/sx; d=56/sz
            if n=='Ombro':
                shape=0;w=53/sx;d=55/sz
            if n=='Dedo': sx,sz=1.15,1.15
            if n=='Armadura':
                at[2]+=12
            if n=='Marca': at[2]+=12
        elif family=='leg':
            sx,sz=1.48,1.36
            if n in ('Calça','Perneira','Tornozeleira','Sandália','Sola'):
                w=56/sx
        elif family=='accessory': sx=sy=sz=1
        # Volumes centrais em proporções fixas, sem cabeça/ombro infantil.
        if j=='Head' and n=='Head':
            shape=0
        if n=='Pescoço':
            at=[0,222,0]; sx=1.18;sy=.60;sz=1.18
        output.append([j,n,c,shape,*at,*[round(v*a,3) for v,a in zip((w,h,d),(sx,sy,sz))],rx,ry,rz,lod])
    anchors={}
    for j,p in sockets.items():
        base=j.removesuffix('Pivot')
        anchors[j]=point(base,*p)
    # O torso central tem um eixo coincidente de pai e filho; o pescoço
    # conecta o tórax à cabeça. Os sockets de mão mantêm a palma utilizável.
    anchors['NeckPivot']=[0,218,0]
    anchors['HeadPivot']=[0,227,0]
    return output,anchors
