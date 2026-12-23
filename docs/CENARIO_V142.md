# v142 — estádio de duelo RPG

Base v141. Pedido do proprietário: substituir fundo verde plano da partida
por cenário de RPG, inspirado em Persona e Pokémon. As referências foram
usadas para direção visual, não para copiar modelos, texturas ou símbolos.

## Implementação
- CenarioDuelo.luau: geometria nativa criada exclusivamente no cliente.
  Paleta azul-noite, aço, turquesa e dourado, alinhada ao HUD aprovado.
  Plataforma em painéis, anéis geométricos, frisos de luz, dois portais
  de carta com emblema original, tribunas, plateia estilizada, galeria
  distante e letreiro do jogo. Um volume de horizonte escuro substitui
  a faixa cinza/verde mesmo em telas altas.
- Mesa3D.luau: substitui bloco antigo de piso e tapete de folhas pelo
  construtor do estádio. O origin da cena e tudo que vem depois (mesa,
  mundos, posições, avatares, luz da mesa, enquadramento, efeitos,
  seleção e lógica de jogo) permanece igual.
- 348 partes estáticas desktop e 234 toque. Sem física, CanQuery,
  CanTouch, CastShadow ou marca Decoracao (que faria objetos do cenário
  se ocultarem na inspeção). Nenhuma atualização contínua; não usa
  partícula, imagem externa nem EditableMesh. Nenhum novo PointLight;
  faixas Neon decorativas não alteram o Lighting da experiência.
- A cena inteira continua sendo destruída ao sair do duelo. O fundo não
  aparece no lobby nem altera o mapa do proprietário.

## Validação offline
- Geometria real via Lune: dois modos, 7.800 raios por modo (15.600 no
  total), 2/3/4 mundos, foco integral e por faixa, cinco proporções de
  tela e ensaios em câmera próxima. Nenhuma parte do cenário interceptou
  os raios para a área do tabuleiro e envelope estratégico. Câmera mais
  distante 313,7 studs permaneceu dentro do horizonte fechado.
- A bancada corrige somente em teste a orientação invertida de
  CFrame.lookAt do Lune 0.10.4, usando base ortonormal equivalente à API
  Roblox. O código da câmera original não mudou.
- Fonte Luau, pacotes XML e instalador idempotente passaram. Servidor (61
  verificações), guia 18 previsões e 972 raios/seleções da v140 passaram.
  Nenhum modelo, áudio, textura, animação, habilidade, Config ou catálogo
  foi alterado.
- Duas prévias de Blender derivadas da geometria executada: vista geral
  na posição estratégica e vista de ensaio próxima. São ilustrações
  externas sem HUD, com iluminação aproximada e volumes nativos sem
  malhas de cabelo importadas. Não representam o FPS ou a imagem exata
  do Roblox Studio.

## Teste no Studio
Play parado, salvar backup; executar APLICAR_v142.txt sobre v141. O
instalador verifica as duas fontes. Abra partida normal, expanda os
mundos e teste aproximação/inspeção, ataque cinematográfico, retorno à
câmera estratégica, movimento reduzido e voltar ao mapa. Verifique a
visibilidade e o desempenho no dispositivo. Nenhum GLB novo.
Publicação GitHub pendente de autorização.
