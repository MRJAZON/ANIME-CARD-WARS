# v138 — elenco completo, movimento corporal
Base local: v137, instalada e testada pelo proprietário. Em 22/12 o ataque
de Gaara Shippuden (v136) e de Naruto Base (v137) foram aprovados no Studio.
O Sábio é a referência original e o seu código/ativos permanecem intactos.
A v138 trabalha todas as demais formas por famílias, sem mudar os modelos,
texturas, mapa, efeitos, HUD, catálogo, dano ou servidor.

## Coreografias
| Forma | Corpo e técnica | Duração / contato (s) |
|---|---|---|
| Naruto Kurama 1 | Corrida, três arrancadas, mudança de direção, pernas e contrarrotação | 2,55 / 1,65 |
| Naruto Baryon | Torção a cada uma de três esferas, caudas com seguimento | 2,90 / 1,94 |
| Baryon banimento | Captura, alavanca com pernas, giro e arremesso | 3,30 / 2,22 |
| Gaara Ferido | Guarda ferida, peso desloca, joelhos flexionam, caixão/clench | 2,55 / 1,62 |
| Gaara Guerra | Abre a base, elevação dos braços/coluna, descida junto com a chuva | 2,65 / 1,70 |
| Gaara Beast | Nuvem orbita o alvo; corpo inclina nas curvas, pernas soltas | 3,20 / 2,20 |
| Beast transformação | Contorção e transferência de peso antes de manifestar Shukaku | 3,10 / 2,08 |
| Shukaku | Patas firmes, garras/cauda, três pulsos, peso de criatura | 3,45 / 2,43 |
| Haku Clássico | Passo lateral, quadril, estalo do punho e agulhas | 1,80 / 0,93 |
| Haku Ferida | Mergulho, travessia do espelho, saída inclinada e soco | 2,38 / 1,46 |
| Haku Edo | Três travessias com alturas e ângulos, máscara na mão | 2,90 / 1,96 |
| Tsunade Senju cura | Salto com giro, palma e absorção de pouso | 2,00 / 1,10 |
| Tsunade Hokage ataque | Chute de machado, elevação da perna e descarga no solo | 2,35 / 1,42 |
| Tsunade Hokage cura | Salto e movimento próprio de guarda/contato | 2,00 / 1,10 |
| Tsunade Guerra ataque | Dois socos contrastantes, rotação e transferência de peso | 2,72 / 1,76 |
| Tsunade Guerra cura | Chakra concentrado no braço, palma e retorno | 2,25 / 1,30 |

A preparação, impulso, contato e recuperação são específicos por forma.
Entrada/repouso/seleção/dano/derrota ganham poses corporais específicas,
mantendo os estados e transições existentes. Modo reduzido preservado; os
efeitos interpretam os mesmos pulsos e contatos lógicos, inclusive os dois
alvos de Shukaku. A nova camada reutiliza RigTropa e os módulos existentes:
AcaoCorporal138 (interpolação, IK de apoio, proteção de piso), cinco
Anim*138, despacho em Gestos/Encenacao. O relógio autoritativo não muda.
Não se reivindica que cada primeiro pulso seja dano extra.

## Testes executados
- 6.234 amostras direcionadas por família em vários ângulos/alvos:
  Naruto 798, Gaara 2.082, Haku 1.284, Tsunade 1.032, Shukaku 1.038.
- 1.424 quadros integrados, 18 ações (incluem as duas aprovadas).
  30/60 FPS determinístico; posições finitas, retornos, piso e contato;
  nenhuma colisão de caixas mão/antebraço/tórax na amostra integrada.
  Limite das caixas = 92% das dimensões; não garante cada vértice real.
- Regressões v136 Gaara (760 amostras) e v137 Naruto Base (480) passaram.
- 18 técnicas de FX nos limites 242/136; sem esferas na areia; 50 itens
  de regras e protocolo; identidade e compilação Luau passaram.
- Manifesto e XML com 95 scripts cliente e 28 servidor conferidos.
- Instalador do patch: rejeita versão diversa, copia 6 módulos novos,
  altera somente Gestos/Encenacao, verifica fonte e permite repetição.
- Pranchas derivadas de CFrames em render externo, não captura do Studio.
  A validação visual e multiplayer no motor está pendente para a v138.

## Integração
Importar AnimeCarss-Animacoes-v138.rbxmx dentro de AnimeCarssArenaV111
e executar APLICAR_v138.txt em Edit. Não substituir modelos, servidor,
nem GLBs v135/v136/v137. A pasta de fontes importadas é preservada em
ServerStorage após instalação. O repositório canônico pode aplicar o patch
de fonte e acrescentar os testes, regenerando o pacote cliente a partir
de IMPORTS.json. Nenhuma publicação externa nesta etapa.

## Homologação visual do proprietário
Em 22/12/2026 às 20:16 (Brasília), Yan confirmou que todas as animações v138 ficaram como desejava após testar no Studio. A revisão do Naruto Sábio (que não havia sido alterado na v138) passa para a v139. Isto confirma a aprovação estética, não a homologação de partidas online completas ou desempenho em todos os dispositivos.
