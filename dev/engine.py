"""Install the official Godot editor and just the Windows x64 release template."""
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path
import io
import time
import zipfile

import requests

TOOLS = Path(__file__).resolve().parents[1] / ".tools"
BASE = "https://github.com/godotengine/godot-builds/releases/download/4.5.1-stable/Godot_v4.5.1-stable_"
EDITOR = "win64.exe.zip"
TEMPLATES = "export_templates.tpz"
DIGESTS = {
    "Godot_v4.5.1-stable_win64.exe": "a829242096d640007de9fa93ea923d0f666d13d6a3b472a0231c820be6dc7627",
    "Godot_v4.5.1-stable_win64_console.exe": "f0336c8b2ae039d39767a64c416f01b1b49d95d8dde87724012874dd4be1c1a8",
    "windows_release_x86_64.exe": "78ccc576e8f8bffd7ef6ad6f36ebd72a41e609a1052225a55b3407c96ea84065",
}


def checked(name, content):
    if sha256(content).hexdigest() != DIGESTS[Path(name).name]:
        raise RuntimeError(f"Unexpected Godot binary for {name}")
    return content


class RemoteArchive(io.RawIOBase):
    """Seekable ZIP with cached HTTP ranges. No full multi-platform template download."""

    def __init__(self, name, size):
        self.url = BASE + name
        self.length = size
        self.position = 0
        self.cache = TOOLS / "parts" / name
        self.cache.mkdir(exist_ok=True, parents=True)
        self.tail = self.fetch((size - 131072, size))

    def fetch(self, span):
        start, end = span
        key = self.cache / f"{start}-{end}"
        if key.exists() and key.stat().st_size == end - start:
            return key.read_bytes()
        header = {"Range": f"bytes={start}-{end-1}", "Accept-Encoding": "identity"}
        for attempt in range(5):
            try:
                with requests.get(self.url, headers=header, stream=True, timeout=(12, 32)) as response:
                    expected = f"bytes {start}-{end-1}/{self.length}"
                    if response.status_code != 206 or response.headers.get("Content-Range") != expected:
                        raise ValueError(f"Missing or mismatched partial content for {key.name}")
                    data = response.content
                    if len(data) != end - start:
                        raise ValueError(f"Incomplete part {key.name}")
                    key.write_bytes(data)
                    return data
            except (requests.RequestException, ValueError) as error:
                if attempt == 4:
                    raise
                print(f"Retry {key.name}: {type(error).__name__}", flush=True)
                time.sleep(1 + attempt)

    def tell(self):
        return self.position

    def seekable(self):
        return True

    def seek(self, offset, whence=0):
        self.position = [0, self.position, self.length][whence] + offset
        return self.position

    def read(self, size=-1):
        start = self.position
        end = min(start + size, self.length) if size >= 0 else self.length
        self.position = end
        if end <= start:
            return b""
        tail_start = self.length - len(self.tail)
        if start >= tail_start:
            return self.tail[start - tail_start:end - tail_start]
        step = 1024 ** 2
        pieces = [(i, min(i + step, end)) for i in range(start, end, step)]
        if len(pieces) == 1:
            return self.fetch(pieces[0])
        print(f"Fetching {len(pieces)} blocks from {self.cache.name}", flush=True)
        with ThreadPoolExecutor(max_workers=6) as pool:
            return b"".join(pool.map(self.fetch, pieces))


def install(name, size, files):
    missing = []
    for src, dst in files.items():
        if dst.exists():
            checked(src, dst.read_bytes())
        else:
            missing.append(src)
    if not missing:
        return
    with zipfile.ZipFile(RemoteArchive(name, size)) as archive:
        for filename in missing:
            payload = checked(filename, archive.read(filename))
            target = files[filename]
            target.parent.mkdir(exist_ok=True, parents=True)
            target.write_bytes(payload)
            print("Installed", target.name, flush=True)


if __name__ == "__main__":
    install(EDITOR, 76685794, {n: TOOLS / "engine" / n for n in DIGESTS if n.startswith("Godot_")})
    target = "templates/windows_release_x86_64.exe"
    install(TEMPLATES, 1355592535, {target: TOOLS / target})
