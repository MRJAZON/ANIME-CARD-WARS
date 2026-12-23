# Instalação — v145

## Atualizar a v144 existente (recomendado)
1. Salvar backup do lugar e parar o Play.
2. Abrir a Barra de Comandos e executar [Patches/INSTALAR-BALANCEAMENTO-V145.txt](Patches/INSTALAR-BALANCEAMENTO-V145.txt).
3. Conferir a Saída: `[ACW V145] Instalada!`. Se a fonte divergir, não force: a instalação foi cancelada antes de alterar fontes. Envie a mensagem da Saída.
4. Testar turnos R1 (1,2), R2 (2,1), R3 (1,2), vida 40, fusão +1 mana, habilidades e poderes. **Não importar novamente modelos nem a arena.**

## Reconstruir a partir do código
Em uma **cópia** do mapa, importe o pacote de modelos v135 em ReplicatedStorage, servidor v145 em ServerScriptService e cliente v145 em StarterPlayerScripts. Não manter dois Duelo/Servidor ativos. Preserve os nomes internos V111.

- [AnimeCarss-Modelos3D-v135.rbxmx](AnimeCarss-Modelos3D-v135.rbxmx)
- [AnimeCarss-Servidor-v145.rbxmx](AnimeCarss-Servidor-v145.rbxmx)
- [AnimeCarss-Arena3D-v145.rbxmx](AnimeCarss-Arena3D-v145.rbxmx)

GLB: importar nós separados, manter materiais/texturas, mover cada conjunto para ReplicatedStorage como:
- [v135](Originais3D/Cabelos/AnimeCarss-Cabelos-v135.glb): AnimeCarssCabelosV135
- [v136](Originais3D/Acabamento136/AnimeCarss-Acabamento-v136.glb): AnimeCarssAcabamentoV136
- [v137](Originais3D/Materiais137/AnimeCarss-Materiais-v137.glb): AnimeCarssMateriaisV137
- [v143.3](Originais3D/Cabelos143/AnimeCarss-Cabelos-v1433.glb): AnimeCarssCabelosV1433. Manter 9 cabelos e 4 marcadores, sem mesclar. O cliente calibra pela geometria/nomes. Tobi, Sasori e Ichiraku usam modelo nativo preservado. Não apagar os conjuntos v135–v137.
- [v143](Originais3D/Cabelos143/AnimeCarss-Cabelos-v143.glb): contingência histórica para os três cabelos restaurados; não é necessário quando v143.3 funciona.

A melhoria holográfica realizada diretamente no Studio pelo proprietário ainda não consta no código exportado; não substitua o cenário local por este pacote quando o objetivo for apenas atualizar regras.

### Homologação
Em dois clientes de Studio, validar escolha de mundos, iniciativa, 40/40 HP, ataques, mana, escudo, fusão e vitória. Em duelo local testar a troca de aparelho apenas quando mudar o jogador. No treino testar rodadas pares e ímpares, incluindo expansão. Teste visual do cenário novo deve acontecer no mapa do proprietário.
Para prévias individuais: no cliente Play, sem partida aberta, executar `require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.CharacterPreviewStudio).open()`.

---

## Referência histórica (v142 e anteriores; não use para substituir v145)

> **Atualização v143:** 12 novas tropas T1, cabelos 3D e habilidades de apoio. Siga [este roteiro de instalação](docs/ATUALIZACAO_V143.md) antes dos procedimentos históricos abaixo.

# ANIME CARD WARS · instalação no Roblox Studio

**Já instalou a v141?** Pare o Play, salve uma cópia do lugar e execute todo o conteúdo de APLICAR_v142.txt na barra de comandos em modo edição. Confira [ACW V142] Instalada!. São dois módulos de cliente, sem novo servidor, GLB ou RBXMX. Se houver fonte divergente, não force a substituição.

F5, Cartas → Treino contra bot e abra uma partida. Confira o entorno do estádio, iluminação decorativa, plateia, portais e visão durante inspeção/ataque. O mapa externo, o HUD e os mundos devem permanecer intactos.

**Instalação completa:** use os arquivos do código-fonte v139. Importe os três arquivos RBXMX da raiz no seu lugar atual. Se baixou os três separadamente, o ZIP só será necessário para acessar fontes, testes e a importação opcional do Sábio. Os scripts já ficam dentro das pastas. Preserve o mapa e seu Naruto_Sage_R6.

**Primeira partida** — Depois da instalação, pressione F5 e abra **Cartas → Regras · Arena → Treino contra bot**. Deixe CenarioLocal desativado. Escolha **Dunas** primeiro e **Geleira** depois, escolha o poder e confirme. Gaara Shippuden e Haku Clássico devem aparecer na mão. Observe a respiração, amplie uma carta e volte. Toque em Gaara e depois num aro livre de Dunas. Confira o gasto de uma mana, a saída da carta e a pose de braços cruzados. Encerre o turno, observe o adversário e, quando Gaara estiver pronto, selecione-o e escolha **Atacar**. Marque a frente da faixa adversária ou a faixa livre e confirme. Confira a onda, o dano único e o retorno da câmera. Repita com **Bosque** e **Pradaria** para encontrar Tsunade e Naruto. Veja também a seção 3 sobre fusão.

O [relatório da v135](docs/PARTIDA_V135.md) distingue o teste em Luau das verificações em Play. O cliente tem sufixo v142 e o servidor v141 e ambos preservam os nomes internos V111.

## Passo adicional importante: malhas reais de cabelo e areia v135

Além dos três RBXMX, importe **AnimeCarss-Cabelos-v135.glb** pelo Importador 3D, sem mesclar as peças. O arquivo também está em [Originais3D/Cabelos](Originais3D/Cabelos/AnimeCarss-Cabelos-v135.glb). Nomeie o Model resultante **AnimeCarssCabelosV135** e mova-o a ReplicatedStorage. Mantenha os 19 nós separados (Hair_…, SandWave, SandWall, SandSwirl e malhas de acabamento). No Importador 3D, mantenha Import Only As Model e não ative Merge Meshes. Ancore as peças. Não é necessário posicionar o Model no mapa. Isso garante a fonte do cabelo esculpido, da cabeça, dos chanfros e das cristas/espirais/paredes de areia, sem depender de EditableMesh; se a experiência já permitir malhas locais, o cliente é capaz de montá-las. O GLB não é um mapa, não substitui o Sábio nem os três pacotes.

Além do pacote v135, mantenha os GLBs complementares `Originais3D/Acabamento136/AnimeCarss-Acabamento-v136.glb` e `Originais3D/Materiais137/AnimeCarss-Materiais-v137.glb` importados como os modelos `AnimeCarssAcabamentoV136` e `AnimeCarssMateriaisV137` em ReplicatedStorage, com nós separados. São necessários para reproduzir a estética aprovada da v138; não remova os anteriores.

Em Play, na barra de comandos do cliente, verifique:

    print(require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.Cabelos).visualStatus("NarutoBase"))

Esperado: Cabelo3D+Cabeca+Bisel. Nativo significa que a fonte detalhada ainda não está disponível; confira a pasta e os nomes. Se o importador exigir autorização para ativos, conclua a importação no Studio. A pasta v134 do GLB pode permanecer temporariamente como backup; a v135 tem prioridade. Para conferir a revisão real:

    print(require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.Cabelos).sourceStatus("NarutoBase"))
    print(require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.Cabelos).sourceStatus("SandWave"))

Procure indicação de v135 importado ou local. Não mantenha dois clientes nem dois servidores ativos.

## 1 · Instalar sobre uma cópia do lugar

1. Encerre o Play, salve uma cópia do lugar e abra **Exibir → Explorador**, **Propriedades**, **Saída** e **Barra de comandos**. Em algumas versões essas janelas ficam em **Janela** ou aparecem como Explorer, Output e Command Bar. Mantenha o mapa e os modelos originais.
2. Localize versões antigas das pastas de duelo. Desative os scripts de entrada `Duelo` e `Servidor` dessas versões antes da importação. Guarde as pastas antigas com outros nomes fora de StarterPlayerScripts e ServerScriptService. Confira também se há um `AnimeCarssV11RPC` antigo colocado manualmente em ReplicatedStorage. O novo servidor cria esse RemoteFunction ao iniciar e interrompe a inicialização se encontrar uma duplicata.
3. No **Explorador**, clique com o botão direito no destino de cada linha, escolha **Inserir de arquivo…** ou **Inserir do arquivo…** e selecione o pacote extraído. Os serviços mantêm os nomes técnicos em inglês. Se o Studio inserir uma pasta no Workspace, mova a pasta inteira para o destino correspondente.

| Pacote desta entrega | Destino no Explorer | Pasta e entrada ativas |
|---|---|---|
| [AnimeCarss-Modelos3D-v135.rbxmx](AnimeCarss-Modelos3D-v135.rbxmx) | ReplicatedStorage | `AnimeCarssModelosV135` |
| [AnimeCarss-Servidor-v141.rbxmx](AnimeCarss-Servidor-v141.rbxmx) | ServerScriptService | `AnimeCarssServidorV111` → Script `Servidor` |
| [AnimeCarss-Arena3D-v142.rbxmx](AnimeCarss-Arena3D-v142.rbxmx) | StarterPlayer → StarterPlayerScripts | `AnimeCarssArenaV111` → LocalScript `Duelo` |

4. Confirme uma única cópia ativa por destino. Os ModuleScripts ficam ao lado de sua entrada. O auxiliar opcional `Fonte/Mesa.server.luau` fica fora dos pacotes. O mapa existente pode continuar com seus avatares.
5. Pressione F5. Durante o Play, procure `ReplicatedStorage/AnimeCarssV11RPC` e o botão **Cartas**. Se a janela informar que o servidor está ausente, confira primeiro o Output do servidor, o nome das pastas e a existência de scripts duplicados.

**Ao atualizar da v134**, substitua cliente e servidor juntos. Retire a antiga AnimeCarssModelosV134 e mantenha apenas AnimeCarssModelosV135 ativa. Durante Play o servidor transfere as 14 matrizes para `ReplicatedStorage/Assets/Troops/<chave>/Model` antes de abrir o RPC. Objetos antigos com o mesmo nome no destino dessas 14 formas ficam em `AnimeCarssModelosV135/Preservados` durante o teste. Ao parar o Play, o Studio reverte essas mudanças temporárias. A origem da réplica do Sábio é explicada na seção 2.

**Conferência dentro da partida** — No Explorador do cliente procure `Workspace/AnimeCarss_MesaLocal`. Cada tropa invocada tem atributos AnimeUID, Dono, Coluna e Lado. Visual identifica as formas do elenco. O nome técnico Akari@1:1 corresponde ao Gaara Shippuden. Com a mão visível e o tabuleiro em repouso, execute na **Barra de comandos do cliente** em Play.

```lua
local c = game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111
print(table.concat(require(c.TestsPartida).run(), "\n"))
```

Confira na Saída as fontes e as contagens de peças que mudaram de pose em 0,73 s. O diagnóstico só lê a partida. Se aparecer “Modelo adaptado” em vez de “ReplicatedStorage v135”, o cliente montou as peças localmente. Verifique o destino do pacote, o nome da pasta e os avisos [ANIME] no servidor. Se o teste apontar zero movimento, mantenha a carta visível sem rolar a mão e verifique a Saída. Se o Sábio ficar pendente, siga a seção 2. Em caso de duplicação, pare o Play e confira as versões antigas dos scripts de entrada.

## 1.1 · Character Preview Studio

1. Em **Teste**, clique em **Jogar** ou pressione **F5**. Aguarde o botão **Cartas**. Deixe a mesa fechada. Se uma partida estiver aberta, volte ao mapa antes.
2. Na aba **Teste**, confira se a execução atual é **Cliente**. Se estiver em **Servidor**, alterne para **Cliente**. Na **Barra de comandos**, cole esta linha e pressione Enter.

```lua
require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.CharacterPreviewStudio).open()
```

3. O painel esquerdo lista as 15 fichas. O nome na faixa inferior identifica a escultura presente. À direita fica o retrato animado. O Sábio pode levar alguns instantes para carregar. Se a falha persistir, use a importação da seção 2.
4. Use **Frente**, **Lado**, **Costas**, **Livre**, **Girar peça** e **Girar vista**. Arraste no centro para orbitar em dois eixos. Use a roda do mouse ou **Aproximar** e **Afastar**. **Cine** ativa a câmera automática da ação. Desligue-a para inspecionar uma pose de outro ângulo.
5. **Contorno** alterna a borda do modelo na plataforma. **Efeitos** alterna as partículas e objetos visuais. **2º alvo** mostra outro robô. A criatura já abre com dois. A seleção de dois alvos e o cálculo de dano são testados na partida. A bancada local não envia ações nem altera pontos de vida.
6. Para inspecionar um contato, escolha **¼×**, **½×**, **1×** ou **2×**, clique no movimento e use **Pausar**. Use **Continuar**, **Reiniciar** e **Repetir** para comparar. A cor azul indica controle ativo. Botões apagados não se aplicam à ficha selecionada.
7. Clique em **Fechar** para devolver a câmera e o HUD. Para fechar pela barra de comandos, execute `require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.CharacterPreviewStudio).close()`. Também é possível parar o teste com Shift+F5. O estúdio só abre no cliente de desenvolvimento, sem botão nas partidas públicas.

### 1.2 · Roteiro das animações

- Use **Respirar** por dois ciclos, compare rosto e tronco no retrato, depois **Invocar** e **Selecionar**. Confira a base dos pés e o contorno nos quatro ângulos. A forma exclusiva surge pela transformação.
- Teste **Dano**, **Dano crítico** e **Derrota**. Nas três fichas de gelo confira espelho, trincas e estilhaços. **Banir** e **Restaurar** ensaiam o desaparecimento e a volta da vítima. **Especial** na quarta ficha da Pradaria exibe a ação de quem a lança.
- Clique em **Ataque** nas fichas ofensivas e defensivas, depois nas duas últimas de suporte. Compare as contagens e os tempos com a [revisão individual](docs/REVISAO_3D.md). Para ver o salto da primeira ficha de suporte use **Cura**. Repita **Cura** nas outras duas.
- Na quarta ficha de Dunas clique em **Transformar**. Compare a criatura com a última opção do elenco. Selecione esta última e use **Ataque** com **2º alvo** ligado. Em partida, compare os dois valores realmente calculados conforme a seção 4.
- Os avisos de contato na bancada são marcadores de ensaio. Confira números, custo, turnos, defesa, banimento e duração reais na partida.

## 2 · Preparar materiais do proprietário

### Sábio

1. Se já existir o Model aprovado `Naruto_Sage_R6`, preserve-o. O caminho prioritário é `ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6`. O servidor procura também no Workspace e prepara uma cópia sem scripts. Preserve `AnimeFront`, `AnimeRightHand`, `AnimeJoint` e a orientação do original.
2. Sem o modelo no lugar, o cliente tenta construir uma matriz local a partir das 12 malhas empacotadas. Se o Output indicar restrição a EditableMesh, falta de memória ou falha de criação, siga o passo 3. A partida continua com uma ficha de diagnóstico.
3. Com o Play parado, abra o Importador 3D do Studio e escolha [ModelosTropa/Naruto_Sage_R6_Studio.glb](ModelosTropa/Naruto_Sage_R6_Studio.glb). Mantenha as 12 malhas separadas e o material com a textura de paleta. O arquivo contém o atlas UV. Para conferir a cor, veja [Sage_Paleta.png](ModelosTropa/Sage_Paleta.png). Desative a fusão de malhas. Se o Studio exigir publicação de malha ou textura, a operação e as permissões cabem ao titular da experiência.
4. Nomeie o Model externo `Naruto_Sage_R6`, habilite Archivable e mova-o para a pasta `Model` no caminho do passo 1. Crie as pastas intermediárias como Folder se preciso. **Somente no modelo recém-importado deste pacote**, adicione o atributo booleano `AnimeCapeClearance` verdadeiro. Ele reduz uma pequena oscilação da capa junto ao punho. A matriz local já usa essa calibração. Os nomes originais identificam as juntas. Confira `Head`, `Hair`, `Headband`, `Torso`, `RightArm`, `LeftArm`, `RightLeg`, `LeftLeg`, `Cloak`, `CloakBack`, `Collar` e `Scroll` com [Sage_Juntas.json](ModelosTropa/Sage_Juntas.json).
5. A frente é +Z, com o pergaminho atrás. Para corrigir uma rotação introduzida pelo importador, use o Attachment `AnimeFront` orientado para a frente real ou `AnimeYawDegrees` no Model. O primeiro tem prioridade. A mão é calculada na extremidade do braço direito quando `AnimeRightHand` estiver ausente. A cabeça do GLB recebido é lisa abaixo da bandana. O material original está em [Naruto_Sage_R6.glb](ModelosTropa/Naruto_Sage_R6.glb). O [Blender](ModelosTropa/Naruto_Sage_R6.blend) contém a amostragem da pose para revisão fora do Studio.

### Outras formas e recursos

- As 14 adaptações das imagens enviadas já vêm no pacote de modelos. Na ausência de uma matriz completa, o cliente usa `OriginaisDados` e `Originais` sem publicar malhas. Os GLB na pasta `Originais3D/Malhas` servem para revisão e edição externa, com os clipes `Repouso` e `Habilidade`. Não os reimporte sobre as peças nativas. Eles não contêm o controlador de jogo nem os eventos de efeitos.
- A [lista de modelos](MODELOS.json) indica o destino de cada matriz. Nas 14 formas nativas a v135 prioriza as peças aprovadas. Uma placa com o mesmo nome no mapa não substitui a tropa.
- Para modelos rígidos em partes, use nomes de cabeça, cabelo, máscara, tronco, braços e capa reconhecidos por `RigTropa` ou o atributo `AnimeJoint` no grupo. A pose de referência vem da própria malha. Use o atributo `AnimePose` com o texto `Origem` se a postura já estiver esculpida. Exemplo de pivô opcional de cotovelo, Attachment `AnimeRightLowerArmPivot`. A palma é `AnimeRightHand`. Os atributos numéricos opcionais `AnimePortraitSpan`, `AnimePortraitFocus` e `AnimePortraitX` ajustam, respectivamente, altura do recorte, distância do foco ao topo e deslocamento horizontal do retrato. Ajuste com a animação rodando.
- A arte do projeto está em `ArteArena` e `ArteHUD`. O cliente carrega `ArteDados` e `Simbolos`. Quando faltar permissão para EditableImage, usa Frame, UIGradient e molduras procedurais em menor resolução. Compare a [prancha](ArteHUD/Painel-e-cartas.png) e a [prova de tipos](ArteHUD/Tipografia.png) em Play. Os GLB de cenário estão em `Modelos3D`.
- **Som opcional**. Os cinco WAV originais ficam em `Audio`. Se o proprietário quiser habilitá-los, precisa disponibilizá-los como áudio permitido para essa experiência e criar cinco objetos Sound em `ReplicatedStorage/AnimeCardWarsAudio`. Use os nomes `areia`, `gelo`, `chakra`, `dano` e `cura` e o SoundId real de cada um. Na ausência de um som, o efeito correspondente fica silencioso. Nenhum recurso foi enviado a uma conta.

## 3 · Primeira partida e Rasengan

1. Com o atributo CenarioLocal ausente ou falso, abra **Cartas**, deixe **Regras · Arena** e **Sorte · Desativada** e inicie **Treino contra bot** ou **Duelo local**. Referência e Progressão continuam no seletor de regras.
2. Selecione **Pradaria** primeiro e **Dunas** depois. Toque novamente para desfazer. Escolha o poder e confirme. No duelo local, passe o aparelho conforme o aviso. Para comparar os dois lados, repita a ordem de mundos na segunda escolha.
3. Arraste **Naruto Base** sobre a segunda carta, **Rei**, e confira a prévia do Sábio. No celular, inicie o arraste na vertical antes de levar a carta à vizinha. Um movimento horizontal inicial rola a mão. A primeira carta do gesto define família e mundo do resultado. A fusão na mão é gratuita e pode antecipar a compra de um tipo superior.
4. Selecione o Sábio no fim da mão. Abra **Ver ficha**, volte e toque num aro livre de Pradaria. A invocação custa 2. Uma troca em posição ocupada exige repetir o toque. Escolha **Finalizar turno**. A tropa fica pronta na rodada seguinte.
5. Toque na tropa e em **Atacar** ou use a espada. Se houver defensor, marque a primeira tropa da faixa. Com a faixa vazia, toque no lado rival da mesma faixa para o ataque direto. Use **Confirmar** ou repita o toque no alvo simples. Confira se a esfera acompanha a mão direita e se o valor aparece no impacto.
6. **Cancelar** ou Esc retorna à inspeção de origem se ela ainda for válida. Repita para fechar. Durante a apresentação, encerra a sequência já resolvida. **Movimento** alterna a câmera fixa. **Aproximar** percorre setores. Escolha os destinos pelos aros diretamente na mesa. **Histórico** mostra as ações recentes. **Mapa** fecha a mesa e mantém a sessão. **Desistir** pede um segundo toque em até três segundos e encerra a sessão. O rival online vence por W.O.
7. Confira as expansões nas rodadas 5 e 9. Elimine os 30 HP do rival ou conclua por desistência. Teste **Novo duelo** e **Voltar ao mapa**.

## 4 · Cenário local com as 14 cartas

1. Pare o Play. Em `ServerScriptService/AnimeCarssServidorV111/Servidor`, adicione **ao Script** o atributo booleano `CenarioLocal` com valor verdadeiro.
2. Inicie F5 → **Cartas** → **Regras · Arena** → **Duelo local**. A primeira tela deve ser a mesa da rodada 12. O servidor verifica IsStudio, modo local e Arena. O cenário fica fora do treino e do duelo online.
3. Cada lado começa com 44 de mana, poder Aurora, 14 cartas, Pradaria, Dunas, Geleira e Bosque. A mesa inclui Baryon carregado, Sábio, Gaara Beast Mode, Gaara Guerra Ninja com 3/5, duas formas de Haku e duas de Tsunade. A ordem abaixo evita interferência entre os testes.
4. Com Tsunade Guerra Ninja, cure Gaara Guerra Ninja. Espere **+2** e **5/5**. Tsunade Senju só pode curar outra aliada ferida.
5. Marque **Banir** em Baryon. Escolha uma aliada, cancele e confira a carga. Repita contra uma inimiga diferente das peças de Dunas. A marca deve indicar retorno na rodada 14. Ao inspecioná-la, confira a rodada e os PV. A casa fica reservada.
6. Com Gaara Beast Mode, confirme **Transformar · 6**. Confira Shukaku com 14/14 e sem uma nova ação. Após os dois turnos, marque duas frentes inimigas, desmarque uma, escolha outra e confirme uma vez. Compare os dois números de dano. Avance até o retorno do banimento.
7. Para testar outra sequência, pare e reinicie o Play ou encerre o duelo e abra outro local. Para voltar à abertura normal, pare o Play, mude CenarioLocal para falso e reinicie.

## 5 · Validação dentro do Studio

Na barra de comandos em **modo Edição**, com as três pastas instaladas, execute o bloco a seguir.

```lua
local s = game.ServerScriptService.AnimeCarssServidorV111
local c = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
for _, name in ipairs({"Tests","TestsArena","TestsFusao","TestsNaruto","TestsMatchRPC","TestsHabilidades"}) do
    print(name, table.concat(require(s[name]).run(), "\n"))
end
print(table.concat(require(c.TestsInteracao).run(), "\n"))
print(table.concat(require(c.TestsProtocoloDuelo).run(require(s.MatchRPC)), "\n"))
```

Durante **Play**, use a barra de comandos do **cliente** com a mesa fechada. Execute um teste de cada vez, trocando o nome abaixo por `TestsRetratos`, `TestsPoseR6`, `TestsCatalogoVisual`, `TestsOrientacao`, `TestsVisuais`, `TestsPosicoes`, `TestsInspecao` ou `TestsVisaoEstrategica`. Com o Sábio presente execute também `TestsNarutoVisual` e `TestsCinematica`.

```lua
local c = game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111
print(require(c.TropasAnime).diagnose("Akari@2:2"))
print(table.concat(require(c.TestsRetratos).run(), "\n"))
```

O teste de retratos usa uma mão com 14 cartas e começa com duas cópias do Sábio. Espere dez segundos sem rolar. Ele mede os quadros e mudanças nas duas cabeças, abre a ficha, testa a inspeção de Shukaku e confere a remoção das assinaturas. Repita em modo celular. Para a mão do elenco completo, use o cenário da seção 4.

Em uma sessão isolada, `require(c.TestsProtocoloDuelo).remote()` testa o RemoteFunction real. A função sai de uma eventual sessão aberta e cria um treino temporário. Use a mesma declaração de `c` do bloco anterior.

Para o teste de rede, inicie **Servidor e clientes** (Server & Clients) com dois clientes. Abra **Duelo online** nos dois, conclua as escolhas e compare os impactos, o histórico, as cartas ocultas e a vitória. Repita com clique duplo, saída durante o contato, reconexão e novo duelo. Verifique a remoção de `AnimeCarss_MesaLocal`, controles, foco e câmera em cada saída.

Use o emulador em 1366×768, 1920×1080, 844×390 e 390×844. Gire durante seleção e inspeção. Confira custo, nomes, vida, mana, rodada, turno, botões, bordas, oclusão e toques. Registre capturas de galeria, mão, mesa expandida, alvo marcado, impacto e transformação. Compare o Sábio dos dois lados na mão, na inspeção e contra tropa e jogador. No profiler, compare o custo em repouso e após ciclos de entrada e saída, incluindo o modo de arte alternativa.

Os comandos externos ao Studio e o estado real de cada teste estão no [relatório](docs/PARTIDA_V135.md).
