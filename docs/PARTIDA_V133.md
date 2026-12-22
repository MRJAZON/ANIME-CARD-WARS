# v133 — revisão visual das tropas jogáveis

Base: o arquivo original AnimeCarss-v132-Fontes.zip enviado pelo titular. Nenhuma mudança publicada externamente; a main e os PRs não foram alterados. A versão é entregue como pacote importável no mapa existente.

## Diagnóstico
As capturas do usuário mostravam Tsunade com olhos/sobrancelhas/boca no tabuleiro e na carta, e soldados genéricos com braços finos. O mesmo gerador Originais3D/esculpir.py produzia as duas cópias. O tórax central media 82×77×48, enquanto o antebraço media 27×40×32; havia feições como peças em Head. Figuras.luau também adicionava olhos em soldados genéricos. Movimentos.luau definia ataques de 1,4–2,95 s, cura de 1,68 s e especial de 2,45 s. Eram tempos reais curtos, não um problema de velocidade global. A entrada de uma unidade podia ser abreviada pelo próximo comando após 0,44 s.

## Correções
- Corpo compartilhado em Originais3D/corpo_roblox.py, regenerado nas 13 formas humanoides. Ombros, mangas, antebraços, mãos e pernas foram alargados; a cabeça deixou de dominar a silhueta. Remoção das peças de feições, sem apagar roupas, cabaça, cabelo, bandana e máscaras físicas. Tsunade Senju e Gaara Shippuden foram os primeiros casos de conferência. A geometria da criatura Shukaku permanece própria; a matriz original do Sábio e seus arquivos GLB, Blender, pose e Rasengan não foram trocados. A réplica do Sábio tira somente decals faciais explicitamente nomeados, sem alterar a matriz.
- Soldados genéricos de outros mundos usam a mesma proporção aproximada; o avatar temporário do duelista, e o avatar de conta, não foram remodelados.
- Gestos, Encenacao e Efeitos3D revisados: braço cruzado, mãos juntas, respiração, redução de respiração durante ação, contato das mãos na cura, clone com aproximação/elevação/impulso/arremesso, pulsos e retorno da câmera; tempos prolongados por forma. Os deslocamentos instantâneos continuam distintos. O jogador recebe um único resultado do servidor por ação.
- Mesa3D retém a apresentação até o contato e a recuperação; entrada agora tem 1,2 s, reação 0,58 s, morte 1,12 s. Em modo reduzido a apresentação continua curta e estável.
- Pacote de modelos v133 versionado na preparação e no carregamento do cliente para não aceitar recursos v132 como se fossem novos. A cópia nativa local tem a mesma geometria caso o pacote não tenha replicado. O cliente não exige upload de GLBs externos.

## Duração das ações (s, modo normal)
| Forma | Antes | v133 |
|---|---:|---:|
| Naruto Base | 2,44 | 4,30 |
| Naruto Sábio | 4,50 | 4,50 |
| Naruto Kurama 1 | 2,54 | 4,40 |
| Naruto Baryon | 2,12 | 4,55 |
| Gaara Shippuden | 1,57 | 3,05 |
| Gaara Ferido | 2,14 | 4,20 |
| Gaara Guerra Ninja | 2,27 | 4,25 |
| Gaara Beast Mode | 2,80 | 4,85 |
| Shukaku | 2,52 | 5,25 |
| Haku Clássico | 1,40 | 2,90 |
| Haku Ferida | 2,02 | 4,10 |
| Haku Edo Tensei | 2,95 | 4,85 |
| Tsunade Senju (cura) | 1,68 | 3,20 |
| Tsunade Hokage (ataque/cura) | 1,87 / 1,68 | 3,65 / 3,20 |
| Tsunade Guerra Ninja (ataque/cura) | 2,20 / 1,68 | 4,25 / 3,48 |
| Especial de Baryon | 2,45 | 5,20 |
| Transformação | 2,28 | 5,00 |

## Verificações
- Luau CLI: 50 resultados de testes de regras, habilidades, fusão, protocolo, privacidade, RPC e simulações.
- Lune: reabertura dos modelos XML, instalação, 1.089 peças das 14 matrizes, carta/campo, duas orientações, 14 cartas elegíveis e Shukaku exclusivo, 3 partidas completas BotAI × BotAI, 137 ações. A mesma geometria é clonada em ambos os contextos.
- Teste novo de identidade: larguras e formas da base, nenhuma peça facial humanoide, soldado antigo sem feições, respiração de 3,5–5 s, ações com amostragem 30/60 FPS, pulsos e retorno; comparação byte a byte dos módulos centrais de regras/contrato e arquivos do Naruto Sábio.
- 18 sequências, 1.458 amostras de movimentos, efeitos e enquadramentos. Distância mão/alvo no contato das três curas inferior a 0,52. Malhas GLB e clipes exportados. Prévia externa produzida a partir dos CFrames de Luau, não do Studio.
- **Pendente:** execução real no Roblox Studio do usuário. Ainda não se pode declarar aprovação visual, ausência de todas as interseções, desempenho no notebook/celular ou funcionamento dos dois clientes Roblox. A validação em Lune não substitui essa etapa.
- Nenhuma alteração autoritativa em regras, atributos, custos, dano, oportunidade de uso de habilidade, banimento, transformação, mana, mapa ou HUD. A entrega inclui os módulos visuais de instalação no servidor, não uma nova arquitetura de gameplay.

## Instalação
Ver [guia](../GUIA.md). Desative os scripts antigos, retire o pacote AnimeCarssModelosV132 e importe as três pastas v133 em uma cópia do projeto. Mantenha o Naruto_Sage_R6 original e o mapa. Jogue primeiro com Dunas/Geleira e depois Bosque/Pradaria. Compare foto 1 (mesa), foto 2 (Tsunade + retrato) em Play; corpo maior, sem rosto e ações mais legíveis.

Análise de tipos: Luau-LSP 1.71.0 com definições oficiais Roblox, compilador Luau 0.751; 90 fontes distintos compilados e analisados sem erros. Ensaios de controles do Studio auxiliar, com serviços simulados, passaram nas 15 formas (não é Play). Os arquivos originais do Sábio foram conferidos por SHA-256. Pacote atual contém os dados da partida, fontes autorizadas e derivados atualizados.
