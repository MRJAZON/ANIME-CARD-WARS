> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

# Arquitetura técnica

Luau `--!strict`, comentários em português, módulos Roblox irmãos em duas árvores. A fonte está em `Fonte/` e é compartilhada para evitar divergências. O manifesto `IMPORTS.json` descreve exatamente o que vai em cada RBXMX; o pacote contém 40 fontes únicas, 38 scripts no cliente e 18 no servidor (há módulos duplicados na distribuição).

```mermaid
flowchart TD
  Input[HUD / mão / clique / arraste] --> Client[Duelo.client]
  Client --> Preview[Regras.check / Alvos / Selection]
  Client -->|RemoteFunction + revisão| Server[Servidor.server]
  Server --> Core[Regras.apply / selectWorlds]
  Core --> State[MatchState / Types]
  Core --> Systems[CardCatalog / Mana / Progressao / Mundos / Fusao / Suporte / PoderBase]
  Core --> Events[LuckAndSkills]
  Server -->|snapshot filtrado| Client
  Client --> Scene[Mesa3D / Biomas / Figuras / Marcadores / EnquadramentoCamera]
  Client --> UI[AnimeUI / Mao3D / Inspecao / AudioVFX]
```

## Responsabilidades dos arquivos

| Arquivos | Função |
|---|---|
| `Types`, `Config`, `MatchState` | Contratos tipados, configuração, estado, gerador aleatório por partida |
| `Progressao`, `Mana`, `Mundos` | Marcos de rodada, saldo, seleção e mapeamento lógico |
| `CardCatalog`, `Fusao` | Catálogo e mutação validada de mão |
| `Regras`, `Suporte`, `PoderBase` | Validação e execução de ações, combate, cura, poder e vitória |
| `LuckAndSkills`, `BotAI` | Eventos, cálculo de dano, IA heurística que usa Regras.check |
| `Servidor.server`, `MatchRPC` | Adaptador Roblox, sessões, pareamento local, RPC, snapshots e validação |
| `Duelo.client`, `Selection`, `Alvos` | Controlador da sessão, seleção e confirmação de ações |
| `AnimeUI`, `Mao3D`, `Inspecao` | HUD, mão 3D, arraste e detalhes da tropa |
| `Mesa3D`, `PosicoesArena`, `SlotFeedback`, `Marcadores` | Arena, coordenadas, hitboxes, feedback, seleção e animações |
| `Biomas`, `CatalogoBiomas`, `ModelosBiomas`, `ModelosDados` | Composição dos terrenos, biblioteca nativa e modelos opcionais |
| `Figuras`, `Avatares`, `AudioVFX`, `EnquadramentoCamera` | Personagens, avatares, feedback e enquadramento |
| `ArteTerreno` | Recurso de arte anterior preservado, não é o piso principal da v0.9 |
| `Mesa.server` | Script opcional legado para desativar avatar; não integra os RBXMX atuais |
| `Tests`, `TestsArena`, `TestsFusao`, `TestsInteracao`, `TestsPosicoes`, `TestsVisuais` | Testes de regras, interações, posições e câmera |

## Instâncias Roblox

- `ServerScriptService/AnimeCarssServidorV111/Servidor` (Script).
- `StarterPlayer/StarterPlayerScripts/AnimeCarssArenaV111/Duelo` (LocalScript), com módulos irmãos.
- `ReplicatedStorage/AnimeCarssV11RPC` (RemoteFunction criada pelo servidor).
- `ReplicatedStorage/AnimeCarssModelosV09` (pasta opcional de modelos importados).
- `PlayerGui/AnimeCarssHUD` (ScreenGui criada pelo cliente).

Não rode versões diferentes juntas. Cliente e servidor precisam usar o mesmo identificador de RPC e os mesmos módulos compartilhados.

## Protocolo RPC

Consulte o [contrato vigente](CONTRATO_CLIENTE_SERVIDOR.md) para comandos,
retornos, campos privados, revisão e sincronização visual.

## Estado de partida

`Match`: jogadores, turno, rodada, número de posições, fase choosing, vencedor, revisão, configuração, log, RNG e hooks. `Side`: mundos, ofertas, escolhas, HP, mana, gasto, crédito, entradas, poder equipado/rodada de uso, mão, deck e campo. `Unit`: id de catálogo, dono, posição, PV, rodada de entrada, rodada da última ação/farm. `Action`: intenção, não resultado. A revisão aumenta a cada ação aceita e impede repetição de intenções antigas. As cartas na mão são IDs de catálogo indexados por posição; não há UUID persistente de instância.

## Separação lógica e visual

A renderização local nunca decide dano, saldo ou resultado. O cliente calcula previews com módulos compartilhados, solicita ação e anima o resultado autoritativo. Inspeção, arraste, seleção, câmera e biomas não devem modificar o estado de partida. Na expansão, mantenha índices lógicos e dados das tropas; reconstruir somente arte que mudou. A arena usa dimensões de `PosicoesArena` (passo 12 studs, meio comprimento 10,3, distância lateral 2,1, profundidades 1,75/4,95/8,15) e `Mundos` para IDs. A exclusão visual é uma política de layout, não regra de jogo.

## Como estender

- Carta: altere `CardCatalog` e verifique IDs, classe, nível, evolução, aparência em `Figuras` e os testes de catálogo.
- Poder: inclua definição/efeito em `PoderBase`, UI de seleção e feedback; valide recarga, custo, vitória e snapshots.
- Mundo: sincronize lista/ID em `Mundos`, catálogo de cartas, arte/composição, escolhas, limites do RPC e testes. O código atual pressupõe oito mundos em vários pontos.
- Combate: altere `Regras` primeiro, depois feedback/UI/bot; não adicione dano no cliente.
- Visual: mantenha `CanQuery`/colisões e zonas reservadas, não altere IDs lógicos.


## Apresentação cinematográfica (v0.11)

A lógica de partida continua em Regras e no servidor. Cinematica define os pesos por etapa; NarutoRig resolve pose/IK; TropasAnime mapeia a carta para modelo e ataque; AtaquesAnime despacha efeitos; Rasengan apresenta energia; CameraAtaque calcula a câmera; Avatares constrói réplicas sentadas. Duelo/Mesa3D serializam a apresentação e restauram a câmera. HistoricoVisual armazena até 24 snapshots filtrados por participante, para reproduzir revisões contíguas. Consulte [CINEMATICA_V11.md](CINEMATICA_V11.md).


## v0.11.1

`OrientacaoPersonagem` resolve a frente importada antes de `NarutoRig` capturar as juntas. `Retrato3D` reutiliza a frente do rig com câmera dedicada. `Avatares` normaliza o corpo a 11,7 studs sem incluir acessórios na escala e `Mesa3D` recompõe a perspectiva. O servidor e o RPC da v0.11 permanecem os mesmos. Veja [calibração](CORRECOES_V111.md).

## Contrato v0.11.2

O adaptador Roblox delega sessões, transporte e projeções privadas ao
`MatchRPC`; o núcleo de regras não mudou. Consulte o
[contrato atual](CONTRATO_CLIENTE_SERVIDOR.md) e a
[auditoria da v0.11.2](AUDITORIA_SERVIDOR_V112.md).

## Contrato v0.11.2 no cliente

`ProtocoloDuelo` acrescenta o `matchId` da sessão a todo pedido e um `actionId` novo a cada intenção (`select`, `action`, `bot`). Não decide regras nem usa serviços. O `Duelo.client` só encena o `last` de um snapshot contíguo (revisão anterior + 1) cujo `eventId` ainda não viu. Numa lacuna, ressincroniza sem animar. Um snapshot de outra sessão, como a resposta "Partida expirada.", recomeça a mesa do zero. Sem resposta do servidor, o cliente consulta o estado em vez de reenviar. **Desistir** chama `leave` com o `matchId` e pede um segundo toque em até 3 s; no online, o rival vence por W.O. e vê isso no resultado. **Mapa** só fecha a tela.

## v0.12 (fase 1, registro visual)

`CatalogoVisual` é o registro visual dos personagens: modelo, rig esperado, frente, pose, efeito de ataque, retrato, contorno, altura, respiração, sons (só chaves lógicas) e cinemática, sem nenhum campo de combate. Não depende de outros módulos. `TropasAnime` monta a fachada a partir dele, confere o efeito de ataque em `AtaquesAnime` e ignora, com aviso, um item inválido. Até a fase 3 o jogo lê só `asset` e `attack`; os outros campos registram os valores que o `NarutoRig`, o `Retrato3D` e a `CameraAtaque` ainda usam fixos. Veja [PLANO_V012.md](PLANO_V012.md).
