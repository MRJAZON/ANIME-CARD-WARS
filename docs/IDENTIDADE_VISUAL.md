# Identidade visual permanente — ANIME CARD WARS

Decisão de direção na v133, 22/12/2026. Vale para o elenco atual, formas, transformações e novas séries/mundos. O Naruto Sábio fornecido é a referência de proporções e acabamento; o original em ModelosTropa permanece intacto.

## Humanoides e criaturas

O corpo é o avatar clássico blocado do Roblox: ombros largos, tórax retangular, braços e pernas espessos de seção quase quadrada, cabeça proporcional; cotovelos e punhos podem ter segmentos para articulação, não para criar braços finos. A face exposta mostra somente o tom de pele e a iluminação. Não desenhe olhos, pupilas, sobrancelhas, nariz, boca, marcas faciais/desenhos de expressão, selos na pele da testa nem decals de rosto. Máscaras físicas, símbolos da bandana, roupa e cabelo permanecem. Transferir ferimentos e transformações para pose, roupa, energia e acessórios. Não alterar o avatar da conta do jogador.

| Parte | Referência GLB (L×A×P) | Base v133 (unidade do gerador) |
|---|---|---|
| Cabeça | 1,58×1,30×1,36 | 87,42×72,24×74,88 |
| Tórax | 2,03×2,16×1,16 | 108,24×110,11×61,44 |
| Braço | 1,04×1,91×1,06 | largura 55 e profundidade 56; articulado |
| Perna | 1,03×1,99×1,19–1,20 | largura 56, comprimento total ≈110 |

A altura do corpo não inclui caudas, chapéus, cabaça ou aura. Shukaku conserva forma animal, garras, focinho e cauda. Traços faciais da criatura fazem parte da anatomia dela, não da face humana. Contorno externo preto com preenchimento transparente no campo; no ViewportFrame, use a silhueta de fundo compartilhada já existente. Não adicione traços entre peças. O retrato não deve recortar a cabeça, nem recalcular sua câmera durante cada respiração.

## Fluxo para nova tropa

1. Preserve o ID, catálogo e ficha aprovados. Cadastre o vínculo da forma com autorização do programador do servidor em Elenco/CatalogoVisual. Não invente dano, cura ou efeito lógico.
2. Em Originais3D/esculpir.py, adicione o traje, cabelo, armas e acessórios ao rig; use corpo_roblox.humanoid para todos os humanoides. Escolha grupos AnimeJoint e pontos Anime…Pivot; reutilize o conjunto de ombro, cotovelo, mão, quadril, joelho e pé. O gerador filtra as feições e mantém marcas de máscara/bandana. Para uma criatura declare a anatomia própria.
3. Em Fonte/Gestos.luau, defina guarda, respiração de 3,5–5,0 segundos, movimentos secundários e gesto característico. Não altere a matriz do Sábio; por solicitação de 22/12, a v139 revisa apenas sua animação corporal mantendo relógio e efeitos. Em Movimentos.luau, use a duração em segundos reais e os marcadores do contato. Em Encenacao.luau, sincronize deslocamento e peso do corpo em fases. Em Efeitos3D.luau, mantenha o efeito na mão/arma conforme a técnica.
4. Use Figuras e Retrato3D para obter a mesma matriz em campo, seleção, retrato e inspeção; cada cópia independente. Verifique frente, costas, perfil, postura, encaixes dos acessórios, pés e máscara. Use AnimePortraitSpan, AnimePortraitFocus, AnimePortraitX apenas se necessário. Não desenhe imagem substituta.
5. Regenerar: python3 Originais3D/esculpir.py, python3 Originais3D/exportar.py, python3 Originais3D/render.py, python3 Testes/build_modelos.py, python3 Testes/manifesto.py, python3 Testes/build_imports.py. Execute Testes/validar_identidade135.py, validar_partida135.py e validar_estudio.py. O arquivo Animado GLB é derivado para revisão externa; a partida usa as mesmas peças nativas e CFrames.
6. Em Studio: comparar a carta na mão, a inspeção e a unidade real no tabuleiro, em ambos os lados e em 30/60 FPS, testar o ataque, cura, morte, transformação, troca de turno, duas cópias, saída durante ação, modo reduzido e duelo online. Registrar limitações se o motor não estiver disponível.

## Ritmo e autoridade

- Entrada: aproximadamente 1,2 s + voo inicial. Seleção: cerca de 0,42 s. Ritmo revisado v135: simples 1,8–2,65 s; técnica elaborada 2,4–3,45 s; cura 2,0–2,25 s; reação 0,43 s; derrota 0,78 s. O Rasengan aprovado do Sábio conserva 4,50 s.
- Preparo, execução, contato, reação e recuperação visíveis. Variação por forma, não multiplicador global. Amostragem por tempo absoluto e curva suave, sem acumulação na junta. A respiração reduz a amplitude durante ações.
- Movimento reduzido preserva o resultado autorizado e corta a câmera/efeitos longos. A saída deve restaurar pose, transparência, câmera, controles e limpar os clones.
- Escudo visual de Haku, múltiplos pulsos e arremesso são apresentação do resultado do servidor. Não multiplicar valores aplicados, não enviar dano pelo cliente, não aguardar animação para o servidor resolver o turno. Preservar matchId, revisão, actionId e eventId.
- Otimizar efeitos e retratos fora da área visível; acompanhar a fluidez real no notebook alvo e celular. O teste offline não mede FPS do Roblox.

## Complemento v134: acabamento de escultura
O Sábio é referência também da qualidade da malha: cabelo facetado, mechas com direção, volume traseiro e paleta de sombras, cabeça suavemente biselada e roupa com relevo. Não basta alargar retângulos. Use Originais3D/cabelos.py para criar cabelo real por família/forma, acessórios e atlas UV. A geometria do Sábio pode ser reutilizada em outras formas do próprio Naruto como cópia, nunca substituída. Cabelos.luau integra as malhas reais com a mesma matriz da carta/campo, com contingência nativa explícita. Teste em Play que visualStatus indica Cabelo3D. Consulte [PARTIDA_V134.md](PARTIDA_V134.md).

## Complemento v135: impacto e areia
Ações devem salientar antecipação, aceleração, contato e recuperação; usar camadas com núcleo, brilho, geometria móvel, partículas secundárias, fragmentos e ondas de pressão. Não utilizar esferas como geometria de areia. Esculpir cristas, paredes e espirais, usar grãos e poeira; fallback também mantém essa silhueta. Separar as técnicas por cores e movimento. Testar orçamento tanto no desktop quanto no celular; efeitos reduzidos não mudam regra. O padrão é inspirado em jogos como All Star Tower Defense, sem copiar ativos. Veja [PARTIDA_V135.md](PARTIDA_V135.md).

## Próxima revisão: articulação corporal
Feedback de 22/12 após experimentar a v135: efeitos e acabamento ficaram muito melhores, mas os bonecos ainda parecem engessados, com pouca excursão de movimento e articulações limitadas. Antes da próxima entrega, intensificar ação do corpo inteiro: quadril, joelhos, tornozelos, tronco, ombros, cotovelos e punhos; antecipação, transferência de peso, rotação, deslocamento, impulso e recuperação. Conferir silhuetas em poses-chave e ausência de interpenetração, especialmente em braços cruzados. Usar câmera fixa para comparar a animação sem esconder o movimento com VFX. Não redesenhar o corpo nem alterar regras ou dano. Este é um requisito futuro, não uma implementação.

### Aceite do proprietário (v136, 22/12)
Ataque Gaara Shippuden aprovado em Roblox Studio: impacto e movimento corporal
são o padrão mínimo da etapa seguinte. Naruto Base ainda parece deslizar no ar
com pose congelada: antecipação, impulso, giro, seguimento e aterrissagem
articulados são obrigatórios na futura revisão. Não advance automaticamente.
Orientação de cabelo deve ser verificada por frente, perfil e costas; os
marcadores do pacote AcabamentoV136 eliminam suposições sobre rotação global
do importador. Mais pigmentos e texturas reais na criatura, sem mudar regras.

### Aceite de direção v137
O proprietário aprovou a forma atual dos corpos mesmo não correspondendo
exatamente a um avatar Roblox clássico; não remodelar. Sábio é a referência
exata de contraste e textura, particularmente seus quatro tons de pele.
Naruto Base agora usa lançamento, giro, amortecimento e retorno com corpo
articulado. O ataque aprovado do Gaara permanece intacto. Avançar uma tropa
por vez conforme a orientação humana.

### Padrão de animação aceito v137–v138
O usuário aprovou expressamente o Naruto Base v137, incluindo movimento do
corpo inteiro no impulso, voo e pouso. Junto do Gaara Shippuden v136, estas
são referências de animação para outras tropas. A v138 distribui as demais
coreografias por família, não deve mudar o estilo dos corpos/texturas.

### Aceite v138 e próxima direção v139
Em 22/12/2026 Yan confirmou no Roblox Studio que todas as coreografias v138 ficaram exatamente no estilo desejado. Naruto Sábio era a exceção (ainda usava sua animação antiga), por isso ele autorizou a revisão corporal v139 mantendo o modelo, o Rasengan e a duração. O logotipo e as oito ilustrações pixel do HUD foram aprovados quanto à identidade: conservar desenhos, formas e cores, somente elevar a nitidez. A arena mantém a lógica 2×3, ganha espaço real por tropa e cenografia low-poly detalhada com sombra, base, luz e destaque; não bloquear posições. Bugs de clique foram explicitamente adiados.
