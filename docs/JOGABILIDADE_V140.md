# v140 — vida e seleção
Base: v139.1 (HUD corrigido e aprovado no Studio). O proprietário pediu
30/30 HP temporariamente na Arena, uma vez que as partidas terminavam cedo,
e correção do clique na ficha da tropa já em campo, especialmente a fileira
próxima. Nenhuma alteração radical no restante.

## Vida
Config.make("Arena"): hp/hpMax = 30; perfis Referência e Progressão continuam
12. MatchState e RPC já transportam hpAtual/hpMaximo. Placar usa a razão dos
dois valores e Aurora limita pela capacidade máxima. Cliente e servidor
devem carregar a mesma configuração; nenhuma mudança incompatível no contrato.

## Seleção
O raycast anterior percorria toda a cena, de modo que a primeira parte
atingida podia não ter a identidade válida de uma casa. Atribuição de
CanQuery e atributos de lado/casa dependia da mudança de lado da instância,
enquanto malhas/cabelos podiam ser substituídos. A caixa invisível do
marcador de ataque era maior que o símbolo visível. São defeitos identificados
em código; sem uma reprodução no motor não podemos atribuir o relato a
uma única causa com certeza.

O cliente agora restringe a seleção a casas pertencentes à mesa e tropas
existentes; o modelo é convertido à identidade da posição. Usa resultado
geométrico nativo e amostragem por caixas orientadas para peças visíveis
não consultáveis, sem permitir que decoração, efeitos, avatares, peças
auxiliares, invisíveis, vencidas ou fora do setor sejam o alvo. O aro
elegível é testado no plano da mesa, e o ícone da espada pelo símbolo
visível, não por sua caixa invisível. A consulta só ocorre no clique,
e o hover continua restrito aos aros. O servidor continua revalidando
todas as ações de jogo. Nenhuma escolha em campo envia novo tipo de ação.

## Testes e análise
- 51 verificações Luau de regras e RPC: ambos começam com 30; Aurora não
  excede 30; legados 12; duelo online lógico completo até vitória; bot
  Arena terminou; ações inválidas continuam rejeitadas.
- 48 duelos comparativos bot contra bot (24 por valor, mesmas sementes e
  configurações): com 12 HP, rodada mediana 5 e 52 ações; com 30 HP,
  rodada mediana 7 e 89 ações. Chegaram à rodada 9: 0 e 3. Todos os
  primeiros jogadores venceram nessa amostra com o bot existente.
  É um sinal para investigar vantagem do primeiro turno e estratégia do
  bot, não uma previsão de resultados entre humanos. Nenhuma correção de
  balanceamento fora da vida foi feita.
- Geometria: 324 cliques sobre partes de tropas não consultáveis, 324 seleções de aros e 324 rejeições fora de aros, 2/3/4 mundos, dois lados, três proporções de tela. Filtro de peças invisíveis/auxiliares e prioridade frente/trás exercitados.
- 3 duelos bot × bot com matrizes de tropas: 229 ações e 48 contatos simulados; controles do laboratório com 15 formas.
- Instalador: simula os dois destinos, recusa alterações locais antes de tocar em qualquer fonte, confirma igualdade de todos os módulos ao pacote final e reexecução idempotente. Compilação e XML conferidos.
- O teste de integração TestsPosicoes foi ampliado para clicar nas seis posições por mundo e assento; escrito e compilado, não executado no motor.
- A validação em Studio do dispositivo real, a resposta a cliques físicos,
  e o desempenho durante a partida ainda estão pendentes.

## Iniciar teste
Pare o Play. Salve uma cópia do lugar e execute APLICAR_v140.txt integralmente
na Barra de Comandos em edição. A verificação exige v139.1 correta nos dois
destinos; se divergir, envie a Saída. A versão mantém o lugar, modelos,
pacotes de materiais, servidor (fora Config e testes), animações, HUD,
biomas e efeitos. Não publique nem mescle automaticamente.

F5, comece um duelo novo de Arena. Confira 30/30 nos dois retratos.
Clique em tropas próximas e distantes com a ficha fechada, próprias e rivais;
deve abrir a ficha correspondente sem precisar escolher outra tropa primeiro.
Depois teste o atalho da espada, alvo de ataque, cura, invocação e fechamento
da ficha, alternando foco de mundo e incluindo tela de toque.
