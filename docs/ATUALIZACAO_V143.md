**Hotfix v143.1:** o catálogo de malhas em Luau foi dividido em três módulos, sem modificar geometria, dados ou lógica. O Studio impõe limite de 200 mil caracteres por fonte. Use o TXT corrigido. Se já tentou instalar a v143, execute diretamente o novo após parar o Play.

# ANIME CARD WARS — v143: 12 tropas T1

Base de instalação: v142, mantendo o cenário RPG, HUD, mapa, Naruto Sábio, demais tropas e animações aprovadas.

## Fichas

| Tropa | Mundo | Classe | ATK | DEF | Especial |
|---|---|---|---:|---:|---|
| Teuchi no Ichiraku | Pradaria | Suporte | 1 | 5 | Escudo 4, a cada 2 rodadas, independente do ataque |
| Sasori Marionnette | Dunas | Defensiva | 2 | 6 | Defesa visual por outra marionete |
| Killer Bee Shippuden | Geleira | Ofensiva | 4 | 4 | — |
| Jiraya Clássico | Bosque | Ofensiva | 3 | 3 | — |
| Sasuke Shippuden | Rochoso | Ofensiva | 5 | 3 | Raikiri; clarão breve de impacto |
| Tobi | Rochoso | Ofensiva | 4 | 3 | — |
| Konan Shippuden | Céu | Ofensiva | 4 | 3 | — |
| Kaguya Otsutsuki | Céu | Suporte | 0 | 4 | +2 ATK a um aliado por 2 rodadas |
| Shikamaru Shippuden | Noite Escura | Suporte | 0 | 4 | Bloqueia ataque de um inimigo na rodada seguinte |
| Hashirama | Noite Escura | Defensiva | 1 | 6 | Defesa visual com parede de madeira |
| Madara Uchiha | Inferno | Ofensiva | 5 | 2 | — |
| Orochimaru | Inferno | Ofensiva | 4 | 3 | — |

Todas são T1 e custam 1 mana. As duas famílias nomeadas de cada mundo aparecem na abertura; as compras posteriores mesclam cartas nomeadas e provisórias legadas. Não foram inventadas evoluções T2/T3/T4 para os 12 novos personagens. Até aprovar as próximas fichas, uma nova tropa sem evolução definida não pode ser fundida como origem. As regras, as concessões e as evoluções válidas preexistentes continuam.

O escudo absorve dano primeiro, inclusive de Meteoro; a sobra fere a vida real. Não se acumula sobre escudo ativo. Kaguya aplica +2 à ATK na rodada atual e na seguinte, sem acumular. Shikamaru bloqueia apenas ataque na próxima rodada, não outras ações, e mantém uma ligação visual enquanto sustenta seu alvo. Kaguya e Shikamaru não atacam. Sasori e Hashirama têm defesa visual, sem acrescentar redução de dano não especificada. Sorte, regras e dano permanecem resolvidos pelo servidor.

## Visual e arquitetura

- Modelos nativos facetados em `ModelosWest143`, `ModelosRock143`, `ModelosSky143`, `ModelosDark143`, com paleta, materiais e peças articuladas próprias. Teuchi e Sasori não dependem de anatomia humana. Bee é maior. Os modelos humanos mantêm a identidade faceless; máscaras e óculos são objetos físicos.
- Onze cabelos esculpidos em malhas fechadas com facetas e atlas de textura. O cozinheiro usa o gorro. O import recomendado possui quatro marcadores que calibram a orientação; se não estiver disponível ou não tiver textura, as mechas nativas continuam visíveis. Não substitui nenhum cabelo antigo.
- Cada ação usa coreografia amostrada no tempo absoluto (`Anim*143`) e efeitos próprios no pool `FX*143`. Impacto com câmera, reação, luz e clarão breve do Sasuke (desativado no modo reduzido). Contato do Sasori ergue a vítima e a derruba; a animação não altera dano nem cria ações adicionais. Efeitos delimitados a 242 peças desktop e 136 no toque.
- Laboratório de personagens atualizado para lista rolável com 27 formas, suporte especial e defesas. Sem scripts externos ou Assets de outros jogos.
- Arquivos lógicos alterados: Types, Elenco, CardCatalog, Combate, Suporte, PoderBase, BotAI, PreviaCombate, contrato das unidades e resultados; campos opcionais adicionais. O RPC não ganhou endpoints nem comandos; as habilidades usam o comando support já validado.
- Testes automatizados: `TestsFichas143`, `validar_visuais143.py`, `validar_cabelos143.py`, `validar_interface143.py`, testes individuais das famílias e regressões de servidor. Lune replica geometria e seleciona poses; não prova iluminação, importador de malhas, física do Studio ou comportamento em Roblox real.

## Instalação

1. Salve uma cópia do lugar e pare o Play.
2. Se ainda estiver em v141, aplique primeiro a v142. Abra `INSTALAR-V143.1.txt` (arquivo de texto UTF-8), copie tudo e cole na Barra de Comandos do Studio fora do Play. Enter. A rotina cruza hashes das fontes antiga e nova e, se uma fonte divergir, não modifica nada. Aparece `[ACW V143.1] Instalada!`.
   Alternativa recomendada se a barra não aceitar o TXT grande: no Explorador, insira `AnimeCarss-Patch-v143.rbxmx` em ReplicatedStorage; confirme a pasta `ACW_PatchV143`; copie `APLICAR-V143-CURTO.txt` para a Barra de Comandos. Após a confirmação, pode apagar somente a pasta temporária ACW_PatchV143. Não execute as duas alternativas: escolha uma.
3. Importe pelo Importador 3D `AnimeCarss-Cabelos-v143.glb`, preserve os nomes e texturas; mantenha o conjunto inteiro com os marcadores ACW_Origin/Front/Up/Right. Mova o Model para ReplicatedStorage e renomeie exatamente `AnimeCarssCabelosV143`. Não apague os pacotes V135, V136 e V137. O import de cabelo é fortemente recomendado para usar as malhas detalhadas; sem ele ainda existe fallback nativo.
4. F5, selecione mundos no Treino contra bot. Os dois personagens nomeados de cada mundo aparecem na mão inicial. Teste escudo/buff/paralisia em partidas reais e confirme custos e rodadas.
5. Para ver todas as 27 formas, sem iniciar duelo, em Play selecione Cliente na barra de comandos e execute:
   ```lua
   require(game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV111.CharacterPreviewStudio).open()
   ```
   Use a lista rolável: os novos entram após Shukaku. Teste Ataque, Cura/Escudo/Buff/Paralisar, Dano, Invocar, Selecionar, Derrota. O Sasori e Hashirama mostram suas defesas no botão Dano. O escudo, buff e paralisia no laboratório são apresentações; o efeito persistente é exercitado na partida.
6. Se o instalador recusar versões diferentes, não force e não duplique as pastas ativas. Os pacotes completos de servidor/cliente v143 acompanham as fontes para integração manual em uma cópia, no lugar das pastas antigas (mesmos nomes históricos AnimeCarssServidorV111/AnimeCarssArenaV111).

Sem publicação no GitHub nesta entrega. A homologação visual final deve acontecer no Studio do proprietário.
