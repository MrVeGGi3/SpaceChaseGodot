#!/usr/bin/env python3
"""Importa arte gerada por IA (fundo verde chapado) para o projeto Godot.

Só depende do ImageMagick (`convert`/`identify`). Uso:

  # sprite com fundo verde → PNG transparente encaixado em LxA (mesmo tamanho do antigo)
  tools/import_art.py sprite ORIGEM.jpeg DESTINO.png 500x500

  # vários quadros/variações com o MESMO recorte (alinhados entre si);
  # o recorte vem da primeira origem (ex.: o quadro completo)
  tools/import_art.py frames 474x461 A.jpeg:a.png B.jpeg:b.png ...

  # fundo de tela cheia (opaco), cortado no centro para LxA (padrão 1920x1080)
  tools/import_art.py background ORIGEM.jpeg DESTINO.png [1920x1080]

Caminhos de DESTINO são relativos a "Space Chase 2.0/assets/".

Como o verde sai: a "verdice" de cada pixel é g − max(r, b). O fundo é medido no canto
da imagem (D). Acima de D − 0,08 fica transparente, abaixo de D − 0,33 fica opaco e
no meio fica a borda suave. Só nos pixels não opacos o verde é tirado da cor
(despill), então as plantas da hidropônica continuam verdes.
"""
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "Space Chase 2.0", "assets")
MARGIN = 0.96  # o objeto ocupa 96% da caixa
WORK = 1400    # lado maior de trabalho (o chroma key em -fx é lento em 2048²)
EDGE = 6       # px da moldura zerada depois do chroma key (ruído na borda)


def run(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True).stdout.strip()


def background_greenness(src):
    r, g, b = (float(v) for v in run("convert", src, "-resize", "64x64!", "-crop", "8x8+0+0",
                                     "-scale", "1x1!", "-format", "%[fx:r] %[fx:g] %[fx:b]", "info:").split())
    return g - max(r, b)


def keyed(src, tmp):
    """Gera tmp (PNG RGBA, lado maior WORK) sem o fundo verde."""
    d = background_greenness(src)
    if d < 0.3:
        raise SystemExit(f"{src}: o canto não parece verde chapado (verdice {d:.2f})")
    hi, lo = d - 0.08, d - 0.33
    run("convert", src, "-resize", f"{WORK}x{WORK}>", "-alpha", "set",
        "-channel", "A", "-fx", f"(g-max(r,b))>={hi:.4f}?0:((g-max(r,b))<={lo:.4f}?1:({hi:.4f}-(g-max(r,b)))/{hi - lo:.4f})",
        "-channel", "G", "-fx", "a<0.99?min(g,max(r,b)):g", "+channel",
        # zera uma moldura fina: o Gemini às vezes deixa uma linha de outra cor
        # na borda, que entraria no recorte e encolheria o objeto
        "-shave", f"{EDGE}x{EDGE}", "-bordercolor", "none", "-border", f"{EDGE}x{EDGE}", tmp)
    return tmp


def trim_geometry(png):
    return run("convert", png, "-format", "%@", "info:")


def fit(png, geometry, dest, box):
    w, h = (int(v) for v in box.split("x"))
    inner = f"{int(w * MARGIN)}x{int(h * MARGIN)}"
    out = os.path.join(ASSETS, dest)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    run("convert", png, "-crop", geometry, "+repage", "-resize", inner,
        "-background", "none", "-gravity", "center", "-extent", box,
        "-define", "png:color-type=6", out)
    print(f"{dest}  {box}")


def tmp_path(name):
    base = os.environ.get("TMPDIR", "/tmp")
    return os.path.join(base, "import_art_" + os.path.basename(name) + ".png")


def main(argv):
    if len(argv) < 2:
        raise SystemExit(__doc__)
    mode = argv[1]
    if mode == "sprite":
        src, dest, box = argv[2:5]
        png = keyed(src, tmp_path(src))
        fit(png, trim_geometry(png), dest, box)
    elif mode == "frames":
        box, pairs = argv[2], [p.split(":", 1) for p in argv[3:]]
        pngs = [keyed(s, tmp_path(s)) for s, _ in pairs]
        geometry = trim_geometry(pngs[0])
        for png, (_, dest) in zip(pngs, pairs):
            fit(png, geometry, dest, box)
    elif mode == "background":
        src, dest = argv[2:4]
        box = argv[4] if len(argv) > 4 else "1920x1080"
        out = os.path.join(ASSETS, dest)
        run("convert", src, "-resize", box + "^", "-gravity", "center", "-extent", box,
            "-quality", "90", out)
        print(f"{dest}  {box}")
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
