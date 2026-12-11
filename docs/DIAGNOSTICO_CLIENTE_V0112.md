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
