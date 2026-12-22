> Histórico anterior ao pacote v120. Para a instalação vigente, use o [guia](../GUIA.md), a [revisão dos modelos](REVISAO_3D.md) e o [relatório de HUD e 3D](RELATORIO_HUD.md).

# Linha de base antes das alterações

Inspeção em 5c0182b de feat/client-visual-foundation. A main estava em 5034cfa (v0.9). A revisão escolhida descende de 23ac70d (v0.11.1), já integra 89633f5 (servidor v0.11.2), a pose rígida, a inspeção com oclusão, a câmera pelas duas bordas e o registro visual. A árvore estava limpa, sem AGENTS.md. Consultei CONTRIBUTING, GUIA, CORRECOES_V111, NARUTO_SAGE, IMPORTS e os validadores. A origem canônica é Fonte. Nenhum lugar Roblox, ZIP da v0.11 ou GLB de personagem estava no checkout. Os 20 GLB de ambiente e ArteV08 estão presentes.

## Caminho observado no código

Duelo recebe o clique de Mao3D ou Mesa3D, consulta Selection e Alvos e envia a revisão por ProtocoloDuelo e AnimeCarssV11RPC. Servidor delega a MatchRPC. Regras valida e aplica. A versão anterior recalculava o defensor no ataque e encaminhava apenas o primeiro onAfterDamage. O autor recebia a resposta e o rival consultava state com since a cada 0,55 s. HistoricoVisual mantinha 24 revisões privadas. O cliente deduplicava por eventId, atualizava o estado, animava a figura antiga, depois sincronizava a mesa. Cura vinha de texto e mostrava um valor fixo de ficha 2. A mão usava largura limitada entre 110 e 180 e altura relativa sem razão fixa. Os discos exibiam letras e índices. A mesa tinha passo 12 e profundidade 10,3. A visão estratégica ajustava dois limites usando o contorno sentado do rival. Não havia fim automático na rodada 14.

## Modelo aprovado

PrepararTropas privilegia ReplicatedStorage/Assets/Troops/NarutoSage/Model/Naruto_Sage_R6 e, na ausência, clona Workspace/Naruto_Sage_R6 durante Play. Existência no lugar ainda por verificar. Nomes de AnimeJoint reconhecidos incluem Torso, Head, Cape, LeftUpperArm, RightUpperArm, LeftLowerArm, RightLowerArm, LeftHand, RightHand e as pernas. Conferir AnimeFront, AnimeChest, AnimeLeftShoulder/Elbow/Wrist, equivalentes à direita e AnimeRightHand. A frente lógica é +Z. O retrato usa 12° de yaw e FOV 31. O corpo tem referência 2,6, contorno preto externo, ciclos de 3,6 s, braços cruzados por IK ou ombros R6. O Rasengan original dura 4,5 s com contato em 3,2 s. Não medi o modelo no motor.

## Execução inicial

Python 3.12, texlua e CLI oficial Luau 0.751. build_imports.py --check conferiu 23 e 57 scripts. validar_servidor.py passou 27 itens. validar_local, validar_naruto, validar_pose_r6, validar_v011 e validar_v09 passaram. Pose padrão sem cruzamento de volumes nos 91 instantes. O teste já avisava sobre braços curtos em 108 proporções e interpenetração extrema de 0,22 em transição. validar_v0111 passou os blocos geométricos e parou ao comparar com o ZIP histórico Anime-Carss-v11-Fontes.zip ausente. luau-compile --null Fonte/*.luau passou. Sem Studio no Linux, testes de motor pendentes.
