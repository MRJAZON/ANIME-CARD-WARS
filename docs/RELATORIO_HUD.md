# ANIME CARD WARS · HUD e retratos 3D · v120

**Entrega para homologação em Roblox Studio.** O cliente e o servidor incluem a partida, as 14 cartas de baralho, a forma exclusiva e os caminhos de materiais. O Sábio é a única das 15 chaves com geometria de personagem recebida. O lugar do proprietário e o Studio não estavam disponíveis. As provas abaixo são de código, geometria, projeção e simulação. Rede real, toques, aparência final e FPS permanecem em aberto.

[Instalação e cenário local](../GUIA.md) · [Revisão por chave](REVISAO_3D.md) · [Materiais](MODELOS.md) · [Saída dos testes](RESULTADOS_HUD.txt) · [Continuidade](../CONTINUIDADE.md)

## Recuperação e integração

A base de trabalho foi `6a4b945` em `feat/partida-anime`, com os 197 arquivos do ZIP v111 conferidos. A linha `feat/hud-retratos-3d` conserva o histórico da base e a incorporação dos três módulos do ZIP de retratos em `ca47cf6`. O GLB avulso e o GLB do ZIP são idênticos. O SHA-256 do original é `f2e5ad786592952e25c9f126b3155341996e98fcc6122df3879b627d9f8a7b4e`.

Na retomada, o ponto `6adf212` preservou 9 arquivos modificados e 71 novos antes de editar. A recuperação externa inclui o repositório, os anexos e os auxiliares. Os RBXMX e o ZIP ganharam sufixo v120. Os nomes internos V111 e o RemoteFunction foram mantidos. Não houve publicação de recursos ou do jogo.

**Fluxo de ação.** Mao3D, Inspecao e Mesa3D entregam a intenção a Duelo. Alvos e Regras consultam as opções. ProtocoloDuelo identifica sessão e ação. O servidor confere revisão, identidade, saldo e destinos. Combate registra PV iniciais e finais e a remoção uma vez por alvo. A atualização leva também os indicadores individuais de crítico e esquiva. Mesa3D utiliza o evento para apresentar o contato, a reação e a limpeza. Uma resposta repetida não reaplica dano. Uma lacuna de revisões leva à ressincronização.

## 1 · Revisão visual e de movimentos

![Estudo do painel de Rei com o Sábio e o verso compartilhado](../ArteHUD/Painel-e-cartas.png)

- [Prancha de tipografia](../ArteHUD/Tipografia.png). Foram comparadas Fredoka 700, Nunito 650 e Luckiest Guy em 17–26 px. As três contêm os glifos das frases de teste e os acentos verificados. Fredoka preserva caixa mista e números pesados. Nunito dá mais espaço às formas das letras em descrições. O cliente usa FredokaOne e Nunito do Roblox. As métricas reais podem variar. As fontes das provas e suas licenças estão em `ArteHUD/fontes`.
- A arte [Mana](../ArteArena/Mana.svg) foi preservada. Amostras usadas na derivação incluem sombra `#071632`, linha `#86F6FF` de 7 unidades na arte 240×248, luz `#FFFEF2`, azul `#1199E8` e faceta `#41EAFF`. Tema concentra a paleta do HUD. Há 25 novos pares SVG/PNG com gerador, fatiamento das bordas e alternativa nativa. Os ícones foram dispostos em 16, 24 e 40 px. O verso e o lettering de ArteArena continuam compartilhados.
- As fichas passaram a usar um painel contínuo, custo, nome, classe, mundo, atributos, habilidade e ações legais. A reserva acompanha a área superior no celular. Cancelar a seleção retorna à tropa de origem se a revisão e a identidade ainda coincidirem. Os alvos são marcados na mesa. A escolha por uma grade redundante foi retirada.
- Retrato3D compartilha um controlador entre miniaturas visíveis, com limites de 20 ou 30 atualizações por segundo. As réplicas têm uma câmera calculada no repouso e uma segunda camada de silhueta. O ciclo acompanha a cópia da carta na reorganização. O retrato de campo usa a fase do UID. O desenho das cartas na prancha é uma composição de referência em Python, não uma captura do cliente.
- [Vídeo de pose](../ArteHUD/Sage-R6.mp4) e [Blender](../ModelosTropa/Naruto_Sage_R6.blend). O vídeo mostra as vistas frontal e lateral e um retrato em repouso. O movimento vem de NarutoRig. A esfera de estudo acompanha a trajetória amostrada da palma. O deslocamento pelo tabuleiro e a câmera da partida ficam a cargo do cliente.

### Sábio recebido

O [GLB original](../ModelosTropa/Naruto_Sage_R6.glb) tem 12 malhas rígidas, 8.456 triângulos e 72 cores. A cabeça não traz olhos ou boca desenhados abaixo da bandana. Foram conservados o rosto liso, o cabelo, a gola, a capa, o pergaminho e os braços inteiros. A [versão de importação](../ModelosTropa/Naruto_Sage_R6_Studio.glb) conserva as posições e cores com uma textura UV. SageLocal tenta criar a malha localmente se o modelo faltar no lugar. Permissões e memória precisam ser verificadas no cliente. O guia cobre a importação manual.

A sequência de 4,50 s preserva o contato aos 3,20 s. No Blender, a primeira verificação encontrou triângulos do braço direito e da capa em contato em 25 quadros. A matriz empacotada usa `AnimeCapeClearance` para reduzir apenas a oscilação da capa em uma metade do ciclo. Comparando os 181 quadros, somente Cloak e CloakBack mudaram. A mão e as outras dez malhas conservaram todos os valores. Nova prova de 13 pares de peças em 181 quadros sem interseção detectada, incluindo braço contra braço, tronco, cabeça, cabelo, gola, pergaminho e frente da capa. Essa prova é discreta e cobre os pares enumerados no teste.

Os arquivos de origem de 14 variantes continuam ausentes. A [matriz de 15 linhas](REVISAO_3D.md) separa regras, efeitos, diagnóstico e arte por forma. Os efeitos de campo existentes incluem pulsos de areia, gelo, cura e energia. Trajes, acessórios, contato das mãos, clones corporais, caudas, saltos e travessias exigem os modelos e calibração individual. Os protótipos geométricos de teste não substituem esses personagens. O campo usa uma ficha de identificação temporária.

## 2 · Partida e testes

O teste de percurso começa com 3 de mana, Pradaria e Dunas. Naruto Base e Rei resultam no Sábio, invocado por 2. A prontidão só chega na rodada seguinte. A troca de duas posições da faixa vazia atualiza o alvo e uma ação repetida é recusada. O defensor perde 5, 5 e os 2 HP restantes. Após a expansão com Geleira, o segundo lado perde na rodada 5, revisão 17. Uma segunda partida chega à rodada 9 com Bosque e 24 posições por lado.

| Prova | Resultado fora do Studio |
|---|---|
| Luau e tipos Roblox | 80 fontes distintos, incluindo o auxiliar opcional. Compilação e análise passaram. |
| Importações | 28 scripts do servidor e 72 do cliente. Geração, `--check` e desserialização Lune com comparação de todos os Source passaram. |
| Servidor, ações e protocolo | 50 verificações confirmadas. Incluem bot, validação por UID, duplicação, saída, fila e lacunas de revisão. |
| Fusão e câmera local | 15.876 pares, com 1.136 válidos e 14.740 inválidos. 1.440 composições matemáticas. |
| Visuais | 15 chaves, oito molduras nativas, textura decodificada, mana 9/10/100, 38 sequências nos dois modos de movimento. |
| Conteúdo de Inspecao | A função de desenho foi substituída pela captura dos argumentos. Conferidas 14 fichas na mão, Rei, rival sem comandos, duas curandeiras, banimento e a inspeção de Shukaku com 14 PV, sem agir na transformação e com ataque na rodada seguinte. O retrato da criatura ainda requer o GLB. |
| Casos especiais | Sábio nos dois sentidos, direto e contra tropa. Haku com três contatos e perda única. Tsunade T1 sem ataque, cura limitada e dois socos sem excesso. Cancelamento, carga, ausência e retorno após morte da origem. Transformação recusada com 5 e aceita com 6. Shukaku contra zero a três frentes, esquiva e crítico no mesmo evento. |
| Poses R6 | 729 proporções sem interpenetração de repouso. 91 amostras do padrão em ataque passaram. Em proporções extremas, 108 não cruzaram a linha média e houve penetração de até 0,22 unidade R6 na transição. Evitar aplicar esse rig a outros esqueletos. |
| Histórico v0.11.1 | **Incompleto**. Passaram 1.825 orientações, 3.000 casos de cinemática inversa, 135 retratos e 432 projeções. `validar_v0111.py` encerra com código 1 porque falta `../Anime-Carss-v11-Fontes.zip`. A comparação histórica dos 23 módulos não foi executada. A v111 disponível foi verificada separadamente. |

### Mão cheia e projeção

Foram usados 14 rigs do Sábio com as caixas das malhas reais e os nomes das juntas. Nos 301 instantes de 10 s simulados, os pés e as câmeras ficaram estáveis. A variação vertical de referência da cabeça foi 0,0619 stud. A margem superior projetada ficou entre 8,11% e 11,39% da altura. A posição da mão foi conferida em 181 amostras.

Em 300 lotes separados de 14 chamadas de `NarutoRig.pose` no Lune, a mediana foi **0,724 ms** e o percentil 95 foi **1,528 ms** neste ambiente. A medição exclui GPU, custo dos ViewportFrames, camada de contorno, composição, rede e demais scripts. Use `TestsRetratos` no cliente para observar os tempos no dispositivo. Não há medição de FPS no Roblox.

Projeção horizontal da mesa, relativa à largura da janela, com rival de referência e recuo de 58 px. O placar central reserva 8,8% da altura útil superior. A inclinação varia com a largura da mesa e a janela. As 288 combinações matemáticas passaram.

| Janela | Dois mundos | Três | Quatro |
|---|---:|---:|---:|
| 1366×768 | 89,9% | 90,0% | 90,0% |
| 1920×1080 | 90,0% | 90,0% | 90,0% |
| 844×390 | 85,5% | 90,0% | 90,0% |
| 390×844 | 90,0% | 90,0% | 90,0% |

Em 844×390, a visão mais baixa deve ser conferida com as três profundidades ocupadas. A visão por setor mantém a inclinação maior. A projeção não garante legibilidade, toques ou ausência de oclusão.

### Balanceamento

A reprodução das [200 partidas](SIMULACAO.csv) coincidiu byte a byte com o CSV anterior. Cada grupo usa sementes 991–1040 em dois sentidos, com sorte por semente. O segundo começa na rodada 12 em um cenário avançado. As colunas A/B acompanham a composição quando os assentos são invertidos.

| Partidas | Vitórias 1º / 2º | A / B | Rodadas, média e faixa | Dano | Cura efetiva de suporte | Banimentos / transformações / duplos |
|---|---:|---:|---|---:|---:|---:|
| 100 normais | 95 / 5 | 45 / 55 | 5,44 · 4–8 | 5.966 | 352 | 0 / 0 / 0 |
| 100 avançadas | 99 / 1 | 49 / 51 | 2,69 · 2–4 | 9.681 | 2.043 | 80 / 335 / 244 |

Gaara T1 tem 4/3 e Naruto T1 tem 3/3 pelo mesmo custo. Ambos eliminam o outro no primeiro golpe sem sorte. Gaara também vence alvos de 4 PV. Transformar custa 6 além dos 4 da invocação e consome uma ação. Os 12 de dano potencial dependem de duas frentes. A partida normal mais longa acabou antes da compra regular de T4, limitando a observação do banimento de duas rodadas. Tsunade T3 cura até 6 contra médias efetivas de 2,35 e 3,10 de dano por alvo. O primeiro assento dominou nos dois grupos. A iniciativa e a política dos bots precisam ser isoladas em testes humanos. Mantive os valores de combate.

## Reproduzir

Execute a partir da raiz com Python 3, os pacotes de `requirements.txt`, Luau CLI, Lune, luau-lsp e definições Roblox, Blender, EGL e FFmpeg. Os geradores reescrevem as saídas correspondentes. O vídeo e os estudos gráficos já vêm prontos.

```bash
python3 ModelosTropa/preparar.py
python3 Testes/poses_sage.py
blender -b --factory-startup --python-exit-code 1 --python ModelosTropa/blender.py
blender -b ModelosTropa/Naruto_Sage_R6.blend --python-exit-code 1 --python Testes/inspecionar_blend.py
python3 ArteHUD/gerar.py
python3 Testes/exportar_rei.py
python3 ArteHUD/estudo.py
python3 ArteHUD/ver_pose.py
python3 Testes/manifesto.py
python3 Testes/build_imports.py
python3 Testes/build_imports.py --check
luau-compile --null Fonte/*.luau
python3 Testes/analisar.py /caminho/globalTypes.d.luau
for teste in servidor local naruto v09 v011 apresentacao atualizacao fichas pose_r6
do
  python3 "Testes/validar_$teste.py"
done
python3 Testes/carga_mao.py
python3 Testes/simular.py > /tmp/arena-v120.csv
cmp /tmp/arena-v120.csv docs/SIMULACAO.csv
python3 Testes/empacotar.py
python3 Testes/validar_entrega.py ../Anime-Carss-v120-Fontes.zip
```

Execute `python3 Testes/validar_v0111.py` com o ZIP v11 original no diretório pai para completar a comparação histórica. Para comparar o pacote novo com a base imediata, acrescente `../Anime-Carss-v111-Fontes.zip` como segundo argumento de `validar_entrega.py`.

## Homologação pendente

Siga o [roteiro de instalação e teste](../GUIA.md). Em Play, testar a abertura, fusão, dois Sábios, inspeção, troca de alvo, cancelamento e retorno em cada resolução. Testar a alternativa sem EditableMesh, a ampliação, a rotação do celular, o áudio autorizado e o fim de partida. Conferir em dois clientes ações simultâneas, clique duplicado, saída durante o impacto, novo duelo e restauração da câmera. Registrar capturas reais de seleção de mundos, mão, mesa expandida, alvo, impacto e transformação. Para cada modelo recebido, validar as ações físicas descritas na matriz antes de aprovar a arte.
