# ANIME CARD WARS

**Atualização v135 · impacto, areia esculpida e acabamento**

Próxima prioridade visual: articulação corporal mais expressiva, conforme retorno do proprietário. A versão mantém a homologação completa no Studio pendente.

Instale os três pacotes pelo [guia em português](GUIA.md). O cliente contém as formas nativas e as malhas detalhadas de cabelo/cabeça/bisel e areia da v135. Importe também o GLB combinado para garantir a estética quando EditableMesh estiver restrito. O Character Preview Studio funciona no cliente do Roblox Studio, com a mesa fechada. Leia a [identidade permanente](docs/IDENTIDADE_VISUAL.md). Veja o [relatório](docs/PARTIDA_V135.md), a [validação das 15 fichas](docs/REVISAO_3D.md) e os [pontos de recuperação](CONTINUIDADE.md).

![Prancha externa dos modelos](Originais3D/Previas/Miniatura.png)

[Prévia das técnicas v135](Originais3D/Previas/Animacoes-1x-v135.mp4) · [Vídeo de poses](Originais3D/Previas/Elenco.mp4) · [Sábio em Blender](ModelosTropa/Naruto_Sage_R6.blend) · [Revisão da etapa anterior](docs/RELATORIO_HUD.md)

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

## Instalação completa no Roblox Studio

Para esta entrega, [atualize os três pacotes](GUIA.md) em conjunto. Uma cópia antiga do cliente não envia os identificadores necessários.

1. Obtenha uma cópia do mapa original com o responsável pelo projeto. **O mapa editável atual não está neste repositório**: os arquivos fornecidos são módulos de importação, não o lugar completo.
2. Com o Play encerrado, faça backup do lugar e desabilite/remova os scripts Duelo e Servidor das versões antigas.
3. Importe `AnimeCarss-Modelos3D-v135.rbxmx` em `ReplicatedStorage` e `AnimeCarss-Servidor-v135.rbxmx` em `ServerScriptService`.
4. Importe `AnimeCarss-Arena3D-v135.rbxmx` em `StarterPlayer > StarterPlayerScripts`.
5. Pressione F5, abra Cartas e escolha Arena / treino contra bot. Para online, use teste com dois clientes no mesmo servidor.

## Estrutura

```text
Fonte/                   # fonte canônica: Luau, um arquivo por módulo
Modelos3D/               # 20 GLB originais, catálogo e geradores
ArteV08/                 # ilustrações antigas e gerador, preservados como histórico
Testes/                  # testes offline e ferramentas de empacotamento
AnimeCarss-Arena3D-v135.rbxmx  # importação cliente gerada da fonte
AnimeCarss-Servidor-v135.rbxmx # importação servidor gerada da fonte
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
