# Revisão visual v143.2

**Base:** v143.1 já instalada. Sem alterações de regras, atributos, contratos, dano, timings, animações aprovadas ou etapas do servidor.

- Cabelos: os 11 modelos foram reexportados para atlas colorido próprio; Sasuke tem silhueta mais compacta, preto azulado; Konan tem bob ajustado, flor origami; Hashirama, Madara e Orochimaru têm calota e mechas contínuas; Jiraya, Sasori, Killer Bee, Kaguya e Shikamaru têm encaixes revisados. A forma do cabelo do Tobi foi conservada e seu atlas foi refeito.
- Tobi: máscara opaca facetada, espiral visível, tecido escuro atrás, emblemas Akatsuki sólidos. Sasuke: gola e abertura V redimensionadas.
- Sasori, Tobi e Konan: emblemas do manto com volume independente de largura/altura; sem Ball achatadas responsáveis pelo aspecto de pontos visto no cenário. A causa foi inferida das capturas e do código, não reproduzida no renderizador Roblox.
- Cabelos antigos de v143 **não** são usados com a nova escala; o pacote v1432 possui marcador de versão explícito e os marcadores de orientação. O Preview Studio atualiza o ator quando o cabelo chega, sem substituir modelos no meio de ações.
- 10 módulos cliente alterados; fontes server-side e animações idênticas à v143.1.
- Verificações executadas: 11 malhas GLB fechadas com UVs/atlas e 5 marcadores; 11 clones calibrados (import simulado Lune), ausência/versão inválida do pacote e fallback; 12 pares de clones retrato/campo com equivalência geométrica e nuvens sem Ball; 13 ações/1976 quadros, contato e orçamento de efeitos desktop e toque; pré-validação, idempotência de instaladores, compilação Luau e equivalência de todas as fontes dos XML.
- Limitações: prévias externas não testam renderização, importador, iluminação ou física do Roblox Studio. Validar no Studio antes de aprovar. Sem publicação GitHub nesta atualização.
