# v0.11.2 | Auditoria e estabilização do servidor

Base: `23ac70d451a5162257164f5c7536b73cb7921e43`,
[PR #1](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/1).
A `main` ainda apontava para v0.9 (`5034cfa`). A consulta de branches,
tags e cabeças de PR no início da auditoria não revelou versão mais nova.
O trabalho v0.11.1 do Programador 01 fica como pré-requisito, sem merge nesta entrega.

## Inventário e fronteiras

| Arquivo(s) em `Fonte/` | Papel real |
| --- | --- |
| `Servidor.server`, `MatchRPC` (novo) | Adaptador Roblox, fila local à instância, assentos, sessões, revisão, despacho, filtragem e limite de chamadas. |
| `Regras`, `MatchState`, `Types`, `Config` | Transições e invariantes; estado, RNG por partida, tipos e variantes Arena/Referência/Progressão. |
| `CardCatalog`, `Mana`, `Progressao`, `Mundos` | Definições e compra, saldo/gasto, marcos, seleção e mapeamento lógico de posições. |
| `Fusao`, `Suporte`, `PoderBase` | Fusão por índice/revisão, cura de aliado, custo/recarga/efeitos do poder. |
| `LuckAndSkills` | Eventos autoritativos, modificação de dano e sorte configurável; não é ainda um motor universal de efeitos. |
| `BotAI` | Heurística de nível único com validação por `Regras.check`; não consulta a mão humana. |
| `HistoricoVisual` | Buffer de snapshots filtrados; camadas de câmera/efeito no cliente não comandam o dano. |
| `Alvos`, `Selection`, `PosicoesArena` | Prévia e interação local, mapeamento/geométrico visual. A posição válida para o servidor vem de `Mundos` e `Regras`. |
| `Duelo.client`, `PrepararTropas`, `Mesa.server` | Consumidor do RPC, preparação de assets existentes e script opcional de avatar (não empacotado), respectivamente. Mantidos. |

O estado canônico nasce em `MatchState`. `MatchRPC` liga duas pessoas a um
mesmo estado online ou uma pessoa aos dois lados de modos locais. O fluxo
existente é: fila (fora da partida) → escolha de mundos/poder → turno →
expansão quando aplicável → vitória/saída. As transições de regra e
validação não cedem o controle entre a verificação e a mutação. O cliente
recebe projeções, não RNG, hooks ou o estado interno serializado.

## Achados e decisões

| Prioridade | Achado | Encaminhamento |
| --- | --- | --- |
| P0 | Nenhum P0 confirmado na auditoria de código e regressões offline. | Não equivale a homologação ou teste de segurança do Roblox publicado. |
| P1 | Um pedido inválido de iniciar podia encerrar a sessão ativa. Repetir início também podia interromper a partida. | Modo validado antes de trocar estado; início idempotente do mesmo modo em sessão ativa; troca pede saída explícita. |
| P1 | Revisões reiniciavam entre sessões; faltava identidade persistente no contrato. | Revisões iniciais crescentes no processo. ID de sessão e IDs opcionais de ação, sem quebrar o cliente anterior. |
| P1 | No cliente atual, fechar a tela da partida não significa desistir; falta acionamento explícito de W.O. na HUD. | Contrato e solicitação técnica ao Programador 01. Não alterado no cliente. O servidor já aceita saída, e desconexão é W.O. |
| P2 | O snapshot copiava a estrutura do jogador e removia só alguns campos depois; escolhas e poder pendentes não tinham fronteira explícita. | Projeção explícita e filtragem também no histórico; mãos rivais e resultado de fusão continuam privados. |
| P2 | Histórico pode pular animações após expirar a janela; HUD anterior não usa IDs de eventos. Dano de poder e W.O. não têm o mesmo detalhe que o ataque. | Estado atual, ID de evento e motivo de encerramento expostos, sem mudar a apresentação. Contrato universal fica para versões seguintes. |
| P2 | Até 24 snapshots por jogador; cópias completas de projeções e varredura do bot crescem com a mão. A fusão do bot pode varrer pares. | Sem alegar escala de produção. Medir pressão de snapshots e bot antes de migrar a deltas/índices. Não limitar mãos por conta própria. |
| P3 | Sem matchmaking entre servidores, reconexão, limite de turno, persistência, economia ou ranqueamento. | Fora da v0.11.2. Não ativar sem critérios de aceitação próprios. |

## Regras conferidas e preservadas

- Arena começa com 12 HP, 3 mana, 4 cartas (duas por mundo), 2 mundos.
  Nas rodadas seguintes compra 3; a concessão especial **faz parte das 3**:
  nas rodadas 3, 5 e 9 as compras são, respectivamente, 2+1, 1+2 e 1+2
  (garantidas + demais). Não há descarte automático. Mana acumula;
  padrão +3, com +5/+7/+9 nos marcos 5/7/9.
- Tipo 1/2/3/4 custa 1/2/3/4 e libera naturalmente nas rodadas 1/3/5/9.
  Fusão aceita duas cartas distintas de mesmo tipo e classe; famílias e
  mundos podem diferir se os outros critérios baterem. A primeira carta
  define família e mundo resultantes. Sem trava de rodada na Arena.
- Há expansão para 3/4 mundos nas rodadas 5/9, seis posições por mundo e
  lado, dois corredores lógicos de três profundidades. A primeira tropa
  encontrada no corredor defende; sem prioridade nova. Invocar consome mana
  e exige posição do mundo certo. Troca em casa ocupada é ação explícita.
- Tropas agem a partir da rodada seguinte à invocação, uma vez por rodada
  em ataque ou suporte. Cura de suporte: 2 PV até o máximo. Um Poder Base
  por jogador; Meteoro 8 mana, Aurora 7, Ruptura 10 e recarga de 3 rodadas.
- Naruto: `Akari@2:2`, Pradaria, Ofensiva, T2, custo 2, ataque 5, vida 4.
  Rasengan continua visual. Não foi criada uma segunda fonte de dano.
- Arena vigente não termina automaticamente após a rodada 9 e não possui
  desempate por vida. O rumo de regras divergentes de protótipos mais
  antigos deve ser aprovado antes de alterar. Referência e Progressão
  permanecem variantes legadas, não as regras do online.

## Entrega e integração

Branch: `feat/server-core-foundation`, destinada a revisão por PR separado
com base na branch do PR #1. Sem merge automático.

- Criados: `Fonte/MatchRPC.luau`, `Fonte/TestsMatchRPC.luau`,
  `Testes/validar_servidor.py`, este diagnóstico e o
  [contrato cliente–servidor](CONTRATO_CLIENTE_SERVIDOR.md).
- Modificados: adaptador em `Fonte/Servidor.server.luau`, `IMPORTS.json`,
  pacote servidor `AnimeCarss-Servidor-v111.rbxmx` regenerado e documentação
  de arquitetura, testes e mudanças. Nome do arquivo e da pasta de import
  mantidos por compatibilidade; use a cópia **da branch v0.11.2**.
- Dependências de execução: módulos Luau existentes e serviços nativos
  Players, ReplicatedStorage e HttpService. O CLI oficial do Luau e Python 3
  são somente para validação offline.
- No Studio, em cópia de teste, substitua a pasta antiga
  `AnimeCarssServidorV111` em `ServerScriptService` pelo import de servidor
  desta branch. **Não instale as duas versões do servidor lado a lado.**
  Mantenha `StarterPlayerScripts`, cliente do PR #1, mapa e assets como estão.
  Não publique a experiência para rodar essa validação local.
- Homologação pendente: Studio → Teste → Servidor e 2 clientes. Confira
  fila, escolhas, sigilo das mãos, rodada, ataque e animação sob latência,
  partida até vitória, desconexão e novo duelo. Mantenha o PR em rascunho
  até revisão humana. Em modo servidor, execute também
  `require(game.ServerScriptService.AnimeCarssServidorV111.TestsMatchRPC).run()`.

## Resultado dos testes offline

- CLI Luau oficial (`d991dad`): 5 suítes e 27 resultados confirmados.
  `TestsArena` terminou o duelo de bots em 124 ações; `TestsMatchRPC`
  executou uma partida online lógica por HP, com dois assentos simulados,
  além dos fluxos de W.O. e histórico. `TestsFusao` verificou 16.384
  pares de catálogo (1.152 aceitos, 15.232 recusados).
- Compilação Luau dos três módulos/scripts adicionados ou alterados:
  passou. Análise estrita dos dois módulos independentes com resolução de
  imports offline: sem diagnósticos. O adaptador `Servidor.server` depende
  dos tipos Roblox e foi compilado, não executado no motor.
- Manifesto/XML: 23 scripts servidor e 50 do cliente conferidos.
  `git diff --check` sem erros. Cliente, mapa, câmeras, HUD e modelos
  não foram alterados. Não foram realizados testes de carga em produção.
