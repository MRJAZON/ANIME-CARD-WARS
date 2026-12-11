"""Validação geométrica offline da pose cruzada de braços rígidos (v0.11.2).

Reproduz em NumPy a matemática de NarutoRig.rigidCross/aim/place para corpos
blocados R6 de proporções variadas e verifica, por SAT entre caixas orientadas:
  - braço não atravessa torso nem cabeça;
  - braços não atravessam um ao outro;
  - a mão de cada braço passa da linha média (braços realmente cruzados);
  - o braço fica à frente do peito e abaixo do topo do ombro.
Não substitui a conferência no Roblox Studio: o asset real pode diferir de um R6.
Uso: python Testes/validar_pose_r6.py
"""
import itertools, math
import numpy as np

H = 2.6  # altura normalizada da tropa (NarutoRig)


def rigid_cross(sx, sy, sz, length, torso_half, chest_front, t, h):
    """Porta literal de N.rigidCross para um lado; retorna {lado: (dir, offset)}."""
    out = {}
    for side in ("Left", "Right"):
        sign = 1 if side == "Left" else -1
        s = np.array([sign * sx, sy, sz])
        reach = max(.01, length)
        tilt = math.radians(4 if side == "Left" else 9)
        sin_t = min(.96, max(.45, (abs(s[0]) + torso_half * .45) / (reach * math.cos(tilt))))
        cos_t = math.sqrt(1 - sin_t * sin_t)
        d = np.array([-sign * sin_t * math.cos(tilt), -math.sin(tilt), cos_t * math.cos(tilt)])
        edge = max(0, abs(s[0]) - torso_half)
        back = s[2] + edge * cos_t / sin_t - (t * .5) / sin_t
        forward = min(t * 1.6, max(0, chest_front + t * .08 - back)) + (t * .12 if side == "Left" else 0)
        down = (t * .50 if side == "Left" else t * 1.54) + h * .01
        # Rotação com faces alinhadas: colunas X=up×front, Y=up=-dir, Z=front.
        front = np.array([d[2], 0, -d[0]]) if sign > 0 else np.array([-d[2], 0, d[0]])
        front = front / np.linalg.norm(front)
        up = -d
        R = np.column_stack([np.cross(up, front), up, front])
        out[side] = (s, d, np.array([0, -down, forward]), R, np.array([sign * t * .3, 0, t * .3]))
    return out


def aim(a, b):
    """Rotação mínima de a para b (igual a aim() do NarutoRig)."""
    x, y = a / np.linalg.norm(a), b / np.linalg.norm(b)
    c = np.cross(x, y); dot = float(np.clip(x @ y, -1, 1))
    if np.linalg.norm(c) < 1e-5:
        return np.eye(3)
    k = c / np.linalg.norm(c); ang = math.acos(dot)
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]])
    return np.eye(3) + math.sin(ang) * K + (1 - math.cos(ang)) * K @ K


def obb_overlap(c1, R1, e1, c2, R2, e2, eps=1e-4):
    """Teste SAT de interseção entre duas caixas orientadas (folga eps)."""
    axes = [R1[:, i] for i in range(3)] + [R2[:, i] for i in range(3)]
    axes += [np.cross(R1[:, i], R2[:, j]) for i in range(3) for j in range(3)]
    d = c2 - c1
    for ax in axes:
        n = np.linalg.norm(ax)
        if n < 1e-8:
            continue
        ax = ax / n
        r1 = sum(e1[i] * abs(ax @ R1[:, i]) for i in range(3))
        r2 = sum(e2[i] * abs(ax @ R2[:, i]) for i in range(3))
        if abs(d @ ax) > r1 + r2 - eps:
            return False
    return True


# Linha do tempo do Rasengan (porta de Cinematica.sample: só "arms" e "thrust").
CINE = dict(prepare=.45, open=1.10, hold=2.65, dash=3.20, impactEnd=3.65, recover=4.25, duration=4.50)


def smooth(x):
    v = min(1.0, max(0.0, x)); return v * v * (3 - 2 * v)


def ramp(t, a, b):
    return smooth((t - a) / (b - a))


def sample(t):
    end = 1 - ramp(t, CINE["impactEnd"], CINE["recover"])
    return ramp(t, CINE["prepare"], CINE["open"]) * end, ramp(t, CINE["hold"], CINE["dash"]) * end


def quat(R):
    w = math.sqrt(max(0.0, 1 + R[0, 0] + R[1, 1] + R[2, 2])) / 2
    x = math.copysign(math.sqrt(max(0.0, 1 + R[0, 0] - R[1, 1] - R[2, 2])) / 2, R[2, 1] - R[1, 2])
    y = math.copysign(math.sqrt(max(0.0, 1 - R[0, 0] + R[1, 1] - R[2, 2])) / 2, R[0, 2] - R[2, 0])
    z = math.copysign(math.sqrt(max(0.0, 1 - R[0, 0] - R[1, 1] + R[2, 2])) / 2, R[1, 0] - R[0, 1])
    q = np.array([w, x, y, z]); return q / np.linalg.norm(q)


def matrix(q):
    w, x, y, z = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def slerp(A, B, a):
    """Interpolação esférica, como CFrame:Lerp."""
    qa, qb = quat(A), quat(B)
    d = float(qa @ qb)
    if d < 0:
        qb, d = -qb, -d
    if d > .9995:
        q = qa + a * (qb - qa)
    else:
        th = math.acos(d); q = (math.sin((1 - a) * th) * qa + math.sin(a * th) * qb) / math.sin(th)
    return matrix(q / np.linalg.norm(q))


def arm_weight(side, arms):
    """Porta do peso por braço do NarutoRig: direito sai primeiro, esquerdo depois."""
    return smooth(arms / .5) if side == "Right" else smooth((arms - .5) / .5)


def attack_dir(side, thrust):
    if side == "Right":
        a, b = np.array([.28, -.37, .89]), np.array([.08, .02, 1])
        return a + (b - a) * thrust
    return np.array([-.23, -.78, .54])


def check(arm_w, arm_d, arm_len, torso_w, torso_d, torso_h, age=None):
    # Corpo R6 em unidades R6, normalizado como o NarutoRig (altura total -> 2,6).
    legs, head = 2.0, 1.0
    total = legs + torso_h + head
    k = H / total
    tw, td, th = torso_w * k, torso_d * k, torso_h * k
    aw, ad, al = arm_w * k, arm_d * k, arm_len * k
    torso_c = np.array([0, legs * k + th / 2, 0])
    head_c = np.array([0, legs * k + th + head * k / 2, 0])
    # Braço pendente ao lado do torso, topo alinhado ao topo do torso.
    sx = tw / 2 + aw / 2; top = legs * k + th
    torso_half = tw / 2; chest_front = td / 2
    t = min(max(aw, ad, H * .06), H * .24)
    poses = rigid_cross(sx, top, 0.0, al, torso_half, chest_front, t, H)
    arms = {}
    for side, (s, d, off, R, atk) in poses.items():
        assert np.allclose(R @ np.array([0, -1, 0]), d) and abs(np.linalg.det(R) - 1) < 1e-9
        if age is not None:
            # Transição do Rasengan: rotação por slerp, deslocamento do ombro some com "arms".
            arms_w, thrust = sample(age)
            w = arm_weight(side, arms_w)
            R = slerp(R, aim(np.array([0, -1, 0]), attack_dir(side, thrust)), w)
            off = off * (1 - w ** 4) + atk * w
        pivot = s + off
        center = pivot + R @ np.array([0, -al / 2, 0])
        tip = pivot + R @ np.array([0, -al, 0])
        arms[side] = (center, R, np.array([aw / 2, al / 2, ad / 2]), tip, pivot)
    I = np.eye(3)
    problems = []
    for side, (c, R, e, tip, pivot) in arms.items():
        if obb_overlap(c, R, e, torso_c, I, np.array([tw / 2, th / 2, td / 2])):
            problems.append(f"{side}: atravessa torso")
        if obb_overlap(c, R, e, head_c, I, np.array([head * k, head * k / 2, head * k / 2])):
            problems.append(f"{side}: atravessa cabeça")
        sign = 1 if side == "Left" else -1
        if age is None and sign * tip[0] > -0.05 * tw:
            problems.append(f"{side}: mão não passa da linha média (x={tip[0]:.3f})")
        if pivot[1] > top + 1e-6:
            problems.append(f"{side}: braço acima do ombro")
    (c1, R1, e1, *_), (c2, R2, e2, *_) = arms["Left"], arms["Right"]
    if obb_overlap(c1, R1, e1, c2, R2, e2):
        problems.append("braços se atravessam")
    gap = max(float(p[4][2] - chest_front) for p in arms.values())
    return problems, gap / k


def penetration(c1, R1, e1, c2, R2, e2):
    """Menor sobreposição entre eixos SAT: profundidade de interpenetração (0 = separados)."""
    axes = [R1[:, i] for i in range(3)] + [R2[:, i] for i in range(3)]
    axes += [np.cross(R1[:, i], R2[:, j]) for i in range(3) for j in range(3)]
    d = c2 - c1; best = math.inf
    for ax in axes:
        n = np.linalg.norm(ax)
        if n < 1e-8:
            continue
        ax = ax / n
        r1 = sum(e1[i] * abs(ax @ R1[:, i]) for i in range(3))
        r2 = sum(e2[i] * abs(ax @ R2[:, i]) for i in range(3))
        best = min(best, r1 + r2 - abs(d @ ax))
    return max(0.0, best)


def transition_depths(arm_w=1.0, arm_d=1.0, arm_len=2.0, torso_w=2.0, torso_d=1.0):
    k = H / 5
    tw, td, th = torso_w * k, torso_d * k, 2 * k
    aw, ad, al = arm_w * k, arm_d * k, arm_len * k
    I = np.eye(3)
    torso = (np.array([0, 2 * k + th / 2, 0]), I, np.array([tw / 2, th / 2, td / 2]))
    head = (np.array([0, 2 * k + th + k / 2, 0]), I, np.array([k, k / 2, k / 2]))
    poses = rigid_cross(tw / 2 + aw / 2, 2 * k + th, 0.0, al, tw / 2, td / 2, min(max(aw, ad, H * .06), H * .24), H)
    worst = {}
    for i in range(int(CINE["duration"] / .05) + 1):
        age = i * .05; arms_w, thrust = sample(age); boxes = {}
        for side, (s, d, off, R, atk) in poses.items():
            w = arm_weight(side, arms_w)
            Rm = slerp(R, aim(np.array([0, -1, 0]), attack_dir(side, thrust)), w)
            pivot = s + off * (1 - w ** 4) + atk * w
            boxes[side] = (pivot + Rm @ np.array([0, -al / 2, 0]), Rm, np.array([aw / 2, al / 2, ad / 2]))
            for name, box in (("torso", torso), ("cabeça", head)):
                dp = penetration(*boxes[side], *box) / k
                if dp > worst.get(f"{side}×{name}", (0, 0))[0]:
                    worst[f"{side}×{name}"] = (dp, age)
        dp = penetration(*boxes["Left"], *boxes["Right"]) / k
        if dp > worst.get("braço×braço", (0, 0))[0]:
            worst["braço×braço"] = (dp, age)
    return worst


def main():
    cases = list(itertools.product(
        (0.8, 1.0, 1.2),   # largura do braço
        (0.8, 1.0, 1.2),   # profundidade do braço
        (1.8, 2.0, 2.3),   # comprimento do braço
        (1.8, 2.0, 2.4),   # largura do torso
        (0.8, 1.0, 1.3),   # profundidade do torso
        (1.8, 2.0, 2.2),   # altura do torso
    ))
    # Interpenetração é falha; braço curto demais para cruzar a linha média é aviso
    # (limite físico do comprimento do braço, não erro de pose).
    collisions, short = [], []
    worst_gap = 0.0
    for case in cases:
        problems, gap = check(*case)
        worst_gap = max(worst_gap, gap)
        hard = [p for p in problems if "linha média" not in p]
        if hard:
            collisions.append((case, hard))
        elif problems:
            short.append(case)
    print(f"Pose cruzada R6 rígida: {len(cases) - len(collisions)}/{len(cases)} proporções sem interpenetração.")
    print(f"Aviso: {len(short)} proporções (braço curto e torso largo) não cruzam a linha média.")
    print(f"Maior afastamento do pivô do ombro à frente do peito: {worst_gap:.2f} unidades R6.")
    for case, problems in collisions[:12]:
        print("FALHA", case, "; ".join(problems))
    assert not collisions, "há interpenetração"
    # Transição do Rasengan em passos de 0,05 s, R6 padrão: profundidade máxima de
    # interpenetração (aviso, não falha). A pose de ataque já existia na v0.11.1 e
    # atravessa o ombro por si só; aqui se mede também a ida e a volta da pose cruzada.
    worst = transition_depths()
    deep = {n: x for n, x in worst.items() if x[0] > 1e-3}
    if not deep:
        print(f"Transição do Rasengan (R6 padrão, {int(CINE['duration'] / .05) + 1} instantes): sem interpenetração.")
    for name, (dp, age) in sorted(deep.items()):
        print(f"Aviso transição: {name} até {dp:.2f} unidades R6 (t={age:.2f}s)")
    assert not deep, "transição do R6 padrão com interpenetração"
    # Demais proporções: pior caso informado (aviso).
    pior, caso = 0.0, None
    for case in itertools.product((0.8, 1.0, 1.2), (0.8, 1.0, 1.2), (1.8, 2.0, 2.3), (1.8, 2.0, 2.4), (0.8, 1.0, 1.3)):
        dp = max((x[0] for x in transition_depths(*case).values()), default=0.0)
        if dp > pior:
            pior, caso = dp, case
    print(f"Aviso transição, 243 proporções: pior interpenetração {pior:.2f} unidades R6 em {caso}.")
    assert check(1, 1, 2, 2, 1, 2)[0] == [], "R6 padrão deve passar"
    print("R6 padrão (braço 1x2x1, torso 2x2x1): PASS")


if __name__ == "__main__":
    main()
