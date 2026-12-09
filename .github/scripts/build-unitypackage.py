"""Build the Release asset with the same GUIDs as the Git UPM package."""

import argparse
import gzip
import hashlib
import io
from pathlib import Path, PurePosixPath
import re
import tarfile


ROOT = Path(__file__).resolve().parents[2]
IMPORT_ROOT = PurePosixPath("Assets/LordGame/VFX")
GUID = re.compile(r"(?m)^guid: ([0-9a-f]{32})\r?$")
ASSET_TREES = ("Shaders", "Scripts")
LICENSE_FILES = ("LICENSE", "Third Party Notices.md")


def collect_assets():
    sources = []
    for name in ASSET_TREES:
        folder = ROOT / name
        if not folder.is_dir():
            raise ValueError(f"Missing asset folder: {name}")
        sources.append(folder)
        for path in sorted(folder.rglob("*")):
            if path.suffix != ".meta":
                sources.append(path)
            elif not path.with_suffix("").exists():
                raise ValueError(f"Orphaned Unity metadata: {path.relative_to(ROOT)}")
    sources.extend(ROOT / name for name in LICENSE_FILES)

    entries = {}
    for source in sources:
        relative = source.relative_to(ROOT).as_posix()
        meta = source.with_name(source.name + ".meta").read_bytes()
        match = GUID.search(meta.decode("utf-8-sig"))
        if not match:
            raise ValueError(f"Missing GUID: {relative}.meta")
        guid = match.group(1)
        if guid in entries:
            raise ValueError(f"Duplicate GUID {guid}: {relative} and {entries[guid]['pathname'].decode()}")
        entry = {"asset.meta": meta, "pathname": (IMPORT_ROOT / relative).as_posix().encode()}
        if not source.is_dir():
            entry["asset"] = source.read_bytes()
        entries[guid] = entry
    return entries


def build(output):
    entries = collect_assets()
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("wb") as stream, gzip.GzipFile(filename="", mode="wb", fileobj=stream, mtime=0) as compressed:
        with tarfile.open(fileobj=compressed, mode="w", format=tarfile.USTAR_FORMAT) as archive:
            for guid, entry in sorted(entries.items()):
                for suffix, data in sorted(entry.items()):
                    member = tarfile.TarInfo(f"{guid}/{suffix}")
                    member.size = len(data)
                    # Unity's import cache uses file sizes and timestamps.
                    digest = hashlib.sha256(data).digest()
                    member.mtime = 1577836800 + int.from_bytes(digest[:4], "little") % 315360000
                    archive.addfile(member, io.BytesIO(data))
    print(f"Packed {len(entries)} Unity assets and folders into {output}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Path to the .unitypackage file")
    args = parser.parse_args()
    if args.output.suffix != ".unitypackage":
        parser.error("output must end in .unitypackage")
    build(args.output)
