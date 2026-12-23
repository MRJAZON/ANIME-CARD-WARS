# ANIME CARD WARS — v145 (integração de desenvolvimento)

Jogo de cartas estratégico 3D em Roblox/Luau. Consolida v136–v145 sobre a base v135, sem reescrever a arquitetura.

## Estado atual
- 26 formas invocáveis nomeadas + Shukaku exclusivo, 12 novas tropas T1, modelos e animações refinados. Os cabelos v143.3 foram aprovados pelo proprietário em Play.
- Animações corporais articuladas, efeitos detalhados, HUD HD, oito biomas com espaço entre tropas, arena RPG de fundo, seleção e feedback corrigidos.
- Treino Fácil/Normal/Difícil, escudos/buffs/bloqueio, 40 HP, iniciativa alternada, +1 mana por fusão, novos poderes e atributos aprovados.
- 71 verificações automatizadas Luau e 1.036 simulações da v145, incluindo combinações de poderes. Homologação da v145 no Studio e multiplayer real pendente.
- A arena holográfica modificada diretamente pelo proprietário utilizando Codex conectado ao Studio **não foi exportada para o repositório**; a cenografia aqui é a v142 preservada pelas versões seguintes. Não substitua o lugar atual para instalar o balanceamento.

## Instalação
- Já tem a v144 no Studio? Execute [INSTALAR-BALANCEAMENTO-V145.txt](Patches/INSTALAR-BALANCEAMENTO-V145.txt) na Barra de Comandos com Play parado e uma cópia de segurança. Não substitui cenário, modelos ou animações.
- Instalação nova/reconstrução: [GUIA](GUIA.md) e [pacotes cliente v145](AnimeCarss-Arena3D-v145.rbxmx), [servidor v145](AnimeCarss-Servidor-v145.rbxmx), [modelos v135](AnimeCarss-Modelos3D-v135.rbxmx). Importe também os quatro pacotes de malha descritos no guia. Preserve o mapa original: o lugar editável não está incluído.
- Consulte [cabelos v143.3](docs/REVISAO_V143.3.md), [tabuleiro v144](docs/REVISAO_V144.md) e [balanceamento v145](docs/BALANCEAMENTO_V145.md).
- Fontes em `Fonte/`, manifesto em `IMPORTS.json`, catálogo em `MODELOS.json`; documentação histórica no diretório `docs/`.

## Histórico das versões de origem

[Histórico consolidado das versões v120–v135](docs/HISTORICO_V120_V135.md).

Jogo de cartas estratégico 3D para Roblox, inspirado na linguagem visual de Card Wars, com personagens e recursos originais. Cada jogador escolhe mundos, administra mana, invoca tropas, funde cartas e disputa fileiras até derrotar o adversário.

**Combinação anterior: servidor v0.11.2 + cliente v0.11.1.** O código foi publicado no [PR #2](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/2) e aguarda homologação no Roblox Studio. A `main` só será atualizada pelo fluxo de revisão.

![Prévia offline dos modelos 3D](Previa_Modelos_v09.png)

*Renderização offline da geometria exportada, não uma captura do Roblox Studio.*

## Atualização de servidor v0.11.2

- [Auditoria, testes e limites](docs/AUDITORIA_SERVIDOR_V112.md)
- [Contrato do protocolo `AnimeCarssV11RPC`](docs/CONTRATO_CLIENTE_SERVIDOR.md)
- [Instalação para quem já usa a v0.11.1](GUIA-ANTERIOR.md#atualizar-uma-cópia-que-já-usa-o-cliente-v0111)

## Correções v0.11.1

[Guia de calibração e instalação v0.11.1](docs/CORRECOES_V111.md).

## Atualização cinematográfica v0.11

[Instalação, diagnóstico do rig e cronograma da v0.11](docs/CINEMATICA_V11.md). Reutiliza o modelo aprovado no seu Workspace; sem GLB publicado no repositório.

## Comece aqui

| Documento | Conteúdo |
|---|---|
| [Regras da partida](docs/PARTIDA.md) | Mecânicas atuais, cartas, mana, mundos, combate e poderes |
| [Arquitetura](docs/ARQUITETURA.md) | Módulos, fluxo cliente/servidor e contratos |
| [Instalação](GUIA.md) | Importação no mapa, execução e modelos opcionais |
| [Direção artística](docs/ARTE.md) | Identidade visual, composição e critérios de qualidade |
| [Testes](docs/RELATORIO_HUD.md) | Reproduzir testes e homologar a versão |
| [Contribuir](CONTRIBUTING.md) | Branches, PRs, responsabilidades e padrões |
| [Histórico](CHANGELOG.md) | Histórico das versões, incluindo a v0.11.2 |
| [Roadmap](docs/ROADMAP.md) | Pendências e propostas de divisão de trabalho |

## Estrutura

```text
Fonte/                   # fonte canônica: Luau, um arquivo por módulo
Modelos3D/               # 20 GLB originais, catálogo e geradores
ArteV08/                 # ilustrações antigas e gerador, preservados como histórico
Testes/                  # testes offline e ferramentas de empacotamento
AnimeCarss-Arena3D-v142.rbxmx  # importação cliente gerada da fonte
AnimeCarss-Servidor-v141.rbxmx # importação servidor gerada da fonte
GUIA.md                  # instalação conjunta e validação no Studio
ArteHUD/                 # estudo, vídeo, símbolos e componentes editáveis
ModelosTropa/            # Sábio recebido, importação com UV e poses
ArteArena/               # artes da mão e da galeria em SVG e PNG
Audio/                   # efeitos originais em WAV
MODELOS.json             # materiais e caminhos por variante
VALIDACAO.txt            # relatório histórico da v0.9
ALTERACOES.txt           # diferenças v0.8 → v0.9
IMPORTS.json             # manifesto das duas árvores Roblox
.github/                 # modelos de issues e PR
```

`Fonte/` é a fonte de verdade. Não edite diretamente os XML gerados. Após editar os scripts, rode `python Testes/build_imports.py` e teste os dois imports no Studio. Não há dependência de Rojo nesta versão; sua adoção é uma proposta futura.

## Colaboração e direitos

Recomendação: repositório privado, convites individuais e revisão por pull request. O proprietário do jogo deve autorizar a distribuição de fontes e assets; nenhuma licença aberta foi escolhida. Não inclua credenciais, cookies, tokens, dados de jogadores ou assets de terceiros sem permissão. A referência Card Wars é artística, não uma autorização para copiar seus arquivos.
