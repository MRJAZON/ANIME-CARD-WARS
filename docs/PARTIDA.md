> **Atualização v145:** a Arena agora inicia com 40 HP, alterna a iniciativa entre rodadas, concede +1 mana por fusão válida e usa os poderes atualizados. Consulte [balanceamento v145](BALANCEAMENTO_V145.md); o texto abaixo registra a versão histórica quando houver divergência. A implantação no Studio permanece pendente.

# Arena · regras e troca de mensagens

## Compra, custo e fusão

As rodadas 1, 3, 5 e 9 introduzem T1, T2, T3 e T4 nas compras. Os custos são 1, 2, 3 e 4. A fusão ainda pode adiantar um tipo. A abertura concede três de mana e quatro cartas, duas por mundo. Depois entram três cartas por rodada. A concessão de mana é três, exceto nas rodadas 5, 7 e 9, em que é igual ao número da rodada. Mantêm-se saldo acumulado, limite inicial de entradas e as condições de vitória anteriores. Os dois mundos iniciais recebem mais um nas rodadas 5 e 9. Cada mundo tem duas faixas com frente, meio e retaguarda.

O catálogo conserva as famílias legadas. O primeiro T1 de cada mundo prioriza a família em destaque, se houver. As garantias são duas T2 na rodada 3, uma T3 na 5 e uma T4 na 9. A escolha de terreno é cíclica com drawOffset. Nos marcos, a escolha de família começa no destaque. Se a forma não existe, a busca segue o ciclo Akari, Goro, Rei e Yuna **no mesmo terreno e tipo**. Geleira usa Rei em T4 e Bosque usa Akari. Todos os mundos têm alternativa. Se uma edição futura eliminar todas as candidatas, eligible interrompe com o mundo e tipo inválidos, para expor a inconsistência do catálogo. Não existe compra de Shukaku.

Na fusão, duas cartas distintas precisam ter o mesmo tipo e a mesma classe. A carta arrastada determina a cadeia de evolução. O campo nextId garante que a evolução mantém família, mundo e classe. A ausência de destino impede o consumo. A evolução em campo do perfil anterior preserva sua própria regra. Série, família, forma, classe, mundo e chave visual são campos distintos. Veja [todas as variantes](MODELOS.md).

## Vida dos jogadores (v140)

A Arena inicia com **30/30 HP** por jogador por solicitação explícita do proprietário em 22/12/2026. É um parâmetro provisório de balanceamento; dano das cartas, custo, mana, sorte, cura, habilidades, condição de vitória e progressão continuam inalterados. Aurora cura até o máximo real. Os modos legados Referência e Progressão conservam 12/12.

## Campo e ações

DEF é a vida máxima. A primeira tropa presente de cada faixa protege as três profundidades. Na faixa sem tropa, o ataque comum é direto e atinge o jogador uma vez. A colocação comum só permite agir em uma rodada posterior. Atacar, curar, transformar e banir gastam a ação da instância. Os índices continuam internos, sem coordenadas nos textos das casas.

- **Baryon** acumula até dois ataques normais válidos, inclusive contra o jogador. Os três projéteis compartilham o mesmo resultado. Pode guardar a carga ou usá-la para banir outra tropa em qualquer faixa por zero de mana. O alvo aliado exige confirmação. A reserva impede invocação e troca. A peça fica fora do campo e de todos os efeitos até o começo de R+2, mesmo que o autor saia. Retorna com a mesma identidade, forma, vida e carga. A partida pode terminar antes do retorno.
- **Gaara Beast Mode** pronto paga seis para entrar como Shukaku com 14/14, o mesmo dono, UID e posição. A transformação consome a ação e permanece até a morte. Não há troca para remover Shukaku. Após banimento a mesma forma retorna.
- **Shukaku** atinge a frente de duas faixas distintas quando possível. Com uma frente, ataca uma vez. Sem tropas adversárias, pode atacar o jogador uma vez. Os cálculos usam a mesma mesa anterior. Cada alvo recebe base seis, os modificadores da partida e um resultado limitado aos PV disponíveis.
- **Tsunade** recupera 3, 4 ou 6 de outra aliada ferida, limitada ao máximo. T1 não ataca. T2 e T3 escolhem uma ação. A cura do suporte legado na Arena vale dois. Nenhum suporte revive, cria escudo ou cura um jogador.
- **Haku** recebe o dano efetivo. A condição de defesa em Impactos controla o espelho visual no contato final, sem alterar a resolução.

Os custos especiais, a duração da ausência, a carga e o número de alvos ficam em `Fonte/Habilidades.luau`. As fichas ficam em `Fonte/Elenco.luau`. O bot considera as mesmas opções de Combate e valida candidatos com Regras. Os perfis Referência e Progressão usam os seus baralhos anteriores.

## Protocolo de Arena

O servidor cria `ReplicatedStorage/AnimeCarssV11RPC`. O cliente adota o matchId emitido pelo servidor e envia um actionId por intenção. O servidor deriva o assento, verifica revisão, dono, instância, ação, custo e validade do conjunto antes de mutar o estado. As ações de campo identificam a origem por lane e uid. Para troca ou evolução o uid é o da peça que já ocupa a posição. Para invocar numa posição livre, use card e lane.

| Ação | Campos complementares em action |
|---|---|
| attack | target, targetOwner e targetUid. Zero em targetUid identifica ataque direto. Shukaku também envia target2 e uid2 quando houver duas frentes. |
| support | target, targetOwner e targetUid da aliada |
| banish | target, targetOwner e targetUid mais ally verdadeiro se for aliada |
| transform | Apenas a origem e o tipo da ação |
| fusion | card e second, na ordem do gesto |
| power e endTurn | Apenas kind |

A confirmação da dupla é única. O servidor recusa alvo repetido, origem obsoleta, mudança de identidade, dono errado, revisão expirada e campos desconhecidos. Os dados privados da mão e da fusão são filtrados no online. Os eventos de combate levam eventId, revisão, origem, forma e results com valores antes e depois, remoção e cópias necessárias à apresentação. O dano é decidido pelo servidor antes do retorno. A animação usa a cena existente até o contato e então sincroniza com o estado final.

O rival consulta state com since a cada 0,55 s quando livre. Existe uma fila de 24 revisões por observador. Uma lacuna maior provoca ressincronização sem repetir impactos. A memória de recibos mantém 64 identificadores. A duplicação também é impedida pela revisão. O estado inclui away, serializado em lista de instâncias e reindexado no cliente. O retorno entra no início da rodada. As mudanças de turno e de revisão limpam a seleção. A chamada de bot executa a escolha no servidor. O cenário de teste só é injetado durante a criação no Studio e em modo local.

Consulte o [contrato anterior](CONTRATO_CLIENTE_SERVIDOR.md) para o histórico dos comandos de sessão e o [guia](../GUIA.md) para a instalação conjunta.

### Resultados visuais v120

Cada golpe individual de um ataque inclui os campos opcionais booleanos `crit` e `dodged` em seu resultado. A apresentação deriva o valor exibido da diferença efetiva entre os PV anteriores e finais. Dois destinatários podem receber resultados de sorte diferentes na mesma ação. Os pulsos, a câmera e o áudio não fazem novas rolagens. Na ausência dos campos, o cliente conserva a apresentação normal. O servidor continua autorizando o dano antes da reprodução.
