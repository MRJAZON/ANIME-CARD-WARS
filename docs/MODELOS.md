# Manifesto dos modelos

A [lista de materiais](../MODELOS.json) inclui o [Sábio recebido](../ModelosTropa/Naruto_Sage_R6.glb) e 26 modelos projetados a partir das imagens fornecidas. As 12 novas tropas T1 da v143 são construídas no cliente a partir de módulos nativos; o GLB de cabelos v143.3 adiciona as nove esculturas texturizadas sem substituir os pacotes anteriores. Consulte as [sete vistas por forma](REVISAO_3D.md).

Na v135 o servidor instala as 14 esculturas em `ReplicatedStorage/Assets/Troops/<chave>/Model/<modelo>`. A prioridade do material do lugar em ReplicatedStorage ou Workspace vale para o Sábio. Use um Model com Archivable habilitado, peças visíveis, texturas autorizadas e sem scripts. Forneça um Attachment AnimeFront ou calibre o atributo numérico AnimeYawDegrees. A frente lógica aponta para +Z. Consulte [a referência do Sábio](NARUTO_SAGE.md) para as articulações específicas do R6.

O Sábio tenta usar o modelo do lugar e depois a geometria incluída em SageDados se a experiência permitir EditableMesh. Consulte o [guia de importação](../GUIA.md). NarutoRig mantém a coreografia aprovada. Para as demais formas, MaterialTropa limita a altura, Figuras agrupa as peças reconhecidas e Retrato3D usa a mesma pose em mão e ficha. Modelos sem articulação precisam de preparação. Se o Sábio não puder ser carregado, há diagnóstico na ficha e na mesa. As peças nativas das demais chaves dispensam importação. Não há ilustrações estáticas como substitutas.

| ID | Variante | Mundo | Tipo | ATK / DEF / cura | Chave / modelo | Conferir em Play |
|---|---|---|---|---|---|---|
| `Akari@2:1` | Naruto Base | Pradaria | T1 | 3 / 3 / — | `NarutoBase` / `Naruto_Base` | Traje Shippuden, kunai, joelhos em guarda e animação de elevação por dois clones visuais com fumaça. |
| `Akari@2:2` | Naruto Sábio | Pradaria | T2 | 5 / 4 / — | `NarutoSage` / `Naruto_Sage_R6` | R6 recebido com braços inteiros, capa, cabelo, gola, bandana e pergaminho. Conferir a pose cruzada, contorno, ponto da palma e contato do Rasengan nos dois sentidos no Studio. |
| `Akari@2:3` | Naruto Kurama Modo 1 | Pradaria | T3 | 6 / 5 / — | `NarutoKurama1` / `Naruto_Kurama_1` | Forma dourada com face lisa e silhueta legível, palmas unidas, corrida e três deslocamentos com pós-imagens até o contato. |
| `Akari@2:4` | Naruto Baryon | Pradaria | T4 | 9 / 10 / — | `NarutoBaryon` / `Naruto_Baryon` | Mão direita enfaixada, caudas articuladas, lançamento das três esferas e captura por trás com arremesso. |
| `Akari@1:1` | Gaara Shippuden | Dunas | T1 | 4 / 3 / — | `GaaraShippuden` / `Gaara_Shippuden` | Rig de braços cruzados, extensão do braço e controle da crista de areia. |
| `Akari@1:2` | Gaara Ferido | Dunas | T2 | 4 / 5 / — | `GaaraFerido` / `Gaara_Ferido` | Face lisa, traje Shippuden rasgado, braço esquerdo diante do rosto, areia na base e gesto de fechamento do caixão de areia. |
| `Akari@1:3` | Gaara Guerra Ninja | Dunas | T3 | 5 / 5 / — | `GaaraGuerra` / `Gaara_Guerra` | Uniforme de guerra, ambos os braços estendidos e gesto de chuva de areia. |
| `Akari@1:4` | Gaara Beast Mode | Dunas | T4 | 7 / 7 / — | `GaaraBeast` / `Gaara_Beast` | Uniforme de guerra, bolsa e areia orbital, subida na nuvem, volta ao redor da vítima e transição de forma. |
| `Goro@6:1` | Haku Clássico | Geleira | T1 | 1 / 5 / — | `HakuClassico` / `Haku_Classico` | Traje clássico, guarda ofensiva, três agulhas na mão direita e acionamento do pulso. |
| `Goro@6:2` | Haku Ferida | Geleira | T2 | 2 / 6 / — | `HakuFerida` / `Haku_Ferida` | Roupa rasgada, máscara quebrada na diagonal e passagem corporal entre dois espelhos seguida de soco. |
| `Goro@6:3` | Haku Edo Tensei | Geleira | T3 | 2 / 8 / — | `HakuEdo` / `Haku_Edo_Tensei` | Máscara inteira numa mão junto ao rosto, braço avançado, três agulhas na outra mão e travessia com três lançamentos consecutivos. |
| `Yuna@5:1` | Tsunade Senju | Bosque | T1 | 0 / 4 / 3 | `TsunadeSenju` / `Tsunade_Senju` | Traje Senju, salto e contato de cura com uma mão. |
| `Yuna@5:2` | Tsunade Hokage | Bosque | T2 | 2 / 4 / 4 | `TsunadeHokage` / `Tsunade_Hokage` | Traje Hokage, braço na cintura, salto com chute descendente e contato de cura. |
| `Yuna@5:3` | Tsunade Guerra Ninja | Bosque | T3 | 3 / 4 / 6 | `TsunadeGuerra` / `Tsunade_Guerra` | Traje cinza sem casaco, marcas pretas e braço apoiado acima do cotovelo. Dois socos e cura com o braço em chakra. |
| `FormaShukaku` | Shukaku | Dunas | Forma · 6 mana | 6 / 14 / — | `Shukaku` / `Shukaku` | Rig próprio de criatura, garras assimétricas, apoio de peso, impulso, ondas simultâneas e transição de escala. |
| `Teuchi@2:1` | Teuchi no Ichiraku | Pradaria | T1 | 1 / 5 / — | `TeuchiIchiraku` / `Teuchi_Ichiraku` | Restaurante Ichiraku: ramen de escudo e pedra de ataque. |
| `Sasori@1:1` | Sasori Marionnette | Dunas | T1 | 2 / 6 / — | `SasoriMarionnette` / `Sasori_Marionnette` | Hiruko; salto, cauda articulada e defesa da marionete. |
| `KillerBee@6:1` | Killer Bee Shippuden | Geleira | T1 | 4 / 4 / — | `KillerBeeShippuden` / `KillerBee_Shippuden` | Corpo robusto, espadas e giro de breakdance. |
| `Jiraya@5:1` | Jiraya Clássico | Bosque | T1 | 3 / 3 / — | `JirayaClassico` / `Jiraya_Classico` | Três saltos alternados e Rasengan de duas mãos. |
| `Sasuke@8:1` | Sasuke Shippuden | Rochoso | T1 | 5 / 2 / — | `SasukeShippuden` / `Sasuke_Shippuden` | Raikiri com avanço rápido, raios e impacto monocromático. |
| `Tobi@8:1` | Tobi  | Rochoso | T1 | 4 / 3 / — | `Tobi` / `Tobi` | Máscara espiral, giro do braço e passagem dimensional. |
| `Konan@7:1` | Konan Shippuden | Céu | T1 | 4 / 3 / — | `KonanShippuden` / `Konan_Shippuden` | Manto da Akatsuki, flor no cabelo e rajada de papel. |
| `Kaguya@7:1` | Kaguya Otsutsuki | Céu | T1 | 0 / 4 / — | `KaguyaOtsutsuki` / `Kaguya_Otsutsuki` | Levita, cabelo longo e aura verde de buff. |
| `Shikamaru@4:1` | Shikamaru Shippuden | Noite Escura | T1 | 0 / 4 / — | `ShikamaruShippuden` / `Shikamaru_Shippuden` | Rabo de cabelo, guarda pensativa e possessão sustentada. |
| `Hashirama@4:1` | Hashirama  | Noite Escura | T1 | 1 / 6 / — | `Hashirama` / `Hashirama` | Armadura antiga, raiz pontiaguda e muralha de madeira. |
| `Madara@3:1` | Madara Uchiha | Inferno | T1 | 5 / 2 / — | `MadaraUchiha` / `Madara_Uchiha` | Armadura antiga, mechas longas e jutsu bola de fogo. |
| `Orochimaru@3:1` | Orochimaru  | Inferno | T1 | 4 / 3 / — | `Orochimaru` / `Orochimaru` | Túnica clássica, corda roxa e braço serpentiforme. |

As chaves de visual são independentes de série e terreno. Os nomes novos são a convenção adotada nesta integração. Para alterá-los, edite Fonte/Elenco.luau, confira CatalogoVisual e volte a executar `python3 Testes/manifesto.py` e `python3 Testes/build_imports.py`. Os arquivos de manifestação são gerados, sem alterar o lugar.
