#!/usr/bin/env python3
import argparse
import datetime as dt
import math

try:
    from zoneinfo import ZoneInfo
except Exception:
    ZoneInfo = None


def _sun_time(lat, lon, date, tz_name, is_rise):
    tz = None
    if ZoneInfo is not None:
        try:
            tz = ZoneInfo(tz_name)
        except Exception:
            tz = None
    if tz is None:
        tz = dt.datetime.now().astimezone().tzinfo

    local_noon = dt.datetime(date.year, date.month, date.day, 12, 0, tzinfo=tz)
    offset = local_noon.utcoffset()
    utc_offset = (offset.total_seconds() / 3600.0) if offset else 0.0

    n = date.timetuple().tm_yday
    lng_hour = lon / 15.0
    t = n + (((6 - lng_hour) / 24.0) if is_rise else ((18 - lng_hour) / 24.0))

    m = (0.9856 * t) - 3.289
    l = m + (1.916 * math.sin(math.radians(m))) + (0.020 * math.sin(math.radians(2 * m))) + 282.634
    l %= 360.0

    ra = math.degrees(math.atan(0.91764 * math.tan(math.radians(l))))
    ra %= 360.0
    l_quadrant = (math.floor(l / 90.0)) * 90.0
    ra_quadrant = (math.floor(ra / 90.0)) * 90.0
    ra = (ra + (l_quadrant - ra_quadrant)) / 15.0

    sin_dec = 0.39782 * math.sin(math.radians(l))
    cos_dec = math.cos(math.asin(sin_dec))

    cos_h = (math.cos(math.radians(90.833)) - (sin_dec * math.sin(math.radians(lat)))) / (
        cos_dec * math.cos(math.radians(lat))
    )
    cos_h = max(-1.0, min(1.0, cos_h))

    if is_rise:
        h = (360.0 - math.degrees(math.acos(cos_h))) / 15.0
    else:
        h = math.degrees(math.acos(cos_h)) / 15.0

    t_local = h + ra - (0.06571 * t) - 6.622
    utc = (t_local - lng_hour) % 24.0
    local = (utc + utc_offset) % 24.0

    hh = int(local)
    mm = int(round((local - hh) * 60.0)) % 60
    if mm == 60:
        hh = (hh + 1) % 24
        mm = 0
    return f"{hh:02d}:{mm:02d}"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--lat", type=float, required=True)
    parser.add_argument("--lon", type=float, required=True)
    parser.add_argument("--tz", default="Europe/Bratislava")
    parser.add_argument("--date", default=None)
    args = parser.parse_args()

    if args.date:
        date = dt.date.fromisoformat(args.date)
    else:
        tz = None
        if ZoneInfo is not None:
            try:
                tz = ZoneInfo(args.tz)
            except Exception:
                tz = None
        date = dt.datetime.now(tz).date()

    sunrise = _sun_time(args.lat, args.lon, date, args.tz, True)
    sunset = _sun_time(args.lat, args.lon, date, args.tz, False)
    print(f'sunrise="{sunrise}"')
    print(f'sunset="{sunset}"')


if __name__ == "__main__":
    main()
