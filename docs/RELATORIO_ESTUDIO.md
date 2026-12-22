# ANIME CARD WARS · v131 · Modelagem das referências

[Instalação e comandos em português](../GUIA.md) · [Matriz individual e GLB](REVISAO_3D.md) · [Prancha](../Originais3D/Previas/Elenco.png) · [Vídeo de poses](../Originais3D/Previas/Elenco.mp4)

## O que mudou desde a v130

As imagens recebidas substituem a referência visual anterior. Foram modeladas 14 formas com 1.392 peças nativas em hierarquias rígidas. O GLB e a animação do Sábio permanecem iguais. Os nomes técnicos Originais, OriginaisDados e Originais3D continuam para manter os imports. A v130 com as artes antigas permanece recuperável em 6173403.

- Gaara tem cabelo vermelho em cunhas, olhos delineados, marca na testa, túnica e cabaça nas costas. T2 deriva da primeira imagem com fissuras e rasgos. T3 e T4 compartilham o uniforme de guerra. A areia sai da cabaça em T4. Shukaku tem focinho, presas, olhos, garras, marcas e uma cauda de cinco segmentos.
- Haku tem quimono, mechas, coque e grampos. A pose clássica privilegia as três agulhas. A segunda versão tem máscara parcial e barra irregular. A terceira segura a máscara e as agulhas. A defesa ganhou um lote reservado para até dois espelhos com trincas simultâneas.
- Tsunade segue a ordem das imagens, com armadura e bandana na Senju, chapéu e casaco verde na Hokage, cinza e marcas escuras na Guerra. As três curas ganharam partículas ascendentes na região atingida.
- Naruto tem três novas adaptações, a base com kunai, o modo amarelo com palmas próximas e Baryon com mão enfaixada e caudas. O R6 do Sábio foi mantido conforme fornecido, inclusive a face lisa.

As formas sem imagem específica foram derivadas da referência da mesma família e da descrição. São interpretações geométricas em proporções Roblox. Marcas, expressões, dedos, mecanismos de roupa e detalhes de pintura são simplificados. O contorno e o contato fino dos membros precisam de avaliação no motor.

## Integração e verificação

O gerador em Originais3D/esculpir.py produz Fonte/OriginaisDados.luau. O cliente monta e reutiliza as peças e dá prioridade a um modelo do lugar, se presente. A seleção de alvos, regras e valores continuam no servidor anterior. O recorte da câmera considera a largura extra das mechas e do chapéu. A versão v131 corrige o corte observado em formato estreito durante os ensaios.

Os GLB são exportados por Originais3D/exportar.py a partir dos CFrames do Lune. Contêm Repouso e Habilidade. Os efeitos, os gestos secundários e as regras completas ficam no cliente. As pranchas e o vídeo usam essas amostras e a malha recebida, com iluminação própria, transparências aproximadas e tempos normalizados. Não mostram uma partida real. Há 50.444 triângulos nos 14 GLB novos. Consulte [resultados](RESULTADOS_ESTUDIO.txt) para as medições e a exceção histórica.

O Roblox Studio não está disponível neste Linux. Nenhuma das 15 formas teve homologação em Play. Conferir a ocupação de 80–90% nos retratos, a oclusão dos efeitos, o contato das mãos, dois jogadores, celulares e desempenho na MX110. As medições geométricas não comprovam FPS nem ausência de interseções em todos os movimentos.

## Reproduzir

Execute na raiz do projeto com Python 3, as dependências de `requirements.txt`, Lune, Luau, luau-lsp com definições Roblox, EGL, FFmpeg e Blender. A primeira sequência regenera geometria e apresentação externa. A segunda executa verificações. A comparação de ZIP recebe o pacote de referência como último argumento opcional.

```bash
python3 Originais3D/esculpir.py
python3 Originais3D/exportar.py
python3 Originais3D/render.py
python3 Testes/manifesto.py
python3 Testes/build_imports.py
```

```bash
luau-compile --null Fonte/*.luau
python3 Testes/analisar.py ../scratch/globalTypes.d.luau
python3 Testes/build_imports.py --check
python3 Testes/manifesto.py --check
python3 Testes/bancada.py
python3 Testes/validar_estudio.py
python3 Testes/validar_controles.py
python3 Testes/carga_mao.py
python3 Testes/validar_atualizacao.py
python3 Testes/validar_fichas.py
python3 Testes/validar_apresentacao.py
python3 Testes/validar_servidor.py
python3 Testes/validar_local.py
python3 Testes/validar_pose_r6.py
python3 Testes/validar_naruto.py
python3 Testes/validar_v09.py
python3 Testes/validar_v011.py
python3 Testes/simular.py | cmp - docs/SIMULACAO.csv
blender -b ModelosTropa/Naruto_Sage_R6.blend --python-exit-code 1 --python Testes/inspecionar_blend.py
blender --background --factory-startup --python-exit-code 1 --python Testes/conferir_glb.py
ffmpeg -v error -i Originais3D/Previas/Elenco.mp4 -f null -
python3 Testes/empacotar.py
python3 Testes/validar_entrega.py ../Anime-Carss-v131-Fontes.zip ../Anime-Carss-v111-Fontes.zip
```

Substitua `../scratch/globalTypes.d.luau` pelo caminho local das definições. A execução do teste histórico exige o ZIP v11 original.
