# v144 — posições de invocação e indicadores de efeitos
Base: v143.3 aprovada pelo usuário em teste de Studio. Apenas cliente.

## Aros
A imagem mostrou falta das duas casas da profundidade dianteira, apesar de todas as seis casas de cada mundo estarem previstas e válidas na regra. A inspeção dos scripts revelou piso levemente transparente e aros de SurfaceGui dependentes da ordenação de transparência; causa visual provável. A correção torna o piso opaco e coloca os aros de casas vazias e válidas na camada visível (AlwaysOnTop). Aros de tropas ocupadas/origem continuam ocluídos pela miniatura. Mantidas posições, raio, afinidade, disponibilidade e raycast.

## Indicadores
Escudo, bônus de ataque e bloqueio deixaram o plano do chão. BillboardGui acompanha o tronco do modelo e fica deslocado para o lado da câmera; caso o tronco não seja identificado, usa o pad com altura suspensa. Textos com contorno colorido, agrupados verticalmente sem espaços vazios, reduzidos em três/quatro mundos e telas menores. Só aparecem enquanto o estado é válido; ocultos na inspeção/cinemática e fora do mundo em foco. Não interceptam cliques, não alteram estado autoritativo.

## Arquivos
Mesa3D, SlotFeedback, Biomas e TestsPosicoes. Modelo, cabelo, ataque, FX, câmera (enquadramento) e servidor intactos. Nenhum asset novo.

## Validação
- 96 aros (8 biomas × 2 lados × 6 posições): validação de afinidade/estado, camada visível, piso opaco e clique não bloqueado pela geometria do aro (Lune).
- Indicadores desktop e toque: adorno no tronco, posição suspensa alternativa, 3 efeitos simultâneos, layout compacto e expiração, ocultação/retorno e coexistência de seleção.
- 67 verificações do servidor executadas; regras mantidas.
- Compilação Luau; pacote XML alinhado às fontes; instalador incremental completo e curto testados, incluindo preflight/idempotência.
- Testes não rasterizam Roblox; verificar visualmente no Studio a fila dianteira e o efeito junto ao corpo. TestsPosicoes foi reforçado para verificar também a camada dos aros, mas o teste real no Studio permanece pendente.

## Instalação
Pare o Play, copie e execute INSTALAR-V144.txt na Barra de Comandos, partindo da v143.3. Espera-se [ACW V144] Instalada! 4 fontes atualizadas. Não importe GLB, não apague pastas anteriores, não substitua o servidor.
