> **Atualização v145:** a Arena agora inicia com 40 HP, alterna a iniciativa entre rodadas, concede +1 mana por fusão válida e usa os poderes atualizados. Consulte [balanceamento v145](BALANCEAMENTO_V145.md); o texto abaixo registra a versão histórica quando houver divergência. A implantação no Studio permanece pendente.

> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

# Testes e homologação

O relatório original [VALIDACAO.txt](../VALIDACAO.txt) registra testes locais da v0.9. Não é comprovação de execução no motor Roblox.

## Offline

Instale Python 3, `numpy`, `trimesh` e `Pillow` (`python -m pip install -r requirements.txt`). Instale TeX Live com `texlua` acessível no PATH para executar os scripts históricos de testes que adaptam pequenos trechos de Luau para Lua. No Windows, uma alternativa é usar WSL ou ambiente Linux. Execute da raiz:

```sh
python Testes/build_imports.py --check
python Testes/validar_v09.py
python Testes/validar_local.py
```

`validar_v09` verifica 20 GLB, zonas de exclusão, projeções e índices; a comparação com v0.8 só ocorre se a pasta irmã `v08/Fonte` estiver disponível. `validar_local` testa combinações de fusão e projeção de caixas, não o motor completo. `build_imports` verifica XML, fontes e dependências. O empacotador histórico `empacotar.py` necessita de arquivos da v0.8; para uso normal em equipe prefira `build_imports.py`, independente da versão anterior.

## No Studio (pendente de homologação)

Durante Play, antes de abrir o duelo, execute na barra de comando do cliente:

```lua
local p=game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV09
print(table.concat(require(p.TestsPosicoes).run(),"\n"))
print(table.concat(require(p.TestsVisuais).run(),"\n"))
print(table.concat(require(p.TestsInteracao).run(),"\n"))
```

No servidor:

```lua
local p=game.ServerScriptService.AnimeCarssServidorV09
print(table.concat(require(p.TestsArena).run(),"\n"))
print(table.concat(require(p.TestsFusao).run(),"\n"))
```

Verifique as assinaturas dos módulos ao atualizar a versão. Teste também em duas janelas de cliente do mesmo servidor: pareamento, mundo, turno, ações, segredo da mão, desconexão. Verifique Saída e Script Analysis Luau. Valide:

- [ ] Início (Arena v140): 30 HP, 3 mana, 4 cartas e 2 mundos.
- [ ] Progressão 3/5/7/9, compra, mundos e saldo acumulado.
- [ ] Todos os oito biomas: 6 casas distintas, 0/1/2/5/6 ocupadas, afinidade, troca confirmada e retaguarda.
- [ ] Fusão compatível/incompatível, mudança de alvo, clique duplo lógico, suporte e poderes.
- [ ] Inspeção frontal com acessórios e obstáculos; HUD não corta cabeça/pés nem posições.
- [ ] Aparência e proporção dos modelos, efeito holográfico, desktop/mobile e 48 tropas.
- [ ] Partida longa, desconexão e limpeza do HUD/arena.

Registre resultado, versão/commit, modo, resolução, passos e captura se relevante. Não aprove arte sem observar a renderização real.


## v0.11
Execute `python Testes/validar_v011.py` para a linha de tempo real adaptada para Lua, geometria IK, buffer de revisões, contratos e comparação de regras. No Studio, execute `TestsCinematica` e `TestsNarutoVisual` conforme [CINEMATICA_V11.md](CINEMATICA_V11.md). Esses testes do Studio ainda estão pendentes.


## v0.11.1

Execute `python Testes/validar_v0111.py` para verificar orientação, geometria de IK, enquadramentos e preservação das regras contra o ZIP v0.11 (necessário para a comparação). `TestsOrientacao.run()` deve ser executado no cliente do Roblox Studio. Veja [calibração](CORRECOES_V111.md).

### v0.11.2 (cliente, pose de braços rígidos)

Execute `python Testes/validar_pose_r6.py`, a checagem geométrica offline da pose cruzada e da transição do Rasengan.

No Studio, rode `TestsPoseR6` na barra de comandos, em modo Edição ou no cliente de um Play. Ele não depende do asset do Naruto: monta um boneco R6, confere o caminho de braços rígidos, mede interpenetração em repouso e em 91 instantes do Rasengan e verifica a volta exata ao repouso.

```lua
local f = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(f.TestsPoseR6).run(), "\n"))
```

### v0.11.2 (cliente, inspeção sem obstrução)

No Play, com a mesa do duelo fechada, rode `TestsInspecao` na barra de comandos do cliente. Ele monta uma partida local (nada vai ao servidor), põe três tropas na mesma fileira dos dois lados e inspeciona as de profundidade 2 e 3. O teste falha se outra tropa ou decoração ficar na frente do alvo ou atravessar o plano da câmera, se o alvo sair cortado, se um nome de mundo aparecer sobre a inspeção ou se algo continuar oculto depois.

```lua
local f = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(f.TestsInspecao).run(), "\n"))
```

### v0.11.2 (cliente, visão estratégica)

No Play, com a mesa do duelo fechada, rode `TestsVisaoEstrategica` na barra de comandos do cliente. São duas partes:

- **Matemática:** 224 casos, combinando sete telas (de 1068×411 a 2732×2048), de um a quatro mundos, dois tamanhos de rival, com e sem contorno de cabelo e cartas, e duas alturas da barra do Roblox (58 e 36 px). Falha se algum ponto da mesa ou do rival sair da área livre, passar da linha dos retratos (o topo do HUD), cair sob um bloco do HUD nos cantos (retratos, botões da esquerda, placar da rodada e "Aproximar") ou sob a barra de ações, se nenhuma direção ficar justa ou se a câmera ficar mais longe que no ajuste centrado (`E.fit`) com a mesma área.
- **Cena local:** a mesa aberta é medida pela câmera do Roblox duas vezes: com o rival bot e com o avatar de quem roda o teste no lugar do rival (cabelo e acessórios reais). O topo do rival é medido quadro a quadro em repouso, nas poses de derrota e de vitória e com foco na primeira faixa. Falha se o corpo, as cartas ou os acessórios da cabeça dentro da folga `Avatares.HEADWEAR` passarem da linha dos retratos, se o rival ou alguma posição cair sob um bloco do HUD, ou se as posições ficarem sob a barra de ações ou fora das laterais. Se algum outro acessório (asas, capa) passar da linha dos retratos, o relatório avisa, mas o teste não falha. Nada é enviado ao servidor.

```lua
local f = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(f.TestsVisaoEstrategica).run(), "\n"))
```

## v0.11.2: regras e adaptador do servidor

Em uma máquina com o CLI oficial do Luau e Python 3:

```sh
python Testes/build_imports.py --check
python Testes/validar_servidor.py --luau luau
```

O runner resolve apenas a sintaxe de import para arquivos locais e executa
os módulos reais, incluindo o fluxo online em memória até vitória por HP,
privacidade, revisão, fusão, turno, limitações de RPC, W.O. e ressincronização.
Não executa duas instâncias Roblox; a validação real em Studio segue
[pendente](AUDITORIA_SERVIDOR_V112.md#entrega-e-integração).

## v0.12 (cliente, registro visual)

`TestsCatalogoVisual` confere o registro visual (`CatalogoVisual`) e a fachada `TropasAnime`. Não precisa do asset do Naruto e não cria nada na cena; roda no modo Edição ou no cliente de um Play. Falha se:

- uma carta com `visual` não tiver item no registro;
- um item tiver problema: campo desconhecido ou do catálogo lógico, chave desconhecida (pose, retrato, rig, frente, cinemática, animação), efeito de ataque que não existe em `AtaquesAnime`, AssetId no lugar de uma chave de som ou valor fora dos limites;
- o Naruto não tiver os valores de hoje (2,6 studs, braços cruzados, respiração de 3,6 s, retrato em busto, contorno);
- o validador aceitar um dos itens ruins que o teste monta, ou a fachada não separar um item ruim de um válido.

```lua
local f = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(f.TestsCatalogoVisual).run(), "\n"))
```

## Contrato v0.11.2 no cliente

`TestsProtocoloDuelo.run` confere o `ProtocoloDuelo` contra o `MatchRPC` real, com dois jogadores fictícios e relógio falso. Roda no modo Edição; o módulo do servidor entra como argumento:

```lua
local s = game.ServerScriptService.AnimeCarssServidorV111
local c = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(c.TestsProtocoloDuelo).run(require(s.MatchRPC)), "\n"))
```

Cobre:

- pedidos sem e com sessão;
- `actionId` repetido recusado sem reaplicar;
- evento contíguo do rival encenado uma vez;
- lacuna de revisões sem animação;
- `matchId` antigo;
- desistência com W.O. para o rival;
- Cancelar da fila sem `matchId`;
- a janela de 64 eventos.

`TestsProtocoloDuelo.remote` faz a ida e volta pelo `RemoteFunction` real, com GUIDs do `HttpService`, num treino contra bot. Rode no cliente de um Play, antes de abrir o duelo: o teste encerra a sessão que o jogador tiver.

```lua
local c = game.StarterPlayer.StarterPlayerScripts.AnimeCarssArenaV111
print(table.concat(require(c.TestsProtocoloDuelo).remote(), "\n"))
```

Falta validar à mão:

- um treino contra bot completo pela tela: jogadas, animações do rival e fim do duelo;
- o toque duplo em **Desistir** no treino e no duelo local;
- com dois clientes no mesmo servidor, o W.O. na tela do rival e a troca de sessão.
