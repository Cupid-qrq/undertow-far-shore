"""Offline source checks. Only Python and the checked-out files are needed."""
from urllib.parse import unquote
import json
import re

from voices import ROOT, validate as check_voices

GAME = ROOT / "game"
IMPORTED = {".jpg", ".png", ".svg", ".glb", ".gltf", ".ogg", ".ttf"}
RESOURCE = re.compile(r"""["']res://([^"'\n]+?\.[a-z][\w]+)["']""")


def main():
    paths = {p.relative_to(GAME).as_posix(): p for p in GAME.rglob("*")
             if p.is_file() and ".godot" not in p.parts}
    errors = []
    imports = models = 0

    def require(target, owner):
        if target not in paths:
            errors.append(f"{owner} references missing file {target}")

    if len({key.casefold() for key in paths}) != len(paths):
        errors.append("Case-insensitive path collision")
    require("project.godot", "game")
    for name, path in paths.items():
        ext = path.suffix
        if ext in IMPORTED:
            require(name + ".import", name)
        elif ext in {".uid", ".import"}:
            source = name.removesuffix(ext)
            require(source, name)
            if ext == ".import":
                imports += 1
                if f'source_file="res://{source}"' not in path.read_text(encoding="utf8"):
                    errors.append(f"Wrong source_file in {name}")
        elif ext in {".gd", ".gdshader", ".tscn", ".tres", ".godot"}:
            # Array lookups and formatted map names are exercised in the engine.
            for target in RESOURCE.findall(path.read_text(encoding="utf8")):
                if "%" not in target and not target.startswith("../"):
                    require(target, name)
        if ext == ".gltf":
            models += 1
            model = json.loads(path.read_text(encoding="utf8"))
            for item in model.get("buffers", []) + model.get("images", []):
                uri = item.get("uri")
                if uri and not uri.startswith("data:"):
                    target = (path.parent / unquote(uri)).resolve()
                    require(target.relative_to(GAME).as_posix(), name)

    if errors:
        raise SystemExit("\n".join(errors))
    print(f"PASS {imports} imports, {models} glTF dependency sets, literal resource paths")
    check_voices()


if __name__ == "__main__":
    main()
