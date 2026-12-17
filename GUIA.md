# Instalação e homologação no Roblox Studio

**Este pacote combina servidor v0.11.2 e cliente v0.11.1.** O import do servidor
mantém o nome `AnimeCarss-Servidor-v111.rbxmx` por compatibilidade. Use o
arquivo desta branch ou do [PR #2](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/2),
não o arquivo de mesmo nome que está na branch visual do PR #1.

## Atualizar uma cópia que já usa o cliente v0.11.1

1. Faça backup do lugar e encerre o Play.
2. Em `ServerScriptService`, remova ou desabilite a pasta antiga
   `AnimeCarssServidorV111` antes de importar o
   [pacote de servidor](AnimeCarss-Servidor-v111.rbxmx) desta branch. Deve
   ficar somente uma cópia ativa do servidor de duelo.
3. Mantenha `AnimeCarssArenaV111` em `StarterPlayerScripts`, os modelos
   e o mapa como estão. O remote continua sendo `AnimeCarssV11RPC`.
4. Inicie o teste com **Servidor + 2 clientes**. Confira o pareamento,
   seleção inicial, turno, mão privada, ataque, vitória e saída de um jogador.
   Os testes offline passaram, mas não substituem essa homologação.
5. Registre o resultado no [PR #2](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/2).
   Não publique a experiência só para fazer o teste.

Para preparar uma cópia do mapa que ainda não tem os scripts, siga a
instalação completa abaixo. Para ajustes de orientação e pose, consulte
[o guia visual da v0.11.1](docs/CORRECOES_V111.md).

## Instalação completa
1. Faça backup do lugar original e encerre o Play. Não é necessário substituir o mapa.
2. Desabilite ou remova **todos** os LocalScripts `Duelo` e Scripts `Servidor` de versões anteriores.
3. Importe `AnimeCarss-Servidor-v111.rbxmx` em `ServerScriptService`, usando **Inserir de arquivo...**.
4. Importe `AnimeCarss-Arena3D-v111.rbxmx` em `StarterPlayer > StarterPlayerScripts`.
5. Confirme as pastas `AnimeCarssServidorV111`, `AnimeCarssArenaV111` e a comunicação `AnimeCarssV11RPC`. Os modos de jogo preservam as regras da v0.11.1; o servidor mantém histórico por participante.
6. Pressione F5, abra Cartas, selecione Arena e treino contra bot. Escolha os mundos.

## Reconstrução visual
A arena usa terreno contínuo suavemente translúcido, taludes em relevo, contornos temáticos e cinco grupos decorativos 3D por terreno. O código não cria a antiga SurfaceGui ilustrada. A largura de cada par de mundos passou de 8,9 para 12 studs (passo) e a profundidade de cada lado aumentou para 10,3. O objetivo é permitir modelos de aproximadamente 0,6–1,3 alturas de tropa sem invadir as casas. O tamanho de referência artístico é aproximadamente 2,6 studs para as tropas existentes; o escalonamento foi calibrado a partir das proporções do rig, não medido em execução no Studio. A composição é fixa e os biomas só são reconstruídos se o mundo selecionado mudar. As seis posições são preservadas na expansão.

| Mundo | Esculturas |
|---|---|
| Dunas | Caule arredondado, braços ascendentes com juntas suaves, flor, dunas em volume, arenito |
| Pradaria | Árvores com raízes, galhos e tronco grosso; arbusto e tufos de grama |
| Inferno | Basalto com faces inclinadas, duas bacias de lava com margem elevada; pulsação leve da lava |
| Noite Escura | Árvores retorcidas, copas escuras, bacia de água azul, rocha, cogumelos |
| Bosque | Troncos robustos, copas verdes mais densas, arbusto, cogumelos e vegetação |
| Geleira | Prismas de gelo com pontas, montes de neve e poça congelada |
| Céu | Grupos de nuvens arredondadas em diferentes volumes e fonte celeste |
| Rochoso | Rochas em volumes e faces inclinadas, musgo, lanternas com armação |

`Modelos3D/` contém 20 arquivos GLB originais, dados de geometria, script gerador e renderizador offline. O jogo usa as mesmas composições construídas com peças nativas (esferas, cilindros e wedges) por padrão. Não depende de imagens ou upload. **As malhas GLB não estão publicadas nem instaladas automaticamente.** Se quiser substituí-las pela malha importada, importe cada GLB pelo Importador 3D do Roblox Studio (requer permissões da conta, e o fluxo pode variar). Crie `ReplicatedStorage/AnimeCarssModelosV09` e coloque os modelos importados nessa pasta com o nome exato do arquivo, sem extensão (ex.: Cacto, ArvorePradaria). Use um único Model com suas peças ou MeshPart por nome, Y para cima. O módulo `ModelosBiomas` clona o modelo, normaliza sua altura e aplica a composição. Verifique orientação, materiais e tamanho; se estiver incorreto, remova o modelo da pasta para voltar à opção nativa. Nenhum AssetId foi inventado. A prévia PNG é um render offline simplificado das malhas exportadas, não uma captura do jogo.

## Problema das posições
Na v0.8, `W.pos`, `W.world` e os loops de criação já geravam seis posições por mundo; não havia evidência de perda lógica das outras quatro. O código usava a própria hitbox semitransparente para destacar a invocação, com seu topo a apenas 0,035 stud acima do piso ilustrado, e a câmera estratégica não reservava espaço para a área do HUD inferior. Além disso, o destaque considerava troca de carta em posição ocupada como uma ação válida. Esses problemas são confirmáveis no código; a contribuição exata de cada um para o sintoma visual observado não pôde ser reproduzida no motor.

Na v0.9, `PosicoesArena` centraliza coordenadas. `SlotFeedback` usa discos físicos independentes das hitboxes, acima do terreno; no repouso são discretos, e na seleção mostram A1–A3 e B1–B3 somente para casas livres e legais. A seleção dá prioridade aos centros dos marcadores legais e permite hover. As casas ocupadas não são anunciadas como livres; a troca anterior permanece possível clicando na tropa e confirmando. O servidor mantém a autoridade. A câmera utiliza as dimensões do tabuleiro, proporção da tela e reserva abaixo do HUD. O botão Aproximar continua oferecendo foco por setor; selecionar carta em foco regional navega para seu mundo compatível.

## Testes no Studio (ainda não executados)
Na Command Bar do **cliente**, durante Play, antes de abrir o duelo:
```lua
local p=game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111
print(table.concat(require(p.TestsPosicoes).run(),"\n"))
print(table.concat(require(p.TestsVisuais).run(),"\n"))
```
Na Command Bar do **servidor**:
```lua
local p=game.ServerScriptService.AnimeCarssServidorV111
print(table.concat(require(p.TestsArena).run(),"\n"))
print(table.concat(require(p.TestsFusao).run(),"\n"))
print(table.concat(require(p.TestsMatchRPC).run(),"\n"))
```
Teste manualmente seleção das seis casas livres de cada bioma, ocupação de 1/2/5/6, mundos incompatíveis, troca, clique nos marcadores traseiros, tela pequena/celular, expansão 5/9 e dois jogadores reais. Confira estética, efeito holográfico, proporções e desempenho com 48 tropas, inspeção, ataque, fusão e saída. O teste de integração do cliente inclui os oito biomas, duas perspectivas, estados de ocupação, raycast real e expansão; ele precisa ser executado para confirmar a correção. A compilação/Script Analysis estrita também é pendente.

## Limitações
Não há Roblox Studio neste ambiente; a qualidade gráfica final, execução de APIs Roblox, comportamento de toque/clique e sincronização online não estão homologados. A câmera estratégica foi validada matematicamente, não no motor. Os perfis legados permanecem com a apresentação anterior. Os modelos são originais e estilizados, não cópias exatas dos assets de Card Wars. O relatório de validação identifica testes locais efetivamente executados.
