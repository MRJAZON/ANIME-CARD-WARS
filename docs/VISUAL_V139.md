# v139 — Naruto Sábio, HUD e arena

Base: v138, aprovada pelo proprietário no Roblox Studio em 22/12/2026.
A autorização v139 é estritamente artística: animar o Sábio no padrão do
elenco aceito, preservar o logotipo e os oito panoramas, ampliar o campo
e detalhar os objetos dos mundos. A correção dos cliques foi adiada.

## Construção
- Naruto Sábio: preserva todos os segmentos/malhas R6 originais, incluindo
  cabelo, manto e acessórios; agora o tronco, pernas, quadril, ombros e cabeça
  levam o peso por fases. Formação do Rasengan, arrancada em arco, contato,
  seguimento e retorno. A matriz rígida R6 não tem articulações de joelho ou
  cotovelo independentes; nenhum segmento foi partido ou remodelado. A técnica
  continua 4,50 s, contato em 3,20 s. Os mesmos efeitos e dano.
- Logo e ilustrações: os SVG/PNG existentes continuam canônicos. ArteDadosHD*
  integra 960×253 no logo e 720×300 nos mundos, com 720×190 / 576×240 no
  toque. Alternativa nativa preserva recortes da logo e contornos pixelados
  utilizando retângulos unidos e gradientes adaptativos. Sem upload de
  texturas no Roblox nem exigência de EditableImage.
- Tabuleiro: 30×25,8 → 48×42 studs na abertura com 2 mundos (2,60× área);
  largura por faixa 15 → 24, profundidade de cada lado 12,9 → 21. Os
  seis centros por lado/mundo preservam índices 2×3. Escala da tropa 1,25
  e bônus do tipo foram mantidos; centro lateral 7,8 e longitudinal 6,9
  studs. Câmera estratégica adapta visualização ao contorno das peças,
  aos botões e à largura da tela, sem substituir a câmera de ataque.
- Biomas: objetos nativos esculpidos, paletas variadas, sombra, base, luz e
  destaques. Decorações periféricas sem colisão, toque ou consulta de raio,
  longe das áreas de invocação. Modo mais leve para telas de toque e para
  uma cena gerada com animações reduzidas. Nenhum modelo externo novo.

## Preservação
Nenhum arquivo do servidor, catálogo, dano, efeitos, cronologia de ataques,
GLBs das tropas ou fontes de animações v138 específicas foi alterado. As
novas distâncias estratégicas naturalmente tornam maiores os percursos
entre cartas, mas não alteram os marcos de contato. A lógica conserva
Mundos.pos e as 24/36/48 posições totais de 2/3/4 mundos.

## Validação offline (não substitui Roblox Studio)
- Sábio: 816 poses com caixas derivadas das 12 malhas reais, alcance da mão
  do Rasengan e reversão do percurso; destinos até 42 studs, contato fixo,
  amostragem determinística. Storyboard de geometria exportada.
- Elenco aprovado: 1.424 quadros de 18 ações, zero sobreposição nas caixas
  de triagem de mãos/antebraço/tórax; 36 percursos longos em ambos os lados,
  2.848 poses e efeitos finitos; pico FX 242 (desktop) e 136 (toque).
- Arena: 720 poses de modelos medidos, folgas mínimas estimadas de 3,44
  studs lateralmente e 3,05 em profundidade (caixas máximas). 1080 posições
  enquadradas em cinco telas; 288 casos estratégicos analisam HUD e foco. 108 instâncias em campos lotados de 24/36/48 tropas sem sobreposição física na amostra.
- Biomas: 192 casas verificadas (8 mundos × 2 lados × 2 qualidades), nenhuma decoração invade retângulo reservado às tropas; até 292 peças por metade desktop e 108 na reduzida, sem sombras na reduzida; alturas AABB máximas 5,72 / 5,91 studs.
- HUD: 9 desenhos testados em modo normal, toque, limite de memória e
  sem EditableImage; fonte original preservada. Alocação de textura total
  7,52 MiB desktop / 4,74 MiB toque. Fallback legado 1,19 MiB. Nativo:
  641 elementos por painel detalhado no desktop, 481 no toque, cache
  reaproveitado. Os nove desenhos ficaram mais próximos das cores do
  original nos ensaios RGB, sem borrões das amostras anteriores.
- Servidor/protocolo: 50 resultados confirmados. Três duelos bot × bot
  terminaram (137 ações e 20 contatos renderizados em ensaio); 15 formas
  e controles do laboratório testados com serviços simulados.
- Instalador: verifica a fonte de origem antes de qualquer alteração,
  recusa divergências, preserva outras fontes e é idempotente.
- Compilação Luau, XML e igualdade fonte/pacote conferidas.

As prévias são renders/projeções externas, não capturas do Roblox Studio.
Os testes geométricos usam caixas de referência para importações que o
Lune não renderiza; não certificam FPS no notebook, clique real, shader,
carregamento de textura no Studio ou homologação multiplayer.

## Teste manual
No Studio, em cópia do lugar: instalar a atualização incremental sobre
v138 com Play parado. Abrir o estúdio de personagens, escolher Sábio,
desativar Cine/Efeitos para avaliar o corpo e depois reativá-los. Conferir
ataque e impacto na partida real. Abrir menu Cartas e seleção de mundos;
conferir logo e painéis em legibilidade normal e tela móvel. Testar os
seis lugares de cada lado, a expansão de 2 para 3/4 mundos e o foco de uma
faixa. Observar a decoração sem cobrir cartas e o FPS com campo cheio.
Não realizar alteração no servidor ou apagar modelos. Não publicar nem
integrar na main sem autorização do proprietário.
