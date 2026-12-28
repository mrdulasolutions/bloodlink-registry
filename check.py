"""Check a catalog snapshot without modifying it."""
import hashlib
import tempfile
from pathlib import Path
from shutil import copyfile

import registry

root = Path(__file__).resolve().parent / "catalog"
with tempfile.TemporaryDirectory() as tmp:
    stage = Path(tmp)
    for item in root.iterdir():
        if item.is_symlink() or not item.is_file() or item.suffix != ".json":
            raise ValueError(f"Unexpected catalog entry {item.name}")
        if item.name != "index.json":
            copyfile(item, stage / item.name)
    registry.build_index(stage)
    expected = (stage / "index.json").read_bytes()
    digest = hashlib.sha256(expected).hexdigest()
    records = registry.search(root, digest)
    print(f"Verified {len(records)} manifest(s). Index SHA-256 {digest}")
