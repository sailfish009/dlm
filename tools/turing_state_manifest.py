#!/usr/bin/env python3
"""Turing input-state manifest and prompt-coverage oracle (dlm_v0.0808).

No model libraries; stdlib only. Hashes and counts are recomputed from
actual files; DLM command outputs are cross-checked against those parses.
"""
from __future__ import annotations
import csv, hashlib, json, re, sys
from pathlib import Path

MANIFEST_VERSION = "turing-state-0808-v1"
DLM_VERSION = "dlm_v0.0818"

def sha256_bytes(b: bytes) -> str:
    return hashlib.sha256(b).hexdigest()

def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

def file_record(path: Path, base: Path | None = None) -> dict:
    st = path.stat()
    rel = str(path.relative_to(base)) if base is not None else str(path)
    return {"path": rel, "bytes": st.st_size, "sha256": sha256_file(path)}

def normalize_prompt(s: str) -> str:
    return " ".join(re.findall(r"[a-z0-9]+", s.lower()))

def parse_web_file(path: Path) -> dict:
    raw = path.read_text(encoding="utf-8", errors="replace")
    turns = []
    for ln in raw.splitlines():
        if "background color" in ln and "'''" in ln:
            try:
                p1 = ln.index("'''"); p2 = ln.index("'''", p1 + 3)
                sp = ln[p1 + 3:p2].strip()
                b = ln.index("background color")
                bar1 = ln.index("|", b); bar2 = ln.index("|", bar1 + 1)
                en = ln.index("}}", bar2 + 1)
                tx = ln[bar2 + 1:en].strip()
            except ValueError:
                continue
            if sp and tx:
                turns.append((sp, tx))
    pairs = []
    for j in range(len(turns) - 1):
        if turns[j][0] != turns[j + 1][0]:
            prompt, response = turns[j][1], turns[j + 1][1]
            pairs.append({"j": j, "prompt": prompt, "response": response,
                          "is_question": "?" in prompt})
    qa = sum(1 for p in pairs if p["is_question"])
    records = len(pairs) + qa
    return {"turns": len(turns), "pairs": len(pairs), "qa": qa,
            "records": records, "prompts": [p["prompt"] for p in pairs],
            "qa_prompts": [p["prompt"] for p in pairs if p["is_question"]]}

def web_inventory(cache_dir: Path) -> dict:
    pages = []
    for p in sorted(cache_dir.glob("dialogue_*.txt"),
                    key=lambda x: int(re.search(r"dialogue_(\d+)", x.name).group(1))):
        num = int(re.search(r"dialogue_(\d+)", p.name).group(1))
        d = parse_web_file(p)
        pages.append({"page": num, **{k: d[k] for k in ("turns", "pairs", "qa", "records")},
                      **file_record(p, cache_dir.parent.parent.parent)})
    seed = cache_dir / "seed.txt"
    seed_rec = None
    if seed.exists():
        seed_rec = {**file_record(seed, cache_dir.parent.parent.parent), "kind": "taxi_seed_metadata", "loaded": False}
    totals = {k: sum(pg[k] for pg in pages) for k in ("turns", "pairs", "qa", "records")}
    return {"available_pages": [pg["page"] for pg in pages], "page_count": len(pages),
            "totals": totals, "pages": pages, "seed": seed_rec}

def parse_axioms(path: Path) -> dict:
    rows = list(csv.DictReader(open(path, encoding="utf-8"), delimiter="\t"))
    facts = sum(1 for r in rows if r.get("kind") == "fact")
    rules = sum(1 for r in rows if r.get("kind") == "rule")
    return {"rows": len(rows), "facts": facts, "rules": rules,
            "columns": list(rows[0].keys()) if rows else []}

def parse_numwords(path: Path) -> int:
    return sum(1 for ln in path.read_text(encoding="utf-8").splitlines() if ln.strip())

def _parse_cmd_payload(payload: str | None) -> str:
    return payload if payload is not None else ""

def _int_pipe(payload: str, idx: int = 0, default: int = 0) -> int:
    parts = payload.split("|")
    try:
        return int(parts[idx])
    except Exception:
        return default

def build_manifest(root: Path, runtime_root: Path,
                   init_records: list[dict] | None = None,
                   status_records: list[dict] | None = None,
                   profile: str = "core",
                   channel_list: str = "channel.lst",
                   transport: str = ":talk") -> dict:
    root = Path(root).resolve(); runtime_root = Path(runtime_root).resolve()
    init_records = init_records or [] ; status_records = status_records or []
    init_by_cmd = {r.get("command", ""): r for r in init_records}
    def payload_of(prefix: str) -> str:
        for c, r in init_by_cmd.items():
            if c.startswith(prefix):
                return _parse_cmd_payload(r.get("payload"))
        return ""
    # ---- runtime / channel ----
    binary = runtime_root / "runtime" / "maru-socket"
    runtime_channel = [runtime_root / ln.strip() for ln in (runtime_root / "channel.lst").read_text().splitlines() if ln.strip()]
    channel_lst_path = root / channel_list
    channel = [root / ln.strip() for ln in channel_lst_path.read_text().splitlines() if ln.strip()]
    ch_entries = []
    for p in channel:
        rec = file_record(p, root); rec["lines"] = p.read_text().count("\n") + 1
        ch_entries.append(rec)
    rt_entries = [file_record(p, runtime_root) for p in runtime_channel]
    channel_join_sha = sha256_bytes("\n".join(f"{e['path']}:{e['sha256']}" for e in ch_entries).encode())
    runtime_join_sha = sha256_bytes("\n".join(f"{e['path']}:{e['sha256']}" for e in rt_entries).encode())
    # ---- all data files (hash inventory) ----
    data_files = []
    for p in sorted((root / "data").rglob("*")):
        if p.is_file() and p.name != "__pycache__":
            data_files.append(file_record(p, root))
    # ---- web cache / axioms / numwords independent parse ----
    cache_dir = root / "data" / "conv_web" / "cache"
    web = web_inventory(cache_dir)
    axioms = parse_axioms(root / "data" / "verified_axioms.tsv")
    numwords = parse_numwords(root / "data" / "maru_number_words.tsv")
    # ---- commands: loaded subset ----
    load_pages = []
    for c, r in init_by_cmd.items():
        if c.startswith(":webload"):
            arg = c.split()[-1] if c.split() else "0"
            try: load_pages = list(range(1, int(arg) + 1))
            except ValueError: load_pages = []
    page_map = {pg["page"]: pg for pg in web["pages"]}
    loaded_pages = [pg for pg in web["pages"] if pg["page"] in load_pages]
    loaded_totals = {k: sum(pg[k] for pg in loaded_pages) for k in ("turns", "pairs", "qa", "records")}
    unloaded_pages = [pg["page"] for pg in web["pages"] if pg["page"] not in load_pages]
    unloaded_records = sum(page_map[n]["records"] for n in unloaded_pages if n in page_map)
    seed = web["seed"]
    # cross-check DLM init/status outputs against independent parses
    checks = {}
    if init_records:
        # arithload payload shape: "<path>|<rows>|<facts>"
        checks["arithload_rows"] = (_int_pipe(payload_of(":arithload"), 1) == axioms["rows"])
        checks["arithload_facts"] = (_int_pipe(payload_of(":arithload"), 2) == axioms["facts"])
        checks["numwords"] = (_int_pipe(payload_of(":numwords"), 0) == numwords)
        checks["webload_pages"] = (_int_pipe(payload_of(":webload"), 0) == len(loaded_pages))
        checks["webload_records"] = (_int_pipe(payload_of(":webload"), 1) == loaded_totals["records"])
    if status_records:
        st = {r.get("command", ""): _parse_cmd_payload(r.get("payload")) for r in status_records}
        if ":webstatus" in st:
            wp = st[":webstatus"].split("|")
            checks["webstatus_pages"] = len(wp) > 0 and int(wp[0]) == len(loaded_pages)
            checks["webstatus_turns"] = len(wp) > 1 and int(wp[1]) == loaded_totals["turns"]
            checks["webstatus_pairs"] = len(wp) > 2 and int(wp[2]) == loaded_totals["pairs"]
            checks["webstatus_qa"] = len(wp) > 3 and int(wp[3]) == loaded_totals["qa"]
            checks["webstatus_records"] = len(wp) > 4 and int(wp[4]) == loaded_totals["records"]
        if ":chunkstatus" in st:
            cp = st[":chunkstatus"].split("|")
            checks["chunkstatus_loaded_zero"] = len(cp) > 0 and int(cp[0]) == 0
        if ":agentstate" in st:
            checks["agentstate_prior_turn_zero"] = "turn=0" in st[":agentstate"]
    if init_records and checks and not all(checks.values()):
        bad = [k for k, v in checks.items() if not v]
        raise ValueError("manifest state cross-check failed: " + ",".join(bad))
    loaded_state = {
        "init_commands": [r.get("command") for r in init_records],
        "command_outputs": [{"command": r.get("command"), "tag": r.get("tag"),
                             "payload": r.get("payload")} for r in init_records + status_records],
        "axioms_rows": axioms["rows"], "axioms_facts": axioms["facts"], "axioms_rules": axioms["rules"],
        "numwords": numwords,
        "loaded_web_pages": [pg["page"] for pg in loaded_pages],
        "loaded_web": {"turns": loaded_totals["turns"], "pairs": loaded_totals["pairs"],
                       "qa": loaded_totals["qa"], "records": loaded_totals["records"],
                       "valid_records": _int_pipe({r.get("command"): r.get("payload") for r in status_records}.get(":webstatus", ""), 5, loaded_totals["records"])},
        "unloaded_web_pages": unloaded_pages, "unloaded_web_records": unloaded_records,
        "seed_present": seed is not None, "seed_loaded": False,
        "learned_chunks": 0, "atoms_theory_loaded": False, "prior_agent_turns": 0,
        "web_corpus_domain": "Taxi Language 10-dialogue cache (English wikibook excerpts)",
    }
    manifest = {
        "manifest_version": MANIFEST_VERSION,
        "dlm_version": DLM_VERSION,
        "runtime": {"root": str(runtime_root), "binary": file_record(binary, runtime_root),
                    "channel_lst": file_record(runtime_root / "channel.lst", runtime_root),
                    "channel_files": rt_entries, "channel_join_sha256": runtime_join_sha},
        "profile": {"name": profile, "channel_list": channel_list,
                    "dialogue_transport": transport, "file_count": len(ch_entries),
                    "channel_list_file": file_record(channel_lst_path, root)},
        "channel": {"root": str(root), "channel_lst": file_record(channel_lst_path, root),
                    "channel_list": channel_list,
                    "files": ch_entries, "channel_join_sha256": channel_join_sha},
        "data": {"files": data_files,
                 "axioms": {"path": "data/verified_axioms.tsv", **file_record(root / "data/verified_axioms.tsv", root), **axioms},
                 "numwords": {"path": "data/maru_number_words.tsv", **file_record(root / "data/maru_number_words.tsv", root), "lines": numwords},
                 "web_cache": {"directory": "data/conv_web/cache", "available": web}},
        "loaded_state": loaded_state,
        "cross_checks": checks,
    }
    manifest["manifest_sha256"] = manifest_digest(manifest)
    return manifest

def manifest_digest(manifest: dict) -> str:
    obj = dict(manifest)
    obj.pop("manifest_sha256", None)
    canon = json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()
    return sha256_bytes(canon)

def verify_manifest(manifest: dict, root: Path, runtime_root: Path,
                    expect_digest: str | None = None) -> list[str]:
    root = Path(root).resolve(); runtime_root = Path(runtime_root).resolve()
    errors = []
    if expect_digest is not None and manifest.get("manifest_sha256") != expect_digest:
        errors.append("digest_argument_mismatch")
    if manifest.get("manifest_sha256") != manifest_digest(manifest):
        errors.append("manifest_digest_mismatch")
    # runtime + channel file hashes
    rt = manifest.get("runtime", {})
    raw_bin = rt.get("binary", {}).get("path")
    if not raw_bin:
        errors.append("runtime_binary_missing")
    else:
        p = runtime_root / raw_bin
        if not p.exists(): errors.append("runtime_binary_file_missing")
        elif sha256_file(p) != rt["binary"].get("sha256"): errors.append("runtime_binary_sha_mismatch")
        if p.exists() and p.stat().st_size != rt["binary"].get("bytes"): errors.append("runtime_binary_bytes_mismatch")
    chan = manifest.get("channel", {})
    cl_rel = chan.get("channel_list", manifest.get("profile", {}).get("channel_list", "channel.lst"))
    cl_path = root / cl_rel
    if not cl_path.exists():
        errors.append("channel_list_missing")
    else:
        if manifest.get("profile", {}).get("channel_list") != cl_rel:
            errors.append("profile_channel_list_mismatch")
        if chan.get("channel_lst", {}).get("sha256") != sha256_file(cl_path):
            errors.append("channel_list_sha_mismatch")
        list_paths = [ln.strip() for ln in cl_path.read_text().splitlines() if ln.strip()]
        man_paths = [e.get("path") for e in chan.get("files", [])]
        if list_paths != man_paths:
            errors.append("channel_list_files_mismatch")
        if manifest.get("profile", {}).get("file_count") not in (None, len(list_paths)):
            errors.append("profile_file_count_mismatch")
        if not manifest.get("profile", {}).get("dialogue_transport"):
            errors.append("profile_transport_missing")
    for entry in chan.get("files", []):
        p = root / entry["path"]
        if not p.exists() or sha256_file(p) != entry.get("sha256"):
            errors.append("channel_file_mismatch:" + entry.get("path", "?"))
    for entry in rt.get("channel_files", []):
        p = runtime_root / entry["path"]
        if not p.exists() or sha256_file(p) != entry.get("sha256"):
            errors.append("runtime_channel_mismatch:" + entry.get("path", "?"))
    for entry in manifest.get("data", {}).get("files", []):
        p = root / entry["path"]
        if not p.exists() or sha256_file(p) != entry.get("sha256"):
            errors.append("data_file_mismatch:" + entry.get("path", "?"))
    # independent counts
    web = web_inventory(root / "data" / "conv_web" / "cache")
    avail = manifest.get("data", {}).get("web_cache", {}).get("available", {})
    if avail.get("page_count") != web["page_count"]: errors.append("available_page_count_mismatch")
    if avail.get("totals") != web["totals"]: errors.append("available_totals_mismatch")
    lw = manifest.get("loaded_state", {}).get("loaded_web", {})
    if lw.get("records", -1) > web["totals"]["records"]: errors.append("loaded_records_exceed_available")
    return errors

def load_prompts(root: Path) -> tuple[dict[int, set[str]], set[str]]:
    web = web_inventory(Path(root) / "data" / "conv_web" / "cache")
    by_page = {}
    for pg in web["pages"]:
        d = parse_web_file(Path(root) / pg["path"])
        by_page[pg["page"]] = {normalize_prompt(x) for x in d["prompts"]}
        by_page[pg["page"]] |= {normalize_prompt(x) for x in d["qa_prompts"]}
    allp = set().union(*by_page.values()) if by_page else set()
    return by_page, allp

def coverage_for_prompt(prompt: str, root: Path, loaded_pages: list[int],
                        available_pages: list[int]) -> dict:
    by_page, allp = load_prompts(root)
    n = normalize_prompt(prompt)
    loaded = set().union(*(by_page.get(p, set()) for p in loaded_pages)) if loaded_pages else set()
    avail = set().union(*(by_page.get(p, set()) for p in available_pages)) if available_pages else set()
    return {"normalized": n, "loaded_exact": n in loaded, "available_exact": n in avail,
            "loaded_matches": sum(1 for p in loaded_pages if n in by_page.get(p, set())),
            "available_matches": sum(1 for p in available_pages if n in by_page.get(p, set()))}

def main():
    import argparse
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=str(Path(__file__).resolve().parents[1]))
    ap.add_argument("--runtime-root", default="/research/maru_v0.0034")
    ap.add_argument("--out", default="")
    ap.add_argument("--verify", default="")
    a = ap.parse_args()
    root = Path(a.root).resolve()
    if a.verify:
        m = json.loads(Path(a.verify).read_text())
        errs = verify_manifest(m, root, Path(a.runtime_root))
        print("MANIFEST-VERIFY", "PASS" if not errs else "FAIL", a.verify, errs)
        sys.exit(0 if not errs else 1)
    m = build_manifest(root, Path(a.runtime_root))
    if a.out:
        Path(a.out).write_text(json.dumps(m, indent=2, sort_keys=True, ensure_ascii=False))
    print("MANIFEST", m["manifest_sha256"], "pages", m["loaded_state"]["loaded_web_pages"],
          "records", m["loaded_state"]["loaded_web"]["records"])
if __name__ == "__main__":
    main()
