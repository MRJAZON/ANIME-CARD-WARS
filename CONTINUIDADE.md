# Continuidade v145 — 23/12/2026

Base integrada de desenvolvimento v145. Cabelos/animações v143.3 aprovados no Studio; v144 aros/indicadores e v145 balanceamento exigem homologação. Não confundir esta cópia de código com o lugar do usuário: o cenário holográfico editado diretamente no Studio por Codex ainda precisa ser exportado. Não substituir o cenário local para aplicar o patch de regras.

Próximo trabalho: usuário está escrevendo as fichas T2 das 12 famílias novas. Aprovou manter mundos até haver mais tropas, manter ganhos de mana atuais e focar elenco antes de decks por mundo, lobby, história, loja, moeda. Não criar novas formas nem números definitivos sem fichas/aprovação. A simulação v145 mostra melhoria global de iniciativa, mas espelhos ainda favorecem P2; validar em duelos reais.

Referências: docs/BALANCEAMENTO_V145.md, docs/SIMULACOES_V145.tsv, docs/REVISAO_V143.3.md, docs/REVISAO_V144.md.

## Histórico anterior

# Continuidade de ANIME CARD WARS

## Histórico · v120

A branch de trabalho é `feat/hud-retratos-3d`, derivada de `feat/partida-anime` em 6a4b945. O estado mais recente está no fim deste arquivo. Os caminhos de recuperação abaixo são referências históricas a backups locais, não arquivos publicados. As primeiras seções preservam o histórico. Consulte [GUIA.md](GUIA.md), [relatório v120](docs/RELATORIO_HUD.md), [material por forma](docs/REVISAO_3D.md) e [testes](docs/RESULTADOS_HUD.txt). Nada publicado. Para importar use os dois arquivos com sufixo v120.

## Histórico da partida e entregas anteriores

Branch local feat/partida-anime a partir de 5c0182b. Nada publicado. O diagnóstico original está em docs/INVENTARIO.md. Os pedidos integrais e o estado anterior à retomada estão na cópia externa ao repositório em Recuperacao/antes-da-retomada.tar.gz, conferida com tar e SHA-256. Contém .git, índice, fontes, não rastreados e scripts auxiliares. Extraia em outra pasta para comparar, preservando a cópia de trabalho.

## Ponto 0 · retomada

- [x] 22 arquivos modificados sem stage, 31 novos, 20 GLB ambientais preservados. Comparação inicial em Recuperacao/parcial.diff. Testes de servidor 27/27 e compilação passaram.
- [x] ArteArena com os vetores e PNG, ArteDados, ArteHUD, MaterialTropa. Dados iniciais de Pradaria e Dunas em Elenco. Combate, Habilidades, MatchRPC e Regras com identidade por invocação, resultados e reservas. Mesa, PosicoesArena e SlotFeedback em integração.
- [!] Os RBXMX ainda representam 5c0182b. O cliente antigo não envia UID nem hidrata ausências. Não instalar este ponto.
- [~] Ligar seleção, mana, cartas, histórico e impacto, validar geometria e fluxo inicial. Preservar pose e tempo do Sábio.
- [ ] Completar demais famílias, transformação exclusiva, bot, cenário de teste privado e resolução visual de cada alvo.
- [ ] Validar servidor, RPC, orientação, interação, câmera e pacotes. Simular partidas invertidas, revisar, gerar relatório, manifesto e guia em português.
- [ ] Aprovação visual no Studio, equipamento real e dois clientes dependem do motor. O pacote não contém modelos de franquia.

## Ponto 1 · Pradaria e Dunas

- [x] Anterior em 6f5e167. Duelo.client, Alvos e Inspecao passaram a enviar uid e confirmar os destinos validados. AnimeUI, Mao3D, ArteHUD, marcador de gasto, galeria, cartas e histórico ligados. Mesa3D, Impactos e CameraAtaque trabalham com resultados por destino, dano efetivo, opção de câmera fixa e limpeza.
- [x] Cenário offline de abertura Pradaria/Dunas, fusão, invocação, dois toques e dano de 3 em alvo com 3 PV. TestsInteracao e TestsProtocoloDuelo passaram. As texturas decodificaram. A primeira prova de geometria detectou sobreposição, reajustei os botões e repeti com sucesso 288 casos incluindo retrato. Corrigida também a conversão de AnimationConstraint da réplica para usar Attachments. Análise estática com definições Roblox sem erro de tipo.
- [~] O teste de geometria é matemático. Ainda falta ver a silhueta, mão e contato reais no Studio. Próximo ponto é completar Elenco, BotAI e testes das habilidades.

## Ponto 2 · elenco e habilidades

- [x] Ponto anterior 6609720. Elenco tem 14 cartas e uma forma, com IDs de Arena e fusões explícitas. Removidos somente os destinos provisórios Goro@6:4 e Yuna@5:4. O giro busca outra família do mesmo terreno. Habilidades centraliza valores.
- [x] BotAI, CenarioLocal e Servidor.server ligados. O atributo booleano CenarioLocal em Servidor só opera em Studio no Duelo local da Arena. TestesHabilidades, TestsFusao, TestsMatchRPC, TestsInteracao e protocolo executados pelo validador de servidor. Passaram 46 itens, incluindo rodada 9 a 14 real pelas regras, proteção, duas frentes, cura limitada e repetição de pedidos.
- [~] Próximos passos incluem simulações com lados invertidos, verificação visual offline, efeitos de contato, revisão das entradas RPC e da limpeza, pacotes finais e documentação.

## Ponto 3 · apresentação e medições

- [x] Ponto anterior 22c71a0. Simulações reproduzíveis em Testes/simular.py e docs/SIMULACAO.csv. 100 duelos naturais e 100 no cenário tardio. Primeiro assento venceu 95 e 99 respectivamente. Nenhuma mudança de custo ou dano.
- [x] Removido o cabeçalho opcional de XML no gerador, que impedia a leitura pelo Lune. O validador de apresentação extrai os scripts de cada pacote e executa as provas matemáticas. Os métodos ausentes de pivô e escala foram adaptados para o R6 sintético. Validadores antigos de fusão, Sábio e exclusão ajustados ao novo catálogo e à escala.
- [~] Coreografias e Impactos separam pulsos, gelo, areia, sequência de contatos e reação. Audio contém cinco efeitos WAV originais, opcionais. O avatar, o material das tropas e a articulação específica de cada variante dependem dos recursos do proprietário.
- [ ] Segunda revisão de interação e de interrupções. Manifesto, documentação de instalação e pacote final.

## Ponto 4 · revisão da interface e da integração

- [x] Ponto anterior f708bb6. A mão, o arraste, a fusão e Ver ficha usam a mesma face 5 por 7. Esc, Cancelar e Mapa interrompem a apresentação sem reenviar a ação. Revisados Duelo, Mao3D, NarutoRig, Rasengan, seleção dupla, confirmação aliada e descarte de chamadas atrasadas.
- [x] MatchRPC recusa campos desconhecidos. TestsMatchRPC compara resultados nos dois assentos e TestsInteracao verifica desmarcação e troca de UID. Passaram 49 itens. Testes/analisar.py conferiu os 73 fontes com definições Roblox e as duas árvores de importação. Mesa.server é auxiliar opcional e permanece fora dos imports.
- [x] PrepararTropas lê todo o Elenco. Testes/validar_apresentacao.py verificou os 15 caminhos com caixas sem tocar nos originais. Os SVG e PNG regenerados permaneceram iguais. As quatro dimensões simuladas constam do relatório.
- [ ] Gerar manifesto, guia e relatório, reconferir os pacotes, testes e entregáveis. Ainda é necessário validar a experiência no Studio.

## Ponto 5 · manifesto e cenários adicionais

- [x] Ponto anterior 9e6a211. Testes/manifesto.py executa o catálogo para gerar MODELOS.json e docs/MODELOS.md. Testes/empacotar.py recusa divergência. Cards pequenos priorizam custo, família, tipo e atributos. A opção Câmera fixa também mantém a vista durante a inspeção.
- [x] TestsHabilidades passou nos dois sentidos com o Sábio, três contatos contra Haku e dois contra uma tropa de 2 PV. Total de 50 itens. A suíte de apresentação também construiu as alternativas de imagem com gradientes nativos. A repetição da simulação produziu CSV idêntico.
- [!] O teste validar_v0111 continua sem a referência externa Anime-Carss-v11-Fontes.zip. As quatro seções matemáticas passam e a comparação histórica fica bloqueada.

## Ponto 6 · entrega local

- [x] Ponto anterior 9e9c678. A ponta de feat/partida-anime reúne os dois pacotes atuais, os fontes e os documentos. Consulte GUIA.md, docs/RELATORIO.md para os dez itens da entrega, docs/ARQUIVOS.md para a lista de arquivos, docs/PARTIDA.md para as regras e docs/MODELOS.md para as dependências visuais. GUIA-ANTERIOR.md preserva o texto de instalação da base.
- [x] Executados compilação, análise de tipos, conferência de imports, manifesto, servidor, apresentação, pose, geometria, versões anteriores e simulação. Saídas em docs/RESULTADOS.txt e docs/SIMULACAO.csv. O ZIP esperado é Anime-Carss-v111-Fontes.zip.
- [!] A v0.11.1 não tem o ZIP externo da v0.11 para a última comparação. Em 844×390 com dois mundos a largura projetada ficou em 61,3%. O primeiro assento venceu 95 de 100 partidas normais. Não houve mudança de balanceamento.
- [~] Conferir o modelo aprovado no lugar. Para as outras variantes, integrar os materiais e o movimento de cada esqueleto quando os arquivos autorizados estiverem disponíveis. Vincular os cinco áudios se desejado.
- [ ] Studio em cópia do mapa. Importar cliente e servidor juntos, validar primeiro a abertura Pradaria/Dunas e o contato do Sábio nos dois lados, depois cenário CenarioLocal, emulador, rotação, dois clientes, interrupção, restauração de controles e medição de desempenho. Registrar capturas e medições reais.

### Retomar em outra pasta

A referência de entrega está em Recuperacao/PONTOS.txt. O bundle contém o histórico completo da branch local. Para testar uma restauração sem alterar o diretório em uso, escolha um nome de pasta novo.

```sh
git bundle verify Recuperacao/Anime-Card-Wars.bundle
git clone --branch feat/partida-anime Recuperacao/Anime-Card-Wars.bundle outra-copia
cd outra-copia
git status --short --branch
python3 Testes/build_imports.py --check
```

A verificação do bundle com git bundle verify deve ser feita dentro de um repositório Git. A clonagem em pasta nova pode partir de fora dele. Para conferir os arquivos de recuperação, execute sha256sum -c Recuperacao/entrega.sha256 a partir de /workspace. A cópia anterior à retomada é separada do bundle. Para mudanças novas, edite Fonte, atualize MODELOS.json com Testes/manifesto.py, gere os pacotes por Testes/build_imports.py e empacote com Testes/empacotar.py. Os comandos de teste estão no relatório.

## Atualização de HUD e retratos · ponto de partida 6a4b945

- [x] Branch feat/hud-retratos-3d criada a partir de feat/partida-anime. Os 197 arquivos do ZIP anterior conferem byte a byte. Backup, bundle e SHA-256 anteriores preservados em Recuperacao. Sem alterações locais ao iniciar. Pedido integral em Anime-Card-Wars-Prompt-Completo-3D-HUD.md.
- [x] GUIA, CORRECOES_V111, NARUTO_SAGE, IMPORTS, ArteArena/Mana, ArteHUD e dados inspecionados. Existem os módulos da Arena, 20 GLB ambientais e nenhum GLB de tropa, ZIP de retratos ou arquivo do lugar. Blender disponível, Studio ausente. Preservar o Sábio com AnimeFront, AnimeJoint e AnimeRightHand quando houver o R6.
- [x] Antes das mudanças, compilação, tipos, imports, manifesto, 50 itens Luau, pose, simulação, câmera e Lune passaram. validar_v0111 segue sem o arquivo da v0.11. Logs em scratch/hud-antes.
- [x] Fluxo atual em Duelo, Alvos, Regras, ProtocoloDuelo, MatchRPC, Combate e Mesa3D. O autor recebe o evento da ação, o rival lê revisões contíguas. A mão redesenhava réplicas pela posição e animava só miniaturas, a inspeção da mão era estática e a de campo tinha as faixas da captura. O Sábio usa ciclo 3,6 s e impacto em 3,2 s. A câmera usava .012 de margem superior sem espaço para a rodada central.
- [ ] Integrar o tema comum, a inspeção única e o controlador compartilhado. Rever cada forma e o contrato de impactos, executar os testes e gerar novas importações.

## Atualização 3D · retomada em 6adf212

- [x] Após a primeira verificação o proprietário forneceu o ZIP de retratos e o GLB. Os três fontes originais e Naruto_Sage_R6.glb entraram em ca47cf6. O GLB enviado à parte é idêntico ao interno. Não foram fornecidas as outras 14 variantes. As instruções de ausência do Sábio nas seções anteriores são históricas.
- [x] Em feat/hud-retratos-3d, antes de editar, conferi os 9 modificados e 71 novos, salvei Recuperacao/hud-antes-de-retomar.tar.gz com .git, anexos e auxiliares. Comparei o conteúdo com tar e gravei hud-antes.sha256. Ponto Git 6adf212. Inclui ModelosTropa, a animação .blend, UV, paleta, as 12 malhas e 8.456 triângulos fornecidos, geradores, ícones, fontes e o tema em integração. Os RBXMX deste ponto ainda são antigos.
- [~] Corrigir os nomes das cores em AnimeUI, integrar retratos simultâneos, painéis e barras, testar as mensagens por alvo e verificar a composição com a malha real. Concluir manifesto e entrega em pacotes novos.

### Ponto de controle · mão, inspeção e câmera

- [x] AnimeUI usa as cores do tema. Mao3D e Inspecao usam Retrato3D, com fases por cópia, diagnóstico, câmera de referência e contorno no ViewportFrame. O cancelamento de alvo reabre a ficha se a revisão e a tropa ainda forem as mesmas. Removida a grade Posições. Placar espelhado, rodada central, saldo e confirmar ligados a Duelo.
- [x] Os RBXMX passaram a v120 para manter o ZIP v111 intacto. Os nomes das pastas internas V111 foram mantidos por compatibilidade. Regeração com 28 e 70 scripts, compilação, tipos e prova Lune. O teste revelou a perda de largura causada pela reserva do placar, corrigida com inclinação por largura e proporção. Os 288 casos são de projeção matemática. Conferir a oclusão entre fileiras em aparelho.
- [ ] Marcadores, resultados, prova gráfica, revisão das 15 chaves, pacote final.

### Ponto de controle · resultados e prova 3D

- [x] Movimentos registra os estados de cada ficha e os tempos usados pela mesa, incluindo a sequência preservada do Sábio. Resultado de sorte por destinatário. Ataques de múltiplos pulsos continuam causando uma única perda por alvo. Ampulheta própria em SlotFeedback. Adicionada a transição da carta para a peça no contato da invocação.
- [x] validar_atualizacao.py fechou uma partida pela API na revisão 17. Pradaria e Dunas, fusão de Naruto Base e Rei, sobra de 1 mana após invocar, troca do alvo direto, expansão na R5 e derrota. Outra execução chegou à R9. Confirmados 38 casos de tempo e crítico/esquiva simultâneos.
- [x] Blender reabriu o arquivo com 12 objetos animados, 8.456 faces, textura interna e 181 quadros a 20 Hz. ArteHUD/estudo.py e ver_pose.py renderizam o GLB com os CFrames da amostragem. A frente do GLB é lisa abaixo da bandana, sem olhos ou boca. Preservada como entregue. Revisados Painel-e-cartas.png, Tipografia.png e quadro de contato de Sage-R6.mp4. São provas externas ao Studio.
- [ ] Prova de carga, matriz de revisão, instruções, execução final e ZIP.

### Ponto de controle · dez segundos de repouso

- [x] Testes/carga_mao.py usa as dimensões e as etiquetas do Sábio. A prova em 14 réplicas durante 301 instantes mostrou margem superior mínima de 3,14%. Ajustado Retrato3D, nova margem de 8,11–11,39% com pés e câmera estáveis. O teste mede separadamente 300 lotes de N.pose.
- [x] TestsRetratos no pacote cliente mede 10 segundos reais no Studio, duas cópias, ficha da mão, inspeção da transformação e descarte. Execução pendente. O HUD agora mantém a reserva acima da folha móvel e informa recarga ou saldo. Validados no Lune o caminho sem EditableImage em oito molduras e a reserva em 9, 10 e 100. Tipos com 80 fontes e RBXMX com 28 e 72 scripts.
- [ ] Atualizar manifesto, guia e resultados, repetir testes e guardar bundle.

### Ponto de controle · revisão das malhas e da entrega

- [x] Em Blender, o teste de triângulos revelou contato de RightArm e Cloak em 25 dos 181 quadros. O atributo opcional AnimeCapeClearance limita somente o trecho negativo da oscilação da capa do GLB empacotado. As 181 amostras conferem com a versão anterior em tudo exceto Cloak e CloakBack. Nova prova com zero interseções nos 13 pares verificados. Regerados Blender, poses, MP4 e pacote cliente. O GLB do usuário e os rigs existentes sem o atributo conservam os valores anteriores.
- [x] Testes/manifesto.py gera MODELOS.json e docs/MODELOS.md e docs/REVISAO_3D.md. GUIA.md informa instalação dos dois pacotes, diagnóstico, GLB separado, CenarioLocal e testes de cliente. Foram mantidos os documentos de origem com indicação de sua época.
- [x] Bateria em scratch/hud-final. As duas importações, tipos, validação de servidor, Lune, regras, casos de pose e comparação das 200 partidas passaram. validar_v0111.py continua sem a referência histórica Anime-Carss-v11-Fontes.zip. A comparação com a v111 será feita à parte no ZIP final.
- [ ] Consolidar relatório, executar Testes/validar_entrega.py e conferir o bundle.

## Entrega v120 · pontos e próxima ação

| Ponto | Conteúdo |
|---|---|
| 77f9304 | Diagnóstico da base e testes prévios |
| ca47cf6 | Fontes de retratos e GLB originais |
| 6adf212 | Estado parcial preservado antes da retomada |
| f98b877 | HUD, mão, inspeção e câmera |
| 1b0f91e | Marcadores, sorte e estudo gráfico |
| e26014b | Provas de carga, recorte e cliente |
| e5141c8 | Calibração da capa, revisão de triângulos, manifesto e guia |

- [x] Teste adicional de conteúdo em Testes/validar_fichas.py com consultas reais de opções. Confere também a inspeção de Shukaku após a transformação e na rodada seguinte, sem simular a malha ausente.
- [x] docs/RELATORIO_HUD.md e docs/RESULTADOS_HUD.txt consolidam o que foi medido. Os pacotes gerados e o ZIP Anime-Carss-v120-Fontes.zip foram comparados com a árvore de trabalho. São 286 arquivos, incluindo os 25 pares de recursos, GLB, Blender, vídeo e fontes. Os 197 caminhos da base estão representados com a troca de sufixo nos dois RBXMX. Desses, 160 arquivos permanecem iguais byte a byte. Os originais v111 e a cópia anterior à retomada permanecem separados.
- [x] A recuperação Git da entrega fica em Recuperacao/HUD-v120.bundle, com lista em HUD-pontos.txt. Para conferir, use git bundle verify dentro do repositório e, em /workspace, sha256sum -c Recuperacao/HUD-v120.sha256. Para restaurar em pasta nova use git clone -b feat/hud-retratos-3d Recuperacao/HUD-v120.bundle ACW-restaurado.
- [ ] Próxima ação no Studio. Importar os dois v120 em uma cópia do mapa, habilitar CenarioLocal no Script Servidor e conferir a rodada 12. Começar pelo Sábio em ambos os lados e pelo teste de duas cópias. Validar a interação das fileiras em 844×390, giro de tela, toque, controle, câmera, limpeza, som e dois clientes. Salvar as capturas indicadas no guia.
- [ ] Para as outras 14 chaves, receber os materiais autorizados de MODELOS.json e mapear juntas, adereços e coreografias específicas. A malha do Sábio não serve como substituição dessas formas. Se aparecer o arquivo histórico Anime-Carss-v11-Fontes.zip, repetir Testes/validar_v0111.py em seu contexto original.

## Estúdio e animações 3D · base v120

- Fases 1–2. Estado limpo em 7608a67, branch de recuperação recuperacao/v120-antes-estudio-3d e ../Recuperacao/Antes-Estudio-3D.bundle verificado antes da edição. Mantida feat/hud-retratos-3d. Conferidos módulos de apresentação e registro, importações, arquivos disponíveis, retratos, animação e testes. Nenhuma mudança de regras prevista.
- Há um GLB de tropa do proprietário em ModelosTropa, sua preparação para Studio e o Blender com 181 quadros. Os outros 20 GLB são de ambiente. Não foram localizados outros modelos de franquia no workspace, anexos ou Drive. O local do usuário só pode ser conferido no Studio. NarutoRig mantém os ombros rígidos, a pose cruzada e o ponto da palma. Cinematica marca 3,2 s em 4,5 s. CameraAtaque acompanha o movimento. Sem interseção nos 13 pares examinados no Blender. Lune confirmou margem de cabelo de 8,11–11,39%, pés e câmera estáveis em 14 cópias. validar_atualizacao e build_imports --check passaram.
- Próximo passo, fases 3–5. Ampliar articulação dos demais materiais em réplicas e criar um alvo original para os ensaios. Não atribuir o alvo a uma carta ou inventar modelo ausente.

### Fases 3–5 · modelo e juntas

RigTropa e Gestos compõem as transformações desde a pose de referência, com grupos para tronco, pescoço, cabeça, roupas, armas, membros, garras e caudas. Figuras mantém o ramo NarutoRig e integra as demais cópias. MaterialTropa remove scripts e vínculos físicos nas cópias. TropasAnime limita buscas no mapa. AlvoTreino é um robô próprio para testes. Testes/bancada.py confirmou 20 juntas virtuais, pés fixos em 300 amostras e alinhamento da palma sem deriva. Análise de tipos passou. As poses dos materiais que faltam precisam de calibração nos modelos reais. Próximo passo, trajetórias, efeitos e câmera. Pacotes ainda da v120.

### Retomada em 2df1b52 · fases 4–8
- Backup integral antes de editar, comparado com tar e com SHA-256 em Recuperacao/Retomada-2df1b52.tar.gz e .sha256. Branch mantida. e580beb registra exatamente os três arquivos que estavam fora do índice, Encenacao, OriginaisDados e esculpir.py.
- Proprietário confirmou que só tinha o Sábio. O projeto conserva essa malha e as fichas lógicas. Para as 14 chaves sem material, as esculturas independentes de Íris, Dário, Talos, Nix e Maíra são artes autorais, não réplicas das franquias. Originais e MaterialTropa entregam peças Roblox com poses, pivôs e emissão. TropasAnime dá prioridade a modelos válidos do proprietário. Regeneração determinística com 1.107 peças. Lune instanciou todas, 22–35 juntas por réplica.
- Encenacao, Efeitos3D e Direcao3D ligados à Mesa3D. Efeitos em lotes reutilizáveis. Impactos usa proximidade e salto dos valores. Transformação confere também a identidade do modelo. Tipos passaram em 88 fontes, sem alterações de regras.
- Próximos passos. Calibrar poses, enquadramento, inspeção, ferramenta privativa de desenvolvimento e realizar provas renderizadas. Regerar pacotes, testar e documentar. RBXMX ainda v120.

### Fases 9 e 10 · retrato e bancada
- Retrato3D calcula a extensão orientada de cabeça e cabelo, mantém o relógio compartilhado, respeita rolagem nas duas direções e aumenta a luz ao selecionar. Gestos ajusta cotovelos e pulsos. CharacterPreviewStudio é um ModuleScript de cliente restrito por RunService no Play, com menu de 15 opções, alvo adicional, câmera, repetição, velocidades e retrato com o mesmo relógio. Abrir fora da mesa com require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.CharacterPreviewStudio).open().
- Originais3D/exportar.py executa os controladores no Lune e exporta GLB hierárquico com dois clipes. render.py gera pranchas e vídeo EGL. Primeira inspeção encontrou o ângulo de duas armas e um quadro invisível na travessia dos espelhos. Correções em revisão. Em seguida executar novamente exportação, testes e embalagem. As prévias não são capturas do Studio.

### Fase 11 · inspeção e verificações
- Ponto 9bf45af com gerador de GLB, retratos e bancada. Modelos processados em Originais3D/Malhas, amostras de Luau em Amostras e imagens de sete vistas em Previas, incluindo vídeo externo de 25 segundos. Regeneração em ordem com esculpir.py, exportar.py e render.py. Usar Python 3, Lune, dependências de requirements.txt, EGL e FFmpeg.
- Testes/validar_estudio.py confirmou 18 sequências autorais em 1.458 instantes, 14 GLB, dois clipes por arquivo e 35.600 triângulos. Testes/validar_controles.py verificou o módulo do estúdio com serviços simulados, 15 opções, troca, descarte, HUD e câmera. Para o R6 o teste de controles usa as caixas dimensionais da malha. Testes/conferir_glb.py reabriu os 14 arquivos em Blender. O recorte mínimo selecionado subiu de 0,33% para 6,18% depois do ajuste. Os vídeos prévios na primeira execução tinham ficado incompletos no desaparecimento da travessia. A versão corrigida decodifica integralmente.
- Manifesto e revisão por forma distinguem as artes autorais do material de franquia. Pacotes v130 gerados com 28 e 81 scripts e nomes V111 preservados. Validar pacote com ZIP v120 e v111. A única falha da bateria inicial foi a referência v11 ausente no teste histórico. Nenhuma execução no Roblox Studio. Próxima etapa, guia, validação final e recuperação.

### Fase 12 · entrega v130
- [x] Em 088b5c9 ficaram os arquivos binários, a tabela das 15 fichas, a ferramenta e as provas. A última revisão ampliou o teste dos retratos para as proporções 0,76, 0,96, 1,10 e 1,78. A câmera recua nas áreas estreitas e a cabeça manteve ao menos 4,63% de margem lateral nas amostras autorais. Não foi medida a ocupação real da moldura no motor.
- [x] Revisão externa em scratch/studio-revisao. 22 verificações passaram, incluindo as duas leituras de RBXMX, Luau, Lune, Blender, FFmpeg, regras, estudos de recorte e os 200 replays. O teste histórico validar_v0111.py parou na comparação com o ZIP v11 ausente depois das quatro baterias matemáticas. Detalhes em docs/RESULTADOS_ESTUDIO.txt, docs/RELATORIO_ESTUDIO.md e docs/REVISAO_3D.md. A versão v120 continua no ZIP separado. Dos 286 arquivos de origem 267 ficaram idênticos e os demais têm correspondentes atualizados. A conferência com a v111 preservou 160 arquivos idênticos de 197 caminhos representados.
- [x] Pacote final Anime-Carss-v130-Fontes.zip. Para conferir novamente, execute python3 Testes/validar_entrega.py ../Anime-Carss-v130-Fontes.zip ../Anime-Carss-v120-Fontes.zip na raiz do repositório. Bundle final em Recuperacao/Estudio-v130.bundle. Para recuperar em nova pasta, use git clone -b feat/hud-retratos-3d Recuperacao/Estudio-v130.bundle ACW-Restaurado. Não substitua um lugar ou clone em uso.
- [ ] Próxima etapa no Roblox Studio, conforme GUIA.md. Abrir o Character Preview Studio com a mesa fechada, validar 15 visuais, campo, mão, ficha ampliada e inspeção. Medir desempenho, toque, câmera, som e dois clientes. A integração aguarda homologação no motor. O Sábio pode exigir importação manual da malha recebida. Para as outras 14 cartas os modelos aqui são esculturas originais, com material de franquia ainda ausente. Nenhum arquivo foi enviado ao Roblox ou ao repositório remoto.

### v131 · referências recebidas após a v130
- Base limpa 6173403 e cópia verificada em ../Recuperacao/Antes-revisao-v131.bundle. As imagens anexadas permitiram adaptar Gaara, Shukaku, Haku, Tsunade e as três outras formas de Naruto. A pasta Originais3D mantém o nome histórico por compatibilidade. Gerador e dados atualizados para 14 formas, 1.392 peças, cunhas de cabelo, selos, vestes e adereços. As esculturas anteriores estão preservadas na entrega e no histórico v130.
- Novos GLB e poses em Malhas e Amostras. Sábio intacto. Ajustado enquadramento de janelas estreitas, partículas de cura, cores de energia e lote de defesa simultânea. Conferir renderização e testes, fechar manifesto e pacote v131.

### Entrega v131
- 08daeab registra o novo elenco e os clipes. Pranchas por forma e vídeo de 25 s gerados e revisados externamente. Margem lateral mínima de 4,95% no ensaio em quatro formatos. 14 GLB reabertos pelo Blender, 28 clipes, 50.444 triângulos e 1.458 amostras. Testes em docs/RESULTADOS_ESTUDIO.txt. A comparação histórica v11 segue sem o ZIP antigo. Nenhuma alteração no servidor, no GLB do Sábio ou em suas rotinas de ataque.
- Pacotes Anime-Carss-v131-Fontes.zip e Gaara-Haku-Tsunade-v131.zip. O segundo serve para edição e revisão das 11 formas prioritárias. Usar o primeiro para instalar. Recuperação em Recuperacao/Estudio-v131.bundle.
- Próxima ação em Play. Seguir GUIA.md, avaliar poses, enquadramento, contato, desempenho e dois clientes. Modelos antigos no mapa podem ocultar uma adaptação. Conferir a origem com TropasAnime.diagnose antes de alterar o mapa.

### v132 · integração na partida
- Estado inicial limpo em 82923e9, bundle Estudio-v131 verificado e branch local recuperacao/v131-antes-partida. Nenhum arquivo artístico alterado.
- Testes/build_modelos.py exporta as mesmas peças nativas e gerador do Sábio no terceiro RBXMX. Gaara Shippuden reaberto com 118 peças. PrepararTropas instala antes do RPC, TropasAnime escolhe a matriz e Mesa3D identifica a tropa e economiza varreduras. Compilação e análise estrita passaram.
- Em curso, verificar todas as cópias depois de serializar e os eventos de uma partida. Fechar guia, relatório, testes e ZIP. Studio pendente.

### v132 · segunda revisão
- Primeiro ponto effefc4. Marcador AnimeBaseV132 corrige inserção deslocada. Verificação de replicação incompleta por contagem de descendentes. O Sábio usa material segmentado do lugar ou constrói a matriz local. TestsPartida lê réplicas ativas em Play, sem alterar o duelo.
- validar_partida132.py passou, incluindo pacote deslocado, 1.392 peças, 14 cartas distribuídas, forma exclusiva, poses nos dois sentidos na escala da Arena, custo e remoção. Análise estrita de 90 fontes passou. Próximo passo, consolidar relatórios e pacote.

### Entrega v132 · integração no jogo
- A partir de cf9ca39, Testes/offline.py permite injetar um serviço temporário compartilhado. Testes/validar_partida132.py agora inclui R6 segmentado, recusa de placa e três partidas BotAI completas, 137 ações, 20 contatos das esculturas. Testes/empacotar.py executa essa prova. 22 de 23 verificações herdadas passaram. Falta o ZIP histórico da v11 para a comparação de validar_v0111.py.
- Cliente, servidor, biblioteca de modelos e fontes descritos em GUIA.md e docs/PARTIDA_V132.md. ZIP em AnimeCarss-v132-Fontes.zip. Recuperação em Recuperacao/Partida-v132.bundle. A v131 e os GLB permanecem preservados.
- Próxima tarefa em Studio, instalar os três RBXMX no lugar atual, rodar Treino contra bot com Dunas e Geleira, conferir TestsPartida e demais passos do guia, validar duas telas e desempenho. Nenhuma partida foi observada no Studio nesta etapa.

## v133 — identidade visual permanente
Recuperada da versão v132 completa fornecida por Yan. Atualizada a matriz nativa usada pela mão, inspeção, campo e efeitos. Criados corpo_roblox.py, AGENTS.md, docs/IDENTIDADE_VISUAL.md, docs/PARTIDA_V133.md e Testes/validar_identidade133.py. Os imports e GLBs são derivados da fonte; o pacote anterior fica no ZIP original de recuperação. Nenhuma publicação externa. Próximo passo: homologar em uma cópia do mapa no Studio, incluindo dois clientes e captura do ataque a 1×. As imagens de estudo são renders externos, não evidência de Play.

## v134 — acabamento após retorno do titular
Após a v133, Yan rejeitou os cabelos em blocos e pediu o padrão detalhado do Sábio. Lida a geometria Hair da matriz e criada uma escultura com mechas e paleta para cada família. Cabeça biselada e roupa com relevo. Os dados locais e o pacote GLB de importação juntam 16 malhas; a contingência nativa continua ativa quando as permissões impedem a geometria real. Mantidos regras, Sábio, mapa e HUD. Reexportados os 13 humanos e a criatura, revisadas as poses, clones e ondas de areia. Homologação visual/EditableMesh dentro do Studio permanece pendente; conferir Cabelo3D+Cabeca+Bisel no diagnóstico. Sem publicação externa.

## Ponto v135 · acabamento e impacto

- Fonte canônica e três RBXMX regenerados; pacote GLB combinado com 19 malhas. O GLB v135 tem prioridade sobre o antigo, aceita nós do importador; sourceStatus diagnostica a fonte.
- Novas técnicas e efeitos exclusivamente client-side, sem alterações nas regras; manter mapa, avatares e Sábio.
- Revisão e testes: docs/PARTIDA_V135.md. Revisão visual no Roblox Studio permanece pendente. Nenhuma publicação externa.

## Consolidação GitHub · v135

- Base remota: feat/client-visual-foundation (5c0182b), já inclui o servidor v0.11.2 e o contrato do cliente. A árvore v135 consolida as entregas posteriores v120, v130, v131, v132, v133, v134 e v135, com fontes, ativos, importações, testes e documentação. Os commits locais históricos citados acima não foram recriados artificialmente.
- Retorno do titular: visual bem melhor, prioridade futura na articulação das tropas; não modificar o jogo nesta publicação.
- Main preservada e PR em rascunho para revisão.
