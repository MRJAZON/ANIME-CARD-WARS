> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

# Direção artística

Referência central: Card Wars (linguagem cartoon, mini-mundos 3D, cores, hologramas suaves), sem reutilizar recursos proprietários. O usuário rejeitou pisos industriais, excesso de Neon, desenhos chapados e detalhes minúsculos. Prefira poucos objetos bem modelados com volume e silhueta reconhecível.

## Identidade dos mundos

| Mundo | Paleta e elementos principais |
|---|---|
| Dunas | Areia quente, cactos arredondados com braços, dunas e arenito |
| Pradaria | Verde vivo, troncos grossos, copas arredondadas, grama e arbustos |
| Inferno | Carvão e vermelho, basalto, lava em bacias com borda |
| Noite Escura | Azul/roxo escuros, árvores retorcidas, água escura e cogumelos |
| Bosque | Verde profundo, raízes e copas densas |
| Geleira | Azul/lilás, gelo facetado, neve e poça congelada |
| Céu | Azul pastel, nuvens volumétricas, fonte celeste |
| Rochoso | Cinza e terra, rochas facetadas, musgo e lanternas |

Altura artística de referência das tropas: ~2,6 studs (estimada pelo rig). Cactos 60–90%, árvores 80–130%, rochas 30–65%, nuvens 30–60%, cristais 35–65% da altura de referência. São metas, não medições visuais homologadas. Deixar corredores para seis posições; objetos decorativos não podem bloquear raycasts de seleção. Terreno contínuo, marcações discretas em repouso e indicadores individuais quando carta compatível for selecionada.

A v0.9 usa dados de geometria para construção nativa e fornece 20 GLB originais opcionais. Consulte [guia de instalação](../GUIA.md) para importação. `Modelos3D/catalogo.json` e `ModelosDados.luau` devem permanecer sincronizados (o gerador produz ambos). `ArteV08/` é histórico; não retorne à abordagem 2D como solução principal. Nunca invente AssetIds. Teste a cena com 2, 3 e 4 mundos por lado e 48 tropas, incluindo tela pequena, antes de aprovar visual.

## Direção visual permanente
Consulte [IDENTIDADE_VISUAL.md](IDENTIDADE_VISUAL.md) antes de editar modelos, retratos ou animações.
