> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

> Referência anterior à entrega de Arena. Para a versão atual, consulte o [guia](../GUIA.md), as [regras e o protocolo atuais](PARTIDA.md) e o [relatório de validação](RELATORIO.md).

> Documento histórico da v0.10. Para instalar a versão atual ou calibrar a pose, consulte [CINEMATICA_V11.md](CINEMATICA_V11.md).

# v0.10 — Naruto, Modo Sábio

Base: `MRJAZON/ANIME-CARD-WARS`, commit `5034cfa223d334f02f05428773582ae4a1d03d00` da main. Os dez arquivos preexistentes de integração/manifesto foram comparados por hash Git com esse commit antes da edição. O pacote local é uma atualização candidata; não altera o mapa ou a main por si só.

## Carta

A Pradaria (mundo 2) possuía duas T2 ofensivas: Akari Solar e Rei Solar. Escolhemos Akari Solar (`Akari@2:2`), ofensiva de maior ataque; a outra continua intacta. O ID, classe Ofensiva/Duelista, 2 mana, 5 ATQ, 4 PV, liberação natural na rodada 3, família Akari e todas as regras foram preservados. Fusão de Akari@2:1 com outra T1 ofensiva resulta em Naruto; Naruto com outra T2 ofensiva resulta em Akari@2:3. O T3 e T4 permanecem os antigos. O evento de combate mantém IDs internos; somente a mensagem exibida resolve o novo nome.

## Instalação (Roblox Studio em português)

1. Encerre a partida (Parar) e faça uma cópia do lugar. Confirme que o `Workspace` possui o modelo aprovado `Naruto_Sage_R6`, exatamente esse nome, com Archivable ativo. Não importe outro personagem. Não renomeie as malhas por enquanto.
2. Desabilite/remova `Duelo` e `Servidor` das versões anteriores. Importe `AnimeCarss-Servidor-v10.rbxmx` em `ServerScriptService` e `AnimeCarss-Arena3D-v10.rbxmx` em `StarterPlayer > StarterPlayerScripts` (botão direito, Inserir de arquivo...). Os dois são obrigatórios; o RPC V10 não é compatível com o V09.
3. Pressione F5. O módulo `PrepararTropas` procura o modelo no Workspace e clona para `ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6` antes de abrir o RPC. O original permanece onde estava. A pasta gerada durante Play não persiste no arquivo do lugar. Opcional: mova uma cópia do modelo original para esse caminho em modo de edição; o servidor usa o template existente. Não duplique os assets.
4. Em Cartas, escolha Arena, Pradaria e outro mundo. Para obter Naruto antecipadamente, funda duas T1 ofensivas tendo como primeira carta a Akari da Pradaria. A compra natural de T2 começa na rodada 3, mas não garante uma unidade específica. Invoque em qualquer célula livre da Pradaria; teste ataque a partir da rodada seguinte.
5. Abra Exibir > Saída. O log informa o caminho do template e eventual diagnóstico de malha. Se não houver o asset, a carta mostra "Modelo Naruto ausente", não um substituto genérico. O jogo mantém as regras e não trava por falta de asset.

## Articulação automática

`NarutoRig` preserva os MeshParts, cores, materiais, texturas e acessórios. Clona, normaliza a altura em torno de 2,6 studs (com limite de largura e profundidade) e centraliza a base dos pés. As juntas cinemáticas guardam a transformação original de cada peça em relação ao pivô do grupo. Cabeça, cabelo e bandana, torso e pergaminho, capa, braços, antebraços e pernas são classificados por nomes/atributos, com inferência geométrica conservadora. Pernas/raiz permanecem fixas no idle. A pose atual usa CFrames em peças ancoradas, não Motor6D/WeldConstraints físicos; isso evita colisões e mantém a mesma lógica no WorldModel da carta. `AnimationController` e `Animator` ficam preparados para futura migração para clips publicados. Não há AnimationId inventado.

**A geometria real não está no repositório nem foi disponibilizada ao ambiente de implementação.** A detecção e a pose são candidatas: se o modelo for uma única malha fundida, não é possível dobrar braços sem separar a geometria. Uma malha rígida por braço permite aproximação, não flexão independente do cotovelo. Para corrigir, selecione os MeshParts no Explorer e adicione o atributo String `AnimeJoint` com um dos valores:

`Root`, `Torso`, `Head`, `Cape`, `LeftUpperArm`, `LeftLowerArm`, `RightUpperArm`, `RightLowerArm`, `LeftLeg`, `RightLeg`.

Também é possível definir em um Model interno que agrupa peças do mesmo membro. As mãos devem seguir o respectivo antebraço, cabelo e bandana seguem Head, pergaminho segue Torso. Se o personagem estiver de costas, ajuste o atributo Number `AnimeYawDegrees` no modelo original (ex.: 180) e reinicie o Play. Frente lógica = +Z antes da rotação da equipe. A confirmação de mãos sem atravessar torso e braços cruzados exige inspeção real. Para uma única malha ou braços fundidos, exporte/separe no Blender preservando os materiais e reimporte; não há separação automática confiável.

## Rasengan e ciclo de vida

- Preparação 0–0,20 s; concentração até 0,50 s; avanço e impacto visual em 0,70 s; recuperação até 1,10 s. Espera de interface: 1,20 s.
- Chakra azul, núcleo branco, partículas e pontos orbitais; trajetória parte da mão e termina no alvo autorizado. A câmera usa o enquadramento existente; morte/reação são atrasadas visualmente até o impacto.
- O servidor calcula dano imediatamente ao aceitar a ação, como antes. O cliente apenas apresenta o resultado já decidido; o efeito não muda HP/PV ou consumo de mana. Um token cancela efeitos antigos ao mudar ação/fechar arena; render loop existente controla idle/ataque, sem loops individuais de respiração.
- O multiplayer usa o snapshot de `last` e consulta periódica existente. O cliente adversário usa a mesma animação quando recebe o evento, incluindo golpe final; a rede real e possíveis saltos de revisões precisam ser testados. Não há garantia de que todas as animações sejam observadas em condições de latência.
- Highlight preto Occluded no modelo, um por clone. ViewportFrame pode não reproduzir o contorno exatamente como o mundo real, e os limites de Highlights devem ser testados com 48 tropas.

## Arte da carta

A mão usa `ViewportFrame` do próprio modelo aprovado, com enquadramento adaptável. Sem modelo disponível, não é possível produzir um PNG oficial fiel. Não incluímos arte conceitual apresentada como modelo real. Para capturar o modelo, em um Play **no cliente**, execute pela Barra de comandos:

```lua
local f = game.Players.LocalPlayer.PlayerScripts:WaitForChild("AnimeCarssArenaV10")
require(f.TestsNarutoVisual).preview()
```

Abre uma composição 300×400 sem textos ou molduras. Capture apenas a imagem (Win+Shift+S), salve e publique como imagem sua no Roblox se tiver os direitos necessários. Defina no `Naruto_Sage_R6` original o atributo String `AnimeCardArt` com `rbxassetid://` seguido do ID real da imagem publicada; reinicie o Play. A carta prioriza esse asset, senão usa o modelo 3D. Feche a prévia destruindo `Players.LocalPlayer.PlayerGui.NarutoCardCapture` na Barra de comandos. A arte PNG oficial, o acabamento e o contorno nessa captura continuam pendentes de validação. Naruto é uma propriedade intelectual de terceiros; antes de publicar comercialmente, confira autorização/licenciamento dos recursos.

## Testes no Studio

Na Barra de comandos em contexto servidor durante Play:

```lua
local f = game.ServerScriptService.AnimeCarssServidorV10
print(table.concat(require(f.TestsNaruto).run(), "\n"))
print(table.concat(require(f.TestsArena).run(), "\n"))
```

No contexto cliente durante Play:

```lua
local f = game.Players.LocalPlayer.PlayerScripts.AnimeCarssArenaV10
print(table.concat(require(f.TestsNarutoVisual).run(), "\n"))
```

Verifique também pose de braços cruzados, ausência de rosto, respiração, ângulo frontal, pés, capa, cabelo, pergaminho, ataque normal/directo, 2+ clones, morte e encerramento, inspeção, arte, fusão, ataque pelo bot e por dois clientes reais. O teste Visual verifica estrutura e posições com o asset presente, não a beleza ou interseção dos membros. Para ver todas as malhas no modelo original:

```lua
local m = workspace:FindFirstChild("Naruto_Sage_R6", true)
assert(m, "Modelo ausente")
for _, p in ipairs(m:GetDescendants()) do
    if p:IsA("BasePart") then print(p:GetFullName(), p.Size, p:GetAttribute("AnimeJoint")) end
end
```

## Fonte e colaboração

Altere os arquivos em Fonte/ e regenere imports com `python Testes/build_imports.py`. Execute `python Testes/build_imports.py --check`. A v0.9 segue preservada no histórico Git. Sugestão de branch: `feat/naruto-sage-v010`. A atualização não inclui nem publica seu modelo original; o mapa/asset é compartilhado por Team Create ou exportação autorizada.
