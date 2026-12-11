# Plano da v0.12: arquitetura visual definitiva de personagens

**Situação (11/12/2026):** só o plano. Nada desta versão foi implementado. A v0.11.2 ainda não foi homologada no duelo real (seções 11 e 12 do [diagnóstico](DIAGNOSTICO_CLIENTE_V0112.md)). Pelo briefing, a numeração "representa marcos sugeridos, não autorização para pular etapas". Por isso, as fases 1 a 3 abaixo não mudam nada do que aparece na tela e podem avançar em paralelo; a v0.12 só fecha depois da v0.11.2.

## 1. O que o briefing pede (ETAPA 02)

- Uma configuração visual por personagem, independente da lógica de combate: ID visual, modelo, orientação, escala, pivô, rig, articulações, pose idle, respiração, animações de invocação, ataque, dano e eliminação, retrato, efeitos especiais, efeitos sonoros e configuração cinematográfica.
- Nada de custo de mana, ataque, vida ou regras de habilidade no registro visual. Esses valores vêm do catálogo lógico (`CardCatalog`).
- Ferramentas internas: diagnóstico de rig, calibração da orientação, ajuste de escala, prévia de poses, visualização de ataques, teste de efeitos, captura de retratos e validação de modelos.
- Objetivo: criar uma tropa nova sem modificar muito o sistema de renderização.

## 2. O que já existe

| Módulo | Onde roda | Papel hoje | Limite |
|---|---|---|---|
| `CardCatalog` | servidor e cliente | Catálogo lógico. `cards["Akari@2:2"].visual="NarutoSage"` liga a carta à chave visual. | Mantido pelo Programador 02; a ligação carta → chave já existe e continua lá. |
| `TropasAnime` | cliente | Registro visual com um item: `NarutoSage` (`asset`, `attack`, `duration`, `impact`). Fachada usada por `Figuras`, `Mao3D`, `Mesa3D` e `Retrato3D`. | Poucos campos; o resto está fixo no `NarutoRig`. |
| `NarutoRig` | cliente | Rig genérico, apesar do nome: classifica peças por `AnimeJoint` ou por nome e geometria, normaliza a altura, posa por CFrame em peças ancoradas (braços rígidos, R6), respira e ataca. Cria o contorno preto (`Highlight` "AnimeCardsOutline"). | Altura fixa de 2,6 studs, pose idle única (braços cruzados), respiração com período de 3,6 s e amplitudes fixas. |
| `OrientacaoPersonagem` | cliente | Frente pelo `Attachment` `AnimeFront`, pelo atributo `AnimeYawDegrees`, por inferência torso/pergaminho ou 180° provisórios. | O registro não diz qual método o personagem deve usar. |
| `AtaquesAnime` + `Rasengan` | cliente | Registro de efeitos de ataque; só o Rasengan. | A ETAPA 04 (v0.13) amplia. |
| `Cinematica` | cliente | Linha de tempo única (duração e impacto). | Igual para todos. |
| `CameraAtaque` | cliente | Câmera de ataque com dois sujeitos. | Igual para todos. |
| `Retrato3D` | cliente | Enquadramento do retrato (cabeça, torso e braços) no `ViewportFrame` da mão. | Um só enquadramento para todos. |
| `Figuras` | cliente | Escultura procedural das tropas comuns; usa `TropasAnime` quando a carta tem `visual`. | — |
| `Mesa3D` | cliente | Invocação e eliminação genéricas (queda e sumiço), iguais para todas as tropas. | Sem animação por personagem. |
| `PrepararTropas` | servidor | Copia `Naruto_Sage_R6` do Workspace para `ReplicatedStorage/Assets/Troops/NarutoSage/Model`. | Só conhece o Naruto, por nome. |
| Testes | cliente | `TestsOrientacao`, `TestsPoseR6` (boneco sintético), `TestsNarutoVisual` (exige o asset), `TestsCinematica`. | — |

Fora do repositório: `ferramentas-studio/VitrineDev.luau` (vitrine de enquadramento com partida local).

## 3. Lacunas

| Item do briefing | Situação |
|---|---|
| ID visual, modelo | Existem (`key`, `asset`). O caminho do modelo é `Assets/Troops/<key>/Model/<asset>`. |
| Orientação | Fica no modelo (atributos). Falta o registro dizer qual método é obrigatório, para a validação acusar um 180° provisório. |
| Escala | Fixa em 2,6 studs. Falta altura-alvo por personagem, com limites. |
| Pivô | Implícito: base dos pés centralizada. Falta documentar e validar. |
| Rig e articulações | Rígido R6 e classificação por nomes. Falta declarar o tipo de rig (rígido R6 ou estático) e conferir as juntas obrigatórias. |
| Pose idle, respiração | Fixas no `NarutoRig`. Falta pose por chave e parâmetros de respiração por personagem. |
| Invocação, dano, eliminação | Genéricas. Faltam chaves por personagem (com o genérico como padrão). |
| Ataque | Chave de efeito mais a linha de tempo da `Cinematica`. A ETAPA 04 amplia. |
| Retrato | Um enquadramento para todos. Falta preset por personagem. |
| Efeitos sonoros | Não existem. O registro guarda só chaves lógicas; IDs reais só com aprovação do responsável (o briefing proíbe inventar AssetIds). |
| Contorno | Sempre ligado. Falta o booleano no registro. |
| Configuração cinematográfica | Uma câmera para todos. Falta preset por personagem. |

## 4. Contrato proposto do registro

```lua
-- Esboço; nomes finais na implementação. Nenhum campo de combate.
export type VisualPersonagem={
 key:string,          -- ID visual; CardCatalog.visual aponta para ele
 asset:string,        -- Model em Assets/Troops/<key>/Model
 rig:string,          -- "rigidoR6" ou "estatico"
 height:number?,      -- altura-alvo em studs (padrão 2,6)
 front:string,        -- "AnimeFront" ou "AnimeYawDegrees": como a frente vem marcada no modelo
 idle:string,         -- chave de pose (ex.: "BracosCruzados")
 breathing:{amplitude:number,period:number}?,
 attack:string,       -- chave em AtaquesAnime
 summon:string?,hurt:string?,death:string?, -- nil = animação genérica da Mesa3D
 portrait:string,     -- preset do Retrato3D (ex.: "Frontal")
 outline:boolean,
 sounds:{[string]:string}?, -- chaves lógicas, sem AssetId
 cinematic:string?,   -- preset da CameraAtaque
}
```

Regras:

- O registro é validado quando o módulo carrega: campos obrigatórios, chaves conhecidas (efeito de ataque, pose, preset) e nenhum campo de combate (`mana`, `cost`, `power`, `health`, `hp`, `skill`). `attack` é sempre a chave de um efeito (texto), nunca um valor de dano.
- `TropasAnime` continua sendo a fachada (`definition`, `template`, `make`, `pose`, `hand`, `front`), para `Figuras`, `Mao3D`, `Mesa3D` e `Retrato3D` não mudarem.
- O item do Naruto migra com os valores de hoje (2,6 studs, braços cruzados, respiração de 3,6 s, retrato atual). A tela não muda.

## 5. Fases

Cada fase com teste no Studio e, quando mudar algo visível, capturas de antes e depois.

1. **Registro e validação (sem asset).** Registro tipado e migração do Naruto. `TestsCatalogoVisual`: toda carta com `visual` tem item; todo item tem ataque suportado e presets conhecidos; nenhum campo de combate.
2. **Ferramentas de diagnóstico (sem asset).** Testadas com um boneco sintético, como o `TestsPoseR6`:
   - validação de modelo: peças visíveis, juntas `AnimeJoint` cobertas, frente marcada, escala, scripts e juntas físicas que o `PrepararTropas` removeria;
   - diagnóstico de rig: relatório da classificação de cada peça;
   - prévia de poses e de ataque: a vitrine trazida para o repositório, só para o Studio;
   - captura de retrato: a prévia do `TestsNarutoVisual`, generalizada por chave.
3. **Presets por personagem.** Altura-alvo, respiração, pose idle, retrato e cinemática lidos do registro, com o valor atual do Naruto como padrão.
4. **Com o asset do Naruto (bloqueado).** Calibrar frente, escala e pose com as ferramentas, capturar o retrato e homologar no duelo real.
5. **Servidor (pedido ao Programador 02).** Generalizar o `PrepararTropas` para copiar qualquer personagem aprovado, não só o `Naruto_Sage_R6`.

## 6. Bloqueios e pedidos

- **Asset `Naruto_Sage_R6`:** sem ele, não há calibração real. A ETAPA 03 diz que o Naruto será o primeiro padrão técnico.
- **Homologação da v0.11.2 no duelo real.**
- **Programador 02:** o `PrepararTropas` genérico (fase 5). Se o servidor precisar da lista de visuais aprovados, o formato é combinado antes.
- **Licenciamento:** o briefing pede "somente personagens e assets autorizados para publicação". A autorização de cada personagem é do responsável.

## 7. Fora da v0.12

- Personagens novos: ETAPA 03, depois do Naruto homologado ("não produza dezenas de tropas antes de validar a arquitetura").
- Ataques novos e o controlador central de apresentação: ETAPA 04 (v0.13).
