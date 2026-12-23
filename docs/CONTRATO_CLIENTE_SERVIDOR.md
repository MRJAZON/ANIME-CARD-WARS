> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

# Contrato cliente–servidor | v0.11.2

## Compatibilidade

Único remote: `ReplicatedStorage.AnimeCarssV11RPC` (`RemoteFunction`).
O servidor recebe `Player` do motor e deriva o assento a partir de `UserId`;
não confia em uma identidade enviada pelo cliente. Não há dependências novas.

```luau
local ok, mensagem, snapshot, assento = remote:InvokeServer(comando, args)
```

`ok` é booleano; `mensagem` é string em PT-BR; `snapshot` e `assento` (1 ou 2)
podem faltar. As strings atuais **não são códigos estáveis**. Trate ausência
de snapshot e falha de transporte separadamente e faça nova consulta de estado.
O cliente v0.11.1 funciona com os campos legados; não precisa enviar os opcionais.

| Comando | Entrada legada | Resultado |
| --- | --- | --- |
| `start` | `mode`: `bot`, `local` ou `online`; `profile` e `luck` opcionais | Cria, entra na fila ou devolve sessão ativa do mesmo modo. Outro modo não substitui um duelo ativo: é preciso sair antes. Online força Arena sem sorte. |
| `state` | `since` opcional | Snapshot atual, ou próximo snapshot contíguo em duelo online. Estar na fila sem partida pode retornar `false`. |
| `select` | `actor`, `rev`, `a`; `b` na abertura, `power` na abertura | Aplica escolhas de mundos compatíveis com a fase e confirma quando ambos escolheram. |
| `action` | `rev`, `action` | Valida turno, regras, mana, carta, posição e alvo no servidor e resolve a ação. |
| `bot` | `rev` | Executa um passo do bot no treino, somente no turno dele. O cliente legado que envia `action` nesse comando não dirige a decisão. |
| `leave` | `{}` | Cancela a fila ou desvincula; em duelo online ativo, o rival vence por W.O. |

Tipos de ação: `endTurn`, `summon`/`swap`/`evolve` (`card`, `lane`),
`fusion` (`card`, `second`), `attack`/`support` (`lane`, `target`) e `power`.
Índices inteiros começam em 1: `card` e `second` referem-se à mão da revisão
enviada; `lane` e `target` são posições atuais. `swap` explícito preserva o
comportamento aprovado de substituir tropa; não é uma invocação comum.
Nos modos local e treino o proprietário do aparelho recebe ambos os lados,
como antes. O bot não decide a partir da mão humana.

## Revisão, identidade e erros

- `snapshot.matchId`: identificador imutável da sessão. Opcional no pedido
  de qualquer comando depois de `start`; se presente, deve coincidir com
  a sessão atual. Use-o em todos os pedidos de um cliente novo.
- `rev`: revisão exata do snapshot para `select`, `action` e `bot`. Não
  presuma que ela começa em 0. O servidor inicia cada partida acima da maior
  revisão já emitida pelo processo e avança dentro da sessão; isso protege o
  cliente legado de ações de uma revisão antiga. No treino, a seleção humana e
  a resposta imediata do bot podem avançar duas revisões numa chamada.
- `actionId`: opcional em `select`, `action` e `bot`, com `matchId`
  obrigatório quando usado. Use um ID novo por intenção e mantenha-o em uma
  tentativa de reenvio. Aceitam-se 1–64 caracteres alfanuméricos, hífen e
  sublinhado. Por jogador/sessão, as 64 últimas ações aceitas com ID ficam
  registradas. Duplicata é rejeitada sem reaplicar, acompanhada do estado
  atual. IDs expulsos da janela não substituem a verificação de revisão; não
  atualize a revisão de uma intenção antiga automaticamente.
- Entradas inválidas, comando fora de fase/turno, sessão ou revisão divergente
  e chamada cedo demais podem retornar `false`. Quando houver snapshot,
  ele é sempre destinado ao solicitante. Legado: `leave` sem `matchId`
  ainda não distingue a sessão antiga da atual.
- Limite: 55 ms por jogador por classe de chamada (`state` ou demais comandos
  válidos). Controle de frequência não substitui autorização nem revisão.

## Snapshot e apresentação

Campos legados: `choosing` (0 ou assento que escolhe), `players`, `turn`,
`round`, `lanes`, `winner` (0 em andamento, 1 ou 2 vitória), `rev`,
`log`, `cfg`, `users` (UserIds dos participantes) e `last`.
`endReason` acrescenta `rules` ou `left` no desfecho. O campo `field`
é lista densa de tropas públicas, ligadas à posição por `lane`.
A configuração contém parâmetros públicos, não a ordem interna do baralho;
`cfg.cap` usa um teto serializável quando o modelo usa infinito.

No online, o servidor filtra cada snapshot e histórico separadamente:
mão, ofertas e escolhas pendentes do rival não são transmitidas. O
poder da abertura só se torna público ao concluir a seleção. O baralho
interno não sai do servidor. Para fusão rival, `last.action` contém
apenas `kind`; seu resultado privado também não aparece no log do oponente.

`last` contém `actor`, `action`, `rev`, `message`, `eventId` e,
para ataque, `event` com os dados existentes (carta, alvo, dano em
`final`, vida `before`/`after`). O `eventId` em `last` é estável e
combina sessão e revisão; não confundir com IDs das cartas. Uma
seleção de mundo ou W.O. não reutiliza o evento visual anterior.
O histórico retém até 24 snapshots por participante; se a revisão pedida
sair da janela ou não for contígua, `state` devolve o snapshot atual. O
novo cliente deve ressincronizar sem encenar ações omitidas, ignorar revisões
antigas e deduplicar por `eventId`. O servidor nunca aguarda animações.

O cliente v0.11.1 deriva disponibilidade com os mesmos módulos de regras
sobre o snapshot, e o servidor sempre revalida. A filtragem de dados pode
limitar prévias de informação privada. Não existe lista de ações/alvos nem
códigos de erro versionados nesta versão.

## Para o Programador 01 (mudanças não feitas aqui)

- Quando atualizar o controlador Luau, enviar `matchId` e `actionId`,
  deduplicar `eventId` e trocar de sessão explicitamente ao receber novo
  `matchId`. Não repetir animações em ressincronização.
- Adicionar controle explícito de **Desistir** que chama `leave`, separado
  do botão que só fecha a tela para voltar ao mapa. A versão v0.11.1 tem
  cancelamento da fila, não desistência explícita na HUD do duelo.
- A animação do Rasengan continua representando um único ataque de 5 de
  dano base do Naruto, sem aplicar dano adicional.

## Extensão compatível v141 — dificuldade do bot
- `start`: campo opcional `difficulty` exclusivamente se `mode="bot"`.
  Valores aceitos: `"facil"`, `"normal"`, `"dificil"`; falta do campo
  implica Normal, compatível com clientes antigos. Valores desconhecidos ou
  em modos local/online são rejeitados. Sessão existente conserva sua escolha.
- Snapshot do bot inclui `botDifficulty` com valor validado. Não aparece
  em duelos locais/online. A ação `bot` não recebe uma dificuldade nova:
  a tomada de decisão utiliza somente a configuração da sessão.
- A prévia de dano e as setas do cliente são exclusivamente locais; usam
  `Regras.options` e dados visíveis e não submetem estimativa ao servidor.
  O servidor continua validando a ação e calculando o resultado real.
