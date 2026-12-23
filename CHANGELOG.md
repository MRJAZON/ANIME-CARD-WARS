# v145 · 23/12/2026 (balanceamento, homologação Studio pendente)

- 40 HP; alternância da iniciativa a cada rodada, mantendo um turno e uma concessão de recursos por lado.
- Sasuke 5/2; Tsunade Senju 0/4; Gaara Beast 7/7; Teuchi escudo 3.
- +1 mana por fusão autoritativa válida; nenhuma recompensa duplicada.
- Meteoro mantido; Aurora cura 9 HP e 3 PV; Ruptura 12 HP direto; recarga 3 rodadas.
- 71 verificações executadas, 1.036 duelos simulados; ver docs/BALANCEAMENTO_V145.md.

# v144 · 23/12/2026

- Seis aros de invocação por mundo renderizados em camada apropriada; escudo, ATK e bloqueio suspensos ao lado das tropas com compactação responsiva.
- Preservados modelos, animações, regra e arena.

# v143.3 · 23/12/2026

- Cabelos e roupa revistos, Tobi/Sasori/Ichiraku preservados, Bee/Jiraya/Kaguya restaurados; nove malhas com textura e marcadores.
- Proprietário aprovou cabelos e animações no Studio. Nova revisão funcional mantém a estética aprovada.

# v143.2 / v143.1

- Correções de encaixe, materiais e limite de Source; versões de desenvolvimento supersedidas por v143.3.

# v143 · 22/12/2026

- 12 tropas T1 novas, duas famílias nomeadas iniciais por mundo, habilidades de escudo/buff/paralisia; combate e efeitos por família.
- Catálogo, cartas/viewports, modelos nativos, cabelos esculpidos e testes de regressão.

# v142 · 22/12/2026

- Fundo local do duelo: estádio original, plataforma escura em painéis, anéis ciano/dourado, arquibancada, silhuetas, letreiro e portais.
- Não altera mapa, Lighting, tabuleiro, modelos, animações, HUD, IA ou regras.
- Cenografia nativa estática, sem colisão, consulta de raio, novos ativos ou partículas contínuas. Modo toque com menos peças.

# v141 · 22/12/2026

- Guia visual temporário da ação: origem, alvos autorizados, setas e estimativa de dano/cura, indicação de ataque direto e habilidades. Não executa RNG nem altera resultado.
- Treino: menu Fácil, Normal e Difícil; escolha validada pelo servidor; estratégias distintas e estado de dificuldade vinculado à sessão.
- A Arena mantém 30 HP, catálogo, modelos, regras, animações e aparência. Identidade mecânica dos mundos somente como proposta.

# v140 · 22/12/2026

- Arena: vida inicial/máxima 30 HP por jogador, provisória, legados 12.
- Seleção em campo: consulta limitada à geometria selecionável das tropas e casas; marcas e efeitos não roubam clique da ficha. Correção do atalho da espada e aros elegíveis.
- Dano, cura, turnos, mana, modelos, HUD, arena, animações e contratos preservados.

# v139.1 · 22/12/2026

- Corrige painéis brancos observados no Studio com EditableImage desativado: os oito panoramas usam mosaicos de cor direta em vez de gradientes simultâneos.
- Conserva a logo, a arte HD, a arena, animações, modelos e servidor.

# v139 · 22/12/2026

- Naruto Sábio: revisão corporal do Rasengan, preservando o modelo e a sequência autorizada.
- HUD: identidade gráfica e pixel art preservadas, com revisão de nitidez nas imagens.
- Arena: espaço entre tropas e mais detalhes nos oito biomas, mantendo as posições e regras originais.
- Nenhuma alteração de servidor, catálogo, ataque/dano ou animações v138 aprovadas. Validação visual v139 pendente no Studio.

# v138 · 22/12/2026

- Todas as formas restantes receberam coreografias corporais específicas, com antecipação, transferência de peso, impacto e recuperação.
- Proprietário aprovou todas as coreografias v138 em Studio. Sábio original não havia sido alterado.

# v137 · 22/12/2026

- Paletas com mais contraste e texturas pigmentadas, usando Sábio como referência.
- Naruto Base: clones com impulso, rotação aérea, kunai e pouso articulado. Aprovado pelo proprietário.

# v136 · 22/12/2026

- Gaara Shippuden: ataque corporal com transferência de peso e impacto, aprovado pelo proprietário.
- Cabelo e orientação revisados em Gaara, Haku e Tsunade; materiais do Shukaku detalhados, pacote complementar.

# v135 · 22/12/2026

- Retorno do proprietário: qualidade visual melhor; articulação corporal ainda limitada. Próxima revisão: ampliar movimento das juntas e do corpo inteiro.

- Cabelos facetados e paletas mais contrastantes; costuras, bainhas, relevos e marcas de Shukaku.
- Areia com três malhas esculpidas e fallback sem esferas; ondas de pressão, poeira e fragmentos angulares.
- Câmera e reações mais rápidas, efeitos em camadas, ParticleEmitters e luz local, orçamento por dispositivo.
- Regras, catálogo, modelo e tempo do Sábio preservados; homologação no motor pendente.

# v134 · 22/12/2026

- Escultura real dos cabelos, cabeça suavizada, peças chanfradas e detalhes de tecido.
- Cabelos locais via EditableMesh e importação de GLB combinado.
- Clones, areia e guarda de Gaara refinados; durações v133 preservadas.
- Nenhuma alteração nas regras, Sábio original, mapa ou avatares.

# v133 · 22/12/2026

- Corpo humanoide clássico, face lisa, poses e tempos específicos por forma na partida.
- Mantidas as regras e a malha Naruto Sábio; Shukaku conserva anatomia própria.
- Pacotes reexportados, documentação permanente e regressões de identidade.
- Validação em Roblox Studio pendente.

# v0.11.2 — estabilização autoritativa (homologação pendente)

- Preserva regras e cliente v0.11.1; corrige reinício indevido e isolamento das revisões entre duelos.
- Introduz identidade de sessão e de eventos, proteção opcional por ID de ação e projeção online explícita.
- Adiciona teste executável do fluxo online e [contrato de integração](docs/CONTRATO_CLIENTE_SERVIDOR.md).
- Homologação com dois clientes no Roblox Studio pendente.

# v0.11.1 — Orientação, retrato e escala (desenvolvimento)

- Referência frontal única +Z, calibração AnimeFront e correção inicial explícita.
- Diagnóstico de antebraços, pivôs calibráveis, ajustes IK, retrato frontal estável e chakra vinculado à mão.
- Duelistas com altura corporal-alvo de 11,7 studs, cadeiras/cartas ampliadas e câmera recomposta.
- Servidor e regras preservados. Homologação real e separação das malhas, se necessária, pendentes.

# v0.11 — Combate cinematográfico (desenvolvimento)

- Naruto: IK de dois segmentos, pivôs calibráveis, diagnóstico e respiração sobre a pose.
- Duelistas sentados, cadeiras, três cartas em leque, bot próprio e ajuste do POV.
- Rasengan: 4,50 s, filamentos, onda de impacto e câmera de acompanhamento.
- Buffer privado online de 24 revisões, HUD no impacto e limpeza da apresentação.
- Regras e atributos preservados. Homologação no Studio e asset original pendentes.

# Histórico do ANIME CARSS

## v0.10 — Naruto Sage (implementação, homologação pendente)

- Akari@2:2 recebe nome e registro visual Naruto — Modo Sábio, sem rebalanceamento.
- Template replicado do modelo aprovado; pose cinemática e Rasengan ligados ao combate original.
- ViewportFrame da carta e opção de arte publicada; diagnóstico de rig e testes no Studio.
- Não inclui a malha original nem arte PNG oficial: dependem do modelo local aprovado.

Resumo do desenvolvimento anterior; o repositório inicia com snapshot v0.9, não com o histórico Git original de cada edição.

| Versão | Foco |
|---|---|
| v0.1–v0.3 | Protótipo Roblox e integração ao mapa existente |
| v0.4–v0.5 | Arena 3D, cartas e duelo, revisão de posições e interface |
| v0.6 | Servidor autoritativo, mana e compras progressivas, mundos, fusão, classes, Poder Base e avatares |
| v0.7 | Remoção de rótulos permanentes, inspeção cinematográfica, fusão por arraste, espadas e ataque confirmado em dois cliques |
| v0.8 | Arte de terrenos separada, câmera por dimensões, fusão somente de mesmo nível e classe |
| v0.9 | Biblioteca de modelos 3D, nova composição dos biomas, posição/feedback independente e câmera estratégica |

## v0.9 — detalhes

Veja [ALTERACOES.txt](ALTERACOES.txt), [GUIA.md](GUIA.md) e [VALIDACAO.txt](VALIDACAO.txt). A lógica de regras do servidor permanece igual à v0.8. O bug visual de posições motivou novos marcadores, hitboxes e enquadramento; sua confirmação no motor ainda está pendente.

## Organização para colaboração

Documentação, manifesto de importação e script de build independente adicionados sem mudar o gameplay. Não atribuir um número de versão de jogo novo apenas por esta reorganização.

## Entrega local v138
- 12 formas restantes: coreografias corporais por família, distintas para ataques, habilidades, curas e transformação.
- AcaoCorporal138 + cinco módulos visuais; integração no cliente com registro de 95 scripts. Sem mudança de servidor, modelos ou paletas.
- Naruto Base v137 e Gaara Shippuden v136 aprovados em Studio e preservados; v138 testada offline, visual Studio pendente.

## v143
- Doze cartas T1 nomeadas, 27 formas visualizáveis, dois personagens nomeados por mundo na abertura.
- Escudo (Teuchi), bônus ATK (Kaguya) e bloqueio de ataque (Shikamaru), autoritativos e com indicadores.
- Doze novos modelos autorais, onze cabelos esculpidos texturizados, treze coreografias de ataque/apoio e duas defesas visuais.
- Prévia rolável do elenco; Raikiri com impacto monocromático não estroboscópico.
- Preserva v142, as interações e o elenco anterior; não cria evoluções não aprovadas.
- Verificação offline executada; homologação em Roblox Studio pendente.

## v143.1
- Divide dados de cabelos em três módulos abaixo de 150 KB; pré-validação do limite de Source em ambos instaladores. Nenhuma alteração de arte ou regra.
