> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

# ANIME CARD WARS · relatório de entrega

**Estado da entrega** — Fontes Luau, dois RBXMX, arte editável, sons, manifesto e cenário de teste disponíveis. A lógica foi executada fora do Roblox. O material de personagem e a validação no Studio continuam pendentes. Não houve publicação de jogo, recursos ou código.

[Instalação e teste](../GUIA.md) · [Saída dos testes](RESULTADOS.txt) · [Amostra de partidas](SIMULACAO.csv) · [Manifesto](MODELOS.md) · [Histórico de continuidade](../CONTINUIDADE.md)

## 1 · Estado recuperado

A referência v0.11.1 está no histórico em `23ac70d`. A branch visual `feat/client-visual-foundation` em `5c0182b` era mais avançada que a main `5034cfa` e incluía o servidor `89633f5`. O [inventário inicial](INVENTARIO.md) registra os módulos, o caminho do clique e a linha de base de 27 verificações do servidor.

Na retomada, havia 22 arquivos modificados sem stage e 31 novos. Os fontes já continham mudanças de combate, mesa, arte e parte de Pradaria e Dunas. A interface ainda precisava consumir a identidade das instâncias e os eventos. Os pacotes estavam na versão anterior. O modelo real do Sábio, o arquivo do lugar e o ZIP histórico da v0.11 estavam ausentes.

## 2 · Trabalho preservado

A cópia anterior à retomada inclui Git, índice, arquivos de trabalho, não rastreados e os pedidos disponíveis. O arquivo foi comparado com o estado original e seu SHA-256 foi reconferido. A branch local `feat/partida-anime` mantém a ascendência anterior. A comparação com `5c0182b` conserva todos os arquivos da base, incluindo ArteV08 e os 20 GLB ambientais. A orientação do Sábio, a respiração, os braços cruzados, o contorno, a curva da câmera, a ficha 5/4 e a linha de tempo foram mantidos no código. O ajuste de limites de tamanho é uniforme. A equivalência visual requer o modelo original. O [guia anterior](../GUIA-ANTERIOR.md) permanece disponível.

## 3 · Implementações retomadas

- Concluída a ligação entre seleção, mão, inspeção, fusão, gasto de mana, invocação e resposta do servidor. A abertura Pradaria e Dunas permite fundir o Sábio.
- Dimensões em PosicoesArena com passo de 15 studs e profundidade de 12,9 por lado. Os pontos de câmera consideram HUD, rival e extensões da mesa. Cada mundo tem seis posições. As coordenadas ficam internas.
- Aros dourados com pulsação, confirmação por aro adicional e traços, cruz de cura e marca de reserva. A troca de ação, a atualização do estado e o cancelamento limpam as seleções. Há histórico, rolagem da mão, inspeção ampliada e câmera fixa.
- Foram preservados combate em faixas, economia, compras, poderes, vitória por HP, treino, duelo local, duelo online e perfis anteriores no código. Regras e protocolo têm cobertura offline.

## 4 · Novas funcionalidades

O [contrato atual](PARTIDA.md) detalha o baralho, os IDs, as ações, os custos e a autoridade do servidor. As 14 cartas têm caminho de entrada. Os únicos destinos T4 retirados são os provisórios de Haku e Tsunade. A garantia busca outra família elegível do mesmo mundo. Shukaku existe apenas como transformação.

A resolução de uma ação registra os resultados de todos os alvos e a identidade da origem. A mesma instância sobrevive à transformação e ao banimento. O bot avalia cura, banimento, transformação e dupla. O cenário de Studio permite exercitar as formas sem depender de sorte.

A apresentação inclui [oito paisagens, letreiro, verso e mana](../ArteArena/Prancha.png), cartas 5 por 7, marcadores, reação, números efetivos de impacto, areia, gelo, energia, rachaduras e cinco WAV originais. O número é consolidado no contato final. As sequências de campo funcionam independentemente do esqueleto. A coreografia corporal real de cada variante ainda depende do material listado no manifesto. Ações simples usam 1,32 s, sequências usam 1,85 s e o modo reduzido usa 0,65 s para o combate. O Rasengan aprovado continua com 4,5 s e contato em 3,2 s na velocidade normal.

## 5 · Correções

- O alvo confirmado é revalidado por posição, dono e instância. A dupla é calculada sobre o mesmo estado anterior. Pedidos vencidos, duplicados e com campos desconhecidos são recusados.
- A cura passou a usar a ficha e o déficit de PV. O dano exibido desconta o excesso letal. A reserva de uma tropa banida bloqueia substituição e deixa de proteger a faixa.
- A primeira prova de câmera detectou conflito com botões. Os limites e posições foram ajustados e testados de novo. Foram revistos enquadramento da inspeção, tamanhos da mão, posição da esfera, densidade de partículas em telas de toque e restauração da câmera.
- Cancelar uma apresentação invalida seus temporizadores. Um erro de efeito pode encerrar a sequência e sincronizar a cena com a decisão do servidor. Houve também ajuste da conversão de AnimationConstraint na réplica do avatar.
- A geração dos RBXMX passou a omitir o cabeçalho XML opcional incompatível com o leitor usado no teste. Cada pacote foi desserializado e comparado com as fontes originais. Os validadores de fusão, catálogo e geometria acompanham as duas exceções T4 e a nova escala.

## 6 · Arquivos

A [lista de arquivos](ARQUIVOS.md) apresenta as mudanças por diretório e situação no Git. `Fonte` contém o código canônico. `IMPORTS.json` descreve os pacotes e `MODELOS.json` descreve as variantes. `ArteArena` e `Audio` contêm originais e geradores. O ZIP é produzido na pasta acima do repositório. A conferência de entrega verificou o CRC e o conteúdo dos 197 arquivos contra o diretório de trabalho, a existência dos 200 links de arquivo locais, 11 SVG, 12 PNG e cinco WAV PCM. São 56 arquivos novos e 57 modificados em relação à base. Não inclui o banco do Git, os arquivos de recuperação nem o lugar privado do Studio.

## 7 · Testes executados

Ambiente Linux, Python 3.12, dependências em requirements.txt, texlua, Luau 0.751, Lune 0.11.2 e luau-lsp 1.71.0 com definições Roblox. Execute na raiz dos fontes. As saídas estão em [RESULTADOS.txt](RESULTADOS.txt).

| Comando | Resultado observado |
|---|---|
| `luau-compile --null Fonte/*.luau` | Todos os 73 fontes compilaram. |
| `python3 Testes/analisar.py /caminho/globalTypes.d.luau` | Tipos conferidos nas duas árvores e no auxiliar de mapa. Sem erros. Aviso do CLI sobre monitoramento automático do sourcemap. |
| `python3 Testes/validar_servidor.py` | 50 itens aprovados em Luau, incluindo protocolo, interação e habilidades. |
| `python3 Testes/validar_local.py` | 1.136 pares de fusão aceitos e 14.740 recusados, cinco casos de índices e repetição, 1.440 combinações geométricas de câmera. |
| `python3 Testes/validar_naruto.py` | Oito atributos do Sábio, chave única, evolução e contrato estrutural da apresentação. |
| `python3 Testes/validar_v09.py` | 20 GLB lidos, 480 exclusões espaciais, 72 enquadramentos e 1.296 centros e raios matemáticos. Mapeamentos de 24, 36 e 48 posições. |
| `python3 Testes/validar_v011.py` | 27.006 amostras da linha de tempo, 2.000 de IK, janela de 24 revisões, 144 composições anteriores e 630 enquadramentos de ataque. |
| `python3 Testes/validar_v0111.py` | **Incompleto, saída 1**. Passaram 1.825 orientações, 3.000 casos de IK, 135 retratos e 432 projeções históricas. A etapa seguinte exige `../Anime-Carss-v11-Fontes.zip`, que já faltava no início. Ela compara módulos da época byte a byte, alguns intencionalmente alterados nesta entrega. |
| `python3 Testes/validar_pose_r6.py` | 729 poses de caixas sem interpenetração em repouso e 91 instantes do R6 padrão sem interpenetração. Os avisos de proporções extremas permanecem. |
| `python3 Testes/validar_apresentacao.py` | Lune conferiu 28 scripts do servidor e 65 do cliente após desserialização, 15 caminhos de materiais sintéticos, 11 imagens e sua alternativa nativa, pulsos, defesa, registro, orientação, trajetória e câmera. |
| `python3 Testes/manifesto.py --check` e `python3 Testes/build_imports.py --check` | Catálogo e manifesto consistentes. Fontes, classes, nomes, dependências e marcação strict conferidos em ambas as pastas. |
| `python3 Testes/simular.py > ../repeticao.csv` e `cmp ../repeticao.csv docs/SIMULACAO.csv` | 200 partidas reproduzidas byte a byte. Guarde repeticao.csv fora da raiz ao empacotar. |

No CLI Luau, o carregamento de módulos foi adaptado para caminhos relativos. O Lune usou uma árvore de teste com caixas no lugar dos materiais e adaptadores de pivô, escala e Attachment. Apenas as partes matemáticas de TestsCinematica e TestsVisaoEstrategica rodaram fora do motor. A alternativa de arte foi construída, sem renderização do HUD.

### Cobertura de combate e interação

| Cenário | Verificação offline |
|---|---|
| Sábio em ambos os lados | Ataque a tropa e depois ao jogador, ficha, trajetória e pose R6 sintética. |
| Haku e golpes múltiplos | Três contatos de Baryon geram uma perda de 5 PV e uma carga. Dois socos contra 2 PV descontam 2. O tempo do espelho e sua quebra ainda exigem observação. |
| Tsunade | Ataque T1 e ação repetida T2 recusados. T3 restaurou 2 em 3/5. Autoalvo, ausente, inimigo e vida cheia recusados. |
| Baryon | Percurso normal sem injeção de mana, cartas ou rodadas. Entrou na 9, atacou na 10 e na 11, baniu na 12 e o alvo voltou na 14 após a morte da origem. Testados também cancelamento, confirmação aliada, ataque direto e reserva. |
| Gaara e Shukaku | Com 5 a transformação falhou sem consumo. Com 6 ocorreu uma vez e bloqueou a ação imediata. Foram exercitadas 0, 1, 2 e 3 frentes, ataque direto único, desmarcação, alvo protegido ou duplicado, UID trocado e revisão vencida. |
| Sessões | Dois assentos simulados receberam o mesmo identificador e a mesma perda. Fusão privada, repetição, fila, desconexão, W.O., sessão nova, revisão antiga e lacunas foram verificados. |

### Câmera

Largura projetada sobre a janela com rival de referência e recuo superior de 58 pixels. As 288 combinações matemáticas de área livre passaram. As porcentagens abaixo são projeções e não medem a legibilidade dos textos.

| Janela | 2 mundos | 3 mundos | 4 mundos |
|---|---:|---:|---:|
| 1366×768 | 89,1% | 90,0% | 90,0% |
| 1920×1080 | 90,0% | 90,0% | 90,0% |
| 844×390 | 61,3% | 90,0% | 90,0% |
| 390×844 | 90,0% | 90,0% | 90,0% |

Em 844×390 com dois mundos, a altura disponível limita o avanço da câmera. A configuração prioriza manter bordas e rival visíveis. Essa combinação ficou abaixo da meta de 85–92% e merece a primeira conferência no emulador.

### Balanceamento

Foram usadas 50 sementes de 991 a 1040 por grupo, duas partidas por semente com lados invertidos, sorte Semente e drawOffset igual ao resto da divisão da semente por quatro. Na abertura normal, A escolhe Dunas e Geleira, depois Pradaria e Bosque. B usa Pradaria e Bosque, depois Dunas e Geleira. Ambos usam Aurora. No grupo tardio, ambos usam os quatro mundos do cenário local. O lado A começa com carga zerada e o B com carga cheia. O grupo tardio mede frequência em uma situação preparada.

| Grupo | Vitórias 1º / 2º | Vitórias A / B | Rodadas jogadas, média e intervalo | Dano total | Cura efetiva de suporte | Banimentos / transformações / duplos |
|---|---:|---:|---:|---:|---:|---:|
| Arena normal, 100 partidas | 95 / 5 | 45 / 55 | 5,44 · 4 a 8 | 5.966 | 352 | 0 / 0 / 0 |
| Início na rodada 12, 100 partidas | 99 / 1 | 49 / 51 | 2,69 · 2 a 4 | 9.681 | 2.043 | 80 / 335 / 244 |

- Gaara T1 tem 4/3 e Naruto T1 tem 3/3 pelo mesmo custo. Ambos eliminam o outro no primeiro acerto sem sorte e sem revide. Gaara tem vantagem contra 4 PV e no dano direto.
- Gaara T4 custa 4 para entrar. Transformar soma 6 e gasta uma ação. O ganho é passar de 4 para 14 de vida máxima e alcançar 12 de dano base distribuído entre duas frentes. Contra uma única frente ou o jogador o valor base cai de 7 para 6.
- A janela de Baryon existe pelas regras. Nenhuma partida natural da amostra chegou à rodada 9. O especial tardio precisa ser avaliado com humanos antes de qualquer mudança de duração.
- A cura máxima de Tsunade T3 é 6. As médias de dano efetivo por alvo de ataque foram 5.966/2.537 = 2,35 e 9.681/3.126 = 3,10. Recuperar o máximo exige um déficit suficiente e uma aliada sobrevivente. A coluna de cura soma todos os suportes e exclui Aurora.
- O primeiro assento dominou os dois grupos. Os resultados combinam a política do bot, a iniciativa e a abertura. Não demonstram equilíbrio competitivo. Mantive atributos, custos e duração. Como próximo experimento isolado, vale comparar iniciativa alternada por rodada com a regra atual, nas mesmas sementes, antes de alterar o jogo.

## 8 · Limitações e pendências

O Roblox Studio e o arquivo do lugar não estão disponíveis neste ambiente. Não houve captura de partida, medição de FPS, teste de toque real, validação do remoto na rede Roblox ou aprovação visual. A prancha exibe os originais gráficos. A presença do Sábio precisa ser confirmada no lugar. Os demais modelos, acessórios e respectivas articulações e animações dependem dos materiais autorizados. O [manifesto por variante](MODELOS.md) descreve os itens em falta. Os WAV exigem associação pelo proprietário.

Nos testes extremos do rig rígido, 108 proporções de braço curto e torso largo não cruzam a linha média, e a maior interpenetração na transição foi 0,22 unidade R6. Esses avisos já estavam na base. O teste de caixas padrão passou. A comparação histórica ausente, a altura da tela pequena e a vantagem de iniciativa seguem registradas para a próxima revisão.

## 9 · Teste no Roblox Studio

Siga o [guia de instalação](../GUIA.md). Importe o servidor em ServerScriptService e o cliente em StarterPlayer → StarterPlayerScripts, com uma só cópia ativa de cada entrada. Comece por Pradaria e Dunas, depois ligue o atributo CenarioLocal no Script Servidor e abra Duelo local em Arena. O guia inclui comandos do Studio, cenário de habilidades, teste de dois clientes, saída durante um ataque, rotação de tela e lista de capturas pendentes.

## 10 · Recuperação

| Referência | Conteúdo |
|---|---|
| `5c0182b` | Base visual anterior às alterações |
| `6f5e167` | Estado parcial recuperado e arquivos novos |
| `6609720` | Primeiro fluxo de Pradaria e Dunas |
| `22c71a0` | Elenco, habilidades, bot e cenário |
| `f708bb6` | Efeitos, sons, simulações e desserialização |
| `9e6a211` | Inspeção, interrupção e preparação de materiais |
| `9e9c678` | Manifesto, mão compacta e regressões de impactos |
| `feat/partida-anime` | Entrega local com documentação e pacotes |

O [registro de continuidade](../CONTINUIDADE.md) contém as decisões e os próximos passos. Os pontos e as cópias verificáveis estão na pasta Recuperacao do workspace. O ZIP de fontes pode ser aberto isoladamente. Para trabalhar com o histórico, use o bundle em uma nova pasta.
