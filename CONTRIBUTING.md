# Como contribuir

Fluxo sugerido para a equipe (não é uma regra já adotada pelo proprietário): use `main` para versões revisadas e uma branch por tarefa, por exemplo `feat/bioma-deserto`, `fix/slots-retaguarda`, `docs/regras`.

1. Abra uma issue com objetivo, critérios de aceitação e área responsável.
2. Atualize a branch principal localmente: `git switch main` e `git pull`.
3. Crie uma branch: `git switch -c feat/minha-tarefa`.
4. Edite `Fonte/` e/ou assets, documente mudanças e adicione testes relevantes. Use Luau `--!strict`, comentários em português e módulos separados. Evite alterações de balanceamento não aprovadas.
5. Gere os RBXMX com `python Testes/build_imports.py`. Rode os testes offline e teste no Studio conforme [TESTES.md](docs/TESTES.md).
6. Faça commits pequenos e descritivos, envie `git push -u origin feat/minha-tarefa` e abra PR para main. Outra pessoa deve revisar. Não confunda teste offline com teste visual.

Não edite simultaneamente o mesmo mapa em cópias independentes sem combinar a integração. Para construção de cenário no Roblox, o proprietário pode usar colaboração nativa (Team Create) e disponibilizar uma cópia de teste. GitHub controla a fonte e os assets; não sincroniza automaticamente as alterações feitas no Studio. Quando editar no Studio, copie mudanças para a fonte canônica e regenere os imports. A adoção de Rojo precisa ser combinada e testada em cópia antes de se tornar obrigatória.

## Integração atual: v0.11.1 e v0.11.2

- [PR #1](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/1) contém a base v0.11.1.
- [PR #2](https://github.com/MRJAZON/ANIME-CARD-WARS/pull/2) contém a v0.11.2 de servidor
  e depende dessa base. Para testar o conjunto, use a branch
  `feat/server-core-foundation` e siga o [guia](GUIA.md).
- Antes do merge, execute a homologação no Studio e registre o resultado nos PRs.
  Integre a base primeiro e, em seguida, confira a base do PR #2 e se o diff
  contém apenas o incremento de servidor e documentação. A aprovação da
  integração é do responsável pelo projeto; não faça push direto na `main`.

## Padrões de revisão

- Regras autoritativas no servidor, UI apenas para feedback.
- Valide ações inválidas, repetidas, expiradas e fora do turno.
- Não quebre interfaces existentes sem atualizar consumidores e documentação.
- Preserve o mapa original e não inclua credenciais, IDs de usuários particulares ou arquivos sem autorização de distribuição.
- Anexe captura real do Studio em PR visual, indique resolução e quantidade de mundos/tropas.
- Não marque teste não executado como aprovado.

Propostas de organização do trabalho: líder/integração, gameplay/backend, HUD e câmera, arte 3D/arena, QA. Uma pessoa pode exercer mais de um papel. O proprietário decide prioridades e aprova mudanças nas regras.
