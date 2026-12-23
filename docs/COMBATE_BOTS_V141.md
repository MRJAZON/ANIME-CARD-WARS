# v141 — leitura do combate e inteligência artificial

Base v140: 30 HP na Arena, seleção das tropas revisada. Solicitação do
proprietário: implementar a segunda e terceira melhorias propostas; a
identidade estratégica dos mundos deve ser explicada, não implementada.

## Guia de combate
- Ao escolher uma ação de tropa pronta, origem com destaque ciano e contorno,
  destinos válidos com os marcadores existentes e trajetória de intenção.
- Setas/labels apenas durante seleção. Os alvos marcados e o alvo apontado
  (ou destino único) exibem previsão. Ataque direto usa um único trajeto
  à base rival, mesmo que as três casas vazias representem o mesmo golpe.
- Até dois destinos em Shukaku, cura limitada ao máximo, retorno do
  banimento e indicação da transformação. Com sorte desativada usa dano
  efetivo limitado pelo PV/HP atual. Com sorte ativada, o texto é uma
  faixa possível, com esquiva/crítico quando relevantes; nunca antecipa
  a rolagem. Modificador desconhecido indica dano base.
- Guia composto por Highlights, Attachments, Beams e BillboardGuis
  não interativos; sem peças consultáveis. Cancelar, confirmar, mudar
  revisão, inspecionar ou fechar cena limpa o guia. Os aros continuam
  obedecendo `Regras.options`, e confirmação/UID/revisão são preservados.
- `PreviaCombate` é somente leitura; não chama RNG, hooks ou aplicação
  de regras. (O servidor continua resolvendo todo o dano.)
- A prévia não considera futuros modificadores privados que ainda não
  existam na versão; se forem adicionados, revisar o contrato público.

## Treino
Menu de seleção de três níveis, normal como padrão. O cliente envia
`difficulty` somente no start modo bot e mostra o nível confirmado pelo
snapshot. O servidor valida e vincula o nível à sessão. Modos local/online
não são afetados. Todas as decisões passam pelas regras autoritativas,
sem acesso às cartas privadas do jogador humano.

- Fácil: escolhas simples e ritmo de iniciante; não usa fusões/efeitos especiais. Na Arena, decide voluntariamente até 2 invocações nas rodadas 1 a 4, 3 depois; até 2 ataques nas primeiras três rodadas, 3 nas seguintes até a sexta, 5 posteriormente. Essas são escolhas da IA, não bloqueios nas regras de um jogador.
- Normal: considera mana, alvos, suporte, poder e fusões.
- Difícil: avaliação tática de ameaças e recursos, prioridades de ataque,
  defesa, economia e combinação de cartas. Exemplo: se um ataque de 1 é suficiente para eliminar um defensor de 1 PV, usa o atacante menor e guarda o de 4 para atingir a base. Evita reservas e fusões excessivas.

A dificuldade não aplica bônus de dano, mana, HP, compra ou sorte.

## Comparação das dificuldades

Dois grupos de 24 pares por confronto (48 pares/96 duelos cada), com
assentos e escolhas iniciais invertidos: **288 duelos concluídos**. Com
o ritmo de iniciante, Normal venceu 90/96 contra Fácil; Difícil venceu
90/96 contra Fácil e 52/96 contra Normal. Resultado de uma simulação
com a IA atual, não uma promessa de taxa de vitória: a vantagem de
começar continua expressiva e precisa de estudo separado. A seleção do
Difícil demonstrou a tática de preservar o atacante mais forte em teste
dedicado. Os limites de trabalho do bot são finitos (mão de até 64
candidatas e 24 candidatas à fusão, Fácil até 8). Dados privados do rival
foram trocados durante o teste sem mudar a escolha da IA.

## Validação e integração
- 18 previsões de combate em ambos os lados, comparadas aos resultados
  reais possíveis. Verificadas ausência de rolagens/efeitos colaterais,
  recusa de alvos inválidos e limpeza do guia (dois destinos, seis feixes).
- 61 verificações Luau de regras, RPC e IA: sessões, níveis, default, dificuldade inválida, compatibilidade, ações legais, partidas completas, decisões repetíveis, privacidade, mão grande e tática.
- 972 ensaios geométricos v140 de seleção preservados.
- 9 configurações de menu: três proporções de tela e três níveis,
  sem sobreposição de botões, seleção/início/voltar e pedido correto
  por modo; UI simulada.
- Teste de integração real `TestsPosicoes.guia()` foi escrito/compilado,
  não executado no Roblox Studio.
- Compilação de todas as fontes e verificação dos XML. Simulação de instalação nas duas pastas, recusa de divergência sem escrita parcial, fontes conferidas e idempotência.
- O fixture CenarioLocal foi incluído no cliente somente para o teste de integração; não tem acesso à sessão real no servidor.
- Instalar por `APLICAR_v141.txt`, Play parado, sobre v140, e iniciar um
  duelo novo. Testar três níveis e o guia ao selecionar, marcar/cancelar
  e confirmar usando mouse e toque.
- Nenhuma nova publicação no GitHub. Catálogo, Config, regras de dano/vida,
  modelos, animações, HUD e arte v139.1 preservados, exceto menu/legenda
  de dificuldade e elementos temporários do combate.
