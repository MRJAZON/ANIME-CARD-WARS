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
