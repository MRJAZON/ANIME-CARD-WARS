# v132 · Tropas na partida de Arena

A v131 já usava os controladores Luau na produção das poses. O gerador esculpir.py escreveu OriginaisDados e exportar.py aproveitou as transformações amostradas para os GLB. A v132 exporta os próprios Models nativos. Nenhuma malha, captura ou coreografia aprovada foi redesenhada.

## O que mudou

O servidor anterior procurava nomes no lugar e o cliente podia escolher um modelo de uma única peça. Não havia biblioteca RBXMX das esculturas. Esses caminhos foram reproduzidos em teste. A causa específica no mapa do proprietário ainda exige abrir o lugar.

- PrepararTropas instala as matrizes antes do RPC, preserva itens anteriores, corrige a origem de modelos deslocados e mantém o Sábio do lugar. Não cria tropas de combate no servidor.
- TropasAnime verifica versão, chave e contagens, com geração local de reserva. Figuras, MaterialTropa e Originais clonam as mesmas peças para WorldModel e campo. O pacote contém 14 Models físicos e os dois módulos de construção do Sábio. O cliente já contém esses módulos para funcionar sem o pacote. Sem o R6 do lugar, a criação das 12 MeshParts depende de EditableMesh e do orçamento do dispositivo. O GLB com UV está no ZIP.
- Mesa3D identifica as cópias por unidade, proprietário e posição. As peças são ancoradas e selecionáveis. A marcação de clique é refeita apenas quando muda o lado ou a instância. TestsPartida lê movimento durante Play. A seleção, a distribuição, os custos e os resultados permanecem com as regras da v131.
- O cliente mantém a unidade entre revisões de mesma identidade. Movimentos, Encenacao, Gestos, Efeitos3D, Direcao3D e Impactos utilizam o resultado recebido. NarutoRig e o Rasengan foram mantidos. As réplicas pertencem à mesa local de cada participante.

## Validação individual

“Integrado” indica vínculo no código e verificações fora do motor. A última coluna descreve o que conferir em Play além de mão, invocação, clique, repouso, dano e remoção. Para a forma exclusiva, conferir a transformação no lugar da compra.

| Forma | Geometria | Roblox | Integrado | Animação | Partida no Studio | Conferir em Play |
|---|---|---|---|---|---|---|
| Naruto Base | 95 peças | Model RBXMX | Sim | Implementada | Pendente | Traje Shippuden, kunai, joelhos em guarda e animação de elevação por dois clones visuais com fumaça. |
| Naruto Sábio | 12 malhas | R6 ou SageLocal | Sim | Implementada | Pendente | R6 recebido com braços inteiros, capa, cabelo, gola, bandana e pergaminho. Conferir a pose cruzada, contorno, ponto da palma e contato do Rasengan nos dois sentidos no Studio. |
| Naruto Kurama Modo 1 | 97 peças | Model RBXMX | Sim | Implementada | Pendente | Forma dourada com rosto legível, palmas unidas, corrida e três deslocamentos com pós-imagens até o contato. |
| Naruto Baryon | 116 peças | Model RBXMX | Sim | Implementada | Pendente | Mão direita enfaixada, caudas articuladas, lançamento das três esferas e captura por trás com arremesso. |
| Gaara Shippuden | 118 peças | Model RBXMX | Sim | Implementada | Pendente | Rig de braços cruzados, extensão do braço e controle da crista de areia. |
| Gaara Ferido | 134 peças | Model RBXMX | Sim | Implementada | Pendente | Rosto rachado, traje Shippuden rasgado, braço esquerdo diante do rosto, areia na base e gesto de fechamento do caixão de areia. |
| Gaara Guerra Ninja | 118 peças | Model RBXMX | Sim | Implementada | Pendente | Uniforme de guerra, ambos os braços estendidos e gesto de chuva de areia. |
| Gaara Beast Mode | 127 peças | Model RBXMX | Sim | Implementada | Pendente | Uniforme de guerra, bolsa e areia orbital, subida na nuvem, volta ao redor da vítima e transição de forma. |
| Shukaku | 126 peças | Model RBXMX | Sim | Implementada | Pendente | Rig próprio de criatura, garras assimétricas, apoio de peso, impulso, ondas simultâneas e transição de escala. |
| Haku Clássico | 72 peças | Model RBXMX | Sim | Implementada | Pendente | Traje clássico, guarda ofensiva, três agulhas na mão direita e acionamento do pulso. |
| Haku Ferida | 78 peças | Model RBXMX | Sim | Implementada | Pendente | Roupa rasgada, máscara quebrada na diagonal e passagem corporal entre dois espelhos seguida de soco. |
| Haku Edo Tensei | 81 peças | Model RBXMX | Sim | Implementada | Pendente | Máscara inteira numa mão junto ao rosto, braço avançado, três agulhas na outra mão e travessia com três lançamentos consecutivos. |
| Tsunade Senju | 79 peças | Model RBXMX | Sim | Implementada | Pendente | Traje Senju, salto e contato de cura com uma mão. |
| Tsunade Hokage | 77 peças | Model RBXMX | Sim | Implementada | Pendente | Traje Hokage, braço na cintura, salto com chute descendente e contato de cura. |
| Tsunade Guerra Ninja | 74 peças | Model RBXMX | Sim | Implementada | Pendente | Traje cinza sem casaco, marcas pretas e braço apoiado acima do cotovelo. Dois socos e cura com o braço em chakra. |

## Testes executados

- Testes/validar_partida132.py reabre o XML pelo Lune, simula a instalação duas vezes e desloca Gaara antes do primeiro carregamento. Compara nomes, cores, tamanhos, orientação, posição, materiais e vínculos das 1.392 peças. Cria cópias nas duas orientações com a escala de PosicoesArena. O R6 foi ensaiado com volumes das 12 peças após decodificação de 8.456 triângulos.
- A abertura com Dunas e Geleira usou Regras.selectWorlds e Regras.apply. Os dois lados receberam e invocaram Gaara. Foram verificados o gasto, a remoção da mão, o ataque e o abate. Oito combinações de ordem e mundos durante 13 rodadas cobriram as 14 cartas. Shukaku ficou fora da compra.
- Três partidas BotAI contra BotAI terminaram em 137 ações ao todo. A rotina de teste manteve cópias por UID e amostrou 20 contatos das esculturas. Lune substitui serviços, pivôs e escala. O teste exercita regras, modelos e controladores, sem executar o loop gráfico de Mesa3D ou a rede do Studio.
- Os testes de habilidades verificaram cura limitada ao PV faltante, banimento e restauração, transformação a seis de mana com preservação de UID, ataque duplo e rejeição de reenvio. Os testes de geometria avaliaram 18 sequências em 1.458 amostras e quatro proporções de retrato. Blender reabriu os 14 GLB com 28 clipes e a fonte do Sábio. O ensaio de proporções alternativas do R6 ainda indica risco de interpenetração com braços curtos. O R6 padrão passou.
- Compilação e análise estrita de 90 fontes distintas, 82 scripts no cliente e 28 no servidor. Na bateria herdada, 22 de 23 verificações passaram. validar_v0111.py realizou as quatro seções matemáticas e interrompeu a comparação histórica por ausência de Anime-Carss-v11-Fontes.zip. A entrega atual usa a v131 como referência de preservação.

## Reprodução e limites

Na raiz, com as dependências do projeto, Luau e Lune instalados, execute os comandos abaixo. O primeiro regenera o terceiro pacote se necessário.

```sh
python3 Testes/build_modelos.py
python3 Testes/validar_partida132.py
python3 Testes/validar_servidor.py
python3 Testes/validar_estudio.py
python3 Testes/empacotar.py
python3 Testes/validar_entrega.py ../AnimeCarss-v132-Fontes.zip ../Anime-Carss-v131-Fontes.zip
```

O mapa editável e o Roblox Studio não estavam disponíveis. Permanecem pendentes o Play no lugar real, o carregamento do Sábio sob as permissões da conta, cliques e toques, apoio dos pés, orientação, contorno, retratos, defesa de gelo, contatos, câmera, efeitos, som, retorno do controle após vitória, dois clientes e desempenho em celular e MX110. Siga o [guia](../GUIA.md) e execute TestsPartida com cartas e unidades visíveis. Nenhuma publicação externa foi feita.
