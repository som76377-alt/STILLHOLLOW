from __future__ import annotations
import base64, io, json, zipfile
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ARCHIVE = ROOT / "assets" / "kenney_foliage-sprites.zip"
HERO_B64 = ROOT / "assets" / "hero_walksheet.webp.b64"
TEMPLATE = ROOT / "game" / "index.template.html"
PHASER_JS = ROOT / "node_modules" / "phaser" / "dist" / "phaser.min.js"
PHASER_JS = ROOT / "node_modules" / "phaser" / "dist" / "phaser.min.js"
OUTPUT = ROOT / "app" / "src" / "main" / "assets" / "index.html"
PREVIEW = ROOT / "build" / "kenney-shaded-foliage-preview.png"

def crop_png(raw: bytes) -> tuple[bytes, Image.Image]:
    image = Image.open(io.BytesIO(raw)).convert("RGBA")
    alpha = image.getchannel("A")
    bbox = alpha.point(lambda a: 255 if a > 8 else 0).getbbox()
    if bbox:
        l, t, r, b = bbox
        pad = 4
        bbox = (max(0, l-pad), max(0, t-pad), min(image.width, r+pad), min(image.height, b+pad))
        image = image.crop(bbox)
    out = io.BytesIO()
    image.save(out, format="PNG", optimize=True, compress_level=9)
    return out.getvalue(), image

def make_preview(images: dict[int, Image.Image]) -> None:
    cell_w, cell_h, cols = 180, 154, 5
    rows = (len(images) + cols - 1) // cols
    canvas = Image.new("RGB", (cols*cell_w, rows*cell_h), (24, 43, 32))
    draw = ImageDraw.Draw(canvas)
    for i, (asset_id, image) in enumerate(sorted(images.items())):
        x, y = (i % cols)*cell_w, (i // cols)*cell_h
        thumb = image.copy()
        thumb.thumbnail((cell_w-16, cell_h-34), Image.Resampling.LANCZOS)
        canvas.paste(thumb, (x+(cell_w-thumb.width)//2, y+5+(cell_h-34-thumb.height)//2), thumb.getchannel("A"))
        draw.text((x+8, y+cell_h-22), f"Kenney shaded {asset_id:04d}", fill=(230, 235, 205))
    PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(PREVIEW, optimize=True)

def main() -> None:
    if not ARCHIVE.is_file() or not HERO_B64.is_file() or not TEMPLATE.is_file() or not PHASER_JS.is_file():
        raise SystemExit("Missing foliage archive, explorer sprite sheet, HTML template, or installed Phaser 3.80.1 runtime. Run npm install first.")
    embedded: dict[str, str] = {}
    previews: dict[int, Image.Image] = {}
    with zipfile.ZipFile(ARCHIVE) as zf:
        names = set(zf.namelist())
        for asset_id in range(52, 102):
            member = f"PNG/Shaded/sprite_{asset_id:04d}.png"
            if member not in names:
                raise SystemExit(f"Missing shaded Kenney foliage sprite: {member}")
            png, preview = crop_png(zf.read(member))
            previews[asset_id] = preview
            embedded[str(asset_id)] = "data:image/png;base64," + base64.b64encode(png).decode("ascii")
    hero = "".join(HERO_B64.read_text(encoding="ascii").split())
    hero_bytes = base64.b64decode(hero, validate=True)
    try:
        avatar = Image.open(io.BytesIO(hero_bytes))
        avatar.verify()
        avatar = Image.open(io.BytesIO(hero_bytes))
    except Exception as exc:
        raise SystemExit(f"Explorer sprite sheet is corrupt: {exc}")
    if hero_bytes[:4] != b"RIFF" or hero_bytes[8:12] != b"WEBP" or avatar.size != (128, 200):
        raise SystemExit(f"Explorer sprite sheet has unexpected format or dimensions: {avatar.format}, {avatar.size}")
    html = TEMPLATE.read_text(encoding="utf-8")
    phaser_runtime = PHASER_JS.read_text(encoding="utf-8")
    html = html.replace("__PHASER_RUNTIME__", phaser_runtime)
    html = html.replace("__FOLIAGE_DATA__", json.dumps(embedded, separators=(",", ":")))
    html = html.replace("__HERO_DATA__", hero)
    if "__PHASER_RUNTIME__" in html or "__FOLIAGE_DATA__" in html or "__HERO_DATA__" in html:
        raise SystemExit("Asset injection placeholders were not fully replaced.")
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(html, encoding="utf-8")
    make_preview(previews)
    print(f"Embedded {len(embedded)} original Kenney shaded PNGs ({sum(len(v) for v in embedded.values())} base64 chars).")
    print(f"Built single-file Phaser game: {OUTPUT.stat().st_size:,} bytes.")
    print(f"Built foliage preview: {PREVIEW}.")

if __name__ == "__main__":
    main()
