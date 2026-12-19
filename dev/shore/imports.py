"""Give the Godot importer consistent mip/VRAM hints before the first cook."""
from pathlib import Path
root=Path(__file__).resolve().parents[2]/"game"
for asset in (root/"shore").rglob("*"):
    ext=asset.suffix.lower()
    sidecar=Path(str(asset)+".import")
    if not asset.is_file() or sidecar.exists() or ext not in [".jpg",".png"]:continue
    spatial=ext==".jpg" or "diegetic" in asset.parts
    path="res://"+asset.relative_to(root).as_posix()
    nrm=asset.stem.endswith("_n") or "_nor_gl" in asset.stem
    sidecar.write_text(f"""[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="{path}"

[params]

compress/mode={2 if spatial else 0}
compress/normal_map={1 if nrm else 0}
mipmaps/generate=true
detect_3d/compress_to=0
""",encoding="utf8")
