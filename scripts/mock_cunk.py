"""Cunk on Cinema after a switch to TheTVDB: the sources disagree on the cut.

TMDB lists six 15-minute parts, TheTVDB three 30-minute ones. After the switch
E1-E3 keep their files and TMDB's E4-E6 are held for review: parked numbers
(PARK_BASE*(k+1)+origin), unmonitored, files kept. Served as item 15 (not in
the library grid); open it with FUSIONHA_SCREENSHOT_ITEM=15.
"""

import copy
import json

CUNK_ID = 15
HELD = {4: 100004, 5: 200005, 6: 300006}


def detail(mock_dir):
    base = json.loads((mock_dir / "items" / "12.json").read_text())
    item = copy.deepcopy(base)
    item.update(id=CUNK_ID, title="Cunk on Cinema", year=2026, is_anime=False, series_type="standard",
                tmdb_id=900001, tvdb_id=476587, imdb_id=None, anidb_id=None, anilist_id=None, mal_id=None,
                metadata_provider="tvdb", resolved_metadata_provider="tvdb", alt_titles=[], similar=[],
                overview="Philomena Cunk turns her attention to a century of cinema.", history=[])
    season = item["seasons"][0]
    template = season["episodes"][0]
    episodes = []
    for n in range(1, 7):
        ep = copy.deepcopy(template)
        held = n in HELD
        ep.update(id=900 + n, episode_number=HELD.get(n, n), absolute_number=None, title=f"Episode {n}",
                  air_date="2026-03-0%d" % n, runtime=15, monitored=not held,
                  held_for_review=held, parked_origin=n if held else None)
        f = ep["files"][0]["file"]
        f.update(id=9000 + n, release_group="CUNK", custom_formats=[], languages=["English"],
                 relative_path=f"Cunk on Cinema (2026)/Season 01/Cunk on Cinema (2026) - S01E0{n} - Episode {n} [WEBDL-1080p].mkv",
                 quality="WEBDL_1080P", size=700_000_000)
        episodes.append(ep)
    season["episodes"] = episodes
    return item
