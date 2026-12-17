#!/usr/bin/env python3
# e2e/demo/mixar.py — mixa a narração de um demo (#978) no vídeo.
#
#   python3 frontend/edumaps/e2e/demo/mixar.py <pasta do demo>
#
# Lê o metadata.json (narracao.falas: o tempo e o WAV de cada fala), põe cada
# fala no seu tempo (adelay), junta sem dividir o volume (amix normalize=0),
# normaliza o volume (loudnorm, -16 LUFS) e grava o video_narrado.mp4 sobre o
# video.mp4 (H.264), copiando o vídeo sem recodificar. Recusa mixar se alguma
# fala invade a seguinte.
import json
import subprocess
import sys
from pathlib import Path


def main(pasta: Path) -> int:
    meta = json.loads((pasta / "metadata.json").read_text(encoding="utf-8"))
    narr = meta.get("narracao")
    if not narr or not narr.get("falas"):
        print(f"[mixar] {pasta.name}: sem narração")
        return 0
    falas = narr["falas"]
    for a, b in zip(falas, falas[1:]):
        if a["t_ms"] + a["dur_ms"] > b["t_ms"]:
            print(f"[mixar] {pasta.name}: a fala de {a['t']} invade a de {b['t']}")
            return 1
    video = pasta / "video.mp4"
    if not video.exists():
        print(f"[mixar] {pasta.name}: falta o video.mp4")
        return 1

    entradas = ["-i", str(video)]
    filtros = []
    for i, f in enumerate(falas, start=1):
        entradas += ["-i", str(pasta / f["arquivo"])]
        filtros.append(f"[{i}:a]adelay={f['t_ms']}:all=1[f{i}]")
    rotulos = "".join(f"[f{i}]" for i in range(1, len(falas) + 1))
    filtros.append(
        f"{rotulos}amix=inputs={len(falas)}:normalize=0:duration=longest:dropout_transition=0,"
        "loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000[voz]"
    )
    saida = pasta / "video_narrado.mp4"
    cmd = ["ffmpeg", "-loglevel", "error", "-y", *entradas,
           "-filter_complex", ";".join(filtros),
           "-map", "0:v", "-map", "[voz]", "-c:v", "copy", "-c:a", "aac", "-b:a", "160k",
           "-movflags", "+faststart", str(saida)]
    subprocess.run(cmd, check=True, stdin=subprocess.DEVNULL)
    print(f"[mixar] {pasta.name}: {len(falas)} falas -> {saida.name}")
    return 0


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("uso: mixar.py <pasta do demo>")
    sys.exit(main(Path(sys.argv[1])))
