#!/usr/bin/env python3
"""Notification history menu (Mod+n / bell icon in bar).
Shows dunst history in rofi; selecting an entry re-displays it."""
import json, subprocess, sys

def main():
    try:
        hist = json.loads(subprocess.check_output(["dunstctl", "history"], text=True))
    except Exception:
        subprocess.run(["notify-send", "Notifications", "no history yet"])
        return
    items = hist.get("data", [{}])[0] if isinstance(hist.get("data"), list) else []
    if not items:
        subprocess.run(["rofi", "-e", "no notifications in history", "-config", __import__("os").path.expanduser("~/.config/rofi/config.rasi")])
        return
    lines, ids = [], []
    for it in items:
        app = it.get("appname", {}).get("data", "")
        summary = it.get("summary", {}).get("data", "")
        body = it.get("body", {}).get("data", "").replace("\n", " ")[:80]
        nid = it.get("id", {}).get("data")
        lines.append(f"{app}: {summary} — {body}" if body else f"{app}: {summary}")
        ids.append(nid)
    sel = subprocess.run(
        ["rofi", "-dmenu", "-i", "-p", "history", "-config",
         __import__("os").path.expanduser("~/.config/rofi/config.rasi")],
        input="\n".join(lines), text=True, capture_output=True).stdout.strip()
    if sel in lines:
        subprocess.run(["dunstctl", "history-pop", str(ids[lines.index(sel)])])

if __name__ == "__main__":
    sys.exit(main())
