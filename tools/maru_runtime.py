"""External Maru runtime/channel resolution for dlm scripts."""
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MARU_ROOT = Path(os.environ.get("MARU_ROOT", "/research/maru_v0.0006")).resolve()
MARU_BIN = Path(os.environ.get("MARU_RUNTIME", str(MARU_ROOT / "runtime/maru-socket")))


def maru_channel_files(maru_root=MARU_ROOT):
    files = []
    for p in (Path(maru_root) / "channel.lst").read_text().splitlines():
        p = p.strip()
        if p:
            files.append(str(Path(maru_root) / p))
    return files


def channel_files(root=ROOT, maru_root=MARU_ROOT):
    files = maru_channel_files(maru_root)
    for p in (Path(root) / "channel.lst").read_text().splitlines():
        p = p.strip()
        if p:
            files.append(str(Path(root) / p))
    return files


def require_runtime():
    if not Path(MARU_BIN).is_file() or not os.access(MARU_BIN, os.X_OK):
        raise SystemExit(f"missing external Maru runtime: {MARU_BIN} (MARU_ROOT={MARU_ROOT})")
    return str(MARU_BIN)
