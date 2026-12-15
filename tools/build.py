"""Verify Godot, import, run QA, export, smoke-test the extracted ZIP and hash deliverables."""
from __future__ import annotations
import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'config/version="([^"]+)"', (ROOT / "project.godot").read_text(encoding="utf8"))[1]
ENGINE = "4.8"
ASSETS = {
    "Godot_v4.8-stable_win64.exe.zip": "a7e86c1dcbf8a1846f5f26c3d35a2bdd222459b5fc74c52f13f4422941e38001",
    "Godot_v4.8-stable_export_templates.tpz": "b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78",
}
PREFIX = "https://github.com/godotengine/godot-builds/releases/download/4.8-stable/"
NOTICES = ["LICENSE", "THIRD_PARTY_NOTICES.md", "docs/GODOT_NOTICES.txt",
           "docs/PLAY.md", "docs/RELEASE_NOTES.md"]
DIST = ROOT / "dist"
BUILD = ROOT / "build"


def digest(path: Path) -> str:
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def obtain(archive_folder: Path | None) -> Path:
    """Install only release tools into a self-contained directory within the build."""
    engine = BUILD / "godot"
    engine.mkdir(exist_ok=True)
    (engine / "_sc_").touch()
    for name, expected in ASSETS.items():
        path = (archive_folder or BUILD) / name
        if not path.exists() and archive_folder is None:
            print("Downloading", name, flush=True)
            with urllib.request.urlopen(PREFIX + name, timeout=180) as stream, path.open("wb") as dst:
                shutil.copyfileobj(stream, dst)
        if digest(path) != expected:
            raise ValueError(f"Wrong checksum for {name}. Check the official release.")
        with zipfile.ZipFile(path) as z:
            for member in z.namelist():
                base = Path(member).name
                if name.endswith(".zip") and base in ("Godot_v4.8-stable_win64.exe", "Godot_v4.8-stable_win64_console.exe"):
                    dst = engine / base
                elif name.endswith(".tpz") and (base == "version.txt" or re.fullmatch(r"windows_(debug|release)_x86_64(_console)?\.exe", base)):
                    dst = engine / "editor_data/export_templates/4.8.stable" / base
                else:
                    continue
                dst.parent.mkdir(exist_ok=True, parents=True)
                with z.open(member) as source, dst.open("wb") as output:
                    shutil.copyfileobj(source, output)
    return engine / "Godot_v4.8-stable_win64_console.exe"


def invoke(binary: Path, *args: str, expect: str = "") -> str:
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    print("Run", binary.name, *args, flush=True)
    env = os.environ.copy()
    profile = BUILD / "test-profile"
    profile.mkdir(exist_ok=True)
    env["APPDATA"] = env["LOCALAPPDATA"] = str(profile)
    result = subprocess.run([binary, *args], cwd=binary.parent, capture_output=True, env=env,
                            startupinfo=startup, timeout=300)
    text = (result.stdout + result.stderr).decode("utf8", "replace")
    print(text[-1200:].encode("ascii", "replace").decode())
    if result.returncode or "ERROR:" in text or expect not in text:
        raise RuntimeError(f"{binary.name} failed or did not report {expect!r}.\n{text[-3200:]}")
    return text


def pack(exe: Path) -> tuple[Path, Path]:
    data = exe.read_bytes()
    pe = struct.unpack_from("<I", data, 60)[0]
    if data[:2] != b"MZ" or data[pe:pe+6] != b"PE\0\0\x64\x86" or data[-4:] != b"GDPC":
        raise ValueError("Expected Windows x64 PE with an embedded Godot pack")
    win = DIST / f"FROSTFANG-Windows-x64-v{VERSION}.zip"
    source = DIST / f"FROSTFANG-Source-v{VERSION}.zip"
    with zipfile.ZipFile(win, "w", zipfile.ZIP_DEFLATED, compresslevel=7) as z:
        z.write(exe, exe.name)
        for item in NOTICES:
            z.write(ROOT / item, Path(item).name)
    ignore = {".git", ".godot", ".import", "build", "dist", "__pycache__", ".env", "export_credentials.cfg"}
    allowed = {"assets", "docs", "scripts", "scenes", "tests", "tools", "media", ".github"}
    with zipfile.ZipFile(source, "w", zipfile.ZIP_DEFLATED, compresslevel=7) as z:
        for path in sorted(ROOT.rglob("*")):
            rel = path.relative_to(ROOT)
            if not path.is_file() or path.is_symlink() or ignore.intersection(rel.parts):
                continue
            if len(rel.parts)>1 and rel.parts[0] not in allowed:
                continue
            if len(rel.parts)==1 and path.name not in {"project.godot","export_presets.cfg","README.md","CHANGELOG.md","CONTRIBUTING.md","SECURITY.md","PROGRESS.md","THIRD_PARTY_NOTICES.md"} and path.name not in {"LICENSE",".gitignore",".gitattributes"}:
                continue
            if path.suffix.lower() in {".zip",".exe",".key",".pem",".pfx",".log",".tmp",".pck",".tpz",".mp4"}:
                continue
            z.write(path, Path("frostfang") / rel)
    for path in [win, source]:
        with zipfile.ZipFile(path) as z:
            if z.testzip() is not None:
                raise ValueError("Archive CRC failure")
    return win, source


def main() -> None:
    cli = argparse.ArgumentParser()
    group = cli.add_mutually_exclusive_group()
    group.add_argument("--editor", type=Path, help="Godot 4.8 stable console binary with matching export templates")
    group.add_argument("--archives", type=Path, help="Offline folder holding the two pinned official downloads")
    cli.add_argument("--verify-only", action="store_true")
    cli.add_argument("--package-only", action="store_true", help="Repackage an existing export after documentation edits")
    args = cli.parse_args()
    if os.name != "nt":
        raise SystemExit("This build driver targets Windows x64.")
    if os.environ.get("GITHUB_REF_TYPE")=="tag" and os.environ["GITHUB_REF_NAME"]!="v"+VERSION:
        raise ValueError("Tag must match config/version")
    for folder in (BUILD, DIST):
        folder.mkdir(exist_ok=True)
        (folder / ".gdignore").touch()
    exe = BUILD / "FROSTFANG.exe"
    if not args.package_only:
        g = args.editor.resolve() if args.editor else obtain(args.archives)
        invoke(g,"--version",expect=ENGINE+".stable")
        flags = ["--headless","--path",str(ROOT)]
        invoke(g,*flags,"--import")
        invoke(g,*flags,"--","--qa",expect="checks / 0 failures")
        if args.verify_only:
            return
        invoke(g,*flags,"--export-release","Windows Desktop",str(exe))
    win, source = pack(exe)
    with tempfile.TemporaryDirectory() as temp, zipfile.ZipFile(win) as z:
        z.extractall(temp)
        invoke(Path(temp)/exe.name,"--headless","--","--smoke-test",expect="SMOKE PASS")
    (DIST/"SHA256SUMS.txt").write_text("".join(f"{digest(f)}  {f.name}\n" for f in [win, source, exe]),encoding="ascii",newline="\n")
    print((DIST/"SHA256SUMS.txt").read_text())


if __name__ == "__main__":
    main()
