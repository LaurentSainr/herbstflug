#!/usr/bin/env python3
"""Sunrise/sunset for Bratislava (48.1486, 17.1077). No dependencies.
Run from cron every 5 min; calls mode.sh only when the effective theme changes.
Manual overrides (light/dark) are respected; 'auto' follows the sun."""
import datetime, math, os, subprocess, sys

LAT, LON = 48.1486, 17.1077
STATE = os.path.expanduser("~/.local/state/hlwm")
MODE_FILE = os.path.join(STATE, "mode")
THEME_FILE = os.path.join(STATE, "theme")

def sunrise_sunset(day: datetime.date):
    # NOAA approximation
    def conv(hours):
        h = int(hours); m = int((hours - h) * 60)
        return datetime.datetime.combine(day, datetime.time(h, m))
    n = day.timetuple().tm_yday
    lng_hour = LON / 15.0
    def calc(rising):
        t = n + ((6 if rising else 18) - lng_hour) / 24
        m = (0.9856 * t) - 3.289
        l = m + 1.916 * math.sin(math.radians(m)) + 0.020 * math.sin(math.radians(2*m)) + 282.634
        l %= 360
        ra = math.degrees(math.atan(0.91764 * math.tan(math.radians(l)))) % 360
        ra = (ra + (math.floor(l/90) - math.floor(ra/90)) * 90) / 15
        sin_dec = 0.39782 * math.sin(math.radians(l))
        cos_dec = math.cos(math.asin(sin_dec))
        cos_h = (math.cos(math.radians(90.833)) - sin_dec * math.sin(math.radians(LAT))) / (cos_dec * math.cos(math.radians(LAT)))
        if abs(cos_h) > 1: return None  # polar day/night
        h = (360 - math.degrees(math.acos(cos_h))) / 15 if rising else math.degrees(math.acos(cos_h)) / 15
        local = h + ra - (0.06571 * t) - 6.622 - lng_hour
        return conv(local % 24)
    return calc(True), calc(False)

def main():
    os.makedirs(STATE, exist_ok=True)
    mode = "auto"
    if os.path.exists(MODE_FILE):
        mode = open(MODE_FILE).read().strip() or "auto"
    theme = mode
    if mode == "auto":
        now = datetime.datetime.now()
        sr, ss = sunrise_sunset(now.date())
        theme = "light" if sr <= now <= ss else "dark"
        if sr is None:
            theme = "light"
    prev = ""
    if os.path.exists(THEME_FILE):
        prev = open(THEME_FILE).read().strip()
    if theme != prev:
        subprocess.run([os.path.expanduser("~/.config/herbstluftwm/themes/mode.sh"), mode], check=False)

if __name__ == "__main__":
    sys.exit(main())
