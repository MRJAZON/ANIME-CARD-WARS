> **Atualização v145:** a Arena agora inicia com 40 HP, alterna a iniciativa entre rodadas, concede +1 mana por fusão válida e usa os poderes atualizados. Consulte [balanceamento v145](BALANCEAMENTO_V145.md); o texto abaixo registra a versão histórica quando houver divergência. A implantação no Studio permanece pendente.

> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

# Manual de regras — modo Arena v0.9

Este manual descreve a implementação atual de `Config`, `Progressao`, `CardCatalog`, `Regras`, `Mundos`, `Fusao`, `Suporte`, `PoderBase` e `LuckAndSkills`. Os valores são provisórios de balanceamento. Os perfis legados Referência e Progressão têm regras distintas; não confundi-los com Arena, o modo padrão.

## 1. Preparação, rodada e vitória

- Dois lados, numerados 1 e 2; cada jogador começa com 12/12 HP na versão histórica descrita aqui (Arena v140: 30/30 HP; veja PARTIDA.md).
- Cada lado escolhe dois mundos diferentes de oito disponíveis e equipa um Poder Base. A seleção é sequencial, e as escolhas de ambos são efetivadas antes do começo da rodada.
- Cada jogador recebe quatro cartas Tipo 1 (duas por mundo) e 3 mana. A mão inicial não recebe três cartas extras.
- O jogador 1 começa. Uma rodada compreende o turno do jogador 1 e o turno do jogador 2. Ao terminar o segundo turno começa a próxima rodada. A mana e a compra são creditadas aos dois lados no início da rodada, depois das escolhas de mundo quando aplicável.
- Vence quem reduzir o HP do rival a zero. Não existe limite de rodadas no modo Arena; após a rodada 9 o jogo continua normalmente. Em duelo online, sair/desconectar também concede vitória ao outro lado se o duelo não terminou.

## 2. Progressão

| Rodada | Mana recebida (não total) | Compra | Mundos por lado | Tipo máximo comprado |
|---|---:|---|---:|---:|
| 1 | 3 | 4 Tipo 1 | 2 | 1 |
| 2 | 3 | 3 Tipo 1 | 2 | 1 |
| 3 | 3 | 2 Tipo 2 + 1 Tipo 1 | 2 | 2 |
| 4 | 3 | 3 entre tipos liberados | 2 | 2 |
| 5 | 5 | 1 Tipo 3 + 2 de tipos anteriores | 3 | 3 |
| 6 | 3 | 3 entre tipos liberados | 3 | 3 |
| 7 | 7 | 3 entre tipos liberados | 3 | 3 |
| 8 | 3 | 3 entre tipos liberados | 3 | 3 |
| 9 | 9 | 1 Tipo 4 + 2 de tipos anteriores | 4 | 4 |
| 10+ | 3 | 3 entre tipos liberados | 4 | 4 |

Mana não gasta acumula; não existe teto de gameplay na Arena (`math.huge` no servidor, valor finito no snapshot). Sem gastos: 3, 6, 9, 12, 17, 20, 27, 30 e 39 até rodada 9. Cartas não utilizadas ficam na mão. A distribuição é atualmente algorítmica/determinística, não um baralho aleatório de tamanho fixo. O filtro de compra usa apenas mundos escolhidos. A escolha de novos mundos nas rodadas 5 e 9 ocorre antes da compra e do crédito daquela rodada.

## 3. Mundos e posições

IDs oficiais: 1 Dunas, 2 Pradaria, 3 Inferno, 4 Noite Escura, 5 Bosque, 6 Geleira, 7 Céu, 8 Rochoso. Cada jogador escolhe independentemente; o mundo da carta precisa corresponder ao mundo da própria posição, não ao mundo rival.

Cada mundo contém duas faixas laterais, cada faixa com Frente, Meio e Retaguarda. Seis posições por mundo: A1/A2/A3 e B1/B2/B3. São 12/18/24 posições por lado com 2/3/4 mundos. Índices globais (base 1): `pos=(faixa-1)*3+profundidade`, `faixa=ceil(pos/3)`, `mundo=ceil(pos/6)`. A defesa utiliza a faixa correspondente no outro lado, independentemente do bioma.

## 4. Catálogo de cartas

128 variantes Arena: 8 mundos × 4 níveis × 4 famílias. IDs `Familia@idMundo:nivel` (ex.: `Akari@1:2`). Classes funcionais e papéis internos:

| Família | Papel interno | Classe | ATQ / PV Tipo 1 | Tipo 2 | Tipo 3 | Tipo 4 |
|---|---|---|---|---|---|---|
| Akari | Duelista | Ofensiva | 4/2 | 5/4 | 6/6 | 7/8 |
| Goro | Guardião | Defensiva | 1/6 | 2/8 | 3/10 | 4/12 |
| Rei | Espadachim | Ofensiva | 3/3 | 4/5 | 5/7 | 6/9 |
| Yuna | Sentinela | Suporte | 2/5 | 3/7 | 4/9 | 5/11 |

Sufixos de nomes: Tipo 1 sem título, Tipo 2 Solar, Tipo 3 Astral, Tipo 4 Dimensional. Custo de mana = nível; incremento por nível: +1 ATQ e +2 PV. Os perfis antigos têm variantes próprias e a carta Akari Ascendente. Não confundir suas regras com a Arena.

## 5. Invocação e troca

Selecione uma carta e clique em uma posição própria compatível, livre, com mana suficiente. A ação consome a carta e o custo; a tropa entra com PV máximo e `born=rodada atual`. A Arena permite no máximo três entradas por lado na primeira rodada; nas demais não há limite adicional configurado além de mana e espaço. Posição ocupada não é livre: a troca (swap) é uma ação separada com confirmação; remove a tropa antiga, sem devolvê-la à mão, e paga o custo integral da nova. Preserve essa regra até decisão explícita de design. Uma carta obtida por fusão pode ser invocada antes de sua liberação natural por compra.

## 6. Combate, suporte e inspeção

Uma tropa está pronta se `born < rodada` e `acted != rodada`. Portanto, não ataca na rodada em que foi invocada; cada tropa normalmente tem uma ação por rodada. Só o jogador do turno pode executar ações. O símbolo de espada indica prontidão. Clique na espada ou no botão Atacar da inspeção; selecione um alvo e clique nele novamente para confirmar. Selecionar outro alvo não deve executar dano. O anel branco com contorno preto marca o atacante e o alvo. A tropa inimiga mais próxima da frente na mesma faixa protege as que estão atrás, independentemente da sua classe. Se a faixa inimiga está vazia, ataque direto ao jogador clicando em uma posição válida da faixa. Não há contra-ataque automático no núcleo. O dano é aplicado ao PV da tropa ou ao HP do rival; PV zero remove a tropa, HP zero encerra a partida.

Por padrão a sorte está desativada. Modos locais opcionais: Semente/Aleatória; 10% esquiva, 15% crítico (condicionado a não esquivar), multiplicador 2 e variação de até ±15%; arredondamento do dano ao inteiro mais próximo. O online força Arena e sorte desativada. Hooks de `LuckAndSkills` permitem bônus antes do dano.

Yuna/Suporte pode curar até 2 PV de um aliado ferido (inclusive a própria tropa se for alvo válido), limitada ao máximo. Usa a ação da rodada e exige prontidão. O sistema de farm de mana de perfis anteriores não roda na Arena. Inspecionar uma tropa mostra os atributos atuais e aproxima a câmera; não consome ação. ESC/cancelar volta ao tabuleiro.

## 7. Fusão

Arraste uma carta sobre outra na mão. Somente cartas distintas com o mesmo nível (1, 2 ou 3) e mesma classe (Ofensiva/Defensiva/Suporte) podem ser fundidas. Nível 4 não evolui. Mundo e família podem diferir. O resultado mantém família e mundo da carta arrastada e sobe um nível, preservando a classe. Ex.: `Akari@1:1 + Rei@2:1 -> Akari@1:2`. Não custa mana; consome duas cartas e gera uma. Se inválida, não altera a mão nem os recursos. O servidor valida índice da mão e revisão da partida; IDs do catálogo não são identificadores únicos de instância.

## 8. Poder Base

Equipado na seleção inicial; recarga de três rodadas após uso. Sem necessidade de carta em campo. Somente no turno do dono, com mana e recarga disponíveis.

| Poder | Mana | Efeito |
|---|---:|---|
| Meteoro | 8 | 3 de dano a todas as tropas inimigas |
| Aurora | 7 | Recupera até 4 HP do jogador e até 2 PV de cada aliado |
| Ruptura | 10 | 4 de dano direto ao rival |

## 9. Modos e limites atuais

Treino contra bot (IA heurística), duelo local (um cliente alterna os lados) e duelo online no mesmo servidor Roblox. Não há matchmaking entre servidores, ranking persistente ou coleção persistente de cartas na v0.9. O balanceamento, o tamanho máximo prático da mão e o desempenho de partidas longas exigem testes de jogo.
