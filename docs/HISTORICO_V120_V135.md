# Consolidação das versões v120–v135
Esta publicação é um snapshot acumulado das entregas locais após a base remota
`feat/client-visual-foundation` em `5c0182b` (que já integra os commits do
servidor v0.11.2 e o protocolo do cliente). Não reescreve a main e não simula
commits antigos indisponíveis. Os identificadores locais históricos em
[CONTINUIDADE.md](../CONTINUIDADE.md) são referências às etapas de trabalho;
não se garante que cada SHA local exista no GitHub.

| Versão de entrega | Alterações consolidadas | Evidência e instruções |
|---|---|---|
| v120 | HUD, tema e símbolos, retrato animado compartilhado, inspeção, câmera, marcadores, apresentação dos resultados autorizados e integração do Sábio | [Relatório HUD](RELATORIO_HUD.md), [resultados](RESULTADOS_HUD.txt) |
| v130 | Estúdio de personagens, esculturas, poses, juntas, respiração e animações 3D; exportação GLB e provas externas | [Relatório Estúdio](RELATORIO_ESTUDIO.md), [resultados](RESULTADOS_ESTUDIO.txt) |
| v131 | Revisão visual das formas de Gaara, Haku e Tsunade a partir de referências; refinamento de poses, trajes e contatos | [Histórico das etapas](../CONTINUIDADE.md) |
| v132 | Incorporação efetiva do elenco à partida: 14 cartas e Shukaku exclusivo, pacote de matrizes, mão, campo, ataques, curas e transformações | [Relatório v132](PARTIDA_V132.md) |
| v133 | Identidade visual humanoide clássica do Roblox inspirada no Sábio; sem feições, braços blocados, respiração, silhueta e tempos por forma | [Relatório v133](PARTIDA_V133.md), [identidade](IDENTIDADE_VISUAL.md) |
| v134 | Cabelo e cabeça em malhas reais, chanfros, cores, detalhes de roupa, clones e importação de GLB combinado | [Relatório v134](PARTIDA_V134.md) |
| v135 | 19 malhas de acabamento e areia; crista, parede e espiral; FX nativo, poeira, fragmentos, luz, câmera e aceleração de técnicas; 1.388 peças nas matrizes | [Relatório v135](PARTIDA_V135.md), [importação](../GUIA.md) |

## Estado vigente
A v135 é a versão de instalação. Os dois antigos RBXMX v111 são substituídos
na árvore atual pelos três v135 (as versões históricas continuam acessíveis no
GitHub por sua base). O mapa editável não está neste conjunto; preservar o
mapa e o Naruto Sábio existente no lugar.

- A publicação inclui fontes Luau, geradores Python, scripts de testes,
  arquivos de importação, modelos e texturas de origem, materiais gráficos,
  prévias e amostras. Não inclui credenciais, estado de conta, ou arquivos de
  trabalho temporários.
- 50 itens de servidor, 3 duelos bot contra bot (137 ações), 18 sequências,
  97 fontes analisadas e testes externos de modelos/efeitos executados na v135.
  A execução externa não substitui Roblox Studio ou teste multiplayer real.
- O usuário observou melhora significativa na v135, mas as animações ainda
  parecem engessadas: próxima tarefa será privilegiar articulação, amplitude,
  transferência de peso, antecipação e seguimento de corpo inteiro. A
  consolidação não implementa essa próxima fase.

## Fluxo de revisão
Conservar os PRs anteriores, revisar o diff da nova branch sobre a base
integrada, testar em uma cópia do lugar e só integrar à main com aprovação do
responsável. Para executar, siga o guia da v135.

A prévia externa `Originais3D/Previas/Elenco.mp4` foi recodificada para reduzir
o tamanho da transferência ao GitHub; mantém a sequência integral de 36,5 s.
O vídeo original de maior resolução está no ZIP v135 entregue ao proprietário.
Todos os arquivos de execução e modelos permanecem idênticos ao ZIP testado.
