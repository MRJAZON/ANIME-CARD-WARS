> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

# v0.11.1 — instalação, orientação e calibração do Naruto

**Estado:** implementação de código, não homologação no Roblox Studio. O GLB original não está neste pacote. A imagem da v0.11 mostra a inspeção olhando para as costas, mas não revela os eixos locais nem a separação das malhas. Não substituímos o modelo aprovado.

## Instalação

1. Pare o Play e salve uma cópia do mapa.
2. Preserve `Workspace/Naruto_Sage_R6` (o modelo original). Desabilite `Duelo` de versões anteriores.
3. Importe `AnimeCarss-Arena3D-v111.rbxmx` em `StarterPlayer > StarterPlayerScripts` (`AnimeCarssArenaV111`).
4. Se já utiliza o servidor v0.11, mantenha-o: a lógica e o RPC `AnimeCarssV11RPC` são idênticos. Caso contrário, desabilite os servidores antigos e importe `AnimeCarss-Servidor-v111.rbxmx` em `ServerScriptService`. Nunca execute dois servidores com o mesmo RPC.
5. Se existir uma cópia persistente antiga em `ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6` em modo edição, guarde um backup e atualize-a com o modelo calibrado. O preparador privilegia essa cópia; sem ela, clona o Workspace a cada Play.
6. F5, treino, selecione Pradaria. Obtenha Naruto T2 ofensivo por compra a partir da rodada 3 ou evolução da Akari T1 da Pradaria com outra T1 ofensiva (Akari como primeira carta). Teste inspeção, retrato e Rasengan.

## O que foi encontrado na v0.11

- `Figuras`, `NarutoRig`, a câmera de inspeção e o retrato assumiam frente +Z. A normalização do asset usava yaw 0 na ausência de atributo, sem confirmação anatômica. A câmera aproximava-se de um lado lógico, não de uma frente verificada. O retrato também girava continuamente o modelo.
- `NarutoRig` podia tratar uma mão isolada como antebraço completo e anunciar um rig articulado. A posição dos punhos podia exceder o alcance dos membros. A geometria do GLB não foi inspecionada: não se afirma que os braços são fundidos, apenas que é uma possibilidade.
- `Avatares` normalizava o corpo inteiro a 4,8 studs e incluía acessórios na medida. As cadeiras e cartas tinham dimensões fixas. A composição estratégica reservava pouco espaço projetado para o torso do adversário.

## Orientação canônica

Mantém-se a convenção histórica do jogo: +Z = frente visual, +Y = topo, +X = esquerda anatômica, para não inverter as tropas existentes. `CFrame.LookVector` é -Z no Roblox, portanto a frente canônica é `CFrame.ZVector`. `OrientacaoPersonagem.resolve` resolve, por ordem:

1. Attachment `AnimeFront`, cujo **LookVector** aponta para fora do peito real.
2. Atributo numérico `AnimeYawDegrees` existente no modelo.
3. Direção horizontal do pergaminho nomeado para o torso nomeado, quando ambos estão disponíveis.
4. Correção inicial de 180 graus baseada na captura enviada. É uma hipótese, não uma leitura da malha. O módulo emite aviso de calibração.

A correção do asset é aplicada antes de capturar as peças e seus pivôs. As transformações seguintes usam o pivot lógico e a frente já normalizada; não somam yaw a cada frame. A inspeção usa o vetor real normalizado e restringe ângulos frontais. O retrato usa uma câmera própria, yaw frontal de 12 graus, sem giro aleatório, e enquadra cabeça e torso. Uma arte publicada opcional só é usada quando o modelo real está indisponível. O Highlight preto no Workspace é preservado; o resultado do contorno no ViewportFrame depende das limitações do motor, não foi comprovado.

### Calibrar a frente sem modificar a geometria

Se ainda estiver errado, não tente vários valores de yaw em módulos. Use `Testes/DiagnosticarNarutoStudio.luau`:

1. Pare o Play. Posicione a câmera do editor diante do rosto/peito do Naruto, exatamente de frente (não em diagonal nem acima).
2. Abra a Barra de Comandos pelo menu **Exibir/Ver**. Copie o conteúdo do script de diagnóstico. Troque `local MODE="relatorio"` por `local MODE="frente"`, execute.
3. O script cria `AnimeFront` como Attachment numa peça do modelo e salva somente esse metadado no modelo em edição. Salve o mapa e reinicie Play. Se estiver usando o template persistente em ReplicatedStorage, atualize-o também.
4. Para ver eixos e marcadores, execute o modo `eixos`; execute `limpar` antes de salvar.

## Braços cruzados: diagnóstico e configuração

A v0.11.1 aplica IK apenas quando há evidência de antebraços independentes em **ambos** os lados. O centro frontal do peito exclui a peça nomeada do pergaminho; `AnimeChest` pode corrigir a referência. A pose cruza os punhos em alturas diferentes, reduz a distância-alvo ao braço oposto e restaura a pose sobre uma transformação base, preservando respiração e o cronograma do Rasengan. O atributo `AnimeRigStatus` no clone informa se a articulação foi reconhecida. `AnimeArticulated` indica reconhecimento estrutural, não aprovação visual.

Execute a ferramenta em modo `relatorio` e confira **Saída**. Ela lista BaseParts, nomes, CFrames locais, dimensões, joints, Bones, Attachments e mapeamentos explícitos. Se as malhas possuem braços separados, mas têm nomes genéricos:

- Selecione cada grupo de peças do membro no Explorador e execute `MODE="marcar"` com `JOINT` igual a `LeftUpperArm`, `LeftLowerArm`, `LeftHand`, `RightUpperArm`, `RightLowerArm` ou `RightHand`, conforme a anatomia. Mãos seguem o respectivo antebraço. Use `Torso`, `Head`, `Cape`, `LeftLeg`, `RightLeg` quando necessário.
- Com uma parte selecionada, execute `MODE="junta"` e ajuste `MARKER` e `OFFSET` para inserir um Attachment no centro real da articulação. Marcadores aceitos: `AnimeLeftShoulder`, `AnimeLeftElbow`, `AnimeLeftWrist`, equivalentes direitos, `AnimeChest` (superfície frontal do peito) e `AnimeRightHand` (palma para o chakra). Ajuste Position no painel Propriedades. O ombro e o cotovelo são os pontos reais de rotação, não o centro arbitrário da malha.
- Se existir apenas uma malha rígida para cada braço, não há como dobrá-la via CFrame ou IK de dois segmentos. Exporte/abra o GLB original no Blender; separe manga/braço superior e antebraço/mão nos cotovelos, preservando aparência, materiais e UVs. Ajuste origens nas articulações, exporte e reimporte uma cópia; marque os grupos e os pivôs. Alternativamente, rig com skinning exige um controlador de Bones próprio (não implementado neste pacote). Não renomeie uma mão isolada como antebraço para forçar o diagnóstico.

## Duelistas

Altura corporal equivalente em pé: 11,7 studs (antes 4,8), aproximadamente 2,44×, ou 4,5× a tropa de referência de 2,6 studs. O corpo, não acessórios, determina o redimensionamento. Os avatares continuam sentados, próximos à borda, com três cartas em leque ampliadas e cadeira proporcional. A câmera estratégica reserva área útil maior, inclinação menos vertical e usa a altura/largura superior do adversário; pernas não entram no enquadramento obrigatório. O piso do pavilhão **local temporário** foi rebaixado para acomodar cadeiras/pernas maiores; o mapa real e as coordenadas jogáveis não mudam. A altura projetada real, oclusão e acessórios ainda devem ser avaliados no Studio.

## Testes reais a executar

Na Command Bar do cliente, durante Play (fora de partida para testes isolados):

```lua
local p=game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111
print(require(p.TestsOrientacao).run())
print(require(p.TestsCinematica).run())
print(require(p.TestsNarutoVisual).run())
require(p.TestsNarutoVisual).preview()
```

Verifique frontal e lateral do Naruto, pose cruzada, mão no Rasengan, retorno pós-ataque, retrato na mão, avatares R6/R15, três cartas, 2/3/4 mundos, jogo em dupla, resolução reduzida e tela cheia. Não homologue até ver a geometria real. Se a pose ainda falhar, envie o relatório completo da Saída ou o arquivo GLB/RBXMX do modelo, não apenas outro print da partida.
