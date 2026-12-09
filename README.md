# ANIME CARSS

Jogo de cartas estratégico 3D para Roblox, inspirado na linguagem visual de Card Wars, com personagens e recursos originais. Cada jogador escolhe mundos, administra mana, invoca tropas, funde cartas e disputa fileiras até derrotar o adversário.

**Versão de referência: v0.11.1 — orientação, retrato e escala dos duelistas (desenvolvimento).** O pacote preserva a implementação entregue nesta versão. A qualidade visual, a execução Luau no Studio e o multiplayer real ainda exigem homologação; testes offline não substituem esses testes.

![Prévia offline dos modelos 3D](Previa_Modelos_v09.png)

*Renderização offline da geometria exportada, não uma captura do Roblox Studio.*

## Correções v0.11.1

[Guia de calibração e instalação v0.11.1](docs/CORRECOES_V111.md).

## Atualização cinematográfica v0.11

[Instalação, diagnóstico do rig e cronograma da v0.11](docs/CINEMATICA_V11.md). Reutiliza o modelo aprovado no seu Workspace; sem GLB publicado no repositório.

## Comece aqui

| Documento | Conteúdo |
|---|---|
| [Regras da partida](docs/REGRAS.md) | Mecânicas atuais, cartas, mana, mundos, combate e poderes |
| [Arquitetura](docs/ARQUITETURA.md) | Módulos, fluxo cliente/servidor e contratos |
| [Instalação](GUIA.md) | Importação no mapa, execução e modelos opcionais |
| [Direção artística](docs/ARTE.md) | Identidade visual, composição e critérios de qualidade |
| [Testes](docs/TESTES.md) | Reproduzir testes e homologar a versão |
| [Contribuir](CONTRIBUTING.md) | Branches, PRs, responsabilidades e padrões |
| [Histórico](CHANGELOG.md) | Evolução do projeto e alterações da v0.11 |
| [Roadmap](docs/ROADMAP.md) | Pendências e propostas de divisão de trabalho |

## Executar no Roblox Studio

1. Obtenha uma cópia do mapa original com o responsável pelo projeto. **O mapa editável atual não está neste repositório**: os arquivos fornecidos são módulos de importação, não o lugar completo.
2. Com o Play encerrado, faça backup do lugar e desabilite/remova os scripts Duelo e Servidor das versões antigas.
3. Importe `AnimeCarss-Servidor-v111.rbxmx` em `ServerScriptService`.
4. Importe `AnimeCarss-Arena3D-v111.rbxmx` em `StarterPlayer > StarterPlayerScripts`.
5. Pressione F5, abra Cartas e escolha Arena / treino contra bot. Para online, use teste com dois clientes no mesmo servidor.

## Estrutura

```text
Fonte/                   # fonte canônica: Luau, um arquivo por módulo
Modelos3D/               # 20 GLB originais, catálogo e geradores
ArteV08/                 # ilustrações antigas e gerador, preservados como histórico
Testes/                  # testes offline e ferramentas de empacotamento
AnimeCarss-Arena3D-v111.rbxmx  # importação cliente gerada da fonte
AnimeCarss-Servidor-v111.rbxmx # importação servidor gerada da fonte
GUIA.md                  # instalação e limitações originais
VALIDACAO.txt            # relatório histórico da v0.9
ALTERACOES.txt           # diferenças v0.8 → v0.9
IMPORTS.json             # manifesto das duas árvores Roblox
.github/                 # modelos de issues e PR
```

`Fonte/` é a fonte de verdade. Não edite diretamente os XML gerados. Após editar os scripts, rode `python Testes/build_imports.py` e teste os dois imports no Studio. Não há dependência de Rojo nesta versão; sua adoção é uma proposta futura.

## Colaboração e direitos

Recomendação: repositório privado, convites individuais e revisão por pull request. O proprietário do jogo deve autorizar a distribuição de fontes e assets; nenhuma licença aberta foi escolhida. Não inclua credenciais, cookies, tokens, dados de jogadores ou assets de terceiros sem permissão. A referência Card Wars é artística, não uma autorização para copiar seus arquivos.
