"""Embed a locally assembled panel in the offline research dashboard."""

from pathlib import Path
import json
import re
from html import escape

panel = json.loads(Path("panel.json").read_text())
assert len(panel) == 74
for month in panel:
    assert len(month) == 24
    for row in month:
        assert re.fullmatch(r"[0-9]{6}", row["code"])
        assert row["notice"] < row["signal"]
        row["name"] = escape(row["name"])
payload = json.dumps(panel, ensure_ascii=False, allow_nan=False).replace("<", r"\u003c")
source = Path("dashboard.html").read_text()
assert source.count("/*PANEL*/[]") == 1
Path("index.html").write_text(source.replace("/*PANEL*/[]", payload))
