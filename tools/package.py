"""Build one clean, reproducible, installable AddOns archive."""
from pathlib import Path
import hashlib
import re
import zipfile

root = Path(__file__).resolve().parents[1]
addon = root / "GearLens"
toc = addon / "GearLens.toc"
manifest = toc.read_text(encoding="utf-8")
version = re.search(r"^## Version: ([a-z0-9.\-]+)$", manifest, re.M).group(1)
files = [toc] + [addon / name for name in manifest.splitlines() if name.endswith(".lua")]
files.extend(sorted((addon / "Art").glob("*.tga")))
dest = root / "dist" / f"GearLens-{version}.zip"
dest.parent.mkdir(exist_ok=True)
with zipfile.ZipFile(dest, "w") as out:
    for path in files:
        entry = zipfile.ZipInfo(path.relative_to(root).as_posix())
        entry.external_attr = 0o100644 << 16
        entry.compress_type = zipfile.ZIP_DEFLATED
        out.writestr(entry, path.read_bytes())
with zipfile.ZipFile(dest) as archive:
    assert archive.testzip() is None
    for path in files:
        assert archive.read(path.relative_to(root).as_posix()) == path.read_bytes()
print(hashlib.sha256(dest.read_bytes()).hexdigest(), dest.name)
