#!/usr/bin/env python3
"""dlm 0.0569 — live REPL baseline: real HTTPS web data + actual LLM dialogue.
Pre-registration: 00-prereg-0569.sh / docs/prereg-0569-live-baseline.sha256.
No truth labels are asserted; only provenance, parse/roundtrip, protocol and
kernel-state criteria are checked. Requires network and /research/models.json.
"""
import json, os, re, socket, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "out"
DEMO = ROOT / "docs/demo"

WEB_LINES = [
    ":webfetch Water",
    ":webask water",
    ":webfetch Ice",
    ":webask ice",
    ":provenance",
    ":status",
]

LLM_PROMPT = ("In one short English sentence, state that alice may read the report.")
LLM_TOKENS = ("Reply with exactly one line, all lowercase, no final period, "
              "using only these tokens: bob can read summary")
LLM_LINES = [
    ":observe a b",
    ":observe b c",
    ":round",
    ":warrant",
    ":query",
    ":yes",
    ":ask " + LLM_PROMPT,
    ":ask " + LLM_TOKENS,
    ":retract b c",
    ":stale",
    ":status",
]


def run_maru(script, lines, timeout=180):
    env = os.environ.copy()
    # resolve external Maru via maru_env.sh in a bash wrapper
    cmd = (f"source {ROOT}/tools/maru_env.sh && timeout {timeout} "
           f"\"$MARU\" $FILES {script}")
    p = subprocess.run(["bash", "-lc", cmd], input="\n".join(lines) + "\n",
                       capture_output=True, text=True, cwd=str(ROOT), env=env)
    return {"rc": p.returncode, "out": (p.stdout or "") + (p.stderr or "")}


def parse_tag(out, tag):
    m = re.search(r"@@" + re.escape(tag) + r" (.*?)@@", out, re.S)
    return m.group(1) if m else None


def parse_tuple(s):
    if not s:
        return None
    m = re.search(r"\((\d+) (\d+) (\d+) (\d+)\)", s)
    return tuple(int(m.group(i)) for i in range(1, 5)) if m else None


def start_proxy():
    p = subprocess.Popen(["python3", str(ROOT / "tools/llm_proxy.py")],
                         stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                         cwd=str(ROOT), text=True)
    time.sleep(1.0)
    return p


def main():
    OUT.mkdir(exist_ok=True)
    DEMO.mkdir(parents=True, exist_ok=True)
    web = run_maru("src/agent/live_web_repl_run.l", WEB_LINES, timeout=180)
    (OUT / "live_web_raw.txt").write_text(web["out"])
    (DEMO / "live_web_session.txt").write_text(web["out"])

    proxy = start_proxy()
    try:
        llm = run_maru("src/agent/live_llm_dialogue_run.l", LLM_LINES, timeout=240)
    finally:
        proxy.terminate()
        try:
            proxy.wait(timeout=3)
        except Exception:
            proxy.kill()
    (OUT / "live_llm_raw.txt").write_text(llm["out"])
    (DEMO / "live_llm_dialogue_session.txt").write_text(llm["out"])

    web_fetch = re.findall(r"@@CMD \(webfetch (\S+) \(https-open (.*?)\)\)@@", web["out"], re.S)
    web_answers = re.findall(r"@@CMD (?!\()(.*)@@", web["out"])
    prov_lines = re.findall(r"@@LIVE-WEB-PROV-LINES \((.*?)\)@@", web["out"], re.S)
    web_obs = parse_tag(web["out"], "LIVE-WEB-OBS")
    web_prov = parse_tag(web["out"], "LIVE-WEB-PROV")

    fetch_ok = True
    fetch_records = {}
    for title, body in web_fetch:
        bm = re.search(r"bytes (\d+)", body)
        sm = re.search(r"sents (\d+)", body)
        okm = re.search(r"ok (\d+)", body)
        am = re.search(r"atoms (\d+)", body)
        rec = {
            "bytes": int(bm.group(1)) if bm else 0,
            "sents": int(sm.group(1)) if sm else 0,
            "ok": int(okm.group(1)) if okm else 0,
            "atoms": int(am.group(1)) if am else 0,
        }
        fetch_records[title] = rec
        if not (body.startswith("host simple.wikipedia.org") and rec["bytes"] > 0
                and rec["sents"] > 0 and rec["atoms"] > 0):
            fetch_ok = False

    prov_text = prov_lines[-1] if prov_lines else ""
    open_prov = re.findall(r"open simple\.wikipedia\.org", prov_text)
    web_gate = {
        "W1_live_fetch_bytes_sents_atoms": fetch_ok and bool(web_fetch),
        "W2_two_open_provenance_and_obs": len(open_prov) >= 2 and int(web_obs or 0) > 0 and int(web_prov or 0) >= 2,
        "W3_nonempty_webask_answers": len(web_answers) >= 2 and all(a.strip() for a in web_answers[:2]),
        "W4_rc0": web["rc"] == 0,
    }

    llm_parse = parse_tag(llm["out"], "ROUND-PARSE")
    llm_verdict = parse_tag(llm["out"], "ROUND-VERDICT")
    ask_replies = re.findall(r"@@ASK-REPLY (.*?)@@", llm["out"])
    read_lines = re.findall(r"@@READ (\S+) \((ingested|abstain|reject|revised).*?\)@@", llm["out"])
    stale = parse_tag(llm["out"], "LIVE-LLM-STATUS")
    warrant_after = parse_tag(llm["out"], "LIVE-LLM-WARRANT")
    query_answer = re.search(r"@@CMD \(answer (yes|no) .*@@", llm["out"])
    proxy_log = proxy.stderr.read() if proxy.stderr else ""
    # stderr is already consumed? proxy may have emitted before termination; capture name from output if possible
    model = "unknown"
    mm = re.search(r"model=([^\s]+)", proxy_log)
    if mm:
        model = mm.group(1).strip("\'\"")

    llm_gate = {
        "L1_proxy_response_and_round_parse": bool(ask_replies) and llm_parse is not None
            and not (ask_replies and ask_replies[0].startswith("ERR:")),
        "L2_round_verdict_warrant_and_query": llm_verdict is not None and query_answer is not None
            and (("accept" in llm_verdict and int(warrant_after or 0) > 0)
                 or ("accept" not in llm_verdict)),
        "L3_ask_through_parser_and_stale_or_status": len(read_lines) >= 1 and stale is not None,
        "L4_rc0": llm["rc"] == 0,
    }
    res = {
        "web": {
            "fetches": fetch_records, "answers": web_answers,
            "obs": int(web_obs or 0), "prov": int(web_prov or 0),
            "provenance_lines": open_prov, "raw": "out/live_web_raw.txt",
            "gate": web_gate,
        },
        "llm": {
            "model": model, "round_parse": llm_parse, "round_verdict": llm_verdict,
            "warrant": int(warrant_after or 0), "ask_replies": ask_replies,
            "reads": [list(x) for x in read_lines], "status": stale,
            "raw": "out/live_llm_raw.txt", "gate": llm_gate,
        },
        "gate": {**web_gate, **llm_gate},
    }
    (OUT / "live_baseline.json").write_text(json.dumps(res, indent=2))
    print("LIVE-WEB fetch", json.dumps(fetch_records, sort_keys=True))
    print("LIVE-WEB answers", web_answers)
    print("LIVE-WEB obs", web_obs, "prov", web_prov)
    print("LIVE-WEB", "PASS" if all(web_gate.values()) else "FAIL", web_gate)
    print("LIVE-LLM model", model, "parse", llm_parse, "verdict", llm_verdict,
          "warrant", warrant_after, "asks", len(ask_replies), "reads", read_lines)
    print("LIVE-LLM", "PASS" if all(llm_gate.values()) else "FAIL", llm_gate)
    print("LIVE-BASELINE", "PASS" if all(res["gate"].values()) else "FAIL")
    if not all(res["gate"].values()):
        print("--- web out ---")
        print(web["out"][-2000:])
        print("--- llm out ---")
        print(llm["out"][-4000:])
        sys.exit(1)


if __name__ == "__main__":
    main()
