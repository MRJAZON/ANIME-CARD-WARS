# v0.11 — Naruto, duelistas e combate cinematográfico

## Estado da entrega
Base: pacote Anime-Carss-v10-Naruto-Fontes.zip. A main consultada no GitHub estava no commit 5034cfa223d334f02f05428773582ae4a1d03d00 (v0.9). As regras e os atributos da carta não foram modificados. Esta é uma versão de desenvolvimento: não há acesso ao motor do Roblox Studio nem ao GLB real aprovado neste ambiente.

## Instalação
1. Encerre o Play, salve uma cópia do lugar e desative todos os scripts `Duelo` e `Servidor` de versões anteriores.
2. Preserve o `Naruto_Sage_R6` original no Workspace; se já houver uma cópia em ReplicatedStorage/Assets/Troops/NarutoSage/Model, confirme que ela corresponde ao original. A preparação do servidor não sobrescreve um template existente.
3. Importe `AnimeCarss-Servidor-v11.rbxmx` em ServerScriptService e `AnimeCarss-Arena3D-v11.rbxmx` em StarterPlayer > StarterPlayerScripts, com Inserir de arquivo...
4. Confira as pastas AnimeCarssServidorV11 e AnimeCarssArenaV11; a comunicação usa AnimeCarssV11RPC. Não misture cliente/servidor antigos.
5. F5, Cartas, Arena, treino contra bot, escolha Pradaria. Funda Akari T1 da Pradaria (carta arrastada) e outra T1 ofensiva, ou compre Naruto T2 normalmente a partir da rodada 3. Invocar custa 2 mana; ataque 5; PV 4. A disponibilidade de ataque continua sendo validada pelas regras.

## Diagnóstico da pose (não é uma confirmação de que o GLB contém cotovelos)
A v0.10 inferia os pivôs a partir de caixas alinhadas aos eixos, aceitava uma malha de braço inteiro como braço superior e direcionava cada segmento por vetores fixos. Quando não havia antebraço separado, aproximava o braço rígido diagonalmente. A captura mostra uma pose aberta, mas a causa específica na malha não pode ser confirmada sem examinar o asset real.

A v0.11 prioriza tags explícitas, usa os centros das malhas para estimar ombro/cotovelo, aceita attachments calibrados e calcula a direção dos dois segmentos por cinemática inversa analítica, com punhos na região do peito, altura e profundidade assimétricas. Respiração é aplicada sobre a pose-base. Não recorta, deforma ou substitui a geometria do modelo sem autorização. Caso o antebraço não exista, mantém uma postura relaxada e informa a necessidade de separar as malhas; não afirma que o braço está cruzado.

Durante o Play, na Command Bar do **cliente**, antes de entrar no duelo:

```lua
local f = game.Players.LocalPlayer.PlayerScripts:WaitForChild("AnimeCarssArenaV11")
print(table.concat(require(f.TestsNarutoVisual).run(), "\n"))
print(table.concat(require(f.TestsCinematica).run(), "\n"))
require(f.TestsNarutoVisual).preview()
```

Feche a captura com `game.Players.LocalPlayer.PlayerGui:FindFirstChild("NarutoCardCapture"):Destroy()` se ela existir. Para ver o status durante uma partida, selecione o modelo de Naruto invocado no Explorador do cliente e consulte seus atributos `AnimeRigStatus`, `Joint_LeftUpperArm`, `Joint_LeftLowerArm`, `Joint_RightUpperArm`, `Joint_RightLowerArm`. O valor ARTICULADO ainda exige inspeção visual.

Se não houver antebraços independentes, encerre o Play e examine o **modelo original** (não a réplica temporária). Use `Testes/DiagnosticarNarutoStudio.luau` na Command Bar para obter nome, tamanho, posição e tags das peças selecionadas. Se o GLB contém braço e antebraço em uma única malha rígida, separe a região do cotovelo em seu editor 3D (Blender, por exemplo) e reimporte preservando escala e aparência. Se houver malhas independentes, não é necessário remodelar: adicione atributo String `AnimeJoint` às peças ou aos grupos que as contêm:

- LeftUpperArm / LeftLowerArm (inclua a mão e o punho na segunda região);
- RightUpperArm / RightLowerArm;
- Torso (incluindo pergaminho quando fixo ao corpo), Head (cabelo e bandana), Cape, LeftLeg, RightLeg.

Calibre, se necessário, attachments `AnimeLeftShoulder`, `AnimeLeftElbow`, `AnimeLeftWrist` e os equivalentes `AnimeRight...` nos centros reais das articulações. Não coloque um attachment no meio de toda a peça se o pivô correto estiver na extremidade. Eles são lidos após a normalização da escala. A frente padrão é +Z; caso a malha esteja girada, configure `AnimeYawDegrees` (Number) no modelo original, testando a frente visual na inspeção. Se a cópia persistente em ReplicatedStorage estiver desatualizada, faça backup dela e atualize-a antes de testar novamente. O projeto não possui o GLB aprovado, então não há coordenadas exatas de pivô garantidas nesta entrega.

## Duelistas
`Avatares` remove os estrados, alinha cintura à mesa, aproxima cada réplica da borda (10,3 + 1,05 studs no Arena) e cria cadeira com assento, encosto, friso e pés até o piso. A altura do assento é calculada a partir do quadril e da espessura da perna. R15 utiliza quadril e joelhos; R6 tem membros rígidos, logo utiliza flexão do quadril e pose aproximada, sem inventar joelhos. A réplica de R15 com AnimationConstraint é convertida localmente para Motor6D quando possível; não altera o Character real. Três cartas decorativas em leque acompanham a mão direita. O bot usa uma descrição própria R15 quando o serviço de avatar responde; fallback procedural durante carregamento/falha. Em modo local no mesmo dispositivo, as duas representações conservam o comportamento anterior de usar a skin do jogador. A câmera estratégica reserva a parte superior ao rival e oculta localmente o avatar próprio quando ele ficaria entre câmera e mesa. 

## Ataque especial: cronograma padrão
| Tempo | Etapa |
|---|---|
| 0–0,45 | Aproximação e preparação |
| 0,45–1,10 | Descruzar braços |
| 1,10–2,10 | Núcleo, esfera e filamentos em formação |
| 2,10–2,65 | Sustentar a energia |
| 2,65–3,20 | Avanço com trajetória em arco |
| 3,20–3,65 | Impacto, onda, reação, número de dano, HP atualizado |
| 3,65–4,25 | Retorno gradual, dissipação e braços cruzados |
| 4,25–4,50 | Retorno estratégico |

Configuração central em `Fonte/Cinematica.luau`: speed (0,5 a 3x), camera (booleano) e intensity (0–1 para emissão de partículas). Não há menu de preferências nesta versão. O ataque dura 4,50 s em velocidade 1x; o controlador espera 0,10 s adicionais para sincronizar a apresentação. `CameraAtaque` usa limites do modelo e uma reserva para a esfera, escolhe ângulos laterais com verificações de obstrução, acompanha os dois sujeitos e retorna à visão estratégica. A trajetória em arco reduz interseções, mas não garante passagem perfeita por todas as decorações sem validação no Studio. O efeito visual viaja localmente; não altera a célula lógica. Nenhum AssetId de áudio ou animação foi inventado.

## Arquitetura e segurança
- `Cinematica`: curva de interpolação, marcos, velocidade, câmera e intensidade.
- `NarutoRig`: preparação, IK, idle, pose de ataque e retorno. `TropasAnime` registra a carta e conecta modelo/rig/ataque.
- `AtaquesAnime`: catálogo de renderizadores; hoje contém Rasengan. Para novo personagem, adicionar renderer e configuração de pose/rig; não criar uma segunda fonte de dano.
- `Rasengan`: núcleo, corpo translúcido, 12 pontos orbitais, 36 segmentos de filamentos, partículas e onda de impacto.
- `CameraAtaque`: enquadramento próximo, arco lateral, acompanhamento e transições, usando EnquadramentoCamera.
- `Avatares`: réplicas sentadas, cadeira, cartas e pose local.
- `Mesa3D` / `Duelo`: consomem o evento autorizado, temporizador protegido por token, bloqueio de ações conflitantes, callback de impacto, sincronização visual e limpeza. O HUD de HP é atualizado no impacto, embora o servidor tenha aplicado o resultado previamente. O alvo visual permanece até a reação e remoção.
- `HistoricoVisual`: buffer de 24 snapshots contíguos por jogador online, privados e filtrados; o cliente solicita o próximo estado após sua revisão, um por vez. Em lacunas longas, ressincroniza para a revisão atual em vez de inventar eventos. No disconnect, libera o buffer. A autoridade permanece em Regras; nenhuma chamada de dano adicional.

## Validação manual
Execute `TestsNaruto`, `TestsArena`, `TestsFusao` na Command Bar do servidor. No cliente execute `TestsCinematica`, `TestsNarutoVisual`, `TestsPosicoes` e `TestsVisuais` antes de abrir Cartas. Não foram executados neste ambiente.

Verifique especialmente: pose frontal e lateral (braços cruzados sem atravessar torso); inspeção e carta; respiração; Naruto aliado/inimigo; ataque direto e contra tropa; alvo derrotado/sobrevivente; retorno da câmera; resize durante animação; mãos e cadeiras R6/R15; bot; expansão; seis posições; dois clientes online, ações consecutivas e desconexão. Registre capturas ou vídeos reais. Os testes offline não confirmam o comportamento do motor, a qualidade gráfica nem a correta articulação do asset real. A fase de homologação continua pendente.
