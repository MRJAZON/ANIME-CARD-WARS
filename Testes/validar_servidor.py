"""Executa os módulos reais de regras e RPC com o CLI oficial do Luau.

A única adaptação é resolver require(script.Parent.X) como require("./X").
Não simula ReplicatedStorage, RemoteFunction, rede Roblox ou renderização.
"""
import argparse
import re
import subprocess
import tempfile
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = Path(__file__).resolve().parents[1] / "Fonte"
suites = ("Tests", "TestsArena", "TestsFusao", "TestsNaruto", "TestsMatchRPC", "TestsHabilidades", "TestsInteracao", "TestsFichas143")
dependency = re.compile(r"require\(script\.Parent\.([A-Za-z0-9_]+)\)")

with tempfile.TemporaryDirectory(prefix="anime-carss-servidor-") as tmp:
    root = Path(tmp)
    def stage(name):
        path = root / f"{name}.luau"
        if path.exists():
            return
        text = (source / path.name).read_text(encoding="utf-8")
        path.write_text(dependency.sub(r'require("./\1")', text), encoding="utf-8")
        for other in dependency.findall(text):
            stage(other)

    lines = ["local total=0"]
    for name in suites:
        stage(name)
        lines.append(
            f'for _,case in ipairs(require("./{name}").run()) do '
            f'print("{name}: "..case); total+=1 end'
        )
    stage("TestsProtocoloDuelo")
    lines.append('for _,case in ipairs(require("./TestsProtocoloDuelo").run(require("./MatchRPC"))) do print("Protocolo: "..case);total+=1 end')
    lines.append('print("Itens confirmados: "..total)')
    runner = root / "run.luau"
    runner.write_text("\n".join(lines) + "\n", encoding="utf-8")
    subprocess.run([args.luau, str(runner)], check=True)
