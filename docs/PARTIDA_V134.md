# v134 — escultura de cabelo, volume e acabamento

## Diagnóstico do titular

A correção v133 engrossou os braços e removeu os rostos, mas não atingiu a qualidade artística do Naruto Sábio. A matriz Hair do Sábio é uma escultura facetada de 696 triângulos, 12 tons, 27 componentes (uma base e mechas). O cabelo nativo antigo usava caixas e duas cunhas por ponta. Não era uma questão de iluminação ou perspectiva.

## O que mudou

- Naruto Base reutiliza a geometria real do cabelo do Sábio, redimensionada à sua cabeça. Kurama reutiliza com variação dourada e Baryon com orelhas/pontas vermelhas e alteração de altura. A matriz Naruto Sábio continua idêntica.
- Gaara: mechas curtas afiladas, penteadas diagonalmente, com camadas, franja e nuca com cristas, cores por forma preservadas.
- Haku: fios lisos com pontas afiladas, coque, faixa física e mechas próprias de frente, perfil e nuca. A máscara quebrada/inteira permanece acessório, a face sob ela é lisa.
- Tsunade: risca central, mechas laterais, dois rabos atrás com elásticos físicos e linhas de volume. A bandana Senju e o chapéu Hokage são preservados.
- Os 13 humanoides também usam uma cópia neutra da cabeça de 508 triângulos do GLB do Sábio, tingida pelo tom original de pele. Peças corporais principais ganham bisel em uma malha de 44 triângulos compartilhada, sem afinar o corpo. Costuras, bolsos, frisos, placas e pregas discretos foram acrescentados ao traje nativo. O mesmo acabamento atende às tropas antigas. Os avatares de conta e o fallback do duelista não usam o novo sistema.
- Shukaku preserva sua anatomia e matriz nativa. Nenhuma alteração de regras, custos, atributos, habilidades, mapa, HUD ou tempo de ataque do Sábio.

| Família | Triângulos de cabelo, por forma | Construção |
|---|---:|---|
| Naruto Base / Kurama / Baryon | 696 / 696 / 768 | Escultura derivada do GLB aprovado, com variações |
| Gaara ×4 | 1.636 | Mechas curvas de seis facetas, frente/laterais/nuca |
| Haku ×3 | 1.404 | Coque, mechas lisas, nó/laço e nuca |
| Tsunade ×3 | 1.664 | Franja, coroa, dois rabos e elásticos |
| Genéricos | 448 | Corte curto em mechas e volume traseiro |

Total de 16 malhas independentes: 13 cabelos, 1 de legado, cabeça e volume biselado. Dados compactados em 5 módulos Luau, atlas UV para importação. Os 14 GLBs completos da pasta Originais3D/Malhas foram regenerados.

## Como a malha aparece na partida

- Cabelos.luau tenta carga local por EditableMesh, uma matriz por cabelo; reutiliza o conteúdo na mão, na ficha, na mesa e nos clones. A troca de matriz fica para o repouso; não interrompe a ação nem repete a invocação.
- Para garantir a aparência mesmo sem EditableMesh, use [AnimeCarss-Cabelos-v134.glb](../Originais3D/Cabelos/AnimeCarss-Cabelos-v134.glb) no importador 3D do Studio, sem mesclar as 16 MeshParts. Nomeie o Model ou Folder AnimeCarssCabelosV134 e coloque em ReplicatedStorage. O sistema reconhece os nomes Hair_<chave>, redimensiona e alinha as cópias automaticamente. Se o importador inverter os cabelos, ajuste o atributo numérico AnimeHairYawDegrees para 180 no Model importado.
- O pacote nativo de contingência continua funcional sem malhas, porém não tem o mesmo detalhe da escultura; o Output avisa. No cliente em Play, execute a expressão de diagnóstico do guia. Resultado esperado: Cabelo3D+Cabeca+Bisel. Nativo indica que o detalhe não carregou: importe o GLB.
- O GLB contém paletas UV como o Sábio, sem texturas externas. A publicação de malhas no Studio, se exigida pelo importador, é do titular. O código não publicou ativos nem enviou o projeto ao GitHub.

## Animações

Durações corrigidas da v133 permanecem: Naruto Base 4,30 s; Sábio 4,50 s; Gaara Shippuden 3,05 s; Haku Edo 4,85 s; Tsunade Senju 3,20 s; transformação 5,00 s; especial Baryon 5,20 s. Nesta revisão:
- Gaara Shippuden cruza os braços mais próximos do tórax com sobreposição em alturas distintas.
- Naruto Base tem dois clones com pontos independentes de contato de cada mão, agachamento, impulso e dissipação durante o arremesso. Continuam sem colisão e sem dano extra.
- Onda de areia recebe leito, crista e grãos com volume; Gaara Ferido tem fechamento e compressão antes da dispersão.
- O cabelo acompanha a articulação Hair/Head, inclusive respiração. A troca de malha não redefine estado autoritativo.
- Render externo e vídeo 1× produzidos com os CFrames dos scripts, não são gravações do Roblox nem homologação visual de Play.

## Homologação
Os testes de regras, round-trip, geometria, atlas, dados compactados, integração com MeshParts simuladas, retrato e amostras de movimento não substituem o teste real EditableMesh/GLB no Studio. O titular deve observar o Naruto Base e o Sábio, Gaara, Haku, Tsunade de frente, costas e perfil, mão e campo, e testar clones, ataque e cura em velocidade normal. Confirmar desempenho e dois clientes.

### Testes efetivamente executados (22/12/2026)
- Compilador Luau 0.751 e Luau-LSP 1.71.0, 96 fontes distintos sem erro de compilação/análise de tipos.
- 50 resultados de regras, segurança, RPC, protocolo e invariantes; 3 partidas completas BotAI × BotAI, 137 ações. Mantidos os arquivos lógicos e os materiais originais do Naruto Sábio byte a byte.
- 16 malhas e 18.908 triângulos de cabelo/cabeça/bisel/legado decodificados sem índices ou triângulos inválidos; atlas de cor, normal, orientação e geometria fechada conferidos em cada GLB.
- 13 formas usando a rota de importação com MeshParts substitutos em Lune: cabeça e cabelo independentes em carta/campo, escalas, pivôs, clones, retrato em quatro proporções, fallback e atualização; avatares preservados. Isto não executa o importador Roblox ou a GPU do dispositivo.
- 18 sequências em 1.458 amostras dos CFrames, 92 partes no pico de efeitos. Teste de determinismo 30/60 amostras. 14 GLBs completos, 28 clipes, 68.032 triângulos com malhas fechadas e rotações unitárias. As três curas apresentaram distância mão/alvo de 0,216, 0,222 e 0,220 unidades no instante de contato, dentro do limite de teste 0,52.
- A revisão externa adicional [Animacoes-1x-v134.mp4](../Originais3D/Previas/Animacoes-1x-v134.mp4) usa 30 FPS, tempos reais e um alvo neutro. O vídeo completo do elenco também está disponível em [Elenco.mp4](../Originais3D/Previas/Elenco.mp4).
