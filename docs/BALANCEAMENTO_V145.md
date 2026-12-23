ANIME CARD WARS — v145 BALANCEAMENTO
Base de código: v144. A arena modificada no Studio pelo Codex não é substituída.

INSTALAÇÃO
1. Salve uma cópia do place (.rbxl/.rbxlx).
2. No Roblox Studio, pare Play, abra Exibir > Barra de Comandos.
3. Cole o conteúdo inteiro de INSTALAR-BALANCEAMENTO-V145.txt e execute.
4. Confirme na Saída: [ACW V145] Instalada!
5. Não importe modelos, não substitua pastas e não instale XML antigo.
O instalador verifica todas as fontes que modifica, tanto cliente como servidor. Caso uma fonte divergir da v144, aborta antes de alterar qualquer fonte; envie a mensagem da Saída para obter uma integração pontual.

REGRAS
Arena: 40 HP. R1 ordem P1/P2; R2 P2/P1; R3 P1/P2, etc.
A transição preserva duas ações de finalizar turno por rodada, uma compra e um ganho de mana por lado. Um mesmo jogador pode terminar e imediatamente começar nova rodada.
Atuais ganhos de mana, mundos, sorte, custos e recargas permanecem.
Sasuke: 5/2; Tsunade Senju: 0/4, cura 3; Teuchi: escudo 3; Gaara Beast: 7/7.
Fusão bem-sucedida na mão concede +1 mana por operação válida (não por carta), incluindo em cadeia. Invocação continua com custo normal; rejeições e repetição de revisão não premiam.
Meteoro: 8 mana, 3 PV de dano a todas as tropas inimigas.
Aurora: 7 mana, +9 HP jogador, +3 PV de cada aliado, limitados aos máximos.
Ruptura: 10 mana, -12 HP rival, não atinge tropas.
Recarga dos poderes: 3 rodadas.

VALIDAÇÃO
71 verificações de regressão (Luau), importador e compilação passaram.
Patch executado em Lune com modelos RBXMX reais: preflight, preservação de alteração de cenário, idempotência, comparação de todas as fontes e limite Source.
784 partidas entre bots difíceis com Meteoro e 252 partidas espelhadas com todas as combinações dos três poderes, sem sorte; resultados em SIMULACOES-V145.tsv.
A v145 atingiu 381 vitórias do jogador 1 e 403 do jogador 2, mediana rodada 8 e 229 partidas chegando à R9 ou além no primeiro teste. Em espelhos de mesma combinação de mundos, 22 de 28 foram vencidas pelo jogador 2; ainda é necessário medir iniciativa e poderes em partidas reais.
Em 252 espelhos com poderes diferentes ou iguais o jogador 2 venceu 194. Este subconjunto é fortemente dependente da ordem de ação e da heurística do bot, não representa jogadores humanos.
Roblox Studio real permanece pendente. Nada publicado no GitHub.

REPRODUÇÃO NO REPOSITÓRIO:
- python3 Testes/build_imports.py --check
- PATH com luau: python3 Testes/manifesto.py --check
- python3 Testes/validar_servidor.py --luau luau
- python3 Testes/simular_balanceamento145.py --luau luau
- Com XML da v144 entregue e Lune: python3 Testes/validar_instalador145.py --base /caminho/v144/Fontes --lune lune
Os scripts de verificação de releases anteriores podem exigir os pacotes daquela release. Patches históricos exigem especificamente sua base; não executar todos sobre v145.
