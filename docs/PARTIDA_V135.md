# v135 — revisão de acabamento, ritmo e impacto
A nova entrega responde ao teste visual da v134 feito pelo proprietário. As cores e o cabelo ainda pareciam simples, as ações estavam lentas e os ataques de areia pareciam bolas. A captura do Naruto Base mostrou um cabelo predominantemente amarelo; uma fonte de contingência ou a importação antiga é uma hipótese, não uma confirmação. A v135 melhora a geometria, a paleta e permite verificar a origem do recurso.

## Direção e referências
- [All Star Tower Defense](https://www.roblox.com/games/4996049426/All-Star-Tower-Defense): identidade visual das habilidades de cada tropa.
- Amostras visuais públicas: [King of Heroes](https://www.gfinityesports.com/article/all-star-tower-defense-king-of-heroes), [Renji](https://www.bilibili.tv/video/2042752349), [Humble Swordsman](https://www.bilibili.tv/en/video/2043832711), [Boruto](https://www.bilibili.tv/en/video/2001626195). Observação de imagens e miniaturas, não medição de gameplay completo. Princípios adotados: núcleo contrastante, arco de luz, silhueta em camadas, fragmentos e poeira, contato rápido. Nenhum asset copiado.
- APIs Roblox: [efeitos](https://create.roblox.com/docs/effects), [beams](https://create.roblox.com/docs/effects/beams), [BloomEffect](https://create.roblox.com/docs/reference/engine/classes/BloomEffect).

## Implementação
- Cabelos com doze tons, mechas menores nas costas e volume por família. Atlas e cortes próprios. Cabeças lisas, corpo blocado, costuras e acabamentos de roupa, marcas de Shukaku. O modelo original Naruto Sábio continua intacto.
- A areia não é mais representada por esferas. SandWave (814 triângulos, crista com curvatura), SandWall (112, painel do caixão) e SandSwirl (516, hélice). Camadas de areia, grãos, estilhaços, poeira e ondas de pressão. Mesmo sem o GLB, usa cristas em cunha, placas e fragmentos; não bolas.
- Efeitos de chakra, gelo, cura e golpes físicos com identidade por família. ImpactoFX concentra partículas nativas, iluminação no contato e pós-processamento local; evita flash repetitivo e respeita efeitos reduzidos. Câmera reage mais rapidamente sem mudar o tabuleiro.
- Pool de até 242 peças desktop / 136 toque, com divisão por alvos e limpeza. Animações não alteram dano, efeitos lógicos, turno, rede ou regras.

| Forma | Duração de ataque |
|---|---:|
| Naruto Base / Kurama / Baryon | 2,65 / 2,55 / 2,90 s |
| Gaara Shippuden / Ferido / Guerra | 1,95 / 2,55 / 2,65 s |
| Gaara Beast / Shukaku | 3,20 / 3,45 s |
| Haku Clássico / Ferida / Edo | 1,80 / 2,38 / 2,90 s |
| Tsunade Hokage / Guerra | 2,35 / 2,72 s |
| Sábio | 4,50 s, mantido |
Curas: 2,00–2,25 s; banimento 3,30 s; transformação 3,10 s. Variações por técnica; não é acelerador global.

## Instalação e diagnóstico
Siga [GUIA.md](../GUIA.md). Três RBXMX v135 + GLB combinado de 19 malhas, sem mesclar. A nova raiz AnimeCarssCabelosV135 é preferida à anterior. Não apagar o Sábio nem Assets. Verifique sourceStatus para NarutoBase e SandWave durante Play. O GLB antigo não contém as três malhas de areia. EditableMesh local tem alternativa nativa se indisponível.

## Validação e limites
O teste externo reproduz CFrames e geometria, mas a luz, partículas nativas, renderização, importador e fluidez reais precisam de Roblox Studio. A [prévia 1×](../Originais3D/Previas/Animacoes-1x-v135.mp4) não é gravação do jogo. Nenhuma homologação visual, no notebook ou multiplayer real é alegada. As verificações locais executadas são registradas na entrega; a instalação deve ser testada numa cópia antes de remover backups.

### Resultados executados
- 97 fontes Luau analisadas; 28 scripts servidor e 89 cliente; pacotes verificados.
- 1.388 peças, 18 sequências, 1.458 amostras animadas, 14 GLB com 28 clipes e 71.128 triângulos.
- 19 malhas capilares/acabamento/areia, 21.106 triângulos decodificados, normais e atlas conferidos. Importação de nós simulada, troca de fonte, clones e quatro sequências de areia com malha. 
- 18 técnicas nas duas qualidades, sem esfera de areia no fallback, limites 242/136 respeitados. Instâncias de partículas, luz e pós-processamento verificadas com emissão/tween simulados.
- Três partidas completas de bot contra bot, 137 ações, 20 contatos visuais, 14 cartas e forma exclusiva; servidor: 50 testes de regra e protocolo. Controles da bancada: 15 verificações. 
- Identidade, tempos em 30/60 FPS e arquivos autoritativos e do Sábio intactos na comparação v134. Não medimos FPS real no Studio.

### Retorno do proprietário após testar
Em 22/12, Yan informou que a v135 ficou bem melhor, mas as tropas ainda parecem engessadas em movimento. A prioridade da próxima revisão é o trabalho de articulação e amplitude corporal, não aumentar apenas o número de efeitos. Este retorno não equivale a aprovação completa ou homologação multiplayer. Nenhuma alteração de animação nesta consolidação de GitHub.
