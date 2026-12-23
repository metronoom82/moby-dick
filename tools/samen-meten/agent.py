#!/usr/bin/env python3
"""De kant van de agent. Voorbeelden:
    agent.py lijst                       wat staat er, en wat wacht op wie
    agent.py zet queequeg 610,480 690,614 --reden "..."
    agent.py akkoord queequeg --reden "..."
    agent.py later walvis-raakvlak --reden "..."
    agent.py beslis boot "Vraag?" "Ja" "Nee"
    agent.py verwerkt vraag-1 "Zo opgelost"
"""
import argparse
import json
import urllib.error
import urllib.request
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent.parent


class Agent:
    def __init__(self, url="http://127.0.0.1:8130", n=1, sleutel=REPO / ".cache/samen-meten/sleutel"):
        self.url, self.n, self.sleutel = url, n, Path(sleutel).read_text().strip()

    def lees(self):
        with urllib.request.urlopen(f"{self.url}/api/beeld?n={self.n}", timeout=10) as r:
            return json.load(r)

    def doe(self, *acties):
        doc = self.lees()
        revs = {i["id"]: doc["rev"] for i in doc["items"]}
        for a in acties:
            if a["wat"] == "zet":
                a.setdefault("rev", revs.get(a["id"], 0))
        rq = urllib.request.Request(f"{self.url}/api/doe", json.dumps({"n": self.n, "acties": list(acties)}).encode(),
                                    {"Content-Type": "application/json", "X-Agent-Sleutel": self.sleutel})
        try:
            with urllib.request.urlopen(rq, timeout=10) as r:
                return json.load(r)
        except urllib.error.HTTPError as f:
            raise SystemExit("Geweigerd: " + json.load(f).get("fout", str(f)))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("wat", choices=["lijst", "zet", "akkoord", "later", "open", "beslis", "verwerkt", "weg", "plaatje", "extra"])
    p.add_argument("id", nargs="?")
    p.add_argument("rest", nargs="*")
    p.add_argument("--reden", default="")
    p.add_argument("--n", type=int, default=1)
    p.add_argument("--url", default="http://127.0.0.1:8130")
    a = p.parse_args()
    ag = Agent(a.url, a.n)
    if a.wat == "lijst":
        d = ag.lees()
        for i in d["items"]:
            print(f"{i['id']:20} {i['herkomst']:9} {i['status']:8} {i['status_door'] or '-':6} {i['punten']}")
            for k in ("opmerking", "beslis", "besloten", "strijd"):
                if i.get(k):
                    print("   ", k, json.dumps(i[k], ensure_ascii=False))
            if i["laag"] == "Vragen":
                print("    vraag", i["reden"], "->", i.get("antwoord_agent", "nog open"))
        for c in d["controles"]:
            if not c["ok"]:
                print("KLOPT NIET:", c["tekst"])
    elif a.wat == "zet":
        ag.doe({"wat": "zet", "id": a.id, "punten": [[float(v) for v in r.split(",")] for r in a.rest], "reden": a.reden})
    elif a.wat == "plaatje":
        ag.doe({"wat": "plaatje", "id": a.id, "beeld": a.rest[0], "reden": a.reden})
    elif a.wat == "extra":
        ag.doe({"wat": "extra", "id": a.id, "extra": json.loads(a.rest[0])})
    elif a.wat == "beslis":
        ag.doe({"wat": "beslis", "id": a.id, "tekst": a.rest[0], "opties": a.rest[1:]})
    elif a.wat == "verwerkt":
        ag.doe({"wat": "verwerkt", "id": a.id, "tekst": a.rest[0]})
    elif a.wat == "weg":
        ag.doe({"wat": "weg", "id": a.id})
    else:
        ag.doe({"wat": "status", "id": a.id, "status": a.wat, "reden": a.reden})
