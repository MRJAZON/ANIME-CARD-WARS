# Diagnóstico inicial — Programador 01 (client-side), rumo à v0.11.2

**Natureza:** análise estática do código e execução de validadores offline. Nada foi executado no Roblox Studio. Nenhum item abaixo está homologado. Afirmações sobre a geometria do Naruto são hipóteses enquanto o modelo `Naruto_Sage_R6` não for inspecionado.

## 1. Estado do repositório (10/12/2026)

| Ref | Commit | Conteúdo |
|---|---|---|
| `main` | `5034cfa` | v0.9, commit único |
| `fix/v0111-character-orientation-and-duelist-scale` | `23ac70d` | v0.10 + v0.11 + v0.11.1 num único commit |
| PR #1 (aberto) | `23ac70d → main` | Descrição: "Não mesclar até homologação e revisão dos colaboradores" |

- Não há outras branches, releases ou issues (a única "issue" listada é o próprio PR #1).
- v0.10 e v0.11 não existem como commits separados; o histórico intermediário está nos arquivos `ALTERACOES-v10/v11/v111.txt`.
- **Base desta branch (`feat/client-visual-foundation`):** `23ac70d`, a cabeça do PR #1, ainda não mesclado. Se o PR mudar antes da integração, esta branch precisa ser rebaseada.

## 2. Módulos citados no briefing: confirmação

Todos existem em `Fonte/`: `Duelo.client`, `Mesa3D`, `Mao3D`, `Figuras`, `NarutoRig`, `TropasAnime`, `Rasengan`, `AtaquesAnime`, `Cinematica`, `CameraAtaque`, `EnquadramentoCamera`, `OrientacaoPersonagem`, `Retrato3D`, `Inspecao`, `Avatares`, `Biomas`, `Marcadores`, `AudioVFX`. Também relevantes: `HistoricoVisual` (buffer de snapshots no cliente) e `PrepararTropas` (**roda no servidor**, antes da criação do RPC).

Responsabilidades reais:

| Módulo | Papel |
|---|---|
| `TropasAnime` | Registro visual (`NarutoSage` → asset, ataque, duração). Lê `CardCatalog.cards[id].visual`. |
| `NarutoRig` | Clona o template, remove juntas/Humanoid, ancora peças, corrige a frente, normaliza para 2,6 studs, classifica peças em juntas, aplica pose por CFrame (idle, respiração, Rasengan). |
| `OrientacaoPersonagem` | Resolve a frente: `AnimeFront` > `AnimeYawDegrees` > vetor pergaminho→torso > 180° provisório. Convenção: frente = +Z. |
| `Figuras` | Usa `TropasAnime` se a carta tiver visual; senão constrói a figura procedural. |
| `Mesa3D` | Cena, câmera única (`frame()`), inspeção, apresentação de ataque, token `animToken`. |
| `CameraAtaque` / `Cinematica` | Plano do ataque e linha do tempo de 4,5 s. |
| `Retrato3D` / `Mao3D` | Retrato em ViewportFrame na mão (yaw 12°, recorte acima de 37% da altura). |
| `Duelo.client` | Sessão, RPC, consulta periódica (0,55 s), fila de apresentação. |

## 3. Naruto: causas encontradas no código

### 3.1 Braços cruzados nunca aparecem sem mapeamento manual (determinístico, confirmado no código)

- `classify()` (inferência geométrica) só produz `LeftUpperArm`/`RightUpperArm`, **nunca** `LowerArm`.
- `hasForearm()` só aceita antebraço se a peça tiver nome com `forearm`/`lowerarm`/`antebraco`, atributo `AnimeJoint`, ou Attachments `AnimeXElbow` + `AnimeXWrist`.
- Sem isso, `articulated=false` e `crossed()` devolve a direção `(-sign*0.12, -0.96, 0.18)`: **braço quase vertical, caído ao lado do corpo**.
- Se o modelo segue o padrão R6 (peças `Left Arm`/`Right Arm` inteiras), cada braço vira `UpperArm` rígido e a pose resultante é sempre "braços caídos", qualquer que seja a calibração de frente.

**Correção proposta para a v0.11.2 (a validar no Studio):** um modo "R6 rígido" com a pose clássica de braços cruzados do Roblox: rotação só no ombro, cada braço horizontal à frente do peito apontando para o lado oposto, um ligeiramente acima e à frente do outro, com afastamento do peito calculado a partir de `chestFront`. Não simula cotovelo e combina com a direção artística de corpo blocado. O caminho IK de dois segmentos continua para modelos com antebraços reais.

### 3.2 Orientação (hipótese; depende do asset)

- A correção é aplicada **uma única vez** em `NarutoRig.make` (`PivotTo`) antes de capturar as poses de repouso. Inspeção (`Mesa3D`, `frontOnly`), retrato e Rasengan usam todos `base.ZVector`. **Não encontrei aplicação dupla de yaw.**
- Consequência: se a frente do asset estiver errada, inspeção, retrato e Rasengan erram **juntos**, por uma única causa.
- O fallback de 180° está correto para um R6 padrão (que olha para −Z), **mas só se o pivô do modelo estiver alinhado**. Imports de GLB frequentemente trazem pivô rotacionado. Nesse caso o erro passa a ser de 90° ou de outro ângulo.
- O passo pergaminho→torso só funciona com peças nomeadas exatamente `torso`/`chest` (ou `AnimeJoint=Torso`) e `scroll`/`pergaminho`.

### 3.3 Template obsoleto ignora a calibração (confirmado no código)

`PrepararTropas` retorna cedo se já existir `ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6`. Uma cópia persistente antiga tem prioridade sobre o modelo calibrado no Workspace. Isso explica "calibrei e nada mudou". Hoje o único remédio é manual. Ver a solicitação S1 ao Programador 02.

## 4. Câmera e apresentação

- Um único controlador de câmera (`Mesa3D.frame`) com prioridade **inspeção > plano de ataque > estratégico**. O token `animToken` cancela efeitos antigos. `cancelAnimation()` restaura decoração, plano e inspeção.
- `animate()` chama `cancelAnimation()`, que zera `inspectedLane`. Quando chega uma ação do rival, a inspeção é interrompida. `Duelo.client` também chama `reset()` a cada snapshot novo (`rev` maior), fechando painel e seleção. Comportamento coerente, mas descarta a seleção parcial do jogador durante o turno rival.
- A apresentação do rival usa só `data.last`. Se a consulta (0,55 s) pular revisões, ações intermediárias não são animadas. O buffer `HistoricoVisual` existe, mas depende de o servidor fornecer os snapshots intermediários.
- **O valor de cura é extraído do texto da mensagem** (`string.match(message, "%+(%d+)")`). Contrato frágil. Ver S3.

## 5. Duelistas

Lido no diff de `Avatares`:

- Réplicas locais sentadas: não tocam no Character real nem no mapa. `TARGET_HEIGHT=11.7` (4,5 × 2,6 studs).
- A pose sentada é aplicada pelo `C0` dos Motor6D. Os ângulos de quadril e ombro diferem entre R6 e R15. As chaves de cotovelo e joelho só existem em R15; em R6 essas linhas não têm efeito.
- Cadeira procedural e leque de três cartas físicas (±19°).

Altura projetada, oclusão pela mesa e enquadramento do adversário: **não verificados**.

## 6. Validação offline (baseline)

| Script | Resultado aqui | Motivo |
|---|---|---|
| `build_imports.py --check` | **PASS** (cliente 50 scripts, servidor 21) | — |
| `validar_v0111.py` | não executável | exige `Anime-Carss-v11-Fontes.zip`, que não está no repositório |
| `validar_v011.py`, `validar_v09.py`, `validar_naruto.py`, `validar_local.py` | não executáveis | dependem de `texlua` (LuaTeX), ausente nesta máquina |

Os quatro scripts chamam `subprocess.check_output(['texlua', ...])`.

**Achado para o responsável:** os PASS registrados em `VALIDACAO-v111.txt` não são reproduzíveis só com o repositório. Falta o zip da v0.11 e falta documentar a dependência de `texlua` em `requirements.txt`/`docs/TESTES.md`.

Não há checagem de tipos `--!strict` real: os validadores adaptam Luau para Lua 5.x. Recomendação: adotar `luau-analyze` (ferramenta oficial da Roblox) no fluxo.

## 7. Solicitações ao Programador 02 (servidor/contratos)

> O briefing nomeia "Claude" como dono do servidor em vários trechos e o ChatGPT como Programador 02 em outros. Este documento trata o dono do servidor como **Programador 02**.

| # | Problema | Campo/mudança | Formato proposto | Compatibilidade |
|---|---|---|---|---|
| S1 | Template persistente obsoleto anula a calibração | `PrepararTropas`: comparar versão em vez de retornar cedo | atributo `AnimeTemplateVersion` (número) no modelo; recopiar se o do Workspace for maior | compatível |
| S2 | Espada e "pronto para atacar" calculados no cliente via `Regras.ready` | prontidão autoritativa por unidade | `snapshot.players[i].field[k].ready: boolean` | aditivo |
| S3 | Valor de cura lido do texto da mensagem | resultado estruturado do evento | `last.event = {kind="heal", amount=n, target=lane}` | aditivo |
| S4 | Revisões puladas na consulta perdem animações | eventos desde a revisão `since` | `state({since=rev})` → `events: {{rev, actor, action, event}}` | aditivo; o cliente atual ignora |

## 8. Bloqueios para homologar a v0.11.2

1. **Geometria do Naruto:** exportar `Naruto_Sage_R6` (Salvar em arquivo → `.rbxm`) ou rodar `Testes/DiagnosticarNarutoStudio.luau` com `MODE="relatorio"` e enviar a Saída completa.
2. **Roblox Studio:** toda pose, câmera e escala só pode ser homologada executando no Studio.
3. **GitHub:** push e PR exigem `gh auth login` e permissão de escrita em `MRJAZON/ANIME-CARD-WARS` (ou um fork).
4. **Propriedade intelectual:** Naruto é personagem de terceiros, e "Card Wars" é marca de terceiros. O próprio projeto exige assets autorizados para publicação. O pipeline deve ser genérico; o lote de novas tropas deve usar designs originais ou licenciados.

## 9. Implementado: pose de braços cruzados para braços rígidos (candidata, não homologada)

**Arquivos:** `Fonte/NarutoRig.luau`, `AnimeCarss-Arena3D-v111.rbxmx` (regenerado), `Testes/validar_pose_r6.py` (novo). Servidor, regras e contratos intactos.

**Quando entra:** o modelo tem os dois braços separados do torso, mas nenhum antebraço confirmado (caso típico de R6: `Left Arm`/`Right Arm` inteiros). Antes, esse caso deixava os braços caídos. Agora o status do clone (`AnimeRigStatus`) passa a ser `BRAÇOS RÍGIDOS: CRUZADOS PELO OMBRO, CONFERIR POSE`. Modelos com antebraço confirmado continuam no IK de dois segmentos; modelos sem braços separados continuam como estavam.

**Como funciona** (`N.rigidCross`, calculado uma vez por clone):

- Cada braço gira só no ombro e fica quase horizontal à frente do peito, apontando para o lado oposto. A inclinação para baixo é de 4° no braço esquerdo e 9° no direito.
- A rotação mantém as faces do bloco alinhadas: frente do braço para a frente, largura na vertical. A rotação mínima deixava o braço "de quina" e fazia ele atravessar o torso.
- O pivô do ombro avança só o necessário para a borda de trás do braço ficar à frente do peito (`chestFront`), com limite de 1,6 espessura.
- O braço esquerdo fica uma espessura acima do direito e um pouco à frente, para os dois não se atravessarem.
- No Rasengan, a rotação interpola até a pose de ataque e o deslocamento do ombro vai a zero. No fim do ataque, a pose cruzada volta exatamente igual, porque o cálculo não depende do tempo.

**Validação offline** (`python Testes/validar_pose_r6.py`): porta em NumPy da mesma matemática, com teste SAT entre caixas orientadas.

- R6 padrão: PASS.
- 729/729 proporções de corpo blocado sem interpenetração (braço×torso, braço×cabeça, braço×braço).
- Aviso em 108 proporções (braço curto e torso largo): a mão não passa da linha média. É limite físico do comprimento do braço.
- O ombro pode ficar até 0,75 unidade R6 à frente do peito. **Visto de lado, pode aparecer uma folga no ombro.** É o custo de cruzar braços rígidos sem atravessar o corpo, igual às poses R6 clássicas. A capa pode disfarçar.
- **Transição do Rasengan** (R6 padrão, 91 instantes de 0,05 s): **sem interpenetração** depois do ajuste. Antes do ajuste, a pose de ataque herdada da v0.11.1 já atravessava o ombro em ~0,4 unidade, e a ida e a volta da pose cruzada somavam um braço atravessando o outro (0,47).
  O ajuste vale só para braços rígidos; o IK com antebraço não mudou:
  - os braços descruzam em sequência: o direito (de baixo, que faz o Rasengan) sai primeiro e volta por último, e o esquerdo (de cima) sai depois e volta primeiro;
  - o deslocamento do ombro da pose cruzada recua devagar (quarta potência);
  - durante o ataque, o ombro fica 0,3 espessura para fora e 0,3 para a frente.
  Nas outras 243 proporções testadas, o pior caso ainda atravessa 0,22 unidade (braço fino, profundo e longo, com torso estreito).
- Se o modelo tiver peças de antebraço/mão sem mapeamento, o status ganha o sufixo `PEÇAS DE ANTEBRAÇO/MÃO SEM MAPEAMENTO: MAPEAR PARA IK`. Mapeá-las (seção "Braços cruzados" de `CORRECOES_V111.md`) ativa o IK de dois segmentos no lugar desta pose.
- O teste não executa o Luau: confere a matemática portada para Python sobre um corpo R6 ideal, não o código no motor.
- **Checagem de tipos:** feita pela Análise de script do Roblox Studio (veja abaixo); `luau-analyze`/`luau-lsp` não foram usados.
- **Não verificado no asset real:** `torsoHalf` e `chestFront` vêm do grupo "Torso", que recebe toda peça não classificada (bolsas, cinto, pergaminho sem nome). Isso pode inflar o avanço do ombro até o limite de 1,6 espessura.

**Executado no Roblox Studio em 10/12/2026** (Baseplate local novo, nada publicado nem salvo; scripts importados a partir dos dois `.rbxmx` desta branch):

- **Análise de script:** 0 erros e 38 avisos no projeto inteiro. No `NarutoRig`, o único aviso é na linha 37 (`return string.gsub(...)` devolve dois valores), que já existia no commit `23ac70d`. O código novo (`export type Cross`, `N.rigidCross`, `CFrame.fromMatrix`, peso por braço) não tem aviso nem erro com `--!strict`.
- **Play (servidor + cliente):** só o aviso esperado `Naruto_Sage_R6 não encontrado` do `PrepararTropas`. O cliente carregou e mostrou o botão "Cartas". O duelo não foi jogado.
- **Boneco R6 padrão** (`Testes/PoseR6Studio.luau`, peças `Torso`/`Head`/`Left Arm`/`Right Arm`/pernas, frente em -Z) passado por `N.make`:
  - status `BRAÇOS RÍGIDOS: CRUZADOS PELO OMBRO, CONFERIR POSE`, `rigid=true`, frente do rig `(0,0,1)` pelo fallback de 180°;
  - em repouso, os braços ficam cruzados à frente do peito, com o esquerdo acima do direito;
  - nas vistas de frente, de lado e de cima, nenhum braço atravessa o torso ou a cabeça;
  - de lado, os braços aparecem soltos à frente do peito, sem ligação com o ombro (a folga prevista);
  - durante o Rasengan (0,8 s e 2,0 s), nada atravessa o corpo de forma visível;
  - em t=4,5 s, as posições impressas são idênticas às de repouso.
- **`TestsPoseR6`** (novo teste do motor, em `Fonte/`, sem depender do asset) rodou em 11/12/2026 em modo Edição: `true`. Resultado: caminho de braços rígidos, repouso sem interpenetração com as mãos cruzando a linha média, 91 amostras do Rasengan sem interpenetração e volta exata ao repouso. A Análise de script não marca avisos nele.
- **Não foi possível jogar um duelo daqui:** os cliques no botão "Cartas" durante o Play não chegaram ao jogo pelo controle remoto. Escala dos duelistas e enquadramento seguem sem conferência.
- **Não testado:** o asset real do Naruto, que não está disponível, nem a pose dentro de uma partida.

**Para conferir no Studio com o Naruto real** (Play, cliente):

1. Na Saída, confira se o aviso do Naruto mostra o novo status. Se mostrar `MALHAS SEM BRAÇOS SEPARADOS`, os braços não estão separados no modelo e esta pose não se aplica.
2. Olhe o Naruto de frente, de lado e de cima: braços cruzados, sem atravessar torso, capa ou pergaminho.
3. Rode o Rasengan e confira se a pose cruzada volta no fim.
4. Rode os testes `TestsOrientacao.run()` e `TestsCinematica.run()`. O retorno exato da pose depois do ataque continua sendo verificado.
5. Se a frente ainda estiver errada, a pose fica cruzada **nas costas**. Calibre `AnimeFront` antes (seção 3.2) e apague a cópia antiga em `ReplicatedStorage` (seção 3.3).

## 10. Avisos de tipo da Análise de script (cliente)

Medido no Roblox Studio em 11/12/2026, com os dois imports desta branch: **38 → 14 avisos**, 0 erros antes e depois.

**Corrigidos** (só tipos ou retorno explícito; o comportamento é o mesmo):

| Arquivo | Linha(s) | Correção |
|---|---|---|
| `AnimeUI` | 44 | `Activated` repassa para o callback sem argumentos |
| `NarutoRig` | 37, 42 | `(string.gsub(...))` devolve só a string; comparação `current ~= model` tipada como `Instance` |
| `Inspecao` | 9 | `I.open` declara o retorno `Frame?` |
| `ModelosBiomas` | 43 | rotação com 9 componentes explícitos, como nos 248 itens de `ModelosDados` |
| `Duelo` | 19, 47, 226, 232, 296 | `LocalPlayer :: Player`; laço de `hydrate` tipado; prévia de fusão devolve `nil,nil` |
| `Mesa3D` | 86, 230, 304, 520 | `LocalPlayer :: Player`; carta sem mundo não chama `table.find`; efeito do chakra refinado |
| `TestsNarutoVisual`, `TestsVisuais` | 28; 14, 44 | `LocalPlayer :: Player`; unidade da mesa tipada como `Model` |

Depois da correção: Play sem erros novos, e `TestsPoseR6` passou no modo Edição e no cliente do Play.

### 10.1 Segunda rodada: 14 → 8 avisos

- `Duelo` 200, 209, 248, 257, 348: o verificador acusava "union type" só quando `submit` recebia uma tabela literal (as chamadas com `local a:T.Action` já passavam). As tabelas agora levam `:: T.Action`.
- `Duelo` 227: `local st:Stage=stage or Scene.open(...)`, sem refinamento que o verificador perde.

Medido no Studio em 11/12/2026: 0 erros, 8 avisos, Play só com o aviso esperado de `Naruto_Sage_R6` ausente.

**Restantes, deixados de propósito (8):**

- `Avatares` 71 e `Duelo` 236 (`Expected this to be 'User', but got 'number'`): o Roblox criou o tipo `User` junto com os **IDs de usuário com escopo** (IDs diferentes por jogo, contra rastreamento entre jogos; anúncio na DevForum em junho de 2026, lançamento adiado para depois de outubro). Segundo a equipe do Roblox na DevForum, um número ainda é aceito e convertido para `User` internamente. Por isso não mexi: um `:: any` só esconderia o aviso. Quando o lançamento estiver concluído, trocar para `Player.User` onde o jogador estiver disponível e testar retrato e avatar com duas contas.
- `Avatares` 87 e 89 (×4): `AnimationConstraint.Part0/Part1/C0/C1` obsoletos. Funcionam; migrar quando houver teste com avatar R15 atualizado.
- **Pedido ao Programador 02:** `TestsArena` 47 (`card.cost` pode ser nil), nas duas árvores (×2). O módulo testa regras do servidor e não foi alterado.

Fontes: DevForum, "Update on Safety & Privacy: Introducing Scoped User Identifiers" (t/4677155), "Feedback on Players:GetPlayerByUserId" (t/4810780) e "GetUserThumbnailAsync not working client sided with Scoped User Id" (t/4807469).

## 11. Câmera: inspeção encoberta por outras tropas (corrigida, não homologada)

**Como foi visto (11/12/2026):** Roblox Studio, Baseplate local, Play, janela do jogo 1068×411 (2,6:1). Os cliques no jogo não chegam pelo controle remoto e o `VirtualInputManager` não roda na barra de comandos. Por isso, uma vitrine local (`VitrineDev`, ferramenta fora do repositório) montou a `Mesa3D` com uma partida simulada por `Regras`: mundos, invocações, ataques e rodadas. **O fluxo real do `Duelo.client` não foi exercitado.** A escala dos duelistas continua não homologada.

**Encontrado:**

- **Visão estratégica (2 mundos):** o rival (avatar de bot, R15) ocupa 29% da altura da tela (y 0,17–0,46). As posições ficam em y 0,38–0,72 e sobra uma faixa vazia acima do rival. A parte de baixo dele fica escondida pela mesa, e o leque de três cartas aparece.
- **Ataque simples (sem asset de anime):** a câmera se aproxima e volta exatamente à pose estratégica. OK.
- **Expansão:** rodada 5 (3 mundos) e rodada 9 (4 mundos) renderizam bem. OK.
- **Inspeção de tropa no fundo (profundidade 2 ou 3), dos dois lados: defeito.** `Framing.choose` só desvia do que o raycast encontra, mas as peças das tropas e da decoração têm `CanQuery=false`. A checagem de decoração só olha o segmento centro→câmera. Na prática:
  - lado do jogador: uma tropa atravessando o plano da câmera (bloco vermelho enorme na borda), além de outra tropa e um cacto gigante na frente do alvo;
  - lado rival: alvo pequeno, em parte atrás de outra tropa, com cabeça e espada enormes em primeiro plano;
  - o nome do mundo (`AlwaysOnTop`) ficava sobre o rosto de uma tropa.

**Correção** (`Fonte/EnquadramentoCamera.luau`, `Fonte/Mesa3D.luau`):

- `Framing.foreground(pose, fov, viewport, modelo, grupos)` (novo) trabalha no espaço da câmera, a partir da pose final da inspeção, sem projetar pontos que estão atrás dela. Devolve cada grupo com um vértice dentro do quadro e mais perto que o vértice mais próximo do alvo, ou com uma peça atravessando o plano da câmera. O que fica rente ao chão do alvo (até 0,5 stud acima) é ignorado, então contornos e taludes nunca somem.
- Grupos: cada outra tropa inteira (com a espada) e cada objeto de decoração inteiro (cacto, árvore), para não sobrar membro ou galho solto. Avatares, cadeiras, posições e mesa ficam de fora; `A.visible` continua cuidando dos avatares.
- Na inspeção, esses grupos recebem `LocalTransparencyModifier=1`, só no cliente, e voltam ao sair pelo mesmo `restoreDecor()` dos bloqueios de decoração. O novo `fade()` guarda só o primeiro valor de cada peça. A mesma decoração pode vir dos dois testes, e gravar 1 como valor original deixaria a peça oculta depois da inspeção.
- Os nomes dos mundos ficam ocultos durante a inspeção.

**Verificado no Studio (11/12/2026), Play, cliente:**

- `TestsInspecao` (novo, `Fonte/`) monta a cena local com três tropas na mesma fileira dos dois lados e inspeciona as de profundidade 2 e 3. **No código anterior, falhou:** tropas na frente do alvo e atravessando o plano da câmera, um cacto na frente do alvo e o nome do mundo visível. Depois da correção: `true`.
- `TestsVisuais` e `TestsPoseR6`: `true`.
- Análise de script: 0 erros e os mesmos 8 avisos da seção 10.1.
- Capturas de antes e depois, na vitrine: o alvo aparece inteiro e sem nada na frente, dos dois lados.

**Pendente (próximas entregas, cada uma com capturas de antes e depois):**

1. **Presença do rival na visão estratégica.** Tratada na seção 12. A estimativa de cerca de 18% não considerava o placar da rodada; com ele, o ganho medido é bem menor.
2. **Avatares ao fundo da inspeção.** Na profundidade 3, o avatar do jogador (ou o do rival, do outro lado) aparece enorme atrás do alvo. Por desenho, `Mesa3D` mostra o avatar do jogador na inspeção e na cinemática. Decisão de arte: manter, mudar o ângulo ou ocultar.
3. **Tropas de anime:** a nova regra já as cobre, porque o `rig.model` delas é o próprio clone do anime (`Figuras.make`). Mas nem a inspeção nem a cinemática (`CameraAtaque`) foram testadas sem o asset, e a cinemática pode ter o mesmo problema de primeiro plano.
4. **Homologar no duelo real:** precisa de alguém clicando no Play, ou de um gancho só de Studio que dirija o `Duelo.client` sem cliques. Esse gancho toca o cliente do duelo e depende de aprovação.

## 12. Visão estratégica: rival entre o placar e a barra de ações (ajustada, não homologada)

**Como foi visto (11/12/2026):** mesma vitrine local da seção 11 (`VitrineDev`), agora desenhando os blocos do HUD do `duelHUD()`: retratos, placar da rodada, botões laterais e barra de ações. As medições usam `medir` (projeção da câmera do Roblox), com o código anterior e o novo no mesmo Studio, em três janelas: 1068×411, 1068×591 e HD 1080 (1919×1079, pelo emulador de dispositivos do Studio). Foram dois rivais: o bot e o avatar da conta do Studio no lugar do rival, como o `Duelo.client` faz no modo local. Esse avatar tem cabelo alto, chapéu, asas e outros quatro acessórios. **O fluxo real do `Duelo.client` não foi exercitado.**

**Encontrado:**

- A área livre da visão estratégica era fixa em frações da janela (topo 0,075 e base 0,745). Mas o HUD fica numa `ScreenGui` que respeita a barra do Roblox (`GetGuiInset` = 58 px no Studio), e por isso as frações dele não são frações da janela. O placar da rodada, no centro do topo, termina em y 0,216 numa janela de 411 px, em 0,177 numa de 591 px e em 0,136 numa de 1080 px.
- O enquadramento antigo põe o topo do rival bot em y 0,17 em qualquer janela. Em janelas baixas (411 px), o topo da cabeça ficava sob o placar.
- O enquadramento só conhecia o corpo (até o topo da cabeça). Cabelo, chapéu e cartas ficavam de fora. Com o avatar real, o cabelo entrava sob o placar nas duas janelas medidas com o código anterior (topo em y 0,10, em 411 px e em HD 1080).
- Com a perspectiva, `E.fit` centraliza a caixa dos pontos. A borda de baixo (a beira da mesa) limita, e sobra folga em cima.

**Correção** (`Fonte/EnquadramentoCamera.luau`, `Fonte/Mesa3D.luau`, `Fonte/Avatares.luau`):

- `E.fitEdges` (novo) mantém a orientação de `E.fit`, mas também desloca o centro óptico. Cada ponto limita o deslocamento a um intervalo, e a menor distância em que todos os intervalos se cruzam sai de uma fórmula fechada. Quando só as laterais limitam, a pose é a mesma de `E.fit`.
- `E.strategicArea` usa o fim do placar como topo da área livre e o começo da barra de ações como base, convertidos para a janela com o inset da barra do Roblox. As frações do HUD ficam em `E.hud`, com um comentário no `Duelo.client`.
- `Avatares.envelope` (novo) mede o contorno do rival já sentado: cantos das peças visíveis da metade de cima do corpo, das cartas e dos acessórios da cabeça (cabelo, chapéu, máscara). Os acessórios da cabeça ficam limitados a uma folga de 2,9 studs em volta dela (`A.HEADWEAR`, um quarto da altura do duelista). Asas, capas e outros acessórios do corpo ficam de fora. Um acessório maior que a folga pode encostar no placar, mas não afasta a câmera da mesa.
- O `Mesa3D` mede esse contorno quando o avatar real do rival carrega (ou troca) e o passa para `E.strategic` junto com os pontos da mesa e o topo mínimo do rival. A pose também é recalculada quando o inset muda.

**Medido** (rival = caixa de todas as peças visíveis do avatar, acessórios incluídos; posições = as 24 posições jogáveis; valores em frações da janela):

| Janela | Rival | Código | Rival (y) | Altura do rival | Posições (x) | Fim do placar |
|---|---|---|---|---|---|---|
| 1068×411 | bot | anterior | 0,17–0,46 | 0,29 | 0,36–0,64 | 0,216 |
| 1068×411 | bot | novo | 0,23–0,50 | 0,27 | 0,37–0,63 | 0,216 |
| 1068×411 | avatar real | anterior | 0,10–0,46 | 0,37 | 0,36–0,64 | 0,216 |
| 1068×411 | avatar real | novo | 0,23–0,53 | 0,30 | 0,39–0,61 | 0,216 |
| 1068×591 | bot | anterior | 0,17–0,46 | 0,29 | 0,29–0,71 | 0,177 |
| 1068×591 | bot | novo | 0,19–0,48 | 0,28 | 0,30–0,70 | 0,177 |
| 1068×591 | avatar real | novo | 0,19–0,51 | 0,32 | 0,33–0,67 | 0,177 |
| 1919×1079 | bot | anterior | 0,17–0,46 | 0,29 | 0,29–0,71 | 0,136 |
| 1919×1079 | bot | novo | 0,15–0,45 | 0,30 | 0,28–0,72 | 0,136 |
| 1919×1079 | avatar real | anterior | 0,10–0,46 | 0,37 | 0,29–0,71 | 0,136 |
| 1919×1079 | avatar real | novo | 0,15–0,49 | 0,34 | 0,32–0,68 | 0,136 |

O avatar real com o código anterior não foi medido em 591 px. Nas outras duas janelas, o código anterior deu às posições o mesmo enquadramento com os dois rivais.

**Leitura:**

- Nada do rival fica mais sob o placar, com o bot ou com o avatar real. Antes, a cabeça do bot entrava sob o placar em 411 px, e o cabelo do avatar real em 411 px e em HD 1080.
- O preço é espaço. Com o placar no centro do topo, o cabelo só cabe se a câmera recuar. Com o avatar real, a faixa das posições fica mais estreita que no código anterior: cerca de 14% em HD 1080 (de 0,42 para 0,36 da largura da janela), 19% em 591 px e 21% em 411 px. Com o bot, ela fica cerca de 5% mais larga em HD 1080 e de 5% a 7% mais estreita nas janelas menores.
- A estimativa de "rival cerca de 18% maior", feita antes desta entrega, não valia: ela ignorava o placar.

**Verificado no Studio (11/12/2026), Play, cliente, em 1069×411 e em HD 1080 (1919×1079):**

- `TestsVisaoEstrategica` (novo): 224 casos matemáticos, com e sem contorno de cabelo e cartas. Depois, a cena local, com o bot e com o avatar real no lugar do rival. O topo do rival foi medido quadro a quadro em repouso, na pose de derrota, na de vitória e com foco na primeira faixa. Ficou entre y 0,229 e 0,232 em 411 px (placar até 0,216) e entre 0,152 e 0,154 em HD 1080 (placar até 0,136). Nenhuma peça entrou sob o placar, nem as asas.
- A primeira execução falhou num caso só de matemática (2732×2048, três mundos, com cabelo). O teste tomava o ajuste centrado como limitado pelas laterais porque a folga delas era de 0,0019, abaixo da tolerância de 0,002, mas quem limitava era a base. O mesmo cálculo, refeito fora do Studio, confirmou isso. O teste passou a comparar as poses só quando sobra folga em cima e embaixo.
- `TestsVisuais`, `TestsInspecao` e `TestsPoseR6`: `true` nas duas janelas.
- Análise de script: 0 erros e os mesmos 8 avisos da seção 10.1. Os do `Avatares` desceram 3 linhas (74, 90 e 92).
- Capturas em `ferramentas-studio/capturas`: com o avatar real, antes e depois em 411 px e o depois em 591 px. As capturas do bot foram tiradas com o commit `6f35d38`, antes do contorno; para o bot, a diferença é de 1% a 3%.

**Não testado:** a reação a dano do rival (`hurt`, que o inclina para trás um pouco mais que a pose de derrota) e avatares com acessórios da cabeça maiores que a folga.

**Pendente:**

1. **Placar no centro do topo (decisão de HUD).** É ele que limitava o tamanho do rival e, com o contorno, também o da mesa. O responsável aprovou tirá-lo do centro do topo: ver a seção 13.
2. **Celulares:** no emulador do Studio, o iPhone 13 tem 390 px lógicos de altura, perto da janela de 411 px. O rival fica abaixo do placar, mas menor. Não medido; fica para a etapa de compatibilidade mobile.
3. **Homologar no duelo real:** igual à seção 11.

## 13. Placar da rodada fora do centro do topo (ajustado, não homologado)

**Decisão (11/12/2026):** o responsável aprovou tirar o placar da rodada do centro do topo (pendência 1 da seção 12).

**Mudança:**

- `Duelo.client`: o placar saiu do centro do topo (x 0,405, y 0,012, 0,19 × 0,075) e foi para baixo do retrato do rival, ao lado de "Aproximar" (x 0,728, y 0,098, 0,124 × 0,046), na mesma linha de "Mapa" e "Aproximar". O bloco ficou mais baixo, então o texto passou de duas linhas para uma ("Rodada 3 · Você"). Ele termina acima do painel de inspeção, que começa em y 0,16, e não fica coberto por ele.
- `EnquadramentoCamera.hud.top`: de 0,087 (fim do placar) para 0,012 (linha dos retratos). O centro do topo não tem mais nada do HUD.
- `TestsVisaoEstrategica`: o topo conferido passou a ser a linha dos retratos. Os casos matemáticos e a cena local também conferem que nenhum ponto da mesa, do rival ou das posições cai sob os blocos do HUD nos cantos: retratos, botões da esquerda, placar e "Aproximar".
- A posição foi escolhida antes num modelo do enquadramento, fora do Studio. Em nenhuma das oito telas, com as duas alturas da barra do Roblox, algum ponto da cena caía sob esses blocos. A largura da mesa crescia de 18% a 21% nas telas 16:9 e mais largas. Em 4:3 as laterais limitam, e nada muda.

**Medido** (mesma vitrine e mesma régua da seção 12; `d9d0218` é o placar no centro, já com o contorno do rival; valores arredondados em duas casas, então as porcentagens têm alguns pontos de imprecisão):

| Janela | Rival | Código | Rival (y) | Altura do rival | Posições (x) | Largura das posições |
|---|---|---|---|---|---|---|
| 1068×411 | bot | `d9d0218` | 0,23–0,50 | 0,27 | 0,37–0,63 | 0,26 |
| 1068×411 | bot | placar movido | 0,17–0,47 | 0,30 | 0,35–0,65 | 0,30 (+15%) |
| 1068×411 | avatar real | `d9d0218` | 0,23–0,53 | 0,30 | 0,39–0,61 | 0,22 |
| 1068×411 | avatar real | placar movido | 0,17–0,50 | 0,33 | 0,37–0,63 | 0,26 (+18%) |
| 1068×591 | bot | `d9d0218` | 0,19–0,48 | 0,28 | 0,30–0,70 | 0,40 |
| 1068×591 | bot | placar movido | 0,13–0,45 | 0,32 | 0,26–0,74 | 0,48 (+20%) |
| 1068×591 | avatar real | `d9d0218` | 0,19–0,51 | 0,32 | 0,33–0,67 | 0,34 |
| 1068×591 | avatar real | placar movido | 0,13–0,48 | 0,35 | 0,30–0,70 | 0,40 (+18%) |
| 1919×1079 | bot | `d9d0218` | 0,15–0,45 | 0,30 | 0,28–0,72 | 0,44 |
| 1919×1079 | bot | placar movido | 0,08–0,42 | 0,34 | 0,24–0,76 | 0,52 (+18%) |
| 1919×1079 | avatar real | `d9d0218` | 0,15–0,49 | 0,34 | 0,32–0,68 | 0,36 |
| 1919×1079 | avatar real | placar movido | 0,08–0,46 | 0,38 | 0,28–0,72 | 0,44 (+22%) |

**Leitura:**

- Contra o `d9d0218`, o rival fica de 9% a 14% mais alto na tela, e a faixa das posições, de 15% a 22% mais larga.
- Contra o código anterior à seção 12 (placar no centro, sem contorno), com o bot: faixa das posições 7% mais larga em 411 px, 14% em 591 px e 24% em HD 1080; rival 3%, 10% e 17% mais alto. Com o avatar real: faixa 7% mais estreita em 411 px e 5% mais larga em HD 1080. A diferença é que agora nada fica sob o HUD; antes, o cabelo entrava sob o placar.
- O topo do cabelo e do chapéu fica na altura do topo dos retratos.

**Verificado no Studio (11/12/2026), Play, cliente, em 1069×411 e em HD 1080 (1919×1079):**

- `TestsVisaoEstrategica`: os 224 casos matemáticos (em 159 a câmera fica mais perto que no ajuste centrado, até 21%) e a cena local com o bot e com o avatar real. O topo do rival ficou entre y 0,166 e 0,169 em 411 px (linha dos retratos em 0,151) e entre 0,083 e 0,084 em HD 1080 (linha em 0,065), em repouso, na derrota, na vitória e com foco. Nenhum ponto caiu sob os blocos do HUD.
- `TestsVisuais`, `TestsInspecao` e `TestsPoseR6`: `true` nas duas janelas.
- Análise de script: 0 erros e os mesmos 8 avisos.
- Texto do placar: desenhado na vitrine com o mesmo componente do jogo (`AnimeUI.tile`, mesma posição e tamanho), pela barra de comandos. Em 1068×411, "Rodada 3 · Você" fica legível, e o caso mais longo, "Rodada 12 · Rival online", cabe com letras menores.
- Capturas em `ferramentas-studio/capturas`: `estrategica-placar-*` (bot e avatar real, em 411 e 591 px; a do avatar real em 411 px tem o texto do placar) e `estrategica-placar-tres-etapas.jpg`, com o avatar real em 411 px no código anterior, no `d9d0218` e agora.

**Não testado:**

- O `Duelo.client` real: no Studio, os cliques do controle do computador não chegam aos botões do jogo, então o duelo não foi aberto. O placar foi visto só na vitrine, como descrito acima.
- A reação a dano do rival e a recomposição da câmera quando o avatar do rival termina de carregar (como na seção 12).
- Celulares.

**Observado, sem mudança:** no Studio, a lista de jogadores do Roblox (`PlayerList`, aberta por padrão no canto superior direito) cobre o retrato do rival e "Aproximar", antes e depois desta mudança. O placar novo fica quase todo à esquerda dela; na janela de 1068 px de largura, ela cobre a ponta direita do bloco e encosta no fim do texto. O jogo não desliga essa lista hoje; fica para o HUD definitivo (ETAPA 05).
