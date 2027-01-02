#!/usr/bin/env python3
"""
Turns the design workbook into the JSON files the game reads.

    python3 tools/export_data.py

Reads  design/Game_Workbook.xlsx
Writes data/*.json
Prints a validation report, and exits non-zero if there are errors.

WHY THIS EXISTS
---------------
The workbook is the source of truth for every number, name and rule in the
game. The game itself can't read .xlsx, so this script converts each tab into
a plain JSON file. Nothing in the game hardcodes content; it all comes from
these files.

HOW TO ADD A COLUMN
-------------------
Add it in the workbook, then add one line to the matching SHEETS entry below
saying what the column is called in the spreadsheet, what to call it in JSON,
and what kind of value it holds. That's it.

The validation at the bottom is deliberately the same set of checks that
DataDB.gd runs inside the game, so a problem gets caught here — at your desk,
with a readable message — rather than as a crash on a phone.
"""

import datetime
import json
import re
import sys
import unicodedata
from pathlib import Path

try:
    import openpyxl
except ImportError:
    sys.exit(
        "This script needs the 'openpyxl' library to read .xlsx files.\n"
        "Install it with:  python3 -m pip install openpyxl"
    )

REPO_ROOT = Path(__file__).resolve().parent.parent
WORKBOOK = REPO_ROOT / "design" / "Game_Workbook.xlsx"
DATA_DIR = REPO_ROOT / "data"

# Cells that mean "no value here". The workbook uses a few different spellings
# of "not applicable", and the brief says to treat them all as empty and work
# the real value out from the module or committee data at runtime.
#
# "majority" is in this list on purpose: it's how the Stages tab writes the
# win threshold for a committee stage, where the real number depends on how
# many members that particular committee has. The engine works it out as
# floor(size / 2) + 1 at battle setup.
NULL_TOKENS = {"", "-", "—", "–", "varies", "majority", "n/a", "na", "tbd", "none", "?"}


# ---------------------------------------------------------------------------
# Column types
# ---------------------------------------------------------------------------
# Each column in the config below says what kind of value it holds:
#
#   "str"   plain text, kept as written
#   "id"    an identifier such as C01 or ST02 — text, but whitespace-trimmed
#           and required to be non-empty
#   "int"   a whole number
#   "num"   a number that may have decimals
#   "pct"   a share written as a fraction (0.3 means 30%) — kept as a fraction
#   "list"  a comma-separated list of IDs, e.g. "M03, M04" -> ["M03", "M04"]
#   "json"  a cell holding a JSON value, e.g. an intent pattern array
#
# Any type may be empty unless it is the sheet's ID column.


def normalise_header(text):
    """
    Makes header matching forgiving about invisible differences.

    Spreadsheets pick up non-breaking spaces, and the workbook mixes three
    different dash characters (-, –, —, and the maths minus −). None of that
    should stop a column being found, so we flatten it all before comparing.
    """
    if text is None:
        return ""
    text = unicodedata.normalize("NFKC", str(text))
    text = text.replace("−", "-").replace("–", "-").replace("—", "-")
    text = text.replace(" ", " ")
    return re.sub(r"\s+", " ", text).strip().lower()


def slugify(text):
    """'Party support: allied buff (>)' -> 'party_support_allied_buff'."""
    text = unicodedata.normalize("NFKC", str(text)).strip()
    text = re.sub(r"\s*\([^)]*\)\s*$", "", text)     # drop a trailing (note)
    text = re.sub(r"[^0-9A-Za-z]+", "_", text)
    return text.strip("_").lower()


# ---------------------------------------------------------------------------
# What to export, tab by tab
# ---------------------------------------------------------------------------
# "columns" is a list of (spreadsheet header, JSON key, type).
# "id_pattern" filters out the summary rows at the bottom of a tab: only rows
#     whose first column looks like a real ID are kept. Rows that are skipped
#     are listed in the report so a typo'd ID can't disappear silently.
# "drop_rows" does the same job for tabs whose first column isn't an ID.
# "optional" names columns that may not exist yet; they export as null and
#     raise a warning rather than an error.

# Names in the Question Themes tab, filled while the questions are built.
KNOWN_THEME_NAMES = set()

SHEETS = {
    "Suits": {
        "out": "suits.json",
        "key": "element",
        "columns": [
            ("Element (canon)", "element", "id"),
            ("Suit (JP)", "suit_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Gloss", "gloss", "str"),
            ("Card Design Template", "card_design_template", "str"),
            ("Kin Suit", "kin_suit", "str"),
        ],
        "optional": ["Kin Suit"],
    },
    # Topics (2026-12-20, Cameron): the subject of a non-bill level, like a bill without a Floor Vote. A level names one in its Topic
    # column; its stakeholders give the two sides of the lean pick; cues, questions and transition lines name it where they name a bill.
    "Topics": {
        "out": "topics.json",
        "key": "topic_id",
        "id_pattern": r"^TP\d+$",
        "optional_sheet": True,
        # The six party columns (2026-12-24): where each party stands on the topic, folded into "positions" by fold_topic_positions().
        "optional": ["Case For", "Case Against", "Who Gains", "Who Pays", "Butsutou (PT01)", "Yezo Heritage Party (PT02)", "Frontier Party (PT03)",
                     "Five Point Independents (PT04)", "Keizaijiyuutou (PT05)", "Country Initiative (PT06)"],
        "columns": [
            ("Topic ID", "topic_id", "id"),
            ("Topic Name", "name", "str"),
            ("Description", "description", "str"),
            ("Room", "room", "str"),
            ("Stakeholders Override", "stakeholders_override", "str"),
            ("Case For", "case_for", "str"),
            ("Case Against", "case_against", "str"),
            ("Who Gains", "who_gains", "str"),
            ("Who Pays", "who_pays", "str"),
            ("Butsutou (PT01)", "party_PT01", "str"),
            ("Yezo Heritage Party (PT02)", "party_PT02", "str"),
            ("Frontier Party (PT03)", "party_PT03", "str"),
            ("Five Point Independents (PT04)", "party_PT04", "str"),
            ("Keizaijiyuutou (PT05)", "party_PT05", "str"),
            ("Country Initiative (PT06)", "party_PT06", "str"),
        ],
    },
    # Alignment bars (2026-12-24, Cameron): how close Yezo stands to another country, 0 to 100. A region is a city the player can fly
    # to; a bar is one country's meter; Region Bars says which bars a landing in a region opens. Rows whose Active cell does not start
    # with Yes are prepared for later and never reach the player. Checked by check_alignment_bars().
    "Regions": {
        "out": "regions.json", "key": "region_id", "id_pattern": r"^RG\d+$", "optional_sheet": True, "optional": ["Note", "Tickets From", "Look", "Hall Picture", "Media Picture", "Caucus Picture"],
        "columns": [
            ("Region ID", "region_id", "id"),
            ("City", "city", "str"),
            ("Country (short name)", "country", "str"),
            ("Government name in text", "government", "str"),
            ("Ticket Item ID", "ticket_item", "str"),
            ("Zone", "zone", "str"),
            ("Active", "active", "str"),
            ("Tickets From", "tickets_from", "str"),   # the first day the city's tickets are sold, YYYY.MM.DD
            # The city's own look (2026-12-25, Cameron): a style in the UI Styles tab that replaces the player's while they are there, and the
            # three pictures every room in that city is held in. Blank keeps the player's own look and the usual rooms.
            ("Look", "look", "str"),
            ("Hall Picture", "hall_picture", "str"),
            ("Media Picture", "media_picture", "str"),
            ("Caucus Picture", "caucus_picture", "str"),
        ],
    },
    "Bars": {
        "out": "bars.json", "key": "bar_id", "id_pattern": r"^BR\d+$", "optional_sheet": True,
        "columns": [
            ("Bar ID", "bar_id", "id"),
            ("Bar Name", "name", "str"),
            ("Country", "country", "str"),
            ("Start", "start", "int"),
            ("Min", "min", "int"),
            ("Max", "max", "int"),
            ("Drift Min", "drift_min", "int"),
            ("Drift Max", "drift_max", "int"),
            ("Band Set ID", "band_set", "str"),
            ("Active", "active", "str"),
        ],
    },
    "Region Bars": {
        "out": "region_bars.json", "key": "region_id", "optional_sheet": True, "optional": ["Note"],
        "columns": [
            ("Region ID", "region_id", "id"),
            ("Bar ID", "bar_id", "str"),
        ],
    },
    "Bar Bands": {
        "out": "bar_bands.json", "key": "band_set", "optional_sheet": True,
        "columns": [
            ("Band Set ID", "band_set", "id"),
            ("Band", "band", "str"),
            ("Min", "min", "int"),
            ("Max", "max", "int"),
        ],
    },
    # What each party and organization wants of a bar, and what it pays each week the bar stands there. Kind is Party or Booster. A
    # party's row pays only the players of that party.
    "Bar Goals": {
        "out": "bar_goals.json", "key": "bar_id", "optional_sheet": True, "optional": ["Name (reference only)", "Status"],
        "columns": [
            ("Bar ID", "bar_id", "id"),
            ("Kind", "kind", "str"),
            ("ID", "who", "str"),
            ("Min", "min", "int"),
            ("Max", "max", "int"),
            ("Party support", "party_support", "int"),
            ("Rewards", "rewards", "target_delta_list"),
            ("Funds", "funds", "int"),
        ],
    },
    # News between two countries that moves a bar. While a moment is in the news, the ticker and overheard lines whose condition is
    # `news` with the moment's ID may be shown.
    "Bar Moments": {
        "out": "bar_moments.json", "key": "moment_id", "id_pattern": r"^MO\d+$", "optional_sheet": True,
        "optional": ["Seasons", "Only In Band", "Once", "Weight", "Cooldown Weeks", "Note"],
        "columns": [
            ("Moment ID", "moment_id", "id"),
            ("Bar ID", "bar_id", "str"),
            ("Title", "title", "str"),
            ("Delta", "delta", "int"),
            ("Seasons", "seasons", "id_list"),
            ("Only In Band", "only_in_band", "str"),
            ("Once", "once", "str"),
            ("Weight", "weight", "int"),
            ("Cooldown Weeks", "cooldown_weeks", "int"),
        ],
    },
    # What waits at each end of a bar (2026-12-24, Cameron): the topic, the bill and the folder scene that brings them, the donor group a passed
    # bill earns, and the emergency motion that overturns the law once the bar is back at Overturned At. Checked by check_bar_extremes().
    "Bar Extremes": {
        "out": "bar_extremes.json", "key": "bar_id", "optional_sheet": True, "optional": ["Note"],
        "columns": [
            ("Bar ID", "bar_id", "id"),
            ("Band", "band", "str"),
            ("Topic ID", "topic_id", "str"),
            ("Bill ID", "bill_id", "str"),
            ("Folder Event ID", "folder_event_id", "str"),
            ("Donor Group", "donor_group", "str"),
            ("Weekly Funds", "weekly_funds", "int"),
            ("Weekly Campaign Fund", "weekly_campaign_fund", "int"),
            ("Overturned At", "overturned_at", "int"),
            ("Overturn Bill ID", "overturn_bill_id", "str"),
            ("Overturn Event ID", "overturn_event_id", "str"),
            ("Active", "active", "str"),
        ],
    },
    # Who the player can be (2026-09-26 pull — was data/player.json, written
    # by hand, until now). Reshaped below (fold_player()) into
    # {"protagonists": [...]}: the four meta columns fold into one
    # starting_meta dict per row, matching what DataDB._load_protagonists()
    # has always expected. No "default protagonist" column — the first row
    # is the default, the same fallback _load_protagonists() already uses
    # when data/player.json's own default_protagonist is missing or unknown.
    "Player": {
        "out": "player_raw.json",
        "key": "player_id",
        "id_pattern": r"^PC\d+$",
        "columns": [
            ("player_id", "player_id", "id"),
            ("name_en", "name_en", "str"),
            ("party", "party", "str"),
            ("blurb", "blurb", "str"),
            ("Constituency support", "starting_jiban", "int"),
            ("Reputation", "starting_kanban", "int"),
            ("Funds", "starting_yen", "int"),
            ("Party support", "starting_party_support", "int"),
            ("starting_xp", "starting_xp", "int"),
            ("Gender", "gender", "str"),
            ("Committee", "committee", "str"),
            ("Positioning", "positioning", "str"),
            ("Element 1", "element_1", "str"),
            ("Element 2", "element_2", "str"),
            ("Region", "region", "str"),
            ("District Name", "district_name", "str"),
            ("District Type", "district_type", "str"),
            # 2026-10-30: what a new run with this protagonist starts holding,
            # "SH21 x1; SH15 x2" (fold_player checks the items exist).
            ("Starting Items", "starting_items", "str"),
            # 2026-11-20 (two offices): the town or neighborhood where this protagonist's
            # District office stands ("Noheji"); the strip says "To Noheji".
            ("District Office", "district_office", "str"),
        ],
        "optional": ["Starting Items", "District Office"],
    },
    # The Office's own dynamic flavor lines (design proposal, 2026-09-26):
    # a notice shows when its one condition (a staff role hired/not-hired, or
    # a meta variable's value against a threshold) is true. See
    # OfficeNotices.gd for how a row is checked and CLAUDE.md for the schema.
    # 2026-11-20 (two offices, slice 5): the named places of each protagonist's district, by type. Text asks for a type
    # ("{place:harbor}") and gets the protagonist's own name. See PlaceTokens.gd.
    "Places": {
        "out": "places.json",
        "optional_sheet": True,
        "optional": ["Note"],
        "columns": [
            ("Protagonist", "protagonist", "str"),
            ("Place Type", "place_type", "str"),
            ("Name (EN)", "name", "str"),
            ("Note", "note", "str"),
        ],
    },
    # 2026-12-29 (Cameron): the local groups that speak for an organization. Text asks for one with "{group:BO06}" and gets a name from the
    # protagonist's district, or one with no Protagonist, which may appear anywhere. See LocalGroups.gd.
    "Local Groups": {
        "out": "local_groups.json",
        "optional_sheet": True,
        "optional": ["Protagonist", "Town", "Note"],
        "columns": [
            ("Organization ID", "organization", "str"),
            ("Name (EN)", "name", "str"),
            ("Protagonist", "protagonist", "str"),
            ("Town", "town", "str"),
            ("Note", "note", "str"),
        ],
    },
    "Office Notices": {
        "out": "office_notices.json",
        "key": "notice_id",
        "id_pattern": r"^ON\d+$",
        "columns": [
            ("notice_id", "notice_id", "id"),
            ("slot", "slot", "str"),
            ("condition_type", "condition_type", "str"),
            ("condition_target", "condition_target", "str"),
            ("condition_op", "condition_op", "str"),
            ("condition_value", "condition_value", "num"),
            ("text_en", "text_en", "str"),
            # 2026-11-20 (two offices): Capitol, District or Either (blank means Either).
            ("Location", "location", "str"),
        ],
        "optional": ["Location"],
    },
    # The Office screen's news ticker (2026-09-28): a scrolling strip of
    # lines at the bottom of the Office. Same condition schema as Office
    # Notices (staff hired / a meta threshold), or "always" for an
    # unconditional line — but unlike Office Notices there is no "slot": a
    # ticker can show as many eligible lines as there are, one after
    # another, rather than picking one winner. See OfficeTicker.gd.
    "Office Ticker": {
        "out": "office_ticker.json",
        "key": "ticker_id",
        "id_pattern": r"^TK\d+$",
        "optional_sheet": True,
        "columns": [
            ("ticker_id", "ticker_id", "id"),
            ("condition_type", "condition_type", "str"),
            ("condition_target", "condition_target", "str"),
            ("condition_op", "condition_op", "str"),
            ("condition_value", "condition_value", "num"),
            ("text_en", "text_en", "str"),
            # Optional calendar gates (2026-10-27): days of the week and an
            # inclusive date range, ANDed with the condition above.
            ("weekdays", "weekdays", "id_list"),
            ("from_date", "from_date", "str"),
            ("to_date", "to_date", "str"),
            ("yearly", "yearly", "str"),
            # 2026-11-20 (two offices): Capitol, District or Either (blank means Either).
            ("Location", "location", "str"),
        ],
        "optional": ["Location"],
    },
    # A hired staff member's own line about the level the player is about to
    # walk into, shown on the new Level Intro screen between the Office and
    # the level's first stage (2026-09-27). Entirely optional: most
    # level/role combinations will have no row at all, and that role simply
    # stays silent for that level — see LevelIntroCues.gd. Not folded: kept
    # as flat rows, the same shape Office Notices already uses, and read
    # directly by DataDB.level_intros.
    "Level Intro Cues": {
        "out": "level_intros.json",
        "key": "level_id",
        "id_pattern": r"^LV\d+$",
        "optional_sheet": True,
        "columns": [
            ("Level ID", "level_id", "id"),
            ("Role", "role", "str"),
            ("Cue Text", "cue_text", "str"),
        ],
    },
    # The player protagonist's own internal thought about a level, shown on
    # the Level Intro screen right after the staff finish speaking — one row
    # per level, entirely optional (2026-10-01). Only ever shown on a level
    # that names a Floor Vote bill; see LevelIntroCues.player_thought() and
    # LevelIntroScreen.gd. Kept as its own tab rather than another row on
    # Level Intro Cues because that tab's key is (level_id, role) — a
    # thought isn't any one staff member's role, it's the level's own.
    "Level Intro Thoughts": {
        "out": "level_intro_thoughts.json",
        "key": "level_id",
        "id_pattern": r"^LV\d+$",
        "optional_sheet": True,
        "columns": [
            ("Level ID", "level_id", "id"),
            ("Thought Text", "thought_text", "str"),
        ],
    },
    # The How to Play guide (2026-10-06): the list of mechanics and
    # win/lose conditions a new player reads, opened from a button on the
    # title screen and on the Office. One row per entry; Order sorts within
    # the whole guide and Group is only the heading entries sit under (a
    # group appears where its first entry does). Screenshot and Video are
    # file names (no extension) under assets/howto/ — .png and .ogv, the one
    # video format Godot plays on every platform; both optional. Body and
    # Caption may use live {tokens} (see HowToPlay.gd), filled from the
    # current data so a retuned number never leaves the guide wrong.
    # optional_sheet: True, like every recently added tab.
    "How To Play": {
        "out": "how_to_play.json",
        "key": "entry_id",
        "id_pattern": r"^HT\d+$",
        "optional_sheet": True,
        "columns": [
            ("Entry ID", "entry_id", "id"),
            ("Order", "order", "num"),
            ("Group", "group", "str"),
            ("Heading (EN)", "heading_en", "str"),
            ("Heading (JP)", "heading_jp", "str"),
            ("Body (EN)", "body_en", "str"),
            ("Screenshot", "screenshot", "str"),
            ("Caption", "caption", "str"),
            ("Video", "video", "str"),
        ],
    },
    # The Stage Transition screen's own three pools (2026-10-01, §7.9): a
    # short beat between two stages of the same level, where one or more
    # characters drawn from Transition Cast speak (via Transition Dialogue)
    # in front of a Transition Backgrounds pick. All three are flat,
    # optional, blank-tolerant pools — a `Stage ID` cell left blank makes
    # that row usable for ANY stage's transition, the same wildcard
    # PoolPicker.gd reads for all three tables. See StageTransition.gd.
    "Transition Cast": {
        "out": "transition_cast.json",
        "key": "transition_cast_id",
        "id_pattern": r"^TC\d+$",
        "optional_sheet": True,
        "columns": [
            ("Transition Cast ID", "transition_cast_id", "id"),
            ("Stage ID", "stage_id", "str"),
            # An OPxx or SFxx — which it is, is told apart by prefix, the
            # same way _is_bill_id() tells a BIxx from an STxx.
            ("Character ID", "character_id", "str"),
        ],
    },
    "Transition Backgrounds": {
        "out": "transition_backgrounds.json",
        "key": "transition_background_id",
        "id_pattern": r"^TB\d+$",
        "optional_sheet": True,
        "columns": [
            ("Transition Background ID", "transition_background_id", "id"),
            ("Stage ID", "stage_id", "str"),
            ("Background ID", "background_id", "str"),
        ],
    },
    "Transition Dialogue": {
        "out": "transition_dialogue.json",
        "key": "transition_dialogue_id",
        "id_pattern": r"^TD\d+$",
        "optional_sheet": True,
        "columns": [
            ("Transition Dialogue ID", "transition_dialogue_id", "id"),
            # Required (never blank) — a line belongs to whichever character
            # was picked, never a generic nobody.
            ("Character ID", "character_id", "str"),
            ("Stage ID", "stage_id", "str"),
            ("Character Line (EN)", "character_line_en", "str"),
            ("Player Reply (EN)", "player_reply_en", "str"),
            # Optional (2026-10-18): only in the level that votes on this
            # bill (one BIxx), and only for a player who leaned this way
            # (Support or Oppose; blank = either).
            ("Bill ID", "bill_id", "str"),
            ("Stance", "stance", "str"),
            # Optional (2026-10-19, Patron Bills): the bill component(s) this
            # line is about (CBxx), used in levels built from components.
            ("Component ID", "component_ids", "id_list"),
        ],
        "optional": ["Bill ID", "Stance", "Component ID"],
    },
    # Every line the game says to the player. Cameron's to reword; the code
    # asks for a Key and never holds a sentence of its own. A key the code
    # asks for and this tab does not have is an ERROR, checked below, so a
    # typo is caught here rather than appearing on screen mid-playtest.
    # The five spoken lines a card can say when it is played. One row per
    # card, joined to Cards by Card ID. The word-count columns beside them
    # are Cameron's own check and are not exported.
    "Flavor Text": {
        "out": "card_cues.json",
        "key": "card_id",
        "id_pattern": r"^C\d+$",
        "columns": [
            ("Card ID", "card_id", "id"),
            ("Cue 1", "cue_1", "str"),
            ("Cue 2", "cue_2", "str"),
            ("Cue 3", "cue_3", "str"),
            ("Cue 4", "cue_4", "str"),
            ("Cue 5", "cue_5", "str"),
        ],
    },
    # Opponent Cues: what an opponent might say on their turn, drawn instead
    # of the narration sentence when a line exists (scripts/ui/OpponentCues.gd).
    # A row with no Opponent ID is the general pool every opponent with that
    # Suit draws from for that Verb; a row naming one or more opponents is a
    # bespoke line for them only, checked first, never blended with the
    # general pool. Not in this workbook pull yet (2026-09-24) — the feature
    # is new and Cameron has only seen a separate draft tab.
    "Opponent Cues": {
        "out": "opponent_cues.json",
        "key": "cue_id",
        "id_pattern": r"^OC\d+$",
        "optional_sheet": True,
        "optional": ["Stage ID", "Bill ID", "Component ID", "Cue 1 Side", "Cue 2 Side",
                     "Cue 3 Side", "Cue 4 Side", "Cue 5 Side"],
        "columns": [
            ("Cue ID", "cue_id", "id"),
            ("Suit", "suit", "str"),
            ("Verb", "verb", "str"),
            # Blank = the general pool for this Suit; "OP03" or "OP03; OP07"
            # = a bespoke line for those opponents only.
            ("Opponent ID", "opponent_ids", "id_list"),
            ("Cue 1", "cue_1", "str"),
            ("Cue 2", "cue_2", "str"),
            ("Cue 3", "cue_3", "str"),
            ("Cue 4", "cue_4", "str"),
            ("Cue 5", "cue_5", "str"),
            # Optional (2026-10-12): blank = any stage; "ST16" or "ST16; ST13"
            # = said only in those rooms, and checked before the any-stage
            # lines (OpponentCues.gd).
            ("Stage ID", "stage_ids", "id_list"),
            # Optional (2026-10-18): said only in the level that votes on
            # this bill, checked before every other tier (OpponentCues.gd).
            ("Bill ID", "bill_ids", "id_list"),
            # Optional (2026-10-19, Patron Bills): said only in levels built
            # from this bill component (CBxx).
            ("Component ID", "component_ids", "id_list"),
            # Optional (2026-11-04, Cameron): which side of the bill each line
            # argues, For or Against; blank = Neutral (a challenge with no
            # position). In a bill's rooms an opponent only says Neutral lines
            # and their own side's (MemberStance.gd).
            ("Cue 1 Side", "cue_1_side", "str"),
            ("Cue 2 Side", "cue_2_side", "str"),
            ("Cue 3 Side", "cue_3_side", "str"),
            ("Cue 4 Side", "cue_4_side", "str"),
            ("Cue 5 Side", "cue_5_side", "str"),
        ],
    },
    # Law Effects (2026-10-12): what a bill does once it has been voted on,
    # one row per effect. Outcome says whether the row applies when the bill
    # passed or when it failed; Timing says whether it applies once, at the
    # vote, or after every later level (blank = Once). Effects takes the
    # same "BO05 +3; SG02 -2; M09; SH04" list as Shop Grants; the meta and
    # XP columns are plain numbers. See StatuteBook.gd. Ships empty.
    "Law Effects": {
        "out": "law_effects.json",
        "key": "law_id",
        "id_pattern": r"^LW\d+$",
        "optional_sheet": True,
        "columns": [
            ("Law ID", "law_id", "id"),
            ("Bill ID", "bill_id", "str"),
            ("Outcome", "outcome", "str"),
            ("Timing", "timing", "str"),
            ("Effects", "effects", "target_delta_list"),
            ("Constituency support", "constituency_support", "num"),
            ("Reputation", "reputation", "num"),
            ("Funds", "funds", "num"),
            ("Party support", "party_support", "num"),
            ("XP", "xp", "num"),
            ("Campaign fund", "campaign_fund", "num"),   # optional: what a law adds to (or takes from) the campaign fund, in 円
            ("Staff Loyalty", "staff_loyalty", "num"),   # optional (2026-12-17): what a law adds to (or takes from) every hired person's Loyalty
            ("Staff Loyalty Who", "staff_loyalty_who", "str"),   # optional: one staff ID or role instead of everyone
            ("Bar Effects", "bar_effects", "target_delta_list"),   # 2026-12-24: "BR01 -5", what the result does to an alignment bar (Timing Once)
            ("Note", "note", "str"),
        ],
    },
    # Player Cues (2026-10-12): what the PLAYER says, by the suit of the card
    # played and what it did (attack / gain / block, blank = any), optionally
    # only in some stages. Checked before a card's own Flavor Text lines, which
    # stay as the fallback (CardCues.gd). Ships empty: Cameron's to write.
    "Player Cues": {
        "out": "player_cues.json",
        "key": "cue_id",
        "id_pattern": r"^PL\d+$",
        "optional_sheet": True,
        "columns": [
            ("Cue ID", "cue_id", "id"),
            ("Suit", "suit", "str"),
            ("Verb", "verb", "str"),
            ("Stage ID", "stage_ids", "id_list"),
            ("Cue 1", "cue_1", "str"),
            ("Cue 2", "cue_2", "str"),
            ("Cue 3", "cue_3", "str"),
            ("Cue 4", "cue_4", "str"),
            ("Cue 5", "cue_5", "str"),
            # Optional (2026-10-18): the bill(s) this line is about, and the
            # lean it fits (Support, Oppose, or blank for either).
            ("Bill ID", "bill_ids", "id_list"),
            ("Stance", "stance", "str"),
            # Optional (2026-10-19, Patron Bills): the bill component(s) this
            # line is about (CBxx), used in levels built from components.
            ("Component ID", "component_ids", "id_list"),
            # Optional (2026-11-01): a reply line for bill rooms. It answers
            # the kind of question just asked (a Stage Questions Reply Kind:
            # Cost, Evidence, ...), for any bill; {bill} / {Bill} stand for
            # the bill's name (CardCues.gd shortens it most of the time).
            ("Reply Kind", "reply_kinds", "id_list"),
            # Optional (2026-12-01, M14): the question theme(s) this line answers, "Credibility; Honesty". When a card answers a question
            # of one of these themes, a matching row's lines are used at the Balance chance (Player Cues: Theme Line Chance). Suit is
            # required; Verb is optional (blank = attack, gain and block); Stage ID optional (blank = every room).
            ("Theme", "theme_ids", "id_list"),
        ],
        "optional": ["Bill ID", "Stance", "Component ID", "Reply Kind", "Theme"],
    },
    # Stage Questions (2026-10-12): questions that belong to particular
    # stages (a committee asking about its own subject, say), graded like the
    # five room tabs. A stage asks these first and then its room's own pool;
    # a stage with no room pool (a committee) asks only these, so writing rows
    # for a committee is what makes it ask questions. Ships empty.
    "Stage Questions": {
        "out": "q_stage.json",
        "key": "q_id",
        "optional": ["Asked By Party", "Bill ID", "Component ID", "Reply Kind"],
        "id_pattern": r"^[A-Z]\d+$",
        "optional_sheet": True,
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Stage ID", "stage_ids", "id_list"),
            # Optional (2026-10-18): a question about a bill, asked in the
            # stages of the level that votes on it. With a Stage ID too it is
            # asked only in those stages of that level.
            ("Bill ID", "bill_ids", "id_list"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
            # Optional (2026-10-19, Patron Bills): a question about one bill
            # component (CBxx), asked in levels built from components.
            ("Component ID", "component_ids", "id_list"),
            # Optional (2026-11-01): what kind of question this is (Cost,
            # Evidence, Oversight, Risk, Impact, Alternative, Party, Voters,
            # Criticism, Principle). In a bill room the player's reply is a
            # Player Cues row written for that kind, so the answer fits the
            # question rather than repeating the bill's slogans.
            ("Reply Kind", "reply_kind", "str"),
        ],
    },
    # Press Questions: 20 questions for the press conference stage type, each graded
    # S / M / W per suit. Reshaped below into one questions.json keyed by
    # stage type, so a stage draws from a pool rather than naming its own.
    "Press Questions": {
        "out": "q_press.json",
        "key": "q_id",
        "optional": ["Asked By Party"],
        "id_pattern": r"^[A-Z]\d+$",
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
        ],
    },
    # Town Hall Questions: 20 questions for the town hall stage type, each graded
    # S / M / W per suit. Reshaped below into one questions.json keyed by
    # stage type, so a stage draws from a pool rather than naming its own.
    "Town Hall Questions": {
        "out": "q_town_hall.json",
        "key": "q_id",
        "optional": ["Asked By Party"],
        "id_pattern": r"^[A-Z]\d+$",
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
        ],
    },
    # Lobbyist Questions: 20 questions for the lobbyist meeting stage type, each graded
    # S / M / W per suit. Reshaped below into one questions.json keyed by
    # stage type, so a stage draws from a pool rather than naming its own.
    "Lobbyist Questions": {
        "out": "q_lobbyist.json",
        "key": "q_id",
        "optional": ["Asked By Party"],
        "id_pattern": r"^[A-Z]\d+$",
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
        ],
    },
    # Study Session Questions: 20 questions for the policy study stage type, each graded
    # S / M / W per suit. Reshaped below into one questions.json keyed by
    # stage type, so a stage draws from a pool rather than naming its own.
    "Study Session Questions": {
        "out": "q_study_session.json",
        "key": "q_id",
        "optional": ["Asked By Party"],
        "id_pattern": r"^[A-Z]\d+$",
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
        ],
    },
    # Media Ambush Questions: 20 questions for the media ambush stage type, each graded
    # S / M / W per suit. Reshaped below into one questions.json keyed by
    # stage type, so a stage draws from a pool rather than naming its own.
    "Media Ambush Questions": {
        "out": "q_media_ambush.json",
        "key": "q_id",
        "optional": ["Asked By Party"],
        "id_pattern": r"^[A-Z]\d+$",
        "columns": [
            ("Q ID", "q_id", "id"),
            ("Question", "text", "str"),
            ("Theme", "theme", "str"),
            ("Earnest", "earnest", "str"),
            ("Emotional", "emotional", "str"),
            ("Appeal", "appeal", "str"),
            ("Data Driven", "data_driven", "str"),
            ("Divisive", "divisive", "str"),
            ("Duplicitous", "duplicitous", "str"),
            # Optional (2026-10-12): PTxx party IDs, or OWN for the player's own
            # party. Only someone from one of these parties may ask it.
            ("Asked By Party", "asked_by_parties", "id_list"),
            # Optional (2026-10-25): BOxx organizations. Only someone whose
            # Affiliation is one of these may ask it (falls back to the normal
            # rotation, with a warning, when nobody in the room qualifies).
            ("Asked By Organization", "asked_by_orgs", "id_list"),
        ],
    },
    # Which organisation cares about each question theme. A DRAFT: Claude
    # proposed the mapping and Cameron corrects it in the workbook. The Why
    # column is the reasoning, so a wrong row is obvious without reading the
    # questions. Only booster IDs that exist may be used — checked below.
    #
    # optional_sheet: True (2026-10-04) — the tab went missing from a real
    # workbook upload (whether deliberately, pending a rewrite, or by
    # accident is Cameron's to say, not guessed at here); a totally absent
    # tab was a hard export error before this, blocking every other change
    # in the same upload. The game already degrades gracefully per-theme
    # when a row is missing ("a strong answer will please nobody" for that
    # theme, not a crash), so a wholly-absent tab is the same bargain, one
    # level up: no theme pleases any organisation until rows exist again.
    "Question Themes": {
        "out": "question_themes.json",
        "optional_sheet": True,
        "optional": ["Annoys"],
        "key": "theme",
        "columns": [
            ("Theme", "theme", "id"),
            # "BO01" or "BO01; BO02" — a strong answer on this theme can
            # please more than one organisation at once.
            ("Organization", "pleases_boosters", "id_list"),
            ("Why (Claude's reasoning - correct freely)", "why", "str"),
            # Optional (2026-10-10, Cameron): organisations a STRONG answer on
            # this theme sets back, e.g. the groups opposed to what the
            # pleased groups want. Blank for most themes.
            ("Annoys", "displeases_boosters", "id_list"),
        ],
    },
    # Which organisations a party's opinion of the player rests on, and how
    # much (2026-10-10, Cameron). One row per (party, organisation) pair.
    # Weight is any number: positive means the organisation's good standing
    # makes the party like you more, NEGATIVE means a rival (its good standing
    # makes the party like you less). Party ID is a PTxx, or OWN for "whichever
    # party the player belongs to" (the party-tier organisations). Blank
    # weights count as zero; a party with no rows simply has no stakeholder
    # part. Any new organisation or party is just new rows.
    "Party Standing": {
        "out": "party_stakeholders.json",
        "optional_sheet": True,
        "key": "booster_id",
        "columns": [
            ("Party ID", "party_id", "str"),
            ("Booster ID", "booster_id", "id"),
            ("Weight", "weight", "num"),
            ("Note", "note", "str"),
        ],
    },
    # Standing Links (2026-10-18): one organization's standing following (a
    # positive weight) or opposing (negative, a rivalry) the movement of
    # another organization or a meta-variable. Source is a BOxx or a Sanban
    # name (Reputation, Funds ...); Target is a BOxx. Weight is the share of
    # the source's change, in standing points, that the target takes.
    "Standing Links": {
        "out": "standing_links.json",
        "optional_sheet": True,
        "key": "link_id",
        "columns": [
            ("Link ID", "link_id", "id"),
            ("Source", "source", "str"),
            ("Target", "target", "id"),
            ("Weight", "weight", "num"),
            ("Note", "note", "str"),
        ],
    },
    # Patron Bills and Custom Bills (2026-10-19, plan: design/proposals/
    # the finished patron-bills plan, in git history). Four new tabs, all optional and
    # shipped small; nothing reads them yet (step 1: schema only).
    #
    # Bill Components: the pieces a bill is assembled from. Each non-party
    # organization owns three (Slot X core, Y modest, Z ambitious). Phrase
    # fills "A bill to {a} and {b}". Value Tags ("Taxation -0.8; Federal
    # Spending 0.5") name Party Values dimensions and decide how each party
    # leans. Gains/Loses are organization effects ("BO07 +3"). Excludes and
    # Amend Options are lists of CBxx.
    "Bill Components": {
        "out": "bill_components.json",
        "key": "component_id",
        "id_pattern": r"^CB\d+$",
        "optional_sheet": True,
        "optional": ["Excludes", "Each Level Effect", "Amend Options"],
        "columns": [
            ("Component ID", "component_id", "id"),
            ("Owner", "owner", "str"),
            ("Slot", "slot", "str"),
            ("Short Label", "short_label", "str"),
            ("Phrase", "phrase", "str"),
            ("Description", "description", "str"),
            ("Hearing Committee", "hearing_stage", "str"),
            ("Value Tags", "value_tags", "str"),
            ("Gains", "gains", "target_delta_list"),
            ("Loses", "loses", "target_delta_list"),
            ("Excludes", "excludes", "id_list"),
            ("Each Level Effect", "each_level_effect", "target_delta_list"),
            ("Amend Options", "amend_options", "id_list"),
        ],
    },
    # Patron Bills: the request an organization makes at a standing level.
    # Kind is Favor (two of the organization's own components) or Flagship
    # (the organization's X and Z plus its ally's X). Threshold blank = the
    # Balance lever for that kind.
    "Patron Bills": {
        "out": "patron_bills.json",
        "key": "patron_bill_id",
        "id_pattern": r"^PB\d+$",
        "optional_sheet": True,
        "optional": ["Threshold", "Note"],
        "columns": [
            ("Patron Bill ID", "patron_bill_id", "id"),
            ("Organization", "organization", "str"),
            ("Kind", "kind", "str"),
            ("Threshold", "threshold", "int"),
            ("Components", "components", "id_list"),
            ("Ally", "ally", "str"),
            ("Template ID", "template_id", "str"),
            ("Request Line", "request_line", "str"),
            ("Accept Line", "accept_line", "str"),
            ("Decline Line", "decline_line", "str"),
            ("Pass Line", "pass_line", "str"),
            ("Fail Line", "fail_line", "str"),
            ("Note", "note", "str"),
        ],
    },
    # Bill Level Templates: the stages a built level plays, as family tokens
    # (PATRON_MEETING, HEARING, PUBLIC, CAUCUS, VOTE). The code turns a token
    # into a real stage (the lead component's committee for HEARING; Town
    # Hall for a Constituency organization and a Press Conference for a
    # National one for PUBLIC).
    "Bill Level Templates": {
        "out": "bill_level_templates.json",
        "key": "template_id",
        "id_pattern": r"^BT\d+$",
        "optional_sheet": True,
        "optional": ["Stage 4", "Stage 5", "Stage 6", "Stage 7", "Stage 8", "Visit Parties", "Note", "Public Room (Constituency)", "Public Room (National)", "Visit Chance (%)", "Location"],
        "columns": [
            ("Template ID", "template_id", "id"),
            ("Kind", "kind", "str"),
            ("Level Tier", "level_tier", "int"),
            ("Stage 1", "stage_1", "str"),
            ("Stage 2", "stage_2", "str"),
            ("Stage 3", "stage_3", "str"),
            ("Stage 4", "stage_4", "str"),
            ("Stage 5", "stage_5", "str"),
            ("Stage 6", "stage_6", "str"),
            ("Stage 7", "stage_7", "str"),
            ("Stage 8", "stage_8", "str"),
            ("Visit Parties", "visit_parties", "id_list"),
            ("Note", "note", "str"),
            # The room a PUBLIC stage becomes, by the patron organization's tier
            # (2026-10-28, Cameron; first defaults Town Hall and Press Conference).
            ("Public Room (Constituency)", "public_room_constituency", "str"),
            ("Public Room (National)", "public_room_national", "str"),
            # How often a template's MP_VISIT is offered, in percent (blank = always).
            # Two-part bills offer it half the time (Cameron, 2026-11-03).
            ("Visit Chance (%)", "visit_chance_percent", "int"),
            # 2026-11-20 (two offices): where a level built from this template is played.
            ("Location", "location", "str"),
        ],
    },
    # Visit Questions and Visit Answers: what a member says when they visit a
    # patron Flagship (the MP visit, 2026-10-19). A stem is the member's
    # question ({component} is the bill's lead component); an answer is one
    # way of replying in one rhetorical style, and the game offers four.
    # Reply Kind (2026-11-03): the kind of question a stem asks (Principle, Voters,
    # Cost, Risk, Party, Alternative, Trust, Evidence, Criticism, Deal). An answer
    # with the same Reply Kind and style is used first; an answer with a blank kind
    # fits any question (the original generic lines).
    "Visit Questions": {
        "out": "visit_questions.json",
        "optional_sheet": True,
        "optional": ["Reply Kind"],
        "columns": [
            ("Question ID", "question_id", "id"),
            ("Text (EN)", "text_en", "str"),
            ("Reply Kind", "reply_kind", "str"),
        ],
    },
    "Trade Questions": {
        "out": "trade_questions.json",
        "optional_sheet": True,
        "optional": ["Reply Kind"],
        "columns": [
            ("Question ID", "question_id", "id"),
            ("Text (EN)", "text_en", "str"),
            ("Reply Kind", "reply_kind", "str"),
        ],
    },
    # Lobbyist Lines (2026-11-03, Cameron): what a lobbyist says in their own
    # organization's voice during a trade. Protect = when naming the part they
    # want dropped; Deal = when the player picks what to ask for in return.
    "Lobbyist Lines": {
        "out": "lobbyist_lines.json",
        "optional_sheet": True,
        "columns": [
            ("Line ID", "line_id", "id"),
            ("Organization ID", "organization", "str"),
            ("Kind", "kind", "str"),
            ("Line (EN)", "line_en", "str"),
        ],
    },
    "Visit Answers": {
        "out": "visit_answers.json",
        "optional_sheet": True,
        "optional": ["Reply Kind"],
        "columns": [
            ("Answer ID", "answer_id", "id"),
            ("Style", "style", "str"),
            ("Line (EN)", "line_en", "str"),
            ("Reply Kind", "reply_kind", "str"),
        ],
    },
    # Party Values: Cameron's 34-dimension table in long form (one row per
    # party and dimension), so the game can compute how each party leans on a
    # bill from its components' Value Tags. Salience = Value x Priority.
    "Party Values": {
        "out": "party_values.json",
        "optional_sheet": True,
        "columns": [
            ("Party ID", "party_id", "str"),
            ("Dimension", "dimension", "str"),
            ("Value", "value", "int"),
            ("Priority", "priority", "int"),
            ("Salience", "salience", "int"),
        ],
    },
    "Text": {
        "out": "strings.json",
        "key": "key",
        "columns": [
            ("Key", "key", "id"),
            ("Where", "where", "str"),
            ("English", "english", "sentence"),
            ("Placeholders", "placeholders", "str"),
            ("Notes", "notes", "str"),
        ],
    },
    "Segments": {
        "out": "segments.json",
        "key": "segment_id",
        "id_pattern": r"^SG\d+$",
        "optional": ["Initial Favorability %"],
        "columns": [
            ("Segment ID", "segment_id", "id"),
            ("Segment (EN)", "name_en", "str"),
            ("Segment (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Description", "description", "str"),
            # Stored 0-100 (a percent), not a 0-1 fraction like the "pct"
            # columns elsewhere, since the workbook writes it as a whole number.
            ("Initial Favorability %", "initial_favorability_pct", "num"),
        ],
    },
    "Stages": {
        "out": "stages.json",
        "key": "stage_id",
        "id_pattern": r"^ST\d+$",
        # 2026-09-24: the "living rules set" columns proposed in
        # design/proposals/stage_rules_columns.md. Not in the workbook yet —
        # optional so their absence is a warning, not an error — but the
        # engine already reads every one of them where a stage carries it,
        # falling back to its old hardcoded behaviour where it does not.
        "optional": [
            "Bar Model", "Energy Mode", "Energy Pool", "Sequence Mode",
            "Opponent Count", "Question Pool", "Reputation Affects Start",
            "Reveal In Briefing", "Loss Ends Level",
            "Show Transition", "Transition Speaker Count", "Own Party Only", "Stage Type", "Committee", "Bar Effects (Support)", "Bar Effects (Oppose)", "Plays If", "Flip Vote At (% of bar)",
        ],
        "columns": [
            ("Stage ID", "stage_id", "id"),
            ("Stage (EN)", "name_en", "str"),
            ("Stage (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Mode", "mode", "str"),
            ("Bar unit", "bar_unit", "str"),
            # "Numerical" / "Members" etc — describes how the bar reads, not
            # a starting value. Player/Opp start below carry the real numbers.
            ("Bar value", "bar_value_kind", "str"),
            ("Bar max", "bar_max", "int"),
            ("Win threshold", "win_threshold", "int"),
            ("Win %", "win_pct", "num"),
            ("Turn limit", "turn_limit", "int"),
            ("持ち時間 / turn (energy)", "energy_per_turn", "int"),
            ("Hand size", "hand_size", "int"),
            ("失言 gaffe limit", "gaffe_limit", "int"),
            ("Player start", "player_start", "int"),
            ("Opp start", "opp_start", "int"),
            ("% Press", "pct_press", "pct"),
            ("% Party Members", "pct_party_members", "pct"),
            ("% Constituents", "pct_constituents", "pct"),
            ("% Boosters", "pct_boosters", "pct"),
            ("% Bureaucrats", "pct_bureaucrats", "pct"),
            ("% Other", "pct_other", "pct"),
            ("Segment check", "segment_check", "num"),
            ("Favored suit", "favored_suit", "str"),
            ("Win ΔJiban", "win_delta_jiban", "int"),
            ("Win ΔYen", "win_delta_yen", "int"),
            ("Win ΔReputation", "win_delta_reputation", "int"),
            ("Win ΔXP", "win_delta_xp", "int"),
            ("Win ΔParty support", "win_delta_party_support", "int"),
            ("Loss ΔJiban", "loss_delta_jiban", "int"),
            ("Loss ΔYen", "loss_delta_yen", "int"),
            ("Loss ΔReputation", "loss_delta_reputation", "int"),
            ("Loss ΔXP", "loss_delta_xp", "int"),
            ("Loss ΔParty support", "loss_delta_party_support", "int"),
            # See design/proposals/stage_rules_columns.md for what each of
            # these replaces and the full default table for every existing
            # stage. Blank on a row is a deliberate "use the old hardcoded
            # rule for this one" — not an error.
            ("Bar Model", "bar_model", "str"),
            ("Energy Mode", "energy_mode", "str"),
            ("Energy Pool", "energy_pool", "int"),
            ("Sequence Mode", "sequence_mode", "str"),
            ("Opponent Count", "opponent_count", "range"),
            ("Question Pool", "question_pool", "str"),
            ("Reputation Affects Start", "reputation_affects_start", "str"),
            # Blank means "Yes" — a stage tells the player what is coming
            # unless it is explicitly marked to spring it on them instead.
            ("Reveal In Briefing", "reveal_in_briefing", "str"),
            # Blank means "Yes" — losing a stage ends the level, the game's
            # long-standing default. "No" is for a stage whose threshold is
            # only a bonus/penalty switch, not a stop sign: a press
            # conference or a media ambush that runs out of turns should
            # still apply its loss deltas, but the level goes on to the
            # next stage rather than sending the player back to the Office.
            ("Loss Ends Level", "loss_ends_level", "str"),
            # Blank means "No" — the Stage Transition screen (2026-10-01,
            # §7.9) is opt-in per stage, so no existing stage shows it until
            # Cameron switches it on.
            ("Show Transition", "show_transition", "str"),
            # Blank means 1. How many distinct characters StageTransition.gd
            # samples from Transition Cast for this stage's transition.
            ("Transition Speaker Count", "transition_speaker_count", "int"),
            # 2026-10-12 (Cameron): Yes = only MPs of the player's own party
            # are drawn for this room (the party caucus). Blank = No.
            ("Own Party Only", "own_party_only", "str"),
            # 2026-10-16 (Cameron): the TV debate's line rises. Each turn the
            # threshold goes up by a random whole number from Min to Max
            # (inclusive); Cap is the highest it may ever reach (blank =
            # Bar max). Blank Min and Max = the line never moves (the old
            # rule). Survival bar only.
            ("Threshold Rise Min", "threshold_rise_min", "int"),
            ("Threshold Rise Max", "threshold_rise_max", "int"),
            ("Threshold Cap", "threshold_cap", "int"),
            # 2026-10-18: how many units of the game clock finishing this stage
            # costs (blank = 1). Never shown to the player.
            ("Time Units", "time_units", "int"),
            # 2026-10-23: name awareness a WIN of this stage earns (blank = 0).
            ("Win ΔDistrict Awareness", "win_delta_awareness_district", "int"),
            ("Win ΔNational Awareness", "win_delta_awareness_national", "int"),
            # 2026-10-18: the stage whose background picture this stage uses
            # when it has none of its own (a Town Hall about one bill uses
            # ST05's). Blank = its own ID only.
            ("Background ID", "background_id", "str"),
            # Which kind of room this is (2026-12-07; every battle room since 2026-12-24). The vote reading counts Committee, Caucus
            # and Floor Debate; backings and awareness effects name a type (TYPE:Town Hall) instead of listing rooms.
            ("Stage Type", "stage_type", "str"),
            # 2026-12-24: which committee a Committee room is (Finance, Agriculture ...), for backings that belong to one (COMMITTEE:Finance).
            ("Committee", "committee", "str"),
            # What winning this room does to an alignment bar, for a player who argued for or against its topic ("BR01 +4").
            ("Bar Effects (Support)", "bar_effects_support", "target_delta_list"),
            ("Bar Effects (Oppose)", "bar_effects_oppose", "target_delta_list"),
            # 2026-12-15 (Cameron): blank = always plays; `lean_against_party` = plays only when the player's lean on the level's bill
            # opposes their party's line (a whip fight inside a bill level). PlaysIf.gd; the exporter checks the word.
            ("Plays If", "plays_if", "str"),
            # 2026-12-19 (Cameron): blank = an ordinary room. A number (1 to 100) makes it a lobbyist room that keeps playing after the
            # threshold is reached; finishing it with the bar at or above that percentage of its maximum flips one vote to the player.
            ("Flip Vote At (% of bar)", "flip_vote_pct", "int"),
        ],
    },
    "Cards": {
        "out": "cards.json",
        "key": "card_id",
        "id_pattern": r"^C\d+$",
        # The card sheet was replaced wholesale on 2026-09-21 with Cameron's
        # 54-card slate. Gone with it: "Upgrade (+)" (the game has no upgrade
        # mechanic, so every card stands on its printed values), and the
        # Power Score / Power per Cost / Balance flag columns, which were
        # the balancing model's working-out rather than card data. They live
        # in design/CoP_Cards.xlsx if the model is ever revisited.
        #
        # "XP to unlock" is optional: the economy is being priced by
        # playtest rather than by the sheet, so a missing column is fine.
        "optional": ["XP to unlock", "Special", "Special value", "Special note",
                     "Discard To Play", "Discard For Draw", "Party", "Party Step", "One Use", "Once A Turn", "Giver Line"],
        "columns": [
            ("Card ID", "card_id", "id"),
            ("Name (EN)", "name_en", "str"),
            ("Name (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Suit (Element)", "suit", "str"),
            ("Suit (JP)", "suit_jp", "str"),
            ("Type", "type", "str"),
            ("Cost (持ち時間)", "cost", "int"),
            ("Self +", "self_plus", "int"),
            ("Opp −", "opp_minus", "int"),
            ("Guard", "guard", "int"),
            ("Draw", "draw", "int"),
            ("Gaffe +/−", "gaffe", "int"),
            ("Target segment", "target_segment", "str"),
            ("Effect text", "effect_text", "str"),
            ("Tier", "tier", "str"),
            ("XP to unlock", "xp_to_unlock", "int"),
            ("Special", "special", "str"),
            ("Special value", "special_value", "num"),
            ("Special note", "special_note", "str"),
            # 2026-10-21: how many OTHER cards from hand the player discards to
            # play this card (cost), or discards as part of its effect before
            # the Draw column's cards are drawn. Blank = 0.
            ("Discard To Play", "discard_to_play", "int"),
            ("Discard For Draw", "discard_for_draw", "int"),
            # 2027-01-01 (Cameron): a card a party gives. Party is the party's ID; Party Step is how it is earned (Directive, Votes or
            # Opinion). One Use: gone once played. Once A Turn: cannot be played twice in a turn. Blank = an ordinary card.
            ("Party", "party", "str"),
            ("Party Step", "party_step", "str"),
            ("One Use", "one_use", "str"),
            ("Once A Turn", "once_a_turn", "str"),
            ("Giver Line", "giver_line", "str"),   # what the whip or the party's leader says when they hand the card over
        ],
    },
    "Modifiers": {
        "out": "modifiers.json",
        "key": "mod_id",
        "id_pattern": r"^M\d+$",
        "columns": [
            ("Mod ID", "mod_id", "id"),
            ("Name (EN)", "name_en", "str"),
            ("Name (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            # One or more SGxx (Segments) / BOxx (Boosters) IDs — "SG03" or
            # "SG03; BO04" — check each one's own prefix before looking it
            # up. Not every modifier has a trigger at all.
            ("Trigger segment or booster", "trigger_segment_or_booster", "id_list"),
            # Written as a whole number (15 means 15%), unlike the Stages
            # tab's "pct" columns — "num" here so the fraction warning
            # doesn't fire on every row.
            ("Trigger min %", "trigger_min_pct", "num"),
            ("Effect", "effect", "str"),
            ("Reputation cost to activate", "reputation_cost", "int"),
            ("Jiban cost to activate", "jiban_cost", "int"),
            ("Funds (Yen) cost to activate", "funds_cost", "int"),
            # Effect is display-only prose (CLAUDE.md §6). Effect Type is the
            # closed dispatch enum; read Target/Value per the type. See the
            # Claude Code data guide, Part 2.1.
            ("Effect Type", "effect_type", "str"),
            ("Effect Target", "effect_target", "str"),
            ("Effect Value", "effect_value", "num"),
            # 2026-10-18: units of the game clock the backing lasts once bought
            # (blank = permanent).
            ("Duration Units", "duration_units", "int"),
            # 2026-10-23: standing needed to buy this backing (blank = the flat 60).
            ("Required Standing", "required_standing", "int"),
            # 2026-12-24 (Cameron, M30): a second thing a RESOURCE_BONUS_ON_WIN backing pays, by the same target words.
            ("Second Effect Target", "second_effect_target", "str"),
            ("Second Effect Value", "second_effect_value", "num"),
            ],
        "optional": ["Duration Units", "Second Effect Target", "Second Effect Value"],
    },
    "Boosters": {
        "out": "boosters.json",
        "key": "booster_id",
        "id_pattern": r"^BO\d+$",
        "columns": [
            ("Booster ID", "booster_id", "id"),
            ("Organization (EN)", "name_en", "str"),
            ("Organization (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Tier", "tier", "str"),
            ("Linked modifiers", "linked_modifiers", "list"),
            # How warm this organisation is to a brand-new legislator, 0-100
            # (data/booster_standing.json's own "min"/"max"). Blank (2026-09-28,
            # Cameron's to write) falls back to booster_standing.json's flat
            # "start" — GameState.reset_booster_standing() reads this column
            # first, per booster, before the flat default.
            ("Starting Standing", "starting_standing", "int"),
            # Party-tier organizations only (2026-10-18): how hard this body
            # reacts when a bill goes for or against the player's party.
            # Blank = 1.0 (RunParties._apply_party_tier_lean()).
            ("Party Lean Multiplier", "party_lean_multiplier", "num"),
            # 2026-10-18: every organization's own settling-back rate, a
            # percent of its distance from its starting standing per level.
            # Blank = booster_standing.json's decay_percent.
            ("Decay Percent", "decay_percent", "num"),
        ],
    },
    # National Assembly Floor Voting (ST23, 2026-09-26): the six real-world
    # parties, their official colours, and (once Cameron fills it in) which
    # Opponents-tab row is each one's leader for that stage's portrait and
    # cue. Party Name must match the free-text "Party" column on Opponents/
    # Player exactly — checked below.
    "Parties": {
        "out": "parties.json",
        "key": "party_id",
        "id_pattern": r"^PT\d+$",
        "columns": [
            ("Party ID", "party_id", "id"),
            ("Party Name", "name", "str"),
            ("R", "r", "int"),
            ("G", "g", "int"),
            ("B", "b", "int"),
            # Blank until Cameron casts one — never guessed at (CLAUDE.md
            # §4: never invent canon characters). A blank leader is a
            # generic placeholder on screen, the same bargain every other
            # missing-art/missing-cast slot in this project gets.
            ("Leader Opp ID", "leader_opp_id", "str"),
            # The real Sep-18 session of parliament (2026-09-26, Cameron —
            # an earlier May-18 snapshot he sent was a prior, superseded
            # session). Fixed per party across every bill, not re-rolled per
            # vote — see the open question in the 2026-09-26 changelog entry,
            # now answered. Sums to CLAUDE.md §4's 101 seats.
            ("Seats", "seats", "int"),
            # The Floor Vote influence swing's own per-party override
            # (2026-09-28, §7.7): % of this party's own seats immune to the
            # swing. Blank falls back to balance.json's own flat
            # "vote_swing_resistance_default". Filling this in is Cameron's
            # own political-characterization call, the same bargain
            # Boosters' Starting Standing column already keeps.
            ("Vote Resistance", "vote_resistance", "int"),
            # The Floor Vote's party discs (P14, 2026-11-20, Cameron): the initials and the Japanese name. The disc shows the
            # leader's portrait when there is one, else a colour disc holding the Japanese name's first character, with the
            # initials small beside it, so English stays next to the Japanese.
            ("Short Name", "short_name", "str"),
            ("Japanese Name", "japanese_name", "str"),
            # Whip scenes (P15, 2026-11-23, Cameron): the party whips by Party support band (Rules whip_bands). The party leader is
            # the Leader Opp ID above. Each must be an opponent; a blank cell is checked only when a whip scene needs it.
            ("Assistant Whip Opp ID", "assistant_whip_opp_id", "str"),
            ("Deputy Whip Opp ID", "deputy_whip_opp_id", "str"),
            ("Chief Whip Opp ID", "chief_whip_opp_id", "str"),
        ],
        "optional": ["Assistant Whip Opp ID", "Deputy Whip Opp ID", "Chief Whip Opp ID"],
    },
    # One row per bill for National Assembly Floor Voting (ST23) — the
    # bill's own name, its scroll text, and the favorability swing each
    # disposition earns once the vote resolves. Bill ID (BIxx) is its own
    # namespace, separate from Level ID (2026-09-26, Cameron — reusing LVxx
    # as the bill's own key conflated "the bill" with "the level").
    #
    # A level names its own bill directly in one of its "Stage ID for Part N"
    # cells — a BIxx value there stands in for playing ST23 with that bill,
    # the same slot series every other room uses (2026-09-27 pull: Cameron's
    # own levels put "BI01" where another row would put "ST05"). There is no
    # Level ID column here any more; the link runs level -> bill, not bill ->
    # level, resolved by BattleSetup.build_stage_for_slot() and cross-checked
    # below rather than in DataDB (see get_floor_vote()'s own comment).
    "Floor Vote Bills": {
        "out": "floor_vote_bills_raw.json",
        "key": "bill_id",
        "id_pattern": r"^BI\d+$",
        "columns": [
            ("Bill ID", "bill_id", "id"),
            ("Bill Name (EN)", "bill_name", "str"),
            ("Bill Description (EN)", "bill_description", "str"),
            ("Favorability Delta (Supportive)", "favorability_delta_supportive", "int"),
            ("Favorability Delta (Opposed)", "favorability_delta_opposed", "int"),
            ("Favorability Delta (Neutral)", "favorability_delta_neutral", "int"),
            # A bonus on top of the ordinary favorability deltas above,
            # applied only when the Floor Vote influence swing actually
            # flips this bill's own pass/fail outcome (2026-09-28, §7.7).
            # Blank means no bonus — most bills will have none.
            ("Influence Bonus (Reputation)", "influence_bonus_reputation", "int"),
            ("Influence Bonus (Party support)", "influence_bonus_party_support", "int"),
            # Optional (2026-10-15): Majority (blank = Majority) or Supermajority.
            # A Supermajority bill needs Balance's supermajority_percent of the
            # whole house to pass.
            ("Vote Requirement", "vote_requirement", "str"),
            # Optional (2026-10-18): the party whose bill this is (a PTxx) and an
            # override for who counts as the bill's supporters (+) and
            # opponents (-), e.g. "BO28+; BO29+; BO15-". Blank override means
            # the stakeholders are read off the bill's Passed Law Effects row.
            ("Proponent Party", "proponent_party", "str"),
            ("Stakeholders Override", "stakeholders_override", "str"),
            # The "Read the bill" dossier on the stance screen (2026-11-04,
            # Cameron). Each is optional prose; a blank cell skips its line.
            ("Who Gains", "who_gains", "str"),
            ("Who Pays", "who_pays", "str"),
            ("Case For", "case_for", "str"),
            ("Case Against", "case_against", "str"),
            ("Main Risk", "main_risk", "str"),
            ("Middle Ground", "middle_ground", "str"),
            # P15 (2026-11-23, Cameron): the Decision! scene whose Vote Bill this is. The scene's Vote Bill and this cell name each
            # other (the exporter checks both), so a story vote is described in one place and linked from the other.
            ("Decision Scene", "decision_scene", "str"),
            # The Amendment Debate (2026-12-23, Cameron): what the player may table before the bill's floor debate, in one sentence, and the
            # room it is argued in. Both blank = no amendment. The parties' amended votes are on Floor Vote Party Positions.
            ("Amendment Text", "amendment_text", "str"),
            ("Amendment Stage", "amendment_stage", "str"),
        ],
        "optional": ["Proponent Party", "Stakeholders Override", "Who Gains", "Who Pays",
                     "Case For", "Case Against", "Main Risk", "Middle Ground", "Decision Scene",
                     "Amendment Text", "Amendment Stage"],
    },
    # Six rows per bill above (one per party) — folded into that bill's own
    # "positions" list by fold_floor_votes() below, the same
    # bill-plus-positions shape Question Themes folds into each question.
    "Floor Vote Party Positions": {
        "out": "floor_vote_positions_raw.json",
        # No single-column unique key — one row per (Bill ID, Party ID)
        # pair, folded into its bill's own "positions" list below.
        "columns": [
            ("Bill ID", "bill_id", "str"),
            ("Party ID", "party_id", "str"),
            ("Votes Yes", "votes_yes", "int"),
            ("Votes No", "votes_no", "int"),
            ("Votes Abstain", "votes_abstain", "int"),
            ("Disposition", "disposition", "str"),
            ("Cue Text", "cue_text", "str"),
            # Optional (2026-10-14): how much the bill matters to this party,
            # from party issue salience. Blank = no scaling.
            ("Salience", "salience", "int"),
            # Where the party stands once the bill's amendment has carried (2026-12-23). Blank = the bill has no amendment.
            ("Amended Yes", "amended_yes", "int"),
            ("Amended No", "amended_no", "int"),
            ("Amended Abstain", "amended_abstain", "int"),
            ("Amended Disposition", "amended_disposition", "str"),
            ("Amended Cue Text", "amended_cue_text", "str"),
        ],
        "optional": ["Amended Yes", "Amended No", "Amended Abstain", "Amended Disposition", "Amended Cue Text"],
    },
    # The Floor Vote influence swing's own gate (2026-09-28, §7.7): which
    # meta values or booster standings count as "trigger variables", each
    # switched on or off and given its own threshold — every ENABLED row
    # must clear its own bar, a hard AND-gate. Cameron adds/removes rows or
    # flips Enabled to change which variables count without touching code —
    # see VoteInfluence.gd. optional_sheet: True the same way Office
    # Ticker/Level Intro Cues are, since it's new enough that an older
    # workbook re-upload wouldn't have it yet.
    #
    # "Applies To Parties" (2026-10-02) scopes a row to one or more parties
    # instead of the whole chamber — blank still means every party, so a
    # pre-existing unscoped row's behavior never changes. It's in "optional"
    # (not just the sheet) because Cameron is adding this specific column to
    # the tab himself on his own timeline; until it lands, every row reads
    # as blank/unscoped, which is this feature's own "nothing written yet"
    # default — see VoteInfluence.gate_passed()'s own party_id parameter.
    "Vote Influence Triggers": {
        "out": "vote_influence_triggers.json",
        "optional_sheet": True,
        "optional": ["Applies To Parties"],
        "columns": [
            ("Variable", "variable", "str"),
            ("Enabled", "enabled", "str"),
            ("Threshold", "threshold", "int"),
            ("Applies To Parties", "applies_to_parties", "id_list"),
        ],
    },
    # What a name-awareness level does (2026-10-23, Cameron): one row per effect,
    # each tied to one meter (District or National), a condition and a number.
    # See AwarenessEffects.gd. Blank-tolerant: no rows, no effects.
    "Awareness Effects": {
        "out": "awareness_effects.json",
        "optional_sheet": True,
        "optional": ["Once Per"],
        "columns": [
            ("Effect ID", "effect_id", "str"),
            ("Meter", "meter", "str"),
            ("Condition", "condition", "str"),
            ("Threshold", "threshold", "int"),
            ("Effect Type", "effect_type", "str"),
            ("Target", "target", "str"),
            ("Value", "value", "int"),
            ("Timing", "timing", "str"),
            ("Stacking", "stacking", "str"),
            ("Note", "note", "str"),
            # P21 (2026-11-26): `week` (default) or `month`: an effect that pays at most once per calendar month (the District 80 coupon).
            ("Once Per", "once_per", "str"),
        ],
    },
    # Events (2026-10-23, Cameron): a screen of flavor text and fixed choices
    # with variable rewards, bought (Buyable) or arriving on their own
    # (Random). Choices live in Event Choices. See EventEngine.gd.
    "Events": {
        "out": "events.json",
        "optional_sheet": True,
        "columns": [
            ("Event ID", "event_id", "str"),
            ("Title", "title", "str"),
            ("Flavor Text", "flavor", "str"),
            ("Trigger", "trigger", "str"),
            ("Available", "available", "str"),
            ("Hours", "hours", "int"),
            ("Cost (Funds)", "cost_funds", "int"),
            ("Cost (XP)", "cost_xp", "int"),
            ("Weight", "weight", "int"),
            ("Cooldown Hours", "cooldown_hours", "int"),
            ("Min District Awareness", "min_district_awareness", "int"),
            ("Min National Awareness", "min_national_awareness", "int"),
            ("Image", "image", "str"),
            ("Needs Dues Owed", "needs_dues_owed", "str"),
            ("On Date", "on_date", "str"),
            ("Speaker Title", "speaker_title", "str"),
            # 2026-10-30: the seasons an event can be arranged or arrive in
            # (rules.json "seasons"; blank = all year).
            ("Seasons", "seasons", "id_list"),
            # 2026-11-20 (two offices): Capitol, District or Either (blank means Either).
            ("Location", "location", "str"),
            # 2026-11-20 (slice 5): the place types its text asks for ("harbor; festival"). A protagonist whose
            # district lacks one never draws the event.
            ("Needs Place", "needs_place", "id_list"),
            # 2026-11-21 (Cameron): up to two organizations that LEAD the event, shown with their icons on its card. A lead is an
            # organization the event's own text names, usually the one bringing the issue forward; an organization that only has a
            # passive plus or minus from a choice is not a lead. Blank = no lead.
            ("Lead Organizations", "lead_organizations", "id_list"),
            # 2026-12-15 (Version C): "BI58 passed" or "BI58 failed": the event is offered only once the statute book holds that result.
            ("After Law", "after_law", "str"),
            # 2026-12-20 (Cameron): "No" or a number of repeats (blank = once for a Random event, unlimited otherwise); the dates
            # "YYYY.MM.DD to YYYY.MM.DD" between which it can arrive; the weeks that must pass between showings.
            ("Is Repeatable", "is_repeatable", "str"),
            ("Activation Duration", "activation_duration", "str"),
            ("Repeat Duration Gap", "repeat_gap_weeks", "int"),
        ],
        "optional": ["Seasons", "Location", "Needs Place", "Lead Organizations", "After Law", "Is Repeatable", "Activation Duration", "Repeat Duration Gap"],
    },
    "Event Choices": {
        "out": "event_choices.json",
        "optional_sheet": True,
        "columns": [
            ("Event ID", "event_id", "str"),
            ("Choice", "choice", "str"),
            ("Choice Text", "choice_text", "str"),
            ("Result Text", "result_text", "str"),
            ("Funds Cost", "funds_cost", "int"),
            ("Funds Δ", "funds_delta", "range"),
            ("XP Δ", "xp_delta", "range"),
            ("Constituency support Δ", "constituency_delta", "range"),
            ("Reputation Δ", "reputation_delta", "range"),
            ("Party support Δ", "party_support_delta", "range"),
            ("District Awareness Δ", "district_delta", "range"),
            ("National Awareness Δ", "national_delta", "range"),
            ("Rewards", "rewards", "target_delta_list"),
            ("Unlocks Level", "unlocks_level", "str"),
            ("Dues Δ", "dues_delta", "range"),
            # 2026-10-31: a level this choice starts (an Event Only level). The
            # player sees its briefing first and may go back to the event.
            ("Starts Level", "starts_level", "str"),
            # 2026-10-31: what the choice costs on the spot (Commitments.gd).
            ("Commitment", "commitment", "commitment_list"),
            # 2026-10-31 (Cameron, EV65): what keeping or breaking this choice's
            # promise does, replacing the Balance defaults. "BO28 +1; BO15 +2;
            # National +1; Reputation +1". Blank = the defaults.
            ("Promise Kept", "promise_kept", "promise_effects"),
            ("Promise Broken", "promise_broken", "promise_effects"),
            # The line shown when the promise is kept. Blank = a short flash.
            ("Promise Kept Text", "promise_kept_text", "str"),
            # 2026-11-16 (Cameron): the staff role this choice hands the job to,
            # and how many blocks of that person's day it takes (blank = the
            # event's hours). StaffTasks.delegate_fit() says how well each person does it.
            ("Delegate Role", "delegate_role", "str"),
            ("Delegate Hours", "delegate_blocks", "int"),
            # 2026-11-16 (Cameron): this choice changes the task pool of the next
            # day(s): a task family (or MAX for the day's maximum), the change
            # (+/-), and for how many days' pools (blank = 1).
            ("Task Pool Family", "task_pool_family", "str"),
            ("Task Pool Change", "task_pool_change", "int"),
            ("Task Pool Days", "task_pool_days", "int"),
            # 2026-11-20 (two offices): Capitol, District or Either (blank means Either).
            ("Location", "location", "str"),
            # P20 (2026-11-26, Cameron): the campaign. Campaign Fund Delta moves the campaign fund (a cost is negative); Donate Funds moves that
            # many of the player's Funds into it; Lend Campaign Staff Weeks lends a free campaign staff member for that many weeks; Favor Owed
            # (Y) notes that the colleague of the scene now owes the player; Needs hides the choice unless every condition holds.
            ("Campaign Fund Delta", "campaign_fund_delta", "int"),
            ("Donate Funds", "donate_funds", "int"),
            ("Lend Campaign Staff Weeks", "lend_weeks", "int"),
            ("Favor Owed", "favor_owed", "str"),
            ("Needs", "needs", "id_list"),
            # 2026-12-17 (Cameron): links to other mechanics. Accusation is a hand-made claim (H09) the choice lodges; Staff Loyalty changes
            # every hired person's Loyalty (see EventLinks.gd).
            ("Accusation", "accusation", "str"),
            ("Staff Loyalty", "staff_loyalty", "int"),
            ("Staff Loyalty Who", "staff_loyalty_who", "str"),
            ("Bar Effects", "bar_effects", "target_delta_list"),   # 2026-12-24: "BR02 +1", what the choice does to an alignment bar
        ],
        "optional": ["Starts Level", "Commitment", "Promise Kept", "Promise Broken", "Promise Kept Text",
                     "Delegate Role", "Delegate Hours",
                     "Task Pool Family", "Task Pool Change", "Task Pool Days", "Location",
                     "Campaign Fund Delta", "Donate Funds", "Lend Campaign Staff Weeks", "Favor Owed", "Needs",
                     "Accusation", "Staff Loyalty", "Staff Loyalty Who", "Bar Effects"],
    },
    # Decision scenes (2026-11-21, Cameron): the calendar's own DECISION! moments. A scene names the event that holds its title,
    # flavor, choices and effects, says whether it is Mandatory (opens by itself and moves you) or Optional (opened from the Events
    # screen inside a window), who speaks and which picture it wears. Follow-ups (Follows, Delay, Follow If) and what a scene starts
    # (Activates) come in later phases. See design/proposals/DECISION_SCENES_SCHEME_2026-11-21.md and DecisionScenes.gd.
    "Decision Scenes": {
        "out": "decision_scenes.json",
        "optional_sheet": True,
        "columns": [
            ("Scene ID", "scene_id", "str"),
            ("Event ID", "event_id", "str"),
            ("Kind", "kind", "str"),
            ("Opens", "opens", "str"),
            ("Closes", "closes", "str"),
            ("Office", "office", "str"),
            ("Speaker", "speaker", "str"),
            ("Second Speaker", "second_speaker", "str"),
            ("Speaker Face", "speaker_face", "str"),
            ("Scene Picture", "scene_picture", "id_list"),
            ("Follows", "follows", "str"),
            ("Delay", "delay", "int"),
            ("Follow If", "follow_if", "id_list"),
            ("Activates", "activates", "str"),
            ("Notes", "notes", "str"),
            # P15 (2026-11-23, Cameron). Whip Bill: a Floor Votes bill; the scene is a whip scene. Whip Line: Aye or Nay when the
            # whip asks a fixed answer (blank = the player's party's own line on the Whip Bill). Minister: an opponent for the
            # 90-97 Party support band. Vote Bill: the Floor Vote the scene ends in. Max Follow-Ups: an approved longer chain
            # (first scene only). Must End By: no vote scene of the chain may fall after this date (first scene only).
            ("Whip Bill", "whip_bill", "str"),
            ("Whip Line", "whip_line", "str"),
            ("Minister", "minister", "str"),
            ("Vote Bill", "vote_bill", "str"),
            ("Max Follow-Ups", "max_follow_ups", "int"),
            ("Must End By", "must_end_by", "str"),
            # P20 (2026-11-26, Cameron): Card is Decision (default) or Campaign (the CAMPAIGN MOMENT! card). A Random scene is drawn by Weight
            # (Weight Late during mustering and the campaign); Repeat (Y) lets it come again after Cooldown Weeks; Phase limits it to phases of
            # the election cycle; Needs holds it back until every condition is true.
            ("Card", "card", "str"),
            ("Weight", "weight", "int"),
            ("Weight Late", "weight_late", "int"),
            ("Repeat", "repeat", "str"),
            ("Cooldown Weeks", "cooldown_weeks", "int"),
            ("Phase", "phase", "id_list"),
            ("Needs", "needs", "id_list"),
            # 2026-12-15 (Version C): "BI58 passed" or "BI58 failed": a Mandatory scene with no Opens and no Follows that comes Delay days
            # after the law was decided (the bill's own result, so a bill level's vote can start a Scandal! or a follow-up).
            ("After Law", "after_law", "str"),
            # 2026-12-25 (Cameron): the protagonists (PC01 to PC04) whose story the scene belongs to; blank means everyone's.
            ("Protagonist", "protagonist", "id_list"),
        ],
        "optional": ["Protagonist", "Whip Bill", "Whip Line", "Minister", "Vote Bill", "Max Follow-Ups", "Must End By",
                     "Card", "Weight", "Weight Late", "Repeat", "Cooldown Weeks", "Phase", "Needs", "After Law"],
    },
    # P20 (2026-11-26, Cameron): the election cycles. Banners < Campaign Open < Election Day (YYYY.MM.DD). Exactly one cycle may have Player Runs N,
    # and it is the last: the player steps aside and the run ends on its Election Day.
    # P21 phase C (2026-11-26, Cameron): which organizations each segment is made of and the suit that moves it. An organization may be in several segments.
    # Party Weekly Targets (2026-11-29, Cameron): at each week's start the party whip sets one Directive, a target opinion movement for one
    # organization; by the week's end the movement is met (Reward) or missed (Penalty). A row is one party's Directive for one organization.
    "Party Weekly Targets": {
        "out": "party_weekly_targets.json",
        "optional_sheet": True,
        "columns": [
            ("Party ID", "party_id", "id"),
            ("Booster ID", "booster_id", "id"),
            ("Booster Name", "booster_name", "str"),
            ("Directive Cue", "directive_cue", "str"),
            ("Trigger Opinion Range Threshold", "range", "str"),
            ("Target Opinion Change at end of week", "target_change", "int"),
            ("Reward", "reward", "target_delta_list"),
            ("Penalty", "penalty", "target_delta_list"),
        ],
    },
    # P21 phase D (2026-11-26, Cameron): the Rumor! and Scandal! pool. Who accuses (Accusers), what is claimed (Claims) and who prints it (Outlets).
    # See design/proposals/P21D_WORKBOOK_TABS.md for what each column means. The tabs may be empty: nothing draws from them until phase D is built.
    "Accusers": {
        "out": "accusers.json",
        "key": "accuser_id",
        "id_pattern": r"^AC\d+$",
        "optional_sheet": True,
        "optional": ["Gender", "Title", "Group (EN)", "Tracked Org ID", "Name (JP)", "Romaji", "Group (JP)", "Region", "Manner"],
        "columns": [
            ("ID", "accuser_id", "id"),
            ("Accuser (EN)", "accuser", "str"),
            ("Gender", "gender", "str"),
            ("Title", "title", "str"),
            ("Group (EN)", "group", "str"),
            ("Tracked Org ID", "tracked_org", "str"),
            ("Name (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Group (JP)", "group_jp", "str"),
            ("Region", "region", "str"),
            ("Manner", "manner", "str"),
        ],
    },
    "Claims": {
        "out": "claims.json",
        "key": "claim_id",
        "id_pattern": r"^[RSH]\d+$",
        "optional_sheet": True,
        "optional": ["Claim (EN)", "Fits", "Target", "Source", "Note", "Accuser", "Story (EN)"],
        "columns": [
            ("ID", "claim_id", "id"),
            ("Kind", "kind", "str"),
            ("Claim (EN)", "claim_en", "str"),
            ("Fits", "fits", "id_list"),
            ("Target", "target", "str"),
            ("Source", "source", "str"),
            ("Note", "note", "str"),
            # 2026-12-15: an Accusers ID (AC17). A Hand-made claim with one is always spoken by that person, not drawn from the pool.
            ("Accuser", "accuser", "str"),
            # 2026-12-29: how the claim spread, 60 to 80 words, with the same slots as the claim. Blank = the card shows the claim alone.
            ("Story (EN)", "story", "str"),
        ],
    },
    "Outlets": {
        "out": "outlets.json",
        "key": "outlet_id",
        "id_pattern": r"^PR\d+$",
        "optional_sheet": True,
        "optional": ["Reach", "Lodges", "Note", "Manner"],
        "columns": [
            ("ID", "outlet_id", "id"),
            ("Outlet (EN)", "outlet", "str"),
            ("Reach", "reach", "str"),
            ("Lodges", "lodges", "str"),
            ("Note", "note", "str"),
            ("Manner", "manner", "str"),
        ],
    },
    "Segment Map": {
        "out": "segment_map.json",
        "key": "segment_id",
        "id_pattern": r"^SG\d+$",
        "optional_sheet": True,
        "columns": [
            ("Segment ID", "segment_id", "id"),
            ("Suit", "suit", "str"),
            ("Organizations", "organizations", "id_list"),
        ],
    },
    # The street campaign (2026-12-26, Cameron). Rivals: the five people who contest each protagonist's seat, whose strength rises and falls all
    # term (RivalStrength). Drive Areas and Drive Sites: the districts' areas and the places in them, outside the ordinary levels (his ruling).
    # Times of Day and the two weather tabs: the hour and the sky a street outing meets. Checked by check_street_campaign().
    "Rivals": {
        "out": "rivals.json", "key": "rival_id", "id_pattern": r"^RV\d+$", "optional_sheet": True, "optional": ["Party ID", "Name (JP)", "Note"],
        # Suit 1 to 3: how the rival argues in the campaign's debate (the general opponent lines of those suits).
        "columns": [
            ("Rival ID", "rival_id", "id"), ("Name", "name", "str"), ("Name (JP)", "name_jp", "str"), ("Gender", "gender", "str"),
            ("Party", "party", "str"), ("Party ID", "party_id", "str"), ("Protagonist", "protagonist", "str"),
            ("Usual Strength", "usual", "int"), ("Lowest", "lowest", "int"), ("Highest", "highest", "int"),
            ("About", "about", "str"), ("Concedes", "concedes", "str"), ("Wins", "wins", "str"),
            ("Suit 1", "suit_1", "str"), ("Suit 2", "suit_2", "str"), ("Suit 3", "suit_3", "str"),
        ],
    },
    "Drive Areas": {
        "out": "drive_areas.json", "key": "area_id", "id_pattern": r"^AR\d+$", "optional_sheet": True, "optional": ["Note"],
        "columns": [
            ("Area ID", "area_id", "id"), ("Area", "name", "str"), ("Protagonist", "protagonist", "str"), ("Drive Hours", "hours", "int"),
            ("Sites", "sites", "list"), ("Visitor Pool", "pool", "list"), ("Starting Warmth", "starting_warmth", "int"),
        ],
    },
    "Drive Sites": {
        "out": "drive_sites.json", "key": "site_id", "id_pattern": r"^DR\d+$", "optional_sheet": True, "optional": ["Note"],
        "columns": [
            ("Site ID", "site_id", "id"), ("Name on the Sign", "name", "str"), ("Kind", "kind", "str"), ("Area ID", "area_id", "str"),
            ("Noise Limit", "noise_limit", "int"), ("Visitors", "visitors", "int"), ("Regulars", "regulars", "list"),
            ("Best Times", "best_times", "list"), ("Shelter", "shelter", "str"),
        ],
    },
    "Site Kinds": {
        "out": "site_kinds.json", "key": "kind", "optional_sheet": True, "optional": ["Winter Picture", "Note"],
        "columns": [("Kind", "kind", "id"), ("Picture", "picture", "str"), ("Winter Picture", "winter_picture", "str")],
    },
    "Street Questions": {
        "out": "street_questions.json", "key": "question_id", "optional_sheet": True, "optional": ["Organization", "Note"],
        "columns": [("Question ID", "question_id", "id"), ("Organization", "organization", "str")],
    },
    "Times of Day": {
        "out": "times_of_day.json", "key": "time_id", "optional_sheet": True, "optional": ["Lowest Staff Tier"],
        "columns": [
            ("Time ID", "time_id", "id"), ("Time", "name", "str"), ("Clock", "clock", "str"), ("Lowest Staff Tier", "staff_tier", "int"),
            ("Pavement Seconds", "pavement_seconds", "float"), ("New Person Seconds", "arrival_seconds", "float"), ("Patience Seconds", "patience_seconds", "float"),
            ("One In Asks", "one_in_asks", "int"), ("Speech Questions", "speech_questions", "int"), ("Speech Start Crowd", "speech_start", "int"),
            ("Speech New People", "speech_new", "int"), ("Hours", "hours", "int"),
        ],
    },
    # What a line said for a crowd becomes in a small room (2026-12-26); which rooms are small is the Rules row private_room_types.
    "Private Wordings": {
        "out": "private_wordings.json", "key": "wording_id", "id_pattern": r"^PW\d+$", "optional_sheet": True, "optional": ["Note"],
        "columns": [("Wording ID", "wording_id", "id"), ("In Public", "public", "str"), ("In A Private Room", "private", "str"), ("Note", "note", "str")],
    },
    "Weather by Season": {
        "out": "weather_seasons.json", "key": "row_id", "id_pattern": r"^WX\d+$", "optional_sheet": True,
        "columns": [
            ("Row ID", "row_id", "id"), ("Season", "season", "str"), ("Months", "months", "list"), ("Weather", "weather", "str"), ("Chance", "chance", "int"),
        ],
    },
    "Weather Effects": {
        "out": "weather_effects.json", "key": "weather_id", "optional_sheet": True, "optional": ["At Lunch", "After Dark", "After Dark Months", "Hides Groups", "Cold"],
        "columns": [
            ("Weather ID", "weather_id", "id"), ("Weather", "name", "str"), ("Open Crowd", "open_crowd", "int"), ("Sheltered Crowd", "sheltered_crowd", "int"),
            ("Open Patience", "open_patience", "int"), ("Leave Back Row", "leave_back", "int"), ("At Lunch", "at_lunch", "str"),
            ("After Dark", "after_dark", "str"), ("After Dark Months", "after_dark_months", "list"), ("Liked Gift Bonus", "liked_bonus", "int"),
            ("Hides Groups", "hides_groups", "str"), ("Cold", "cold", "str"),
        ],
    },
    "Election Cycles": {
        "out": "election_cycles.json",
        "key": "cycle_id",
        "id_pattern": r"^EC\d+$",
        "optional_sheet": True,
        "optional": ["Note"],
        "columns": [
            ("Cycle ID", "cycle_id", "id"),
            ("Banners Date", "banners_date", "str"),
            ("Campaign Open Date", "campaign_open_date", "str"),
            ("Election Day", "election_day", "str"),
            ("Player Runs", "player_runs", "str"),
            ("Note", "note", "str"),
        ],
    },
    # P20: the campaign's own staff pool (never the regular office staff). Prices and rewards are Balance rows (campaign_*), not columns.
    "Campaign Staff": {
        "out": "campaign_staff.json",
        "key": "staff_id",
        "id_pattern": r"^CS\d+$",
        "optional_sheet": True,
        "optional": ["Name JP", "Romaji", "Biography", "Role Flavor Text", "Gift Likes", "Gift Dislikes", "Gift Like Loyalty",
                     "Gift Neutral Loyalty", "Gift Dislike Loyalty", "Note"],
        "columns": [
            ("Staff ID", "staff_id", "id"),
            ("Staff Role", "role", "str"),
            ("Name", "name", "str"),
            ("Name JP", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Starting Tier for Staff Role", "starting_tier", "int"),
            ("Highest Upgradable Tier for Staff Role", "highest_tier", "int"),
            ("Biography", "biography", "str"),
            ("Role Flavor Text", "role_flavor", "str"),
            ("Gift Likes", "gift_likes", "list"),
            ("Gift Dislikes", "gift_dislikes", "list"),
            ("Gift Like Loyalty", "gift_like_loyalty", "int"),
            ("Gift Neutral Loyalty", "gift_neutral_loyalty", "int"),
            ("Gift Dislike Loyalty", "gift_dislike_loyalty", "int"),
            ("Available", "available", "str"),
            ("Note", "note", "str"),
        ],
    },
    # Capitol venues (P16, 2026-11-23, Cameron): the places the player steps out to from the Capitol office. A venue is a place on the map
    # (Capitol Building or Capital Area), an activity is what you do there (one visit costs its hours once), and a venue line is one
    # piece of gossip, people watching or a rhetoric tip dealt each day. See design/proposals/CAPITOL_VENUES_SPEC_2026-11-23.md.
    "Venues": {
        "out": "venues.json",
        "key": "venue_id",
        "id_pattern": r"^VN\d+$",
        "optional_sheet": True,
        "optional": ["Unlock", "Open Days", "Overheard Every"],
        "columns": [
            ("Venue ID", "venue_id", "id"),
            ("Name", "name", "str"),
            ("Name JP", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Zone", "zone", "str"),
            ("Order", "order", "int"),
            ("Icon", "icon", "str"),
            ("Background", "background", "str"),
            ("Blurb", "blurb", "str"),
            ("Open Days", "open_days", "str"),
            ("Unlock", "unlock", "str"),
            ("Overheard Every", "overheard_every", "int"),
        ],
    },
    "Venue Activities": {
        "out": "venue_activities.json",
        "key": "activity_id",
        "id_pattern": r"^(VA|CM)\d+$",   # CM01 to CM04: the Campaign Office's (P20, 2026-11-26)
        "optional_sheet": True,
        "optional": ["Per Day", "Per Week", "Condition Type", "Condition Target", "Condition Op", "Condition Value",
                     "Rewards", "District Awareness Δ", "Staff Hours", "Bonus After Uses", "Bonus Staff Hours", "Result Text", "Chance",
                     "Extra Rewards", "Or XP", "Bar Effects"],
        "columns": [
            ("Activity ID", "activity_id", "id"),
            ("Venue ID", "venue_id", "str"),
            ("Kind", "kind", "str"),
            ("Name", "name", "str"),
            ("Icon", "icon", "str"),
            ("Pool", "pool", "str"),
            ("Hours", "hours", "int"),
            ("Funds", "funds", "int"),
            ("XP", "xp", "int"),
            ("Per Day", "per_day", "int"),
            ("Per Week", "per_week", "int"),
            ("Condition Type", "condition_type", "str"),
            ("Condition Target", "condition_target", "str"),
            ("Condition Op", "condition_op", "str"),
            ("Condition Value", "condition_value", "num"),
            # 2026-11-24: what a costed activity (Kind act) gives. Rewards is standing ("BO20 +2; BO19 +2") or ENERGY (+1 energy next
            # stage); the awareness and staff-hour columns are whole numbers; the bonus gives more staff hours after that many uses.
            ("Rewards", "rewards", "target_delta_list"),
            ("District Awareness Δ", "district_delta", "int"),
            ("Staff Hours", "staff_hours", "int"),
            ("Bonus After Uses", "bonus_after_uses", "int"),
            ("Bonus Staff Hours", "bonus_staff_hours", "int"),
            ("Result Text", "result_text", "str"),
            ("Chance", "chance", "int"),
            ("Extra Rewards", "extra_rewards", "target_delta_list"),
            ("Or XP", "or_xp", "int"),
            ("Bar Effects", "bar_effects", "target_delta_list"),   # 2026-12-24: "BR01 +1", what doing it adds to an alignment bar
        ],
    },
    "Venue Choices": {
        "out": "venue_choices.json",
        "key": "choice_id",
        "id_pattern": r"^VC\d+$",
        "optional_sheet": True,
        "optional": ["Party", "Weight", "Rewards", "Party Opinion", "XP", "Chance", "Extra Rewards", "Extra Party Opinion", "Extra Tip", "Note"],
        "columns": [
            ("Choice ID", "choice_id", "id"),
            ("Venue ID", "venue_id", "str"),
            ("Step", "step", "str"),
            ("Name", "name", "str"),
            ("Blurb", "blurb", "str"),
            ("Party", "party", "str"),
            ("Weight", "weight", "int"),
            ("Rewards", "rewards", "target_delta_list"),
            ("Party Opinion", "party_opinion", "int"),
            ("XP", "xp", "int"),
            ("Chance", "chance", "int"),
            ("Extra Rewards", "extra_rewards", "target_delta_list"),
            ("Extra Party Opinion", "extra_party_opinion", "int"),
            ("Extra Tip", "extra_tip", "str"),
            ("Note", "note", "str"),
        ],
    },
    "Library Documents": {
        "out": "library_documents.json",
        "key": "doc_id",
        "id_pattern": r"^LD\d+$",
        "optional_sheet": True,
        "optional": ["Title JP", "Kicker", "Party", "Unlock Value", "Hint", "Note", "Video"],
        "columns": [
            ("Doc ID", "doc_id", "id"),
            ("Category", "category", "str"),
            ("Order", "order", "int"),
            ("Title", "title", "str"),
            ("Title JP", "title_jp", "str"),
            ("Kicker", "kicker", "str"),
            ("Body", "body", "str"),
            ("Party", "party", "str"),
            ("Unlock", "unlock", "str"),
            ("Unlock Value", "unlock_value", "str"),
            ("Hint", "hint", "str"),
            ("Note", "note", "str"),
            ("Video", "video", "str"),
        ],
    },
    "Area Characters": {
        "out": "area_characters.json",
        "key": "character_id",
        "id_pattern": r"^(VEN|CA|CB|DI)\d+$",
        "optional_sheet": True,
        "optional": ["Name JP", "Romaji", "Title", "Site", "Note", "Days", "Months", "Gender"],
        "columns": [
            ("Character ID", "character_id", "id"),
            ("Name", "name", "str"),
            ("Name JP", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Title", "title", "str"),
            ("Site", "site", "str"),
            ("Note", "note", "str"),
            ("Days", "days", "str"),
            ("Months", "months", "str"),
            # M, F or G (a group or pair): which pronouns a visitor's reaction lines use. Blank reads they/their (2026-12-17).
            ("Gender", "gender", "str"),
        ],
    },
    "Stage Events": {
        "out": "stage_events.json",
        "key": "event_id",
        "id_pattern": r"^SE\d+$",
        "optional_sheet": True,
        "optional": ["Name JP", "Performer", "Blurb", "Note"],
        "columns": [
            ("Event ID", "event_id", "id"),
            ("Name", "name", "str"),
            ("Name JP", "name_jp", "str"),
            ("Kind", "kind", "str"),
            ("Date From", "date_from", "str"),
            ("Date To", "date_to", "str"),
            ("Performer", "performer", "str"),
            ("Blurb", "blurb", "str"),
            ("Note", "note", "str"),
        ],
    },
    "Venue Milestones": {
        "out": "venue_milestones.json",
        "key": "milestone_id",
        "id_pattern": r"^(VN\d+|OFFICE)$",   # the first column is the venue, or OFFICE for the desk (the row's own ID is the second, VMnn)
        "optional_sheet": True,
        "optional": ["Rewards", "District Awareness Δ", "Funds Δ"],
        "columns": [
            # The venue (VN08, VN09, VN05, ...) is the tab's first column since Cameron's 2026-11-29 workbook; the rows still key on the Milestone ID.
            ("Venue ID", "venue_id", "id"),
            ("Milestone ID", "milestone_id", "id"),
            ("Activity ID", "activity_id", "str"),
            ("Count", "count", "int"),
            ("Result Text", "result_text", "str"),
            ("Rewards", "rewards", "target_delta_list"),
            ("District Awareness Δ", "district_delta", "int"),
            ("Funds Δ", "funds_delta", "int"),
        ],
    },
    "Venue Lines": {
        "out": "venue_lines.json",
        "key": "line_id",
        "id_pattern": r"^VL\d+$",
        "optional_sheet": True,
        "optional": ["Topic", "Condition Type", "Condition Target", "Condition Op", "Condition Value", "On Date", "Date From", "Date To",
                     "Seasons", "After Law", "Weight", "Once", "Hint Kind", "Hint Target", "Unlocks Doc", "Effects", "Note (tone)", "Where"],
        "columns": [
            ("Line ID", "line_id", "id"),
            ("Pool", "pool", "str"),
            ("Topic", "topic", "str"),
            ("Speaker", "speaker", "str"),
            ("Text", "text", "str"),
            ("Condition Type", "condition_type", "str"),
            ("Condition Target", "condition_target", "str"),
            ("Condition Op", "condition_op", "str"),
            ("Condition Value", "condition_value", "num"),
            ("On Date", "on_date", "str"),
            ("Date From", "date_from", "str"),
            ("Date To", "date_to", "str"),
            ("Seasons", "seasons", "id_list"),
            ("After Law", "after_law", "str"),
            ("Weight", "weight", "int"),
            ("Once", "once", "str"),
            ("Hint Kind", "hint_kind", "str"),
            ("Hint Target", "hint_target", "str"),
            ("Unlocks Doc", "unlocks_doc", "str"),
            ("Effects", "effects", "str"),
            ("Note (tone)", "note", "str"),
            ("Where", "where", "str"),
        ],
    },
    # Hosted events (2026-10-23, Cameron): the walking tour and the dinner, each
    # three screens of choices (what to do, a policy topic, a modest promise)
    # followed by guest reactions. Options carry tags; organizations like and
    # dislike tags; reactions are scored from that. See HostedEvent.gd.
    "Hosted Events": {
        "out": "hosted_events.json",
        "optional_sheet": True,
        "columns": [
            ("Hosted ID", "hosted_id", "str"),
            ("Item ID", "item_id", "str"),
            ("Title", "title", "str"),
            ("Intro", "intro", "str"),
            ("Image", "image", "str"),
            ("Awareness Meter", "meter", "str"),
            ("Step 1 Prompt", "prompt_1", "str"),
            ("Step 2 Prompt", "prompt_2", "str"),
            ("Step 3 Prompt", "prompt_3", "str"),
            # 2026-11-21 (Cameron): where it can be hosted: Capitol, District or Either (blank means Either). The dinner is the
            # Capitol's and the walking tour the District's; the item that starts it is refused at the other office.
            ("Location", "location", "str"),
            # 2026-12-24 (Cameron): what the last step's promise is about: Bill (a vote on a bill on offer) or Topic (a local topic and
            # one of its solutions). Blank = the step's options as written.
            ("Promise About", "promise_about", "str"),
        ],
        "optional": ["Location", "Promise About"],
    },
    "Event Options": {
        "out": "event_options.json",
        "optional_sheet": True,
        "columns": [
            ("Hosted ID", "hosted_id", "str"),
            ("Step", "step", "int"),
            ("Slot", "slot", "str"),
            ("Option ID", "option_id", "str"),
            ("Choice Text", "choice_text", "str"),
            ("Tags", "tags", "id_list"),
            ("Flavor", "flavor", "str"),
            # 2026-10-31: what a pick costs or owes (step 3's promise), the
            # Event Choices Commitment grammar. Blank = nothing.
            ("Commitment", "commitment", "commitment_list"),
            # 2026-10-31: the line shown when this pick's promise is kept.
            ("Promise Kept Text", "promise_kept_text", "str"),
            # 2026-12-24 (Cameron): the Topics row this promise answers; the tour offers a topic's promises together.
            ("Topic", "topic", "str"),
        ],
        "optional": ["Commitment", "Promise Kept Text", "Topic"],
    },
    "Organization Tastes": {
        "out": "organization_tastes.json",
        "optional_sheet": True,
        "columns": [
            ("Booster ID", "booster_id", "str"),
            ("Likes", "likes", "id_list"),
            ("Dislikes", "dislikes", "id_list"),
        ],
    },
    "Reaction Lines": {
        "out": "reaction_lines.json",
        "optional_sheet": True,
        "columns": [
            ("Level", "level", "str"),
            ("Line", "line", "str"),
        ],
    },
    # The optional cutscene line shown when the influence swing above
    # actually flips a bill's own pass/fail outcome — one row per (Bill ID,
    # Outcome Direction) pair, entirely optional the same way Level Intro
    # Cues is. See VoteInfluenceCues.gd.
    "Vote Influence Cues": {
        "out": "vote_influence_cues.json",
        "optional_sheet": True,
        "columns": [
            ("Bill ID", "bill_id", "str"),
            ("Outcome Direction", "outcome_direction", "str"),
            ("Cue Text", "cue_text", "str"),
        ],
    },
    # Cosmetic packages (2026-09-28): purely decorative bundles the player
    # buys with Funds/XP. A package can carry any subset of its four piece
    # columns blank — an outfit-only, background-only, or music-only pack
    # is the same row shape as a full bundle. Outfit/Background Variant are
    # filename suffix tokens ArtLoader threads in as a new candidate axis
    # (CosmeticPieces.gd, ArtLoader.gd); the two Music Sound columns name
    # sounds.json keys Audio.play_music() substitutes in — see Audio.gd.
    # optional_sheet: True, the same bargain every recently-added tab gets,
    # since an older re-uploaded workbook wouldn't have it yet.
    "Cosmetic Packages": {
        "out": "cosmetic_packages.json",
        "key": "package_id",
        "id_pattern": r"^CP\d+$",
        "optional_sheet": True,
        "columns": [
            ("Package ID", "package_id", "id"),
            ("Name (EN)", "name_en", "str"),
            ("Name (JP)", "name_jp", "str"),
            ("Description", "description", "str"),
            ("Icon", "icon", "str"),
            ("Cost (XP)", "cost_xp", "int"),
            ("Cost (Yen)", "cost_yen", "int"),
            ("Outfit Variant", "outfit_variant", "str"),
            ("Background Variant", "background_variant", "str"),
            ("Music: Office Sound", "music_office_sound", "str"),
            ("Music: Battle Sound", "music_battle_sound", "str"),
            # 2026-10-23: purchasable alternatives for the dinner and the walking tour.
            ("Dining Variant", "dining_variant", "str"),
            ("Tour Variant", "tour_variant", "str"),
            # 2026-10-26: how the Office calendar is written: "era" or "ainu".
            ("Calendar Style", "calendar_style", "str"),
            # 2026-11-17 (P9): which UI style this package unlocks: "broadcast" or "woodblock".
            ("UI Style", "ui_style", "str"),
        ],
    },
    # 2026-11-17 (P9): the three UI styles' colours, fonts and sizes, one row per
    # token. Style is living_office, broadcast, woodblock or shared.
    "UI Styles": {
        "out": "ui_styles.json",
        "key": "token_id",
        "id_pattern": r"^US\d+$",
        "optional_sheet": True,
        "columns": [
            ("Token ID", "token_id", "id"),
            ("Style", "style", "str"),
            ("Group", "group", "str"),
            ("Token", "token", "str"),
            ("Value", "value", "str"),
            ("Notes", "notes", "str"),
        ],
    },
    # 2026-11-13: the small flash behind a character when they move (attack,
    # gain, guard, hit, defeat, victory), one row per side and move. Colour
    # blank = the character's own Characters-list colour, or "R, G, B".
    "Move Flashes": {
        "out": "move_flashes.json",
        "key": "flash_id",
        "id_pattern": r"^MF\d+$",
        "optional_sheet": True,
        "columns": [
            ("Flash ID", "flash_id", "id"),
            ("Side", "side", "str"),
            ("Move", "move", "str"),
            ("Colour", "colour", "str"),
            ("Width (px)", "width_px", "num"),
            ("Strength", "strength", "num"),
            ("Hold (s)", "hold_seconds", "num"),
            ("Fade (s)", "fade_seconds", "num"),
            ("Notes", "notes", "str"),
        ],
    },
    # 2026-11-16: the daily staff tasks (design/proposals/STAFF_ASSIGNMENTS_
    # 2026-11-16.md). Rewards and penalties are "Name:amount; Name:amount"
    # (StaffTasks.gd reads them). Icon is a neutral LL## code.
    "Staff Assignments": {
        "out": "staff_tasks.json",
        "key": "task_id",
        "id_pattern": r"^TK\d+$",
        "optional_sheet": True,
        "columns": [
            ("Task ID", "task_id", "id"),
            ("Task", "title", "str"),
            ("Icon", "icon", "str"),
            ("Blocks", "blocks", "int"),
            ("Kind", "kind", "str"),
            ("Strong Fit", "strong_role", "str"),
            ("Fair Fit", "fair_role", "str"),
            # 2026-12-18 (Cameron): the Chief of Staff makes four roles, so a
            # task may name a second middle fit. Either column counts as fair.
            ("Moderate Fit", "moderate_role", "str"),
            ("Poor Fit", "poor_role", "str"),
            ("Strong Reward", "strong_reward", "str"),
            ("Poor Penalty", "poor_penalty", "str"),
            ("Due Penalty", "due_penalty", "str"),
            ("Context", "context", "str"),
            ("Work Performed", "work", "str"),
            ("Weight", "weight", "int"),
            # 2026-11-16 (Cameron): the one-word name of the icon family, shown
            # under the task's icon in a staff box. Same icon, same word.
            ("Family", "family", "str"),
        ],
        "optional": ["Family", "Moderate Fit"],
    },
    # 2026-11-16 (Cameron): how many tasks of each family a day rolls, between
    # Min and Max (Cap is the most drivers and items can push it to), and how
    # much of that a weekend day keeps. See StaffTasks.draw_pool().
    "Staff Task Families": {
        "out": "staff_task_families.json",
        "optional_sheet": True,
        "columns": [
            ("Family", "family", "str"),
            ("Min", "min", "int"),
            ("Max", "max", "int"),
            ("Cap", "cap", "int"),
            ("Weekend Factor", "weekend_factor", "int"),
            ("Note", "note", "str"),
        ],
    },
    # 2026-12-18 (Cameron): what each Staff role does that is not in the other tabs, so no role name is typed in the code: the line it
    # says when the player is moved, and the two jobs one role holds (the vote and visit briefings; handling a Blunder!).
    "Staff Roles": {
        "out": "staff_roles.json",
        "optional_sheet": True,
        "columns": [
            ("Role", "role", "str"),
            ("Moved Line", "moved_line", "str"),
            ("Briefs Votes And Visits", "briefs", "str"),
            ("Handles Blunders", "handles_blunders", "str"),
            ("Note", "note", "str"),
        ],
    },
    # 2026-11-16 (Cameron): the most tasks a day delivers, by calendar week (the
    # last row applies to every later week). The families decide how many
    # tasks are generated; this maximum trims the list before it is shown.
    "Staff Task Ramp": {
        "out": "staff_task_ramp.json",
        "optional_sheet": True,
        "columns": [
            ("Week", "week", "int"),
            ("Max Tasks", "max_tasks", "int"),
            ("Weekend Factor", "weekend_factor", "int"),
            ("Note", "note", "str"),
        ],
    },
    # 2026-11-16 (Cameron): game-state conditions that add tasks to a family (or
    # to the day's maximum, Family = MAX) when the day's pool is drawn.
    # See StaffPoolModifiers.gd.
    "Staff Task Drivers": {
        "out": "staff_task_drivers.json",
        "optional_sheet": True,
        "columns": [
            ("Driver ID", "driver_id", "str"),
            ("Note", "note", "str"),
            ("Variable", "variable", "str"),
            ("Test", "test", "str"),
            ("Threshold", "threshold", "int"),
            ("Family", "family", "str"),
            ("Add Min", "add_min", "int"),
            ("Add Max", "add_max", "int"),
            ("Cap", "cap", "int"),
        ],
    },
    "Opponents": {
        "out": "opponents.json",
        "key": "opp_id",
        "id_pattern": r"^OP\d+$",
        "columns": [
            ("Opp ID", "opp_id", "id"),
            ("Name", "name", "str"),
            # "N/A" for almost everyone — a formal post, e.g. "Minister of
            # Finance; Chair of the Committee on Finance" or "Prime
            # Minister; Leader of the Yezo Heritage Party", "; "-joined
            # when someone holds more than one at once (2026-09-26 pull).
            ("Title", "title", "str"),
            ("Gender", "gender", "str"),
            ("Party", "party", "str"),
            ("Party Acronym", "party_acronym", "str"),
            # A booster_id (2026-09-26 pull — restructured from free-text
            # committee names, which moved to the new Role column below).
            # Checked against boosters.json below the table.
            ("Affiliation", "affiliation", "str"),
            # Free text: a committee name for most MPs, or a plain role like
            # "Journalist", "Constituent", "Student" for the non-MP opponents
            # a Non-combat stage draws (Town Hall, Media Ambush, Lobbyist
            # Meeting). Was folded into Affiliation before 2026-09-26.
            ("Role", "role", "str"),
            # "; "-separated STxx list — an opponent can appear in several
            # stages. A committee stage's roster is every opponent whose
            # Stage list names that STxx (Cameron, 2026-09-22); there is no
            # separate committee roster tab any more.
            ("Stage", "stages", "stage_list"),
            ("Suit 1", "suit_1", "str"),
            ("Suit 2", "suit_2", "str"),
            ("Suit 3", "suit_3", "str"),
            # Range-strings: "min-max" rolls between them, a bare number is
            # both min and max, and "0" is the hard sentinel "never uses
            # this move" (not a move that always rolls zero). See the data
            # guide, Part 2.3.
            ("Intent Pattern Range for Attack", "intent_attack_range", "range"),
            ("Intent Pattern Range for Gain", "intent_gain_range", "range"),
            ("Intent Pattern Range for Block", "intent_block_range", "range"),
            # Higher-tier levels (2026-12-24, Cameron): a range added to the
            # person's own range for that move in a Tier 1 or Tier 2 level
            # (blank or 0 adds nothing), and how often each move comes up
            # against the others in that tier (blank is 1). LateMoves.gd.
            ("Tier 1 Attack Bonus", "tier_1_attack_bonus", "range"),
            ("Tier 1 Gain Bonus", "tier_1_gain_bonus", "range"),
            ("Tier 1 Guard Bonus", "tier_1_guard_bonus", "range"),
            ("Tier 2 Attack Bonus", "tier_2_attack_bonus", "range"),
            ("Tier 2 Gain Bonus", "tier_2_gain_bonus", "range"),
            ("Tier 2 Guard Bonus", "tier_2_guard_bonus", "range"),
            ("Tier 1 Attack Rate", "tier_1_attack_rate", "num"),
            ("Tier 1 Gain Rate", "tier_1_gain_rate", "num"),
            ("Tier 1 Guard Rate", "tier_1_guard_rate", "num"),
            ("Tier 2 Attack Rate", "tier_2_attack_rate", "num"),
            ("Tier 2 Gain Rate", "tier_2_gain_rate", "num"),
            ("Tier 2 Guard Rate", "tier_2_guard_rate", "num"),
        ],
    },
    # Levels replace what used to be called "Modules" — Cameron's term for a
    # sequence of linked stages is now "Level" throughout (2026-09-22);
    # "module" survives only as a description of how a level is built, not
    # as data. There's no separate Committee tab any more either: a
    # committee-stage roster is read off the Opponents tab instead (every
    # opponent whose Stage list names that STxx).
    # 2026-09-22: Cameron confirmed the workbook's 30-row LV01-30 table is now
    # the real level data. His old hand-written levels.json (LV01-06, nested
    # stage/opponent objects) was a draft and has been retired — this tab now
    # writes straight to data/levels.json.
    "Levels": {
        "out": "levels.json",
        "key": "level_id",
        "id_pattern": r"^LV\d+$",
        "columns": [
            ("Level ID", "level_id", "id"),
            ("Level Description", "description", "str"),
            ("Cooldown Period (game clock units before this level is available to play again)",
             "cooldown", "int"),
            ("Level Tier", "tier", "int"),
            ("Cost in XP to Unlock if Policy Research Assistant is Vacant", "unlock_cost_vacant", "int"),
            ("Cost in XP to Unlock if Policy Research Assistant is Tier 0", "unlock_cost_tier_0", "int"),
            ("Cost in XP to Unlock if Policy Research Assistant is Tier 1", "unlock_cost_tier_1", "int"),
            ("Cost in XP to Unlock if Policy Research Assistant is Tier 2", "unlock_cost_tier_2", "int"),
            ("Stage ID for Part 1", "stage_1", "str"),
            ("Stage ID for Part 2", "stage_2", "str"),
            ("Stage ID for Part 3", "stage_3", "str"),
            ("Stage ID for Part 4", "stage_4", "str"),
            ("Stage ID for Part 5", "stage_5", "str"),
            ("Stage ID for Part 6", "stage_6", "str"),
            ("Stage ID for Part 7", "stage_7", "str"),
            ("Stage ID for Part 8", "stage_8", "str"),
            ("Stage ID for Part 9", "stage_9", "str"),
            ("Stage ID for Part 10", "stage_10", "str"),
            ("Bonus  Win Range ΔJiban", "bonus_win_range_jiban", "range"),
            ("Bonus  Win Range ΔYen", "bonus_win_range_yen", "range"),
            ("Bonus  Win Range ΔReputation", "bonus_win_range_reputation", "range"),
            ("Bonus  Win Range ΔXP", "bonus_win_range_xp", "range"),
            ("Bonus  Win Range ΔParty support", "bonus_win_range_party_support", "range"),
            ("Win ΔBO01", "win_delta_bo01", "range"),
            ("Win ΔBO02", "win_delta_bo02", "range"),
            ("Win ΔBO03", "win_delta_bo03", "range"),
            ("Win ΔBO04", "win_delta_bo04", "range"),
            ("Win ΔBO05", "win_delta_bo05", "range"),
            ("Win ΔBO06", "win_delta_bo06", "range"),
            ("Win ΔBO07", "win_delta_bo07", "range"),
            ("Win ΔBO08", "win_delta_bo08", "range"),
            ("Win ΔBO09", "win_delta_bo09", "range"),
            ("Win ΔBO10", "win_delta_bo10", "range"),
            ("Win ΔBO11", "win_delta_bo11", "range"),
            ("Win ΔBO12", "win_delta_bo12", "range"),
            ("Win ΔBO13", "win_delta_bo13", "range"),
            ("Win ΔBO14", "win_delta_bo14", "range"),
            ("Win ΔBO15", "win_delta_bo15", "range"),
            ("Win ΔBO16", "win_delta_bo16", "range"),
            ("Win ΔBO17", "win_delta_bo17", "range"),
            ("Win ΔBO18", "win_delta_bo18", "range"),
            ("Win ΔBO19", "win_delta_bo19", "range"),
            ("Win ΔBO20", "win_delta_bo20", "range"),
            ("Win ΔBO21", "win_delta_bo21", "range"),
            ("Win ΔBO22", "win_delta_bo22", "range"),
            ("Win ΔBO23", "win_delta_bo23", "range"),
            ("Win ΔBO24", "win_delta_bo24", "range"),
            ("Win ΔBO25", "win_delta_bo25", "range"),
            ("Win ΔBO26", "win_delta_bo26", "range"),
            ("Win ΔBO27", "win_delta_bo27", "range"),
            ("Win ΔBO28", "win_delta_bo28", "range"),
            ("Win ΔBO29", "win_delta_bo29", "range"),
            ("Win ΔBO30", "win_delta_bo30", "range"),
            ("Win ΔBO31", "win_delta_bo31", "range"),
            ("Win ΔBO32", "win_delta_bo32", "range"),
            # Blank/No (the default) behaves exactly as before: a completed
            # level is still shown, cooldown and all. "Yes" is the new
            # exception — a level marked this way disappears from the
            # Office's own level list, win or loss, the moment it's
            # completed once (Ledger.level_is_hidden()) — a genuine bill's
            # first vote should be a one-time thing, not a replayable grind
            # for the same favorability payout.
            ("One-Time (Yes/No)", "one_time", "str"),
            ("Weekend OK (Yes/No)", "weekend_ok", "str"),
            ("Needs Discovery (Yes/No)", "needs_discovery", "str"),
            ("Host Org (BOxx)", "host_org", "str"),
            # 2026-10-18: Town Hall or Steering Committee marks a Special
            # Level (GameState special levels); blank for every other level.
            ("Special Trigger", "special_trigger", "str"),
            # 2026-10-30: the seasons a level shows in, semicolon-separated
            # names from rules.json's "seasons" (blank = all year).
            ("Seasons", "seasons", "id_list"),
            # 2026-10-31: "Yes" keeps the level off the Office's list; only an
            # event choice (Event Choices, Starts Level) can start it.
            ("Event Only (Yes/No)", "event_only", "str"),
            # What the level is for, said at the start of the Level Intro
            # (2026-11-04, Cameron), and which staff role says it (blank =
            # the first hired staff member, or the player's own thought).
            ("Level Purpose", "purpose", "str"),
            ("Purpose Speaker", "purpose_speaker", "str"),
            # 2026-11-20 (two offices, Cameron): where the level starts: Capitol, District or Either
            # (blank means Either), and how many trips between the offices a "mixed" level has built
            # in (blank or 0 = none; 2 = out and back; 1 = it ends at the other office).
            ("Location", "location", "str"),
            ("Travel Trips", "travel_trips", "int"),
            # 2026-11-20 (slice 6): the protagonists a level is offered to ("PC02"); blank means all of them.
            ("Protagonist", "protagonist", "id_list"),
            # 2026-12-15 (Version C): "BI58 passed" or "BI58 failed": the level is listed only once the statute book holds that result.
            ("After Law", "after_law", "str"),
            # 2026-12-15 (Cameron): the members a Member Visit stage in this level sends, one per ST260 in order
            # (Opponents IDs), and the verb phrase their questions are about ("repeal the old rules").
            ("Visit Members", "visit_members", "id_list"),
            ("Visit Topic", "visit_topic", "str"),
            # 2026-12-20 (Cameron): the Topic (TPxx) a non-bill level is about, and Retired = Yes to keep a level's row but never offer it.
            ("Topic", "topic", "str"),
            ("Retired", "retired", "str"),
            # 2026-12-24 (Cameron): "YYYY.MM.DD to YYYY.MM.DD": the level is offered only on those days (blank = always). The same cell as on Events.
            ("Activation Duration", "activation_duration", "str"),
        ],
        "optional": ["Seasons", "Event Only (Yes/No)", "Level Purpose", "Purpose Speaker", "Location", "Travel Trips", "Protagonist", "After Law", "Visit Members", "Visit Topic", "Topic", "Retired", "Activation Duration"],
    },
    # 3 roles (Policy Research Assistant, Media Spokesperson, District
    # Representative) x 7 starting/upgrade tier configs each. The Reward
    # columns are free text ("+2 for BO05; +2 for SG01", or "N/A") — parsed
    # into a list of {delta, target} at export time, per the data guide §2.5.
    "Staff": {
        "out": "staff.json",
        "key": "staff_id",
        "id_pattern": r"^SF\d+$",
        "columns": [
            ("Staff ID", "staff_id", "id"),
            ("Staff Role", "role", "str"),
            ("Name", "name", "str"),
            ("Starting Tier for Staff Role", "starting_tier", "int"),
            ("Highest Upgradable Tier for Staff Role", "highest_tier", "int"),
            ("Hiring Cost from Funds (Yen)", "hiring_cost_yen", "int"),
            ("Cost to Upgrade from Tier 0 to Tier 1 from Funds (Yen)", "upgrade_cost_0_to_1_yen", "int"),
            ("Cost to Upgrade from Tier 1 to Tier 2 from Funds (Yen)", "upgrade_cost_1_to_2_yen", "int"),
            ("Firing Cost from Funds (Yen)", "firing_cost_yen", "int"),
            ("Staff Role Tier 0 Reward", "tier_0_reward", "reward_list"),
            ("Staff Role Tier 1 Reward", "tier_1_reward", "reward_list"),
            ("Staff Role Tier 2 Reward", "tier_2_reward", "reward_list"),
            # One line about the person, shown on their profile (2026-10-28).
            ("Biography", "biography", "str"),
            # Flavor text about what the role does, shown under the role line
            # on the profile (2026-10-28).
            ("Role Flavor Text", "role_flavor", "str"),
            # 2026-11-16 (Cameron): gift tastes. Item IDs they like and dislike
            # (any other gift is neutral) and the Loyalty each gives; blank
            # amounts use the Balance rows `Staff Gift: ...`.
            ("Gift Likes", "gift_likes", "list"),
            ("Gift Dislikes", "gift_dislikes", "list"),
            ("Gift Like Loyalty", "gift_like_loyalty", "int"),
            ("Gift Neutral Loyalty", "gift_neutral_loyalty", "int"),
            ("Gift Dislike Loyalty", "gift_dislike_loyalty", "int"),
            # 2026-12-24 (Cameron): how far taking a side on a bill moves this person's Loyalty for each organization of theirs it touches,
            # by the rank they hold (Tier 0, 1, 2). Up with your side, down with the other.
            ("Bill Loyalty Tier 0", "bill_loyalty_tier_0", "int"),
            ("Bill Loyalty Tier 1", "bill_loyalty_tier_1", "int"),
            ("Bill Loyalty Tier 2", "bill_loyalty_tier_2", "int"),
        ],
        "optional": ["Biography", "Role Flavor Text", "Gift Likes", "Gift Dislikes", "Gift Like Loyalty",
                     "Gift Neutral Loyalty", "Gift Dislike Loyalty", "Bill Loyalty Tier 0", "Bill Loyalty Tier 1", "Bill Loyalty Tier 2"],
    },
    # Bonus Condition 1/2 are free text in three shapes (a staff-tier gate,
    # an unlock gate, a stacking-buff rule) plus literal "N/A" — not a fixed
    # grammar like the reward/range fields, so they export as-is (data guide
    # §2.6). Classifying them is engine work, not exporter work.
    "Shop": {
        "out": "shop.json",
        "key": "item_id",
        "id_pattern": r"^SH\d+$",
        # 2026-09-25: "Grants" is optional — nothing in the workbook sets it
        # yet, so the whole shop is still an existing-code gap (no purchase
        # path exists, and Description is display-only prose, same rule as
        # Modifiers' Effect column — never parsed). Blank on a row means
        # "not structured yet", the same "optional means Cameron hasn't
        # gotten to it" convention as the Stages living-rules columns.
        "optional": ["Grants", "Icon", "Use In Office", "Use In Stage", "Duration",
                     "Uses Per Turn", "Stack Cap", "Purchase Limit", "Player Choice",
                     "Bonus 1 Role", "Bonus 1 Min Tier", "Bonus 1 Amount",
                     "Bonus 2 Role", "Bonus 2 Min Tier", "Bonus 2 Amount",
                     "Bonus 3 Role", "Bonus 3 Min Tier", "Bonus 3 Amount", "Duration Units", "Card Tier",
                     "Level Tier", "Unlocks Recruitment Tier", "Funds Cap Increase",
                     "In Marketplace (Yes/No)", "Inventory (Personal/Office)", "Deck Size Increase", "Staff Hours",
                     "Staff Effect", "Staff Value", "Staff Target", "Staff Slot", "Staff Days", "Uses",
                     "Travel Mode", "Offered For", "Cost Step XP", "Region ID", "Gift Tags", "Campaign Price", "Pack Size", "Street Use"],
        "columns": [
            ("Item ID", "item_id", "id"),
            ("Item Name", "name", "str"),
            ("Description", "description", "str"),
            ("Purchase Cost from XP", "cost_xp", "int"),
            ("Purchase Cost from Funds (Yen)", "cost_yen", "int"),
            ("Bonus Condition 1", "bonus_condition_1", "str"),
            ("Bonus Condition 2", "bonus_condition_2", "str"),
            # Same "BO05 +1; SG02 -3; M12" shape as a Visitor's Reward
            # column (target_delta_list) — what buying (or being granted)
            # this item actually DOES. A target naming another SHxx is
            # allowed by this column's own format, but GameState refuses to
            # chase it at apply time (a recursion guard, not an export-time
            # one) — an item cannot grant itself or another item, only
            # boosters/modifiers/segments. An item with no structured effect
            # yet (every real row today) still shows its Description prose;
            # it just has nothing to apply.
            ("Grants", "grants", "target_delta_list"),
            # The inventory columns (design/proposals/inventory.md, Cameron
            # 2026-09-25) — every one of them per item, so what an item can
            # do and where is a workbook edit, never a code change.
            #   Icon            file name in assets/icons/, without ".png"
            #   Use In Office   Yes/No: can the Use button work in the Office
            #   Use In Stage    Yes/No: can it work during a stage
            #   Duration        Stage or Level: how long its stage effects last
            #   Uses Per Turn   how often it may be used in one turn (blank = 1)
            #   Stack Cap       most the player may hold (blank = no cap)
            #   Purchase Limit  most that may be bought per level (blank = no
            #                   limit); resets when a level concludes
            ("Icon", "icon", "str"),
            ("Use In Office", "use_in_office", "str"),
            ("Use In Stage", "use_in_stage", "str"),
            ("Duration", "duration", "str"),
            # 2026-10-18: game-clock units the effect lasts from use (blank =
            # the Duration column decides).
            ("Duration Units", "duration_units", "int"),
            # 2026-10-23: hours an item takes to use in the Office (blank = none).
            ("Hours", "hours", "int"),
            # 2026-10-23: the picture shown when the item is used (a background ID).
            ("Image", "image", "str"),
            # 2026-10-23: a hosted event (Hosted Events tab) this item starts.
            ("Hosted Event", "hosted_event", "str"),
            ("Uses Per Turn", "uses_per_turn", "int"),
            ("Stack Cap", "stack_cap", "int"),
            ("Purchase Limit", "purchase_limit", "int"),
            # 2026-09-25 follow-up. "Player Choice": Yes means Use asks
            # WHICH of Grants' pool/tier the effect lands on (SH25/26,
            # "player-selected" in their own Description) instead of picking
            # one at random (SH01-03, "randomly-selected"). "Bonus N Role/
            # Min Tier/Amount": an extra delta layered onto the base Grants
            # effect once the named Staff role (Ledger.STAFF_ROLES) is hired
            # at or above that tier — SH01-03 work without the role; having
            # it adds this on top. Each row's Amount is what THAT row adds
            # beyond a lower row already counted, not the running total (see
            # Items.staff_bonus_rows()'s own comment). Up to 3 rows, blank
            # Role means that row is unused.
            ("Player Choice", "player_choice", "str"),
            ("Bonus 1 Role", "bonus_1_role", "str"),
            ("Bonus 1 Min Tier", "bonus_1_min_tier", "int"),
            ("Bonus 1 Amount", "bonus_1_amount", "int"),
            ("Bonus 2 Role", "bonus_2_role", "str"),
            ("Bonus 2 Min Tier", "bonus_2_min_tier", "int"),
            ("Bonus 2 Amount", "bonus_2_amount", "int"),
            ("Bonus 3 Role", "bonus_3_role", "str"),
            ("Bonus 3 Min Tier", "bonus_3_min_tier", "int"),
            ("Bonus 3 Amount", "bonus_3_amount", "int"),
            # 2026-09-26, Cameron: SH27-29 ("Purchase Random Tier N Card")
            # were bought-then-unusable — Use In Office/Stage both blank
            # ("No") and Grants empty, so nothing about buying one did
            # anything, matching their own Description's "takes effect
            # immediately": they were never meant to sit in the inventory
            # and be Used at all. This is that immediate effect, in the
            # same spirit as Grants but not shaped like it (a random
            # UNOWNED card of a tier is not a standing delta) — blank on
            # every other row, 1/2/3 on SH27/28/29.
            ("Card Tier", "card_tier", "int"),
            # 2026-09-26 follow-up, same reason and same shape as Card Tier:
            # SH13/14 ("Unlock Tier N Level") and SH19 ("Increase Office
            # Funds Cap") were the same kind of bought-then-unusable gap.
            # SH18 ("Unlock New Staff Recruitment Tier") described a gate
            # that did not exist anywhere in the Staff system yet — Cameron
            # settled it as "a candidate's own highest_tier must be at or
            # below GameState.staff_recruitment_tier", raised by 1 here.
            ("Level Tier", "level_tier", "int"),
            ("Unlocks Recruitment Tier", "unlocks_recruitment_tier", "str"),
            ("Funds Cap Increase", "funds_cap_increase", "int"),
            # 2026-10-31 (Cameron): cards an item adds to the deck size, for
            # the rest of the run (bought at most Balance "Deck Expansion:
            # Maximum Purchases" times).
            ("Deck Size Increase", "deck_size_increase", "int"),
            # 2026-10-15, Cameron: a Training Session Coupon. Using the item in
            # the Office starts a free Rhetoric Training draw at this tier
            # (no price, same looks and Pass rules). Blank on every other row.
            ("Free Card Tier", "free_card_tier", "int"),
            # 2026-10-30: "No" keeps an item out of the Marketplace's buy list
            # (it can still be given and used); blank = Yes.
            ("In Marketplace (Yes/No)", "in_marketplace", "str"),
            # 2026-10-31: the Marketplace tab the item is held and sold under.
            # Office = used only by events and visitor choices; blank = Personal.
            ("Inventory (Personal/Office)", "inventory", "str"),
            # 2026-11-16 (Cameron): hours one of these adds to a staff member's
            # working day when given to them on the Staff Assignments screen
            # (coffee and tea). Blank = not a staff item.
            ("Staff Hours", "staff_hours", "int"),
            # 2026-11-16 (Cameron): what a staff item does on the Staff Assignments
            # screen. Effect: HOURS, STRONG_FAMILY, REWARD_MULT, QUIET, GIFT (given to
            # a person) or POOL_FAMILY, POOL_MAX, HOURS_ALL (placed in the Office box). Value:
            # the amount (hours, a percent, or +/- tasks); Target: a task family;
            # Slot: Person or Office; Days: how many days' pools it changes.
            ("Staff Effect", "staff_effect", "str"),
            ("Staff Value", "staff_value", "int"),
            ("Staff Target", "staff_target", "str"),
            ("Staff Slot", "staff_slot", "str"),
            ("Staff Days", "staff_days", "int"),
            # 2026-11-16 (Cameron): how many uses one copy has before it is thrown
            # away (blank = 1). ADD_TASKS, CLEAR_TASKS, RESHUFFLE act at once from
            # the Office box; DOUBLE_BEST and NO_PENALTY are given to a person.
            ("Uses", "uses", "int"),
            # 2026-11-20 (two offices, slice 4): an item that pays for a way to travel (ticket, car or plane) and the
            # protagonists it is sold to (blank = all).
            ("Travel Mode", "travel_mode", "str"),
            ("Region ID", "region_id", "str"),   # 2026-12-24: sold only in this region, or (the region's ticket) for it
            ("Offered For", "offered_for", "id_list"),
            # P21 (2026-11-26): the Political Capital added to the price each time the item is bought (the Funds Cap Increase Petition: 100, 150, 200 ...).
            ("Cost Step XP", "cost_step_xp", "int"),
            # The street campaign (2026-12-26): the taste words a gift answers to, and the three things the campaign fund buys for the van
            # and the crate (Street Use tissues, posters or warmers; Campaign Price buys Pack Size of them).
            ("Gift Tags", "gift_tags", "list"),
            ("Campaign Price", "campaign_price", "int"),
            ("Pack Size", "pack_size", "int"),
            ("Street Use", "street_use", "str"),
        ],
    },
    # 2026-09-25: replaces the old 2-choice/raw-delta sketch (CLAUDE.md's
    # original §8 Office Hours brief). Cameron's real design: multiple
    # choice, several possible questions per visitor (the linked "Visitor
    # Questions" tab below), and rewards/penalties that move a Booster
    # standing, grant a Modifier, or grant a Shop item — not raw meta-
    # variable deltas. See design/proposals/office_hours.md.
    "Visitors": {
        "out": "visitors.json",
        "key": "visitor_id",
        "id_pattern": r"^(VI|VEN|CA|CB|DI|AC|OP)\d+$",   # an AC row borrows from Accusers and an OP row from Opponents (2026-12-18); a CA/CB/DI/VEN row borrows its blank name, Japanese name, romaji and role from Area Characters
        "optional_sheet": True,
        "columns": [
            ("Visitor ID", "visitor_id", "id"),
            ("Visitor (EN)", "name_en", "str"),
            ("Visitor (JP)", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Role", "title", "str"),
            # Same convention as Opponents' own "Stage" column: which STxx
            # this visitor can be drawn for.
            ("Stage", "stages", "stage_list"),
            # "BO05 +1; M12; SH04" — a booster standing bump, a modifier
            # grant, a shop item grant, any mix, in one cell. Which kind
            # each target is comes from its own ID prefix at runtime
            # (RewardTargets.kind_of()), not from a separate column.
            ("Reward", "reward", "target_delta_list"),
            # Same format, applied on a wrong answer instead of a right one
            # — typically a negative delta against a booster ("BO05 -2"),
            # not a Sanban meta-variable hit.
            ("Penalty", "penalty", "target_delta_list"),
            # 2026-11-20 (two offices): Capitol, District or Either (blank means Either).
            ("Location", "location", "str"),
            # M, F or G (a group or pair); blank reads they/their. A CA/CB/DI/VEN row borrows a blank Gender from Area Characters (2026-12-17).
            ("Gender", "gender", "str"),
        ],
        "optional": ["Location", "Gender"],
    },
    # One row = one possible exchange; many rows can share a Visitor ID —
    # the "several questions per visitor" shape, resolved by drawing one at
    # battle setup the same way BattleEngine._draw_questions() already
    # draws from a stage's question pool.
    "Visitor Questions": {
        "out": "visitor_questions.json",
        "key": "question_id",
        "id_pattern": r"^VQ\d+$",
        "optional_sheet": True,
        "columns": [
            ("Question ID", "question_id", "id"),
            # "VI01" or "VI01; VI02" — one question several visitors can
            # equally ask, not one row per visitor.
            ("Visitor ID", "visitor_ids", "id_list"),
            ("Question text", "question_text", "str"),
            ("Choice A", "choice_a", "str"),
            ("Choice B", "choice_b", "str"),
            ("Choice C", "choice_c", "str"),
            ("Choice D", "choice_d", "str"),
            ("Correct Choice", "correct_choice", "str"),
            ("Response - Right", "response_right", "str"),
            ("Response - Wrong", "response_wrong", "str"),
            ("Reaction - Right", "reaction_right", "str"),
            ("Reaction - Wrong", "reaction_wrong", "str"),
            # Dilemma questions (2026-10-16): each choice carries its OWN
            # effects (a target_delta_list: organizations, Sanban variables,
            # items), spoken response and stage-direction reaction, so no
            # choice is "right". All twelve are optional; a choice with a
            # blank Effects cell falls back to the visitor's Reward/Penalty
            # by Correct Choice, and a blank Response/Reaction to the
            # Right/Wrong lines above.
            ("Effects A", "effects_a", "target_delta_list"),
            ("Effects B", "effects_b", "target_delta_list"),
            ("Effects C", "effects_c", "target_delta_list"),
            ("Effects D", "effects_d", "target_delta_list"),
            # 2026-10-31: what each choice costs on the spot (Commitments.gd).
            ("Commitment A", "commitment_a", "commitment_list"),
            ("Commitment B", "commitment_b", "commitment_list"),
            ("Commitment C", "commitment_c", "commitment_list"),
            ("Commitment D", "commitment_d", "commitment_list"),
            ("Response A", "response_a", "str"),
            ("Response B", "response_b", "str"),
            ("Response C", "response_c", "str"),
            ("Response D", "response_d", "str"),
            ("Reaction A", "reaction_a", "str"),
            ("Reaction B", "reaction_b", "str"),
            ("Reaction C", "reaction_c", "str"),
            ("Reaction D", "reaction_d", "str"),
            # 2026-10-31: the line shown when that choice's promise is kept.
            ("Promise Kept Text A", "promise_kept_text_a", "str"),
            ("Promise Kept Text B", "promise_kept_text_b", "str"),
            ("Promise Kept Text C", "promise_kept_text_c", "str"),
            ("Promise Kept Text D", "promise_kept_text_d", "str"),
            # 2026-11-22 (Cameron): the seasons a question can be asked in ("Winter"; blank = all year), like Events and Levels.
            ("Seasons", "seasons", "id_list"),
            # A bill here means "asked only in that bill's level" (Cameron, 2026-12-14); blank = asked in any room.
            ("Bill ID", "bill_ids", "id_list"),
        ],
        "optional": ["Seasons", "Bill ID", "Promise Kept Text A", "Promise Kept Text B", "Promise Kept Text C", "Promise Kept Text D",
                     "Correct Choice", "Response - Right", "Response - Wrong",
                     "Reaction - Right", "Reaction - Wrong",
                     "Effects A", "Effects B", "Effects C", "Effects D",
                     "Response A", "Response B", "Response C", "Response D",
                     "Reaction A", "Reaction B", "Reaction C", "Reaction D",
                     "Commitment A", "Commitment B", "Commitment C", "Commitment D"],
    },
    # "Fed by" and the Critical tier are gone from this tab — the 4 Sanban
    # variables now carry only one consequence threshold on each side.
    "Sanban": {
        "out": "sanban.json",
        "key": "variable",
        "drop_rows": set(),
        "columns": [
            ("Variable", "name_en", "str"),
            ("JP", "name_jp", "str"),
            ("Romaji", "romaji", "str"),
            ("Start", "start", "int"),
            ("Min", "min", "int"),
            ("Max", "max", "int"),
            ("Low threshold", "low_threshold", "int"),
            ("Low consequence", "low_consequence", "str"),
            ("HighThreshold", "high_threshold", "int"),
            ("High consequence", "high_consequence", "str"),
            # 2026-10-18: percent of the distance back toward the protagonist's
            # starting value that this variable settles each level (blank =
            # none), so a meta value cannot climb to its ceiling and stay.
            ("Decay Percent", "decay_percent", "num"),
        ],
    },
}

# Tabs that are documentation, a derived view, or a production tracker.
# They are deliberately not exported; the game never reads them.
NOT_EXPORTED = {
    "README": "documentation",
    "Tone Guide": "writing guidance for the cues, for Cameron not the game",
    "CardStage": "a derived view — the engine recomputes this from cards + affinity",
    "Assets": "art production tracker, not game data",
    "Vote Tally & Swing": "a derived check — the engine computes the same totals from Floor Vote Party Positions at runtime",
}



# ---------------------------------------------------------------------------
# Rules, Standing Rules and Party Start Standing tabs (2026-11-16, audit W-1)
# ---------------------------------------------------------------------------
# These three used to be hand-written JSON files the exporter never touched, so
# their numbers could not be tuned from the workbook (Cameron, 2026-11-14:
# values come from the workbook). Cells hold plain numbers or words; a list or
# an object is written as JSON text; "true" / "false" are booleans.

def parse_value_cell(value):
    """A workbook cell as the value it stands for."""
    if value is None:
        return None
    if isinstance(value, bool):
        return value
    if isinstance(value, float) and value == int(value):
        value = int(value)
    if isinstance(value, (int, float)):
        return value
    text = str(value).strip()
    if text == "":
        return None
    if text.lower() in ("true", "false"):
        return text.lower() == "true"
    if text[0] in "[{":
        try:
            return json.loads(text)
        except ValueError:
            return text
    return text


def read_rules_tab(sheet, report):
    """Rules: Key | Value | Options | Question | Means | Notes | Shape ->
    {key: {value, options, question, means, notes}}. Shape 'block' keeps the
    Value object exactly as written (the calendar eras)."""
    out = {"_README": [
        "Switches for design decisions. GENERATED from the workbook's Rules tab by",
        "tools/export_data.py: edit the workbook, not this file.",
        "The 'options' line lists what each flag accepts; anything else is rejected",
        "with a readable error."]}
    for number, row in enumerate(sheet.iter_rows(min_row=2, values_only=True), start=2):
        key = str(row[0] or "").strip()
        if not key:
            continue
        value, options, question, means, notes, shape = (list(row) + [None] * 7)[1:7]
        if str(shape or "").strip().lower() == "block":
            block = parse_value_cell(value)
            if not isinstance(block, dict):
                report.error("Rules", f"row {number} ({key}): a 'block' Value must be a JSON object")
                continue
            out[key] = block
            continue
        entry = {"value": parse_value_cell(value)}
        for name, cell in (("options", options), ("question", question), ("means", means), ("notes", notes)):
            parsed = parse_value_cell(cell)
            if parsed is not None:
                entry[name] = parsed
        if entry["value"] is None:
            report.error("Rules", f"row {number} ({key}) has no Value")
        out[key] = entry
    return out


def read_standing_rules_tab(sheet, report):
    """Standing Rules: Key | Value | Note. Flat keys, bands as numbered rows:
    gain_band_1_below, gain_band_1_factor (a last band has no 'below'),
    loss_band_N_..., and required_standing_<MODID> for one backing."""
    flat = {}
    for number, row in enumerate(sheet.iter_rows(min_row=2, values_only=True), start=2):
        key = str(row[0] or "").strip()
        if key:
            flat[key] = parse_value_cell(row[1])
    out = {"_README": [
        "How standing with the organisations works. GENERATED from the workbook's",
        "Standing Rules tab by tools/export_data.py: edit the workbook, not this file.",
        "The organisations themselves come from the Boosters tab."]}
    bands = {"gain_band": [], "loss_band": []}
    by_modifier = {}
    for key, value in flat.items():
        found = False
        for prefix in bands:
            if key.startswith(prefix + "_"):
                rest = key[len(prefix) + 1:]
                index, _, field = rest.partition("_")
                if not index.isdigit() or field not in ("below", "factor"):
                    report.error("Standing Rules", f"{key}: expected {prefix}_<number>_below or _factor")
                else:
                    while len(bands[prefix]) < int(index):
                        bands[prefix].append({})
                    bands[prefix][int(index) - 1][field] = value
                found = True
        if found:
            continue
        if key.startswith("required_standing_"):
            by_modifier[key[len("required_standing_"):]] = value
        else:
            out[key] = value
    out["gain_bands"] = [b for b in bands["gain_band"] if b]
    out["loss_bands"] = [b for b in bands["loss_band"] if b]
    out["required_standing_by_modifier"] = by_modifier
    for needed in ("start", "min", "max", "per_please", "per_displease", "per_opposed", "question_swing_cap",
                   "per_mild_please", "per_mild_displease",
                   "instant_win_penalty", "neglect_decay", "decay_percent", "required_standing"):
        if out.get(needed) is None:
            report.error("Standing Rules", f"the row '{needed}' is missing or empty")
    return out


def read_party_standing_tab(sheet, report):
    """Party Start Standing: Key | Value (start, min, max)."""
    out = {"_README": [
        "Where the OTHER FIVE parties stand at the start. GENERATED from the workbook's",
        "Party Start Standing tab by tools/export_data.py: edit the workbook, not this file.",
        "The player's own party lives in Sanban's 'Party support'."]}
    for row in sheet.iter_rows(min_row=2, values_only=True):
        key = str(row[0] or "").strip()
        if key:
            out[key] = parse_value_cell(row[1])
    for needed in ("start", "min", "max"):
        if out.get(needed) is None:
            report.error("Party Start Standing", f"the row '{needed}' is missing or empty")
    return out


# ---------------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------------

class Report:
    """Collects everything worth telling Cameron, then prints it in one block."""

    def __init__(self):
        self.errors = []    # must be fixed — the game will not work
        self.warnings = []  # known gaps — the game works but something is missing
        self.notes = []     # things that happened, for reassurance

    def error(self, where, message):
        self.errors.append(f"{where}: {message}")

    def warn(self, where, message):
        self.warnings.append(f"{where}: {message}")

    def note(self, message):
        self.notes.append(message)

    def print(self):
        print("\n" + "=" * 70)
        print("DATA VALIDATION REPORT")
        print("=" * 70)

        for line in self.notes:
            print(f"  {line}")

        if self.warnings:
            print(f"\n  {len(self.warnings)} warning(s) — the game runs, but these are gaps:")
            for line in self.warnings:
                print(f"    ! {line}")

        if self.errors:
            print(f"\n  {len(self.errors)} ERROR(S) — these must be fixed in the workbook:")
            for line in self.errors:
                print(f"    X {line}")
        else:
            print("\n  No errors. Every cross-reference in the workbook resolves.")

        print("=" * 70 + "\n")


# ---------------------------------------------------------------------------
# Reading cells
# ---------------------------------------------------------------------------

def is_null(value):
    if value is None:
        return True
    return str(value).strip().lower() in NULL_TOKENS


def coerce(value, kind, where, report):
    """Turns one spreadsheet cell into the right kind of JSON value."""
    # "sentence" (the Text tab's English column): only a blank cell is empty, so a row may say "None" (2026-11-29).
    if kind == "sentence":
        return None if value is None or not str(value).strip() else str(value).strip()
    if is_null(value):
        return None

    text = str(value).strip()

    if kind in ("str", "id"):
        return text

    if kind == "list":
        # "M03, M04" -> ["M03", "M04"]
        return [part.strip() for part in text.split(",") if part.strip()]

    if kind == "commitment_list":
        # 2026-10-31: what a choice costs on the spot. "Hours 2; Funds 30000;
        # Item SH25" -> [{"kind": "hours", "amount": 2}, ...]. Item IDs are
        # checked against the Shop tab later (check_commitments).
        found = []
        for part in text.split(";"):
            part = part.strip()
            if not part:
                continue
            match = re.match(r"^(Hours|Funds)\s+(\d+)$", part, re.IGNORECASE)
            if match:
                found.append({"kind": match.group(1).lower(), "amount": int(match.group(2))})
                continue
            # 2026-12-24: a donation to the organization a promise was broken to; the game draws the amount (Balance, Promise: Donation ...).
            if part.lower() == "donation":
                found.append({"kind": "donation"})
                continue
            match = re.match(r"^Item\s+(SH\d+)$", part, re.IGNORECASE)
            if match:
                found.append({"kind": "item", "item_id": match.group(1).upper()})
                continue
            # A follow-up event the choice schedules (2026-10-31): "Followup
            # EV62 after 24" arrives as its own event at the first Office visit
            # that many game hours later (after is optional: next visit).
            match = re.match(r"^Followup\s+(EV\d+)(?:\s+after\s+(\d+))?$", part, re.IGNORECASE)
            if match:
                found.append({"kind": "followup", "event_id": match.group(1).upper(),
                              "after": int(match.group(2) or 0)})
                continue
            # Phase 2: a promise owed later. "Promise Item SH25 within 48 for
            # BO06" or "Promise Hours 2 within 72 for BO04"; within and for
            # are optional (Balance default deadline; the choice's own org).
            match = re.match(r"^Promise\s+(Item\s+(SH\d+)|Hours\s+(\d+)|Funds\s+(\d+))(?:\s+within\s+(\d+))?(?:\s+for\s+(BO\d+))?$",
                             part, re.IGNORECASE)
            if match:
                if match.group(2):
                    entry = {"kind": "promise_item", "item_id": match.group(2).upper()}
                elif match.group(3):
                    entry = {"kind": "promise_hours", "amount": int(match.group(3))}
                else:
                    # 2026-11-07: Funds owed later, paid from the Promises panel.
                    entry = {"kind": "promise_funds", "amount": int(match.group(4))}
                if match.group(5):
                    entry["within"] = int(match.group(5))
                if match.group(6):
                    entry["for"] = match.group(6).upper()
                found.append(entry)
                continue
            # 2026-12-24: the player's word on a bill, kept or broken by the vote. A visitor question's own Bill ID fills in a missing "on".
            match = re.match(r"^Promise\s+Vote\s+(Aye|Nay)(?:\s+on\s+(BI\d+))?(?:\s+for\s+(BO\d+))?$", part, re.IGNORECASE)
            if match:
                entry = {"kind": "promise_vote", "vote": "Yes" if match.group(1).lower() == "aye" else "No"}
                if match.group(2):
                    entry["bill_id"] = match.group(2).upper()
                if match.group(3):
                    entry["for"] = match.group(3).upper()
                found.append(entry)
                continue
            report.error(where, f"commitment {part!r} is not 'Hours N', 'Funds N', 'Item SHxx', "
                         "'Promise Item SHxx|Hours N|Funds N [within H] [for BOxx]' or 'Promise Vote Aye|Nay [on BIxx] [for BOxx]'")
        return found

    if kind == "promise_effects":
        # 2026-10-31: "BO28 +1; National +1; Reputation -2" -> [{"target", "delta"}].
        # Targets: an organization (BOxx), a Sanban name, District or National.
        found = []
        targets = ("Reputation", "Constituency support", "Funds", "Party support", "District", "National")
        for part in text.split(";"):
            part = part.strip()
            if not part:
                continue
            match = re.match(r"^(BO\d+|[A-Za-z ]+?)\s+([+-]\d+)$", part)
            if match and (match.group(1).upper().startswith("BO") or match.group(1) in targets):
                target = match.group(1).upper() if match.group(1).upper().startswith("BO") else match.group(1)
                found.append({"target": target, "delta": int(match.group(2))})
                continue
            report.error(where, f"promise effect {part!r} is not 'BOxx +N', a Sanban name, "
                         "'District +N' or 'National +N'")
        return found

    if kind in ("stage_list", "id_list"):
        # "ST10; ST01; ST02; ST06" -> ["ST10", "ST01", "ST02", "ST06"]. Same
        # split either name: "stage_list" predates this one and several
        # columns already use it, so it stays rather than being renamed.
        return [part.strip() for part in text.split(";") if part.strip()]

    if kind == "range":
        # The range-string convention shared by Levels and Opponents (data
        # guide §2.3): "min-max" rolls between them, a bare number is both
        # min and max, and a bare "0" is the hard sentinel "never happens" —
        # not a roll that always comes out zero — so it exports as null,
        # the same as N/A.
        stripped = text.rstrip("%").strip()
        if stripped == "0":
            return None
        match = re.match(r"^(-?\d+)\s*-\s*(-?\d+)$", stripped)
        if match:
            return {"min": int(match.group(1)), "max": int(match.group(2))}
        try:
            value = int(round(float(stripped)))
        except ValueError:
            report.error(where, f"is not a range, a number, or '0' ({text!r})")
            return None
        return {"min": value, "max": value}

    if kind == "reward_list":
        # "+2 for BO05; +2 for SG01" -> [{"delta": 2, "target": "BO05"}, ...]
        # (data guide §2.5). "N/A" is already None by the time we get here.
        rewards = []
        for clause in text.split(";"):
            clause = clause.strip()
            if not clause:
                continue
            # "+1 of SH04" (Cameron, 2026-12-18): a one-time gift of shop items,
            # so the thing after "of" must be a shop item ID.
            match = re.match(r"^([+-]?\d+)\s+(for|of)\s+(\S+)$", clause, re.IGNORECASE)
            if not match:
                report.error(where, f"reward clause {clause!r} doesn't match '+N for <ID>' or '+N of SH##'")
                continue
            if match.group(2).lower() == "of" and not re.match(r"^SH\d+$", match.group(3)):
                report.error(where, f"reward clause {clause!r}: '+N of' must name a shop item (SH##)")
                continue
            rewards.append({"delta": int(match.group(1)), "target": match.group(3)})
        return rewards

    if kind == "target_delta_list":
        # "BO05 +1; M12 -2; SH04; BO01 +1-6" -> [{"target": "BO05", "delta": 1},
        # {"target": "M12", "delta": -2}, {"target": "SH04", "delta": None},
        # {"target": "BO01", "delta": {"min": 1, "max": 6}}]
        #
        # Cameron's own format (2026-09-25), for the Office Hours Visitors
        # tab's Reward/Penalty columns: unlike "reward_list" above (Staff's
        # "+N for <ID>", one fixed sign of thing per column), a single cell
        # here can mix targets AND signs together — a visitor's Reward
        # column can read "BO05 +1", a Penalty column "BO05 -2" — because
        # which kind of thing a target IS (a booster standing bump, a
        # modifier grant, a shop item) is read from its own ID prefix at
        # runtime, not from this column. A target's delta is one of three
        # shapes: absent (a modifier/shop item is granted outright, not
        # incremented — "M12" alone is valid), a single fixed signed number
        # ("+1", "-2"), or a range to roll at apply time ("+1-6", same
        # "min-max" shape the "range" kind above already uses elsewhere,
        # with an optional leading "+" as pure decoration — "1-6" means the
        # same thing). Rolling a range delta is the applying code's job
        # (mirroring how BattleSetup._opponent_count() rolls its own range),
        # not this exporter's — this only ever produces the {"min","max"}
        # shape, never a rolled number.
        entries = []
        for clause in text.split(";"):
            clause = clause.strip()
            if not clause:
                continue
            head_match = re.match(r"^(\S+)(?:\s+(.+))?$", clause)
            if not head_match:
                report.error(where,
                    f"target clause {clause!r} doesn't match '<ID>', '<ID> +N', or '<ID> min-max'")
                continue
            target, rest = head_match.group(1), head_match.group(2)
            # A pool: "BO01|BO02|BO03 +1" — one of these is picked at random
            # when the entry is applied (Cameron, 2026-09-25: the pool is set
            # in the cell, the code only picks). Exported as "target_pool"
            # rather than "target", so nothing can mistake the whole string
            # for a single ID.
            head = {"target": target}
            if "|" in target:
                pool = [part.strip() for part in target.split("|") if part.strip()]
                if not pool:
                    report.error(where, f"target clause {clause!r} has an empty pool")
                    continue
                head = {"target_pool": pool}
            if rest is None:
                entries.append({**head, "delta": None})
                continue
            rest = rest.strip()
            range_match = re.match(r"^\+?(-?\d+)\s*-\s*(-?\d+)$", rest)
            if range_match:
                entries.append({
                    **head,
                    "delta": {"min": int(range_match.group(1)), "max": int(range_match.group(2))},
                })
                continue
            fixed_match = re.match(r"^([+-]\d+)$", rest)
            if fixed_match:
                entries.append({**head, "delta": int(fixed_match.group(1))})
                continue
            report.error(where,
                f"target clause {clause!r} doesn't match '<ID>', '<ID> +N', or '<ID> min-max'")
        return entries

    if kind == "json":
        try:
            return json.loads(text)
        except json.JSONDecodeError as exc:
            report.error(where, f"is not valid JSON ({exc.msg}): {text!r}")
            return None

    # Numbers. Excel hands back floats for everything, so an "int" column
    # arrives as 3.0 and needs rounding back to 3.
    try:
        number = float(text)
    except ValueError:
        report.error(where, f"should be a number but reads {text!r}")
        return None

    if kind == "int":
        if abs(number - round(number)) > 1e-9:
            report.warn(where, f"expected a whole number, got {number} — rounded to {round(number)}")
        return int(round(number))

    if kind == "pct" and number > 1.0:
        report.warn(
            where,
            f"is {number}, but shares are stored as fractions (0.3 means 30%). "
            "Divide it by 100 in the workbook.",
        )

    return number


def read_table(sheet, config, sheet_name, report):
    """Reads one ordinary tab into a list of dictionaries."""
    rows = list(sheet.iter_rows(values_only=True))
    if not rows:
        report.error(sheet_name, "the tab is empty")
        return []

    headers = [normalise_header(cell) for cell in rows[0]]
    optional = {normalise_header(name) for name in config.get("optional", [])}

    # Work out which spreadsheet column each JSON key comes from.
    column_index = {}
    for header, key, kind in config["columns"]:
        wanted = normalise_header(header)
        if wanted in headers:
            column_index[key] = (headers.index(wanted), kind)
        elif wanted in optional:
            column_index[key] = (None, kind)   # exports as null
            report.warn(
                sheet_name,
                f"column '{header}' is not in the workbook yet, so every "
                f"'{key}' is empty. See design/proposals/ for the proposed version.",
            )
        else:
            report.error(sheet_name, f"expected a column called '{header}' and could not find it")
            column_index[key] = (None, kind)

    id_pattern = config.get("id_pattern")
    drop_rows = config.get("drop_rows")
    records, skipped = [], []

    for row_number, row in enumerate(rows[1:], start=2):
        if row is None or all(is_null(cell) for cell in row):
            continue

        first = "" if row[0] is None else str(row[0]).strip()

        if drop_rows is not None and first in drop_rows:
            continue
        if id_pattern and not re.match(id_pattern, first):
            # A row with a blank first cell is a summary or spacer row at the
            # bottom of a tab — not worth mentioning. A row with something in
            # it might be a mistyped ID, so that one gets reported.
            if first:
                skipped.append(f"row {row_number} ({first!r})")
            continue

        record = {}
        for header, key, kind in config["columns"]:
            index, kind = column_index[key]
            cell = None if index is None or index >= len(row) else row[index]
            record[key] = coerce(cell, kind, f"{sheet_name} row {row_number}, '{header}'", report)
        records.append(record)

    if skipped:
        # These are almost always the summary rows at the bottom of a tab.
        # Listed rather than dropped in silence, so a mistyped ID is visible.
        report.note(
            f"{sheet_name}: skipped {len(skipped)} non-data row(s): {', '.join(skipped)}"
        )

    return records


def read_balance(sheet, report):
    """
    The Balance tab is a list of levers, not a table, and may hold an XP tier
    sub-table. This turns it into one object:

        { "starter_deck_size": 15, ..., "xp_tiers": {...} }
    """
    levers, xp_tiers = {}, {}
    section = None

    for row_number, row in enumerate(sheet.iter_rows(values_only=True), start=1):
        if row is None or all(is_null(cell) for cell in row):
            continue

        label = "" if row[0] is None else str(row[0]).strip()
        if not label or label == "Lever":
            continue

        value = row[1] if len(row) > 1 else None

        # A section header announces the XP tier sub-table.
        if label.upper() == "XP TIER TABLE":
            section = "xp"
            continue

        where = f"Balance row {row_number}, '{label}'"

        if section == "xp" and re.match(r"^(Starter|Tier \d+)$", label):
            xp_tiers[label] = coerce(value, "int", where, report)
            continue

        # Anything else is an ordinary lever. Leaving the section marker set
        # would swallow later levers, so clear it once we're past a sub-table.
        section = None
        number = coerce(value, "num", where, report)
        # Levers like "Starter deck size" are counts. Writing them as 12
        # rather than 12.0 keeps the JSON readable; the decimals that matter
        # (weights, shares) are untouched.
        if isinstance(number, float) and number.is_integer():
            number = int(number)
        levers[slugify(label)] = number

    levers["xp_tiers"] = xp_tiers
    return levers


def read_lists(sheet, report):
    """
    The Lists tab holds the dropdown options for the rest of the workbook —
    one independent list per column, each a different length. Exported so the
    validator can check spelling against the same options you see in Excel.
    """
    rows = list(sheet.iter_rows(values_only=True))
    if not rows:
        report.error("Lists", "the tab is empty")
        return {}

    headers = [None if cell is None else str(cell).strip() for cell in rows[0]]
    lists = {}
    for index, header in enumerate(headers):
        if not header:
            continue
        values = []
        for row in rows[1:]:
            cell = row[index] if index < len(row) else None
            if not is_null(cell):
                values.append(str(cell).strip())
        lists[slugify(header)] = values
    return lists


# ---------------------------------------------------------------------------
# Cross-reference validation
# ---------------------------------------------------------------------------
# Everything below answers one question: does every ID in the workbook point
# at something that actually exists? A card whose suit is misspelled, a module
# naming an opponent who isn't in the roster — these are the mistakes that are
# invisible in a spreadsheet and fatal in a game.

def room_target_known(target, stages):
    """True when a bonus's target names a room: a stage ID, or a TYPE: / COMMITTEE: that at least one stage carries (RoomTargets.gd)."""
    for prefix, column in (("TYPE:", "stage_type"), ("COMMITTEE:", "committee")):
        if target.startswith(prefix):
            wanted = target[len(prefix):].strip()
            return bool(wanted) and any(str(s.get(column) or "").strip() == wanted for s in stages)
    return any(s["stage_id"] == target for s in stages)


def near_duplicate_words(words):
    """Pairs of words so alike that one is probably a typing slip of the other ("Town Hall", "Town Halls")."""
    import difflib
    words = sorted(words)
    return [(a, b) for i, a in enumerate(words) for b in words[i + 1:]
            if difflib.SequenceMatcher(None, a.lower(), b.lower()).ratio() >= 0.88]


def ids_from(records, key):
    return {r[key] for r in records if r.get(key)}


def fold_topic_positions(data, report):
    """Folds a topic's six party columns (2026-12-24) into "positions", the shape a bill's own have: [{"party_id", "disposition"}]. All
    six or none: the stance screen shows every party's leader."""
    for topic in data.get("topics", []):
        found = {k[len("party_"):]: topic.pop(k) for k in [k for k in topic if k.startswith("party_")]}
        filled = {k: str(v).strip() for k, v in found.items() if v}
        for party_id, stance in filled.items():
            if stance not in BILL_DISPOSITIONS:
                report.error("Topics", f"{topic.get('topic_id')} {party_id} is '{stance}': it must be one of {', '.join(BILL_DISPOSITIONS)}")
        if filled and len(filled) < len(found):
            report.error("Topics", f"{topic.get('topic_id')} says where some parties stand but not {', '.join(sorted(set(found) - set(filled)))}")
        topic["positions"] = [{"party_id": party_id, "disposition": stance} for party_id, stance in sorted(filled.items())]


PARTY_STEPS = ("Directive", "Votes", "Opinion")


def check_party_cards(data, report):
    """The cards the parties give (2027-01-01): a real party and step, one card for each, and an item for every one-use card."""
    parties = {party["party_id"] for party in data["parties"]}
    granted = {str(grant.get("target") or "") for item in data["shop"] for grant in item.get("grants") or []}
    seen = {}
    for card in data["cards"]:
        cid, party, step = card["card_id"], card.get("party"), card.get("party_step")
        for column in ("one_use", "once_a_turn"):
            if card.get(column) not in (None, "Yes", "No"):
                report.error("cards", f"{cid} has {column} '{card[column]}': it must be Yes, No or blank")
        if not party and not step:
            continue
        if party not in parties:
            report.error("cards", f"{cid} has Party '{party}', which is not in the Parties tab")
        if step not in PARTY_STEPS:
            report.error("cards", f"{cid} has Party Step '{step}': it must be one of {', '.join(PARTY_STEPS)}")
        if (party, step) in seen:
            report.error("cards", f"{cid} and {seen[(party, step)]} are both the {step} card of {party}")
        seen[(party, step)] = cid
        if not card.get("giver_line"):
            report.error("cards", f"{cid} is a party card with no Giver Line: the whip or the leader would say nothing")
        if step == "Opinion" and card.get("one_use") == "Yes":
            report.error("cards", f"{cid} is given for a high opinion, so it cannot be One Use")
        if step in ("Directive", "Votes") and (card.get("one_use") != "Yes" or cid not in granted):
            report.error("cards", f"{cid} is a {step} card: it must be One Use, with a Shop item whose Grants names it")


def check_topics(data, report, topic_ids):
    """Topics (2026-12-20): each needs a name and stakeholders on both sides (existing organizations only); a level's Topic must exist,
    must not share a level with a bill, and a Retired cell is Yes or blank."""
    booster_ids = {str(b.get("booster_id")) for b in data.get("boosters", []) if isinstance(b, dict)}
    for topic in data.get("topics", []):
        tid = topic.get("topic_id")
        if not topic.get("name"):
            report.error("Topics", f"{tid} has no Topic Name")
        pluses, minuses = 0, 0
        for part in str(topic.get("stakeholders_override") or "").split(";"):
            part = part.strip()
            if not part:
                continue
            if part[-1] not in "+-" or part[:-1] not in booster_ids:
                report.error("Topics", f"{tid} Stakeholders Override entry '{part}' must be an existing organization (BOxx) followed by + or -")
            elif part[-1] == "+":
                pluses += 1
            else:
                minuses += 1
        if pluses == 0 or minuses == 0:
            report.error("Topics", f"{tid} needs organizations on both sides (BOxx+ and BOxx-) in Stakeholders Override")
    bills = set((data.get("floor_votes") or {}).keys()) if isinstance(data.get("floor_votes"), dict) else set()
    for level in data.get("levels", []):
        lid = level.get("level_id")
        topic = level.get("topic")
        if topic:
            if topic not in topic_ids:
                report.error("Levels", f"{lid} names Topic '{topic}', which is not in the Topics tab")
            if any(str(level.get(f"stage_{n}") or "").strip() in bills for n in range(1, 11)):
                report.error("Levels", f"{lid} names a Topic and a bill: a level is about one or the other")
        if level.get("retired") not in (None, "Yes", "No"):
            report.error("Levels", f"{lid} has Retired '{level.get('retired')}': it must be Yes, No or blank")


def news_stories(data):
    """What a ticker, notice or venue line with the condition `news` may name: a story about the player's bills, or an international moment."""
    return {"visit_success", "lobbyist_work"} | {m.get("moment_id") for m in data.get("bar_moments", [])}


# The trigger of an event that a bar at an extreme opens (the Bar Extremes tab says which).
BAR_EXTREME_TRIGGER = "Bar Extreme"
# An emergency motion always carries, with few Nays and abstentions (Cameron, 2026-12-24): at least this many of the 101 members vote Aye.
EMERGENCY_MOTION_AYES = 81


def check_bar_extremes(data, report):
    """The Bar Extremes tab (2026-12-24, Cameron): every row names a real bar and band; a row switched on also needs everything it opens."""
    bars = {b.get("bar_id"): b for b in data.get("bars", [])}
    bands = {(b.get("band_set"), b.get("band")): b for b in data.get("bar_bands", [])}
    events = {e.get("event_id"): e for e in data.get("events", [])}
    scenes = {s.get("event_id"): s for s in data.get("decision_scenes", [])}
    bills = data.get("floor_votes") or {}
    topics = {t.get("topic_id") for t in data.get("topics", [])}
    children = {}
    for scene in data.get("decision_scenes", []):
        children.setdefault(scene.get("follows"), []).append(scene)
    named, seen = set(), set()
    for row in data.get("bar_extremes", []):
        where = f"Bar Extremes {row.get('bar_id')} {row.get('band')}"
        band = bands.get((bars.get(row.get("bar_id"), {}).get("band_set"), row.get("band")))
        if band is None:
            report.error(where, "Bar ID and Band must be a bar and one of its bands")
            continue
        if where in seen:
            report.error(where, "is listed twice")
        seen.add(where)
        if None in (row.get("weekly_funds"), row.get("weekly_campaign_fund"), row.get("overturned_at")) or not row.get("donor_group"):
            report.error(where, "needs a Donor Group, Weekly Funds, Weekly Campaign Fund and Overturned At")
        elif band["min"] <= row["overturned_at"] <= band["max"]:
            report.error(where, "Overturned At lies inside the band, so the law would end where it began")
        if not str(row.get("active") or "").lower().startswith("yes"):
            continue
        if row.get("topic_id") not in topics:
            report.error(where, f"Topic {row.get('topic_id')!r} is not in the Topics tab")
        for column in ("bill_id", "overturn_bill_id"):
            if row.get(column) not in bills:
                report.error(where, f"{column.replace('_', ' ').title()} {row.get(column)!r} is not in Floor Vote Bills")
        wanted = [lv for lv in data.get("levels", []) if lv.get("topic") == row.get("topic_id") or row.get("bill_id") in [lv.get(f"stage_{n}") for n in range(1, 11)]]
        if len(wanted) != 2:
            report.error(where, f"needs one level for the topic and one for the bill; it has {len(wanted)}")
        for level in wanted:
            if str(level.get("needs_discovery") or "").lower() != "yes":
                report.error(where, f"{level['level_id']} must have Needs Discovery Yes: only the folder opens it")
        for column in ("folder_event_id", "overturn_event_id"):
            eid = row.get(column)
            if events.get(eid, {}).get("trigger") != BAR_EXTREME_TRIGGER or eid not in scenes:
                report.error(where, f"{column.replace('_', ' ').title()} {eid!r} must be an event with Trigger {BAR_EXTREME_TRIGGER} and a row in Decision Scenes")
            named.add(eid)
        opened = str(scenes.get(row.get("folder_event_id"), {}).get("activates") or "")
        for level in wanted:
            if f"unlock:{level['level_id']}" not in opened:
                report.error(where, f"the folder's Decision Scenes row must unlock {level['level_id']} in Activates")
        chain = [scenes.get(row.get("overturn_event_id"), {})]
        for scene in chain:
            chain += children.get(scene.get("scene_id"), []) if scene else []
        if not any(s.get("vote_bill") == row.get("overturn_bill_id") for s in chain):
            report.error(where, f"no scene that follows {row.get('overturn_event_id')} holds the vote on {row.get('overturn_bill_id')} (Vote Bill)")
        if not any(s.get("whip_bill") == row.get("overturn_bill_id") for s in chain):
            report.error(where, f"no scene that follows {row.get('overturn_event_id')} is the whip's on {row.get('overturn_bill_id')} (Whip Bill)")
        ayes = sum(p.get("votes_yes") or 0 for p in bills.get(row.get("overturn_bill_id"), {}).get("positions", []))
        if ayes < EMERGENCY_MOTION_AYES:
            report.error(where, f"{row.get('overturn_bill_id')} starts at {ayes} Aye; an emergency motion always carries, so it needs {EMERGENCY_MOTION_AYES} or more")
    for eid, event in events.items():
        if event.get("trigger") == BAR_EXTREME_TRIGGER and eid not in named:
            report.warn(f"Events {eid}", f"has Trigger {BAR_EXTREME_TRIGGER}, but no active row of Bar Extremes names it, so it never comes")


def check_alignment_bars(data, report):
    """The alignment bars (2026-12-24, Cameron): bands cover every number from a bar's Min to its Max exactly once, goals and moments
    name things that exist, and an active bar can be opened by a landing somewhere."""
    bars = {b.get("bar_id"): b for b in data.get("bars", [])}
    regions = {r.get("region_id") for r in data.get("regions", [])}
    bands = {}
    for band in data.get("bar_bands", []):
        bands.setdefault(band.get("band_set"), []).append(band)
    for bid, bar in bars.items():
        cells = [bar.get(k) for k in ("start", "min", "max", "drift_min", "drift_max")]
        if None in cells:
            report.error("Bars", f"{bid} needs a number in Start, Min, Max, Drift Min and Drift Max")
            continue
        start, low, high, drift_low, drift_high = cells
        if not low <= start <= high or drift_low > drift_high:
            report.error("Bars", f"{bid}: Start must lie between Min and Max, and Drift Min must not be above Drift Max")
        expected = low
        for band in sorted(bands.get(bar.get("band_set"), []), key=lambda b: b.get("min") or 0):
            if band.get("min") != expected or band.get("max") is None or band["max"] < band["min"]:
                report.error("Bar Bands", f"{bar.get('band_set')} {band.get('band')} should start at {expected}: bands may not leave a gap or overlap")
                break
            expected = band["max"] + 1
        else:
            if expected != high + 1:
                report.error("Bar Bands", f"{bar.get('band_set')} must end at {high}, the Max of {bid}")
        if str(bar.get("active") or "").lower().startswith("yes") and not any(r.get("bar_id") == bid for r in data.get("region_bars", [])):
            report.error("Region Bars", f"{bid} is active, but no region opens it")
    for row in data.get("region_bars", []):
        if row.get("region_id") not in regions or row.get("bar_id") not in bars:
            report.error("Region Bars", f"{row.get('region_id')} / {row.get('bar_id')}: both must exist in Regions and Bars")
    shop = {i.get("item_id"): i for i in data.get("shop", [])}
    for region in data.get("regions", []):
        where = f"Regions {region.get('region_id')}"
        ticket = shop.get(region.get("ticket_item"))
        if ticket is None or ticket.get("travel_mode") != "region" or ticket.get("region_id") != region.get("region_id"):
            report.error(where, f"Ticket Item ID {region.get('ticket_item')!r} must be a Shop row with Travel Mode region and this Region ID")
        if region.get("tickets_from") and not _real_date(region["tickets_from"]):
            report.error(where, f"Tickets From {region['tickets_from']!r} is not a real YYYY.MM.DD date")
    for item in shop.values():
        if item.get("region_id") and item["region_id"] not in regions:
            report.error(f"Shop {item.get('item_id')}", f"Region ID {item['region_id']!r} is not in the Regions tab")
    for activity in data.get("venue_activities", []):
        for effect in activity.get("bar_effects") or []:
            if effect.get("target") not in bars:
                report.error(f"Venue Activities {activity.get('activity_id')}", f"Bar Effects names '{effect.get('target')}', which is not in the Bars tab")
    for table, columns, name in (("event_choices", ("bar_effects",), "Event Choices"), ("law_effects", ("bar_effects",), "Law Effects"), ("stages", ("bar_effects_support", "bar_effects_oppose"), "Stages")):
        for row in data.get(table, []):
            for column in columns:
                for effect in row.get(column) or []:
                    if effect.get("target") not in bars:
                        report.error(f"{name} {row.get('event_id') or row.get('stage_id') or row.get('law_id')}", f"Bar Effects names '{effect.get('target')}', which is not in the Bars tab")
    known = {"Party": {p.get("party_id") for p in data.get("parties", [])}, "Booster": {b.get("booster_id") for b in data.get("boosters", [])}}
    seen = set()
    for goal in data.get("bar_goals", []):
        name = f"{goal.get('bar_id')} {goal.get('who')}"
        bar = bars.get(goal.get("bar_id"), {})
        if not bar or goal.get("who") not in known.get(goal.get("kind"), set()):
            report.error("Bar Goals", f"{name}: the bar must exist, Kind must be Party or Booster, and the ID must exist")
            continue
        if goal.get("min") is None or goal.get("max") is None or not (bar.get("min") or 0) <= goal["min"] <= goal["max"] <= (bar.get("max") or 100):
            report.error("Bar Goals", f"{name}: Min and Max must be a range inside the bar")
        for reward in goal.get("rewards") or []:
            if reward.get("target") not in known["Booster"]:
                report.error("Bar Goals", f"{name}: Rewards may only name organizations (BOxx), not '{reward.get('target')}'")
        if name in seen:
            report.error("Bar Goals", f"{name} is listed twice")
        seen.add(name)
    for moment in data.get("bar_moments", []):
        mid = moment.get("moment_id")
        bar = bars.get(moment.get("bar_id"))
        if not bar or not moment.get("delta"):
            report.error("Bar Moments", f"{mid} needs an existing Bar ID and a Delta that is not 0")
            continue
        only = moment.get("only_in_band")
        if only and only not in {b.get("band") for b in bands.get(bar.get("band_set"), [])}:
            report.error("Bar Moments", f"{mid}: Only In Band '{only}' is not one of the bar's bands")
        if not any(t.get("condition_type") == "news" and t.get("condition_target") == mid for t in data.get("office_ticker", [])):
            report.error("Bar Moments", f"{mid} has no ticker line (condition_type news, condition_target {mid}), so the player would never learn why the bar moved")


def validate(data, report):
    suits = ids_from(data["suits"], "element")
    # Kin Suit (Suits tab): each suit's kin must be another real suit, and the
    # pairing must run both ways (Earnest <-> Data Driven), so the rule is fair.
    kin_by_suit = {r["element"]: r.get("kin_suit") for r in data["suits"] if r.get("element")}
    for suit, kin in kin_by_suit.items():
        if kin is None:
            continue
        if kin not in suits or kin == suit:
            report.error("Suits", f"{suit}: Kin Suit '{kin}' is not another suit")
        elif kin_by_suit.get(kin) != suit:
            report.error("Suits", f"{suit}: Kin Suit '{kin}' does not name {suit} back")
    stage_ids = ids_from(data["stages"], "stage_id")
    bill_ids_all = set((data.get("floor_votes") or {}).keys()) if isinstance(
        data.get("floor_votes"), dict) else set()
    # A topic (TPxx) can be named wherever a bill is, to scope a line or a question to it.
    topic_ids = {t.get("topic_id") for t in data.get("topics", []) if t.get("topic_id")}
    bill_ids_all |= topic_ids
    check_topics(data, report, topic_ids)
    check_alignment_bars(data, report)
    check_bar_extremes(data, report)
    segment_names = {r["name_en"] for r in data["segments"] if r.get("name_en")}
    segment_ids = ids_from(data["segments"], "segment_id")
    card_ids = ids_from(data["cards"], "card_id")
    mod_ids = ids_from(data["modifiers"], "mod_id")
    booster_ids = ids_from(data["boosters"], "booster_id")
    opp_ids = ids_from(data["opponents"], "opp_id")
    level_ids = ids_from(data["levels"], "level_id")
    staff_ids = ids_from(data["staff"], "staff_id")
    party_ids = ids_from(data.get("parties", []), "party_id")
    bill_ids = set(data.get("floor_votes", {}).keys())
    party_names = {r["name"] for r in data.get("parties", []) if r.get("name")}
    # The Balance tab's XP-tier sub-table is gone from this workbook pull, so
    # this is always empty for now, and the card-tier check below is skipped.
    tier_names = set(data["balance"].get("xp_tiers", {}).keys())
    lists = data.get("lists", {})

    # --- duplicate IDs -----------------------------------------------------
    for name, key in [
        ("cards", "card_id"), ("stages", "stage_id"), ("segments", "segment_id"),
        ("modifiers", "mod_id"), ("boosters", "booster_id"), ("opponents", "opp_id"),
        ("suits", "element"), ("levels", "level_id"), ("staff", "staff_id"),
        ("shop", "item_id"), ("parties", "party_id"),
    ]:
        seen = set()
        for record in data[name]:
            value = record.get(key)
            if value in seen:
                report.error(name, f"{key} '{value}' appears more than once")
            seen.add(value)

    # --- cards -------------------------------------------------------------
    for card in data["cards"]:
        cid = card["card_id"]
        if card["suit"] not in suits:
            report.error("cards", f"{cid} has suit '{card['suit']}', which is not in the Suits tab")
        if card["target_segment"] and card["target_segment"] != "Any":
            if card["target_segment"] not in segment_names:
                report.error(
                    "cards",
                    f"{cid} targets segment '{card['target_segment']}', "
                    "which is not in the Segments tab",
                )
        if card["tier"] and tier_names and card["tier"] not in tier_names:
            report.error(
                "cards",
                f"{cid} has tier '{card['tier']}', which is not in the Balance XP tier table",
            )
        if card["type"] and lists.get("types") and card["type"] not in lists["types"]:
            report.error("cards", f"{cid} has type '{card['type']}', which is not in the Lists tab")
        if card["cost"] is None:
            report.error("cards", f"{cid} has no cost")
        # Discard cards (2026-10-21): the drafting rules are only Tier 1 and 2,
        # only Duplicitous, Divisive, Emotional and Data Driven, Tier 1 discards
        # 2 to play or cycles 1-for-1, Tier 2 discards 1 to play or cycles 1
        # for up to 2. They are a guide for generating and balancing cards, not
        # a limit (Cameron, 2026-10-31): a card the workbook writes differently
        # keeps its own numbers, so a departure is a warning, never an error.
        to_play = card.get("discard_to_play") or 0
        for_draw = card.get("discard_for_draw") or 0
        if (to_play or for_draw) and not card.get("party"):
            if card["suit"] not in ("Duplicitous", "Divisive", "Emotional", "Data Driven"):
                report.warn("cards", f"{cid} discards cards, which the drafting rule gives only Duplicitous, Divisive, Emotional and Data Driven cards")
            if card["tier"] not in ("1", "2"):
                report.warn("cards", f"{cid} discards cards, which the drafting rule gives only Tier 1 and Tier 2 cards")
            if to_play and for_draw:
                report.warn("cards", f"{cid} has both Discard To Play and Discard For Draw (the engine uses Discard To Play)")
            required = {"1": 2, "2": 1}.get(card["tier"])
            if to_play and to_play != required:
                report.warn("cards", f"{cid} discards {to_play} to play; the drafting rule for a Tier {card['tier']} card is {required}")
            if for_draw:
                limit = {"1": 1, "2": 2}.get(card["tier"], 0)
                if for_draw != 1 or not (1 <= (card.get("draw") or 0) <= limit):
                    report.warn("cards", f"{cid} cycles {for_draw} for {card.get('draw')}; the drafting rule for a Tier {card['tier']} card is discard 1, draw 1 to {limit}")

    check_party_cards(data, report)

    # --- affinity ----------------------------------------------------------
    for row in data["affinity"]:
        if row["element"] not in suits:
            report.error("affinity", f"'{row['element']}' is not in the Suits tab")
        for stage_id in row["multipliers"]:
            if stage_id not in stage_ids:
                report.error("affinity", f"column '{stage_id}' is not a stage in the Stages tab")

    combat_stages = {r["stage_id"] for r in data["stages"] if r.get("mode") == "Combat"}
    covered = set()
    for row in data["affinity"]:
        covered |= set(row["multipliers"].keys())
    for stage_id in sorted(combat_stages - covered):
        report.error("affinity", f"combat stage {stage_id} has no affinity column")
    for element in sorted(suits):
        if element not in {r["element"] for r in data["affinity"]}:
            report.error("affinity", f"suit '{element}' has no affinity row")

    # --- stages ------------------------------------------------------------
    for stage in data["stages"]:
        sid = stage["stage_id"]
        if stage["favored_suit"] and stage["favored_suit"] not in suits:
            report.error("stages", f"{sid} favours '{stage['favored_suit']}', which is not a suit")

        mix = stage["segment_mix"]
        # "% Other" isn't a segment (no matching Segments row), but it's
        # still part of the audience and belongs in the 100% check.
        total = sum(v for v in mix.values() if v is not None) + (stage.get("pct_other") or 0)
        if mix and abs(total - 1.0) > 0.001:
            report.error(
                "stages",
                f"{sid} audience shares add up to {total:.0%}, not 100%",
            )

        own_party = str(stage.get("own_party_only") or "").strip()
        if own_party and own_party not in ("Yes", "No"):
            report.error("stages", f"{sid} Own Party Only is '{own_party}': write Yes, No or leave it blank")

        rise_lo = stage.get("threshold_rise_min")
        rise_hi = stage.get("threshold_rise_max")
        rise_cap = stage.get("threshold_cap")
        if rise_lo is not None or rise_hi is not None or rise_cap is not None:
            if rise_lo is None or rise_hi is None:
                report.error("stages", f"{sid} sets part of the threshold rise: fill in both Threshold Rise Min and Max (or neither)")
            elif rise_lo < 0 or rise_hi < rise_lo:
                report.error("stages", f"{sid} Threshold Rise is {rise_lo} to {rise_hi}: Min must be 0 or more and Max at least Min")
            if stage.get("bar_model") != "Survival":
                report.warn("stages", f"{sid} has a threshold rise but is not a Survival (TV debate) stage, so it is ignored")
            top = stage.get("bar_max")
            if rise_cap is not None and stage.get("win_threshold") is not None and rise_cap < stage["win_threshold"]:
                report.error("stages", f"{sid} Threshold Cap {rise_cap} is below its Win threshold {stage['win_threshold']}")
            if rise_cap is not None and top is not None and rise_cap > top:
                report.error("stages", f"{sid} Threshold Cap {rise_cap} is above its Bar max {top}")

        if stage["mode"] == "Combat":
            for field in ("turn_limit", "energy_per_turn", "hand_size", "gaffe_limit"):
                if stage[field] is None:
                    report.error("stages", f"{sid} is a combat stage but has no {field}")
            # Audit E-01 (2026-11-16): these four numbers decide how a fight
            # ends. A blank one used to be a warning; a room with a blank
            # threshold could neither be won nor lost on its turn limit.
            for field in ("bar_max", "win_threshold", "player_start", "opp_start"):
                if stage[field] is None:
                    report.error(
                        "stages",
                        f"{sid} is a combat stage but has no {field}. Write the number in the "
                        "Stages tab (a blank here made a fight that never ends)",
                    )
            # Cameron 2026-11-30: a card's points are the bar's points, so a room read as a percentage is 100 points and "35%" means 35 points.
            if stage.get("bar_value_kind") == "Percentage" and stage.get("bar_max") not in (None, 100):
                report.error(
                    "stages",
                    f"{sid} reads its bar as a percentage but its Bar max is {stage['bar_max']}: a percentage room is 100 points "
                    "(a card's points move the bar one for one)",
                )

    # --- modifiers ---------------------------------------------------------
    valid_effect_types = {
        "RESOURCE_BONUS_ON_WIN", "STAGE_START_BONUS", "HAND_SIZE_BONUS",
        "GAFFE_LIMIT_BONUS", "FUNDS_INCOME_FREEZE", "PARTY_BILL_FLIP_BONUS",
    }
    for mod in data["modifiers"]:
        mid = mod["mod_id"]
        triggers = mod["trigger_segment_or_booster"] or []
        for trigger in triggers:
            if trigger.startswith("SG") and trigger not in segment_ids:
                report.error(
                    "modifiers",
                    f"{mid} triggers on segment '{trigger}', which is not in the Segments tab",
                )
            elif trigger.startswith("BO") and trigger not in booster_ids:
                report.error(
                    "modifiers",
                    f"{mid} triggers on booster '{trigger}', which is not in the Boosters tab",
                )
            elif not trigger.startswith("SG") and not trigger.startswith("BO"):
                report.error(
                    "modifiers",
                    f"{mid} has trigger '{trigger}', which is neither an SGxx segment "
                    "nor a BOxx booster ID",
                )
        if mod["trigger_min_pct"] is None and triggers:
            report.warn(
                "modifiers",
                f"{mid} names a trigger but no trigger min % — "
                "treated as always active once its other condition is met",
            )
        if mod["effect_type"] and mod["effect_type"] not in valid_effect_types:
            report.error(
                "modifiers",
                f"{mid} has Effect Type '{mod['effect_type']}', which is not one of "
                f"{sorted(valid_effect_types)} (data guide §2.1)",
            )
        if mod["effect_type"] in ("STAGE_START_BONUS", "HAND_SIZE_BONUS", "GAFFE_LIMIT_BONUS"):
            # One stage, or several separated by semicolons (2026-10-18).
            for one_target in [t.strip() for t in str(mod["effect_target"] or "").split(";")]:
                if not room_target_known(one_target, data["stages"]):
                    report.error(
                        "modifiers",
                        f"{mid} ({mod['effect_type']}) targets '{one_target}', "
                        "which is not a stage, a TYPE: or a COMMITTEE: in the Stages tab",
                    )
        if mod["effect_type"] == "PARTY_BILL_FLIP_BONUS" and mod["effect_target"] != "PartySupport":
            report.error("modifiers", f"{mid} (PARTY_BILL_FLIP_BONUS) must target PartySupport")
        if (mod.get("second_effect_target") is None) != (mod.get("second_effect_value") is None):
            report.error("modifiers", f"{mid} needs both Second Effect Target and Second Effect Value, or neither")
        if mod.get("second_effect_target") and (mod["effect_type"] != "RESOURCE_BONUS_ON_WIN"
                                                or mod["second_effect_target"] not in ("XP", "Yen", "Jiban", "PartySupport")
                                                or mod["second_effect_target"] == mod["effect_target"]):
            report.error("modifiers", f"{mid}: a Second Effect Target is XP, Yen, Jiban or PartySupport, on a RESOURCE_BONUS_ON_WIN backing, and not the first one again")
        if mod["effect_type"] == "RESOURCE_BONUS_ON_WIN":
            if mod["effect_target"] not in ("XP", "Yen", "Jiban", "PartySupport"):
                report.error(
                    "modifiers",
                    f"{mid} (RESOURCE_BONUS_ON_WIN) targets '{mod['effect_target']}', "
                    "which is not one of XP/Yen/Jiban/PartySupport",
                )

    # --- opponents: stronger moves in higher-tier levels (LateMoves.gd) -----
    for opp in data["opponents"]:
        for tier in (1, 2):
            for word in ("attack", "gain", "guard"):
                bonus = opp.get(f"tier_{tier}_{word}_bonus")
                if bonus and (bonus["min"] < 0 or bonus["max"] < bonus["min"]):
                    report.error("opponents", f"{opp['opp_id']} Tier {tier} {word.capitalize()} Bonus must be a range from 0 up, smallest first")
            rates = [opp.get(f"tier_{tier}_{word}_rate") for word in ("attack", "gain", "guard")]
            if any(rate is not None and rate < 0 for rate in rates):
                report.error("opponents", f"{opp['opp_id']} has a Tier {tier} move rate below 0")
            own = [opp.get(f"intent_{word}_range") for word in ("attack", "gain", "block")]
            if any(own) and not any(o and (r is None or r > 0) for o, r in zip(own, rates)):
                report.error("opponents", f"{opp['opp_id']} would never move in a Tier {tier} level: every move they make has a rate of 0")

    # --- boosters ----------------------------------------------------------
    for booster in data["boosters"]:
        for mod_id in booster["linked_modifiers"] or []:
            if mod_id not in mod_ids:
                report.error(
                    "boosters",
                    f"{booster['booster_id']} links modifier '{mod_id}', "
                    "which is not in the Modifiers tab",
                )

    # --- opponents -----------------------------------------------------------
    for opp in data["opponents"]:
        oid = opp["opp_id"]
        for field in ("suit_1", "suit_2", "suit_3"):
            if opp[field] and opp[field] not in suits:
                report.error("opponents", f"{oid} has {field} '{opp[field]}', which is not a suit")
        # Affiliation is a booster_id since the 2026-09-26 pull. Caught one
        # real mistake this way already: 12 Yezo Heritage Party MPs pointed
        # at BO19-BO30, IDs nothing else in the Boosters tab uses — a
        # party-member row should point at BO17 (Member of Parliament) like
        # every other MP, the same as Cameron confirmed for that batch.
        if opp["affiliation"] and opp["affiliation"] not in booster_ids:
            report.error(
                "opponents",
                f"{oid} has Affiliation '{opp['affiliation']}', which is not in the Boosters tab",
            )
        for stage_id in opp["stages"] or []:
            if stage_id not in stage_ids:
                report.error(
                    "opponents",
                    f"{oid} is listed for stage '{stage_id}', which is not in the Stages tab",
                )
        # A protagonist's own opponent row is kept out of every room on purpose
        # (you never argue against yourself), so it is not worth a warning.
        protagonist_names = {str(p.get("name_en", "")) for p in (data.get("player") or {}).get("protagonists", [])}
        if not opp["stages"] and str(opp.get("name", "")) not in protagonist_names:
            report.warn("opponents", f"{oid} has no Stage listed, so they never appear in a level")

    # Who sits where (Cameron, 2026-10-13):
    #   "Committee on ..."   only MPs whose Role is that committee;
    #   Special Committee    any MP who is not a minister;
    #   Committee of the Cabinet   ministers and committee chairs.
    # Ministers and chairs are read from the Title column ("Minister of ...",
    # "Prime Minister", "Chair of the Committee ...").
    def is_minister(opp):
        return "Minister" in str(opp.get("title") or "")
    def is_chair(opp):
        return "Chair of" in str(opp.get("title") or "")
    for st in data["stages"]:
        st_id, st_name = st["stage_id"], str(st.get("name_en") or "")
        # A bill-specific copy is named "Committee on Finance: Consumption Tax":
        # the room's kind is what comes before the colon (2026-10-18).
        st_name = st_name.split(":")[0].strip()
        seated = [o for o in data["opponents"] if st_id in (o["stages"] or [])]
        if st_name.startswith("Committee on"):
            for opp in seated:
                if opp.get("role") != st_name:
                    report.error("opponents", f"{opp['opp_id']} ({opp.get('role')}) is listed for {st_id} {st_name}, but a committee seats only its own members")
        elif st_name == "Special Committee":
            for opp in seated:
                if opp.get("affiliation") != "BO17" or is_minister(opp):
                    report.error("opponents", f"{opp['opp_id']} is listed for {st_id} {st_name}, which seats MPs who are not ministers")
        elif st_name == "Committee of the Cabinet":
            for opp in seated:
                if not (is_minister(opp) or is_chair(opp)):
                    report.error("opponents", f"{opp['opp_id']} is listed for {st_id} {st_name}, which seats ministers and committee chairs only")

    # --- opponent cues -------------------------------------------------------
    # lean_down was removed as a game mechanic (2026-09-24, IntentRunner.gd)
    # — a Verb outside these three is either a typo or a stale reference to it.
    valid_verbs = {"attack", "gain", "block"}
    # A Party ID in the Opponent ID cell (2026-12-24): what any member of that party says on that topic or bill, in any style.
    party_ids_known = {str(party.get("party_id")) for party in data.get("parties", [])}
    for cue in data.get("opponent_cues", []):
        cue_id = cue["cue_id"]
        if cue["suit"] not in suits and not (cue["suit"] is None and set(cue["opponent_ids"] or []) & party_ids_known):
            report.error(
                "opponent_cues",
                f"{cue_id} has suit '{cue['suit']}', which is not in the Suits tab",
            )
        if cue["verb"] not in valid_verbs:
            report.error(
                "opponent_cues",
                f"{cue_id} has verb '{cue['verb']}', which must be attack, gain, or block",
            )
        for opp_id in cue["opponent_ids"] or []:
            if opp_id not in opp_ids and opp_id not in party_ids_known:
                report.error(
                    "opponent_cues",
                    f"{cue_id} names opponent '{opp_id}', which is not in the Opponents tab (nor a Party ID)",
                )
        if not any(cue.get(f"cue_{i}") for i in range(1, 6)):
            report.warn("opponent_cues", f"{cue_id} has no cue lines written")
        for i in range(1, 6):
            side = cue.get(f"cue_{i}_side")
            if side not in (None, "", "For", "Against", "Ally", "Ally For", "Ally Against", "Undecided"):
                report.error("opponent_cues",
                             f"{cue_id} Cue {i} Side is '{side}': it must be For, Against, Ally, Ally For, Ally Against, Undecided or blank")
            elif side in ("Ally For", "Ally Against") and not cue.get("bill_ids"):
                report.error("opponent_cues", f"{cue_id} Cue {i} Side is '{side}', which needs a Bill ID: with none, an ally's line is shared by every bill")
        for sid in cue.get("stage_ids") or []:
            if sid not in stage_ids:
                report.error("opponent_cues",
                             f"{cue_id} names stage '{sid}', which is not in the Stages tab")
        for bid in cue.get("bill_ids") or []:
            if bid not in bill_ids_all:
                report.error("opponent_cues",
                             f"{cue_id} names bill '{bid}', which is not in Floor Vote Bills")

    # --- law effects (2026-10-12) -------------------------------------------
    bill_ids_known = {b.get("bill_id") for b in data.get("floor_vote_bills", [])} | set(
        (data.get("floor_votes") or {}).keys() if isinstance(data.get("floor_votes"), dict) else [])
    for law in data.get("law_effects", []):
        lid = law["law_id"]
        if bill_ids_known and law.get("bill_id") not in bill_ids_known:
            report.error("Law Effects", f"{lid} names bill '{law.get('bill_id')}', which is not in Floor Vote Bills")
        if str(law.get("outcome") or "").strip().lower() not in ("passed", "failed"):
            report.error("Law Effects", f"{lid} has Outcome '{law.get('outcome')}' — it must be Passed or Failed")
        if str(law.get("timing") or "once").strip().lower() not in ("once", "each level"):
            report.error("Law Effects", f"{lid} has Timing '{law.get('timing')}' — it must be Once, Each level, or blank")
    for bid, bill in (data.get("floor_votes") or {}).items() if isinstance(data.get("floor_votes"), dict) else []:
        req = str(bill.get("vote_requirement") or "").strip().lower()
        if req not in ("", "majority", "supermajority"):
            report.error("Floor Vote Bills", f"{bid} has Vote Requirement '{bill.get('vote_requirement')}' — it must be Majority, Supermajority, or blank")
    # A staff_role condition must name a role the Staff tab really has
    # (2026-10-12). A misspelt role is never hired, so a "hired" line never
    # shows and a "not_hired" line shows always. A warning rather than an
    # error so one bad line cannot stop the whole export.
    known_roles = {member.get("role") for member in data.get("staff", []) if member.get("role")}
    for table in ("office_notices", "office_ticker"):
        for row in data.get(table, []):
            if (row.get("condition_type") == "staff_role" and known_roles
                    and row.get("condition_target") not in known_roles):
                report.warn(table, f"{row.get('notice_id') or row.get('ticker_id')} names the staff role "
                            f"'{row.get('condition_target')}', which is not in the Staff tab "
                            f"({', '.join(sorted(known_roles))}), so it can never be hired")
    # Ticker calendar gates (2026-10-27): weekday names and YYYY.MM.DD dates.
    day_names = {"mon", "tue", "wed", "thu", "fri", "sat", "sun"}
    for row in data.get("office_ticker", []):
        tid = row.get("ticker_id")
        for name in (row.get("weekdays") or []):
            if str(name).strip()[:3].lower() not in day_names:
                report.error("office_ticker", f"{tid} names the day '{name}'; use Mon, Tue, Wed, Thu, Fri, Sat or Sun")
        bounds = []
        for column in ("from_date", "to_date"):
            text = str(row.get(column) or "").strip()
            if not text:
                continue
            parts = text.split(".")
            ok = len(parts) == 3 and all(part.isdigit() for part in parts)
            if ok:
                try:
                    bounds.append(datetime.date(_full_year(int(parts[0])), int(parts[1]), int(parts[2])))
                except ValueError:
                    ok = False
            if not ok:
                report.error("office_ticker", f"{tid}'s {column} '{text}' is not a real date written YYYY.MM.DD")
        yearly = str(row.get("yearly") or "").strip().lower()
        if yearly not in ("", "yes", "no"):
            report.error("office_ticker", f"{tid}'s yearly is '{row.get('yearly')}'; use Yes, No or leave it blank")
        if yearly == "yes" and len(bounds) != 2:
            report.error("office_ticker", f"{tid} repeats yearly, so it needs both a from_date and a to_date")
        if len(bounds) == 2 and bounds[0] > bounds[1] and yearly != "yes":
            report.error("office_ticker", f"{tid}'s from_date is after its to_date")
    for table in ("office_notices", "office_ticker"):
        for row in data.get(table, []):
            if row.get("condition_type") == "law":
                if bill_ids_known and row.get("condition_target") not in bill_ids_known:
                    report.error(table, f"{row.get('notice_id') or row.get('ticker_id')} names bill "
                                 f"'{row.get('condition_target')}', which is not in Floor Vote Bills")
                if str(row.get("condition_op") or "").strip().lower() not in LAW_LINE_WORDS:
                    report.error(table, f"{row.get('notice_id') or row.get('ticker_id')}: a law "
                                 "condition's condition_op must be one of " + ", ".join(LAW_LINE_WORDS))

    topic_ids = {t.get("topic_id") for t in data.get("topics", [])}
    for table in ("office_notices", "office_ticker"):
        for row in data.get(table, []):
            if row.get("condition_type") == "topic" and row.get("condition_target") not in topic_ids:
                report.error(table, f"{row.get('notice_id') or row.get('ticker_id')} names the topic {row.get('condition_target')!r}, which is not in the Topics tab")
            if row.get("condition_type") == "news" and row.get("condition_target") not in news_stories(data):
                report.error(table, f"{row.get('notice_id') or row.get('ticker_id')} names news story "
                             f"'{row.get('condition_target')}'; it must be visit_success, lobbyist_work or a Moment ID")

    # --- player cues (2026-10-12) -------------------------------------------
    # Verb blank = the line fits whatever the card did.
    reply_kinds_asked = {str(q.get("reply_kind") or "").strip()
                         for q in (data.get("questions") or {}).get("stage", [])
                         if isinstance(q, dict) and q.get("reply_kind")}
    reply_kinds_written = {k for c in data.get("player_cues", []) for k in (c.get("reply_kinds") or [])}
    for kind in sorted(reply_kinds_asked - reply_kinds_written):
        report.warn("player_cues", f"Reply Kind '{kind}' is asked by Stage Questions but no "
                    "Player Cues row answers it")
    for cue in data.get("player_cues", []):
        cue_id = cue["cue_id"]
        if cue["suit"] not in suits:
            report.error("player_cues",
                         f"{cue_id} has suit '{cue['suit']}', which is not in the Suits tab")
        if cue.get("verb") and cue["verb"] not in valid_verbs:
            report.error("player_cues",
                         f"{cue_id} has verb '{cue['verb']}', which must be attack, gain, block or blank")
        for sid in cue.get("stage_ids") or []:
            if sid not in stage_ids:
                report.error("player_cues",
                             f"{cue_id} names stage '{sid}', which is not in the Stages tab")
        for bid in cue.get("bill_ids") or []:
            if bid not in bill_ids_all:
                report.error("player_cues",
                             f"{cue_id} names bill '{bid}', which is not in Floor Vote Bills")
        if cue.get("stance") and cue["stance"] not in ("Support", "Oppose"):
            report.error("player_cues",
                         f"{cue_id} has Stance '{cue['stance']}', which must be Support, Oppose or blank")
        # A Stance needs something it is a stance on: a bill, a reply kind, or
        # (2026-11-09, writing review group 2 item H) a topic room's own lines,
        # which a bill level mixes in for a player of that lean.
        if (cue.get("stance") and not cue.get("bill_ids") and not cue.get("reply_kinds")
                and not cue.get("stage_ids")):
            report.error("player_cues", f"{cue_id} has a Stance but no Bill ID, Reply Kind or Stage ID")
        for kind in cue.get("reply_kinds") or []:
            if reply_kinds_asked and kind not in reply_kinds_asked:
                report.error("player_cues",
                             f"{cue_id} names Reply Kind '{kind}', which no Stage Questions row uses")
        if cue.get("reply_kinds") and cue.get("bill_ids"):
            report.error("player_cues", f"{cue_id} has both a Reply Kind and a Bill ID; "
                         "a reply line fits every bill and uses {bill} for the name")
        for theme in cue.get("theme_ids") or []:
            if theme not in KNOWN_THEME_NAMES:
                report.error("player_cues", f"{cue_id} names Theme '{theme}', which is not in the Question Themes tab")
        if cue.get("theme_ids") and (cue.get("bill_ids") or cue.get("reply_kinds") or cue.get("stance")):
            report.error("player_cues", f"{cue_id} has a Theme and also a Bill ID, Reply Kind or Stance; "
                         "a theme line answers a kind of question in any room")
        if not any(cue.get(f"cue_{i}") for i in range(1, 6)):
            report.warn("player_cues", f"{cue_id} has no cue lines written")

    # --- parties ---------------------------------------------------------------
    for party in data.get("parties", []):
        pid = party["party_id"]
        for channel in ("r", "g", "b"):
            value = party.get(channel)
            if value is not None and not (0 <= value <= 255):
                report.error("parties", f"{pid} has {channel.upper()} {value}, outside 0-255")
        leader = party.get("leader_opp_id")
        if leader and leader not in opp_ids:
            report.error(
                "parties",
                f"{pid} names leader '{leader}', which is not in the Opponents tab",
            )
        if not leader:
            report.warn("parties", f"{pid} has no Leader Opp ID yet, so its screen shows a placeholder")
        if party.get("seats") is not None and party["seats"] < 0:
            report.error("parties", f"{pid} has {party['seats']} seats, which is negative")

    total_seats = sum(p.get("seats") or 0 for p in data.get("parties", []))
    if total_seats and total_seats != 101:
        report.warn(
            "parties", f"seats add up to {total_seats}, not the 101-seat house CLAUDE.md §4 fixes",
        )

    # --- floor votes (ST23, National Assembly Floor Voting) -------------------
    # A level names its own bill straight in its stage sequence — a "BIxx"
    # value in a "Stage ID for Part N" cell, same as any other slot would
    # hold an "STxx" — so which bill a level plays is cross-checked down in
    # the "levels" section below, where those slots are already read.
    dispositions = {"Supportive", "Opposed", "Neutral"}
    for bill_id, bill in data.get("floor_votes", {}).items():
        seen_parties = set()
        for position in bill["positions"]:
            party_id = position.get("party_id")
            if party_id not in party_ids:
                report.error(
                    "Floor Vote Party Positions",
                    f"{bill_id} names party '{party_id}', which is not in the Parties tab",
                )
                continue
            seen_parties.add(party_id)
            if position.get("disposition") not in dispositions:
                report.error(
                    "Floor Vote Party Positions",
                    f"{bill_id}/{party_id} has disposition '{position.get('disposition')}', "
                    "which must be Supportive, Opposed, or Neutral",
                )
            for vote_field in ("votes_yes", "votes_no", "votes_abstain"):
                value = position.get(vote_field)
                if value is not None and value < 0:
                    report.error(
                        "Floor Vote Party Positions",
                        f"{bill_id}/{party_id} has a negative {vote_field}",
                    )
        for missing in party_ids - seen_parties:
            report.warn(
                "Floor Vote Party Positions",
                f"{bill_id} has no row for party '{missing}' — that party sits out this vote",
            )

    # --- visitors ------------------------------------------------------------
    for visitor in data.get("visitors", []):
        vid = visitor["visitor_id"]
        if visitor.get("segment") and visitor["segment"] not in segment_names:
            report.error(
                "visitors",
                f"{vid} names segment '{visitor['segment']}', which is not in the Segments tab",
            )

    # --- levels --------------------------------------------------------------
    booster_delta_keys = [f"win_delta_bo{n:02d}" for n in range(1, 33)]
    bills_used_by = {}   # bill_id -> the level(s) that name it, for the duplicate check below
    for level in data["levels"]:
        lid = level["level_id"]
        stage_slots = [level[f"stage_{n}"] for n in range(1, 11) if level.get(f"stage_{n}")]
        if not stage_slots:
            report.error("levels", f"{lid} names no stages at all")
        for slot in stage_slots:
            # A "BIxx" slot plays National Assembly Floor Voting (ST23) with
            # that specific bill — the same slot series every other room
            # uses, just naming a bill instead of a Stage ID (2026-09-27
            # pull). Checked against Floor Vote Bills, not the Stages tab.
            if re.match(r"^BI\d+$", slot):
                if slot not in bill_ids:
                    report.error("levels", f"{lid} names bill '{slot}', which is not in the Floor Vote Bills tab")
                else:
                    bills_used_by.setdefault(slot, []).append(lid)
            elif slot not in stage_ids:
                report.error("levels", f"{lid} uses stage '{slot}', which does not exist")
        for key in booster_delta_keys:
            bo_id = "BO" + key[-2:]
            if level.get(key) is not None and bo_id not in booster_ids:
                report.error("levels", f"{lid} has a '{key}' column, but {bo_id} is not in the Boosters tab")

    for bill_id, levels_naming_it in bills_used_by.items():
        if len(levels_naming_it) > 1:
            report.error(
                "levels",
                f"{bill_id} is named by more than one level ({', '.join(levels_naming_it)}) "
                "— a bill can only be played once",
            )
    # A story vote (P15) is played by its Decision! scene, as a one-stage level made when the scene is answered, so a bill whose
    # scene names it needs no level of its own.
    scene_votes = {str(s.get("vote_bill")) for s in data.get("decision_scenes", []) if s.get("vote_bill")}
    for bill_id in bill_ids - bills_used_by.keys() - scene_votes:
        report.warn("Floor Vote Bills", f"{bill_id} is not named by any level's own stage list")

    # --- staff ---------------------------------------------------------------
    for member in data["staff"]:
        sfid = member["staff_id"]
        for tier_key in ("tier_0_reward", "tier_1_reward", "tier_2_reward"):
            for reward in member.get(tier_key) or []:
                target = reward["target"]
                if target.startswith("BO") and target not in booster_ids:
                    report.error(
                        "staff", f"{sfid} {tier_key} rewards booster '{target}', which does not exist",
                    )
                elif target.startswith("SG") and target not in segment_ids:
                    report.error(
                        "staff", f"{sfid} {tier_key} rewards segment '{target}', which does not exist",
                    )
                elif target.startswith("SH"):
                    # "+1 of SH04": a one-time gift of a shop item (2026-12-18).
                    if target not in {str(r.get("item_id")) for r in data.get("shop", [])}:
                        report.error(
                            "staff", f"{sfid} {tier_key} gives shop item '{target}', which does not exist",
                        )
                elif not target.startswith("BO") and not target.startswith("SG"):
                    report.error(
                        "staff",
                        f"{sfid} {tier_key} rewards '{target}', which is neither a BOxx "
                        "booster, an SGxx segment nor an SHxx shop item",
                    )

    # --- level_intros ----------------------------------------------------------
    # A hired staff member's own line about a level, shown on the Level Intro
    # screen. Entirely optional per (level, role) — most combinations will
    # have no row, and that role just stays silent for that level. Only the
    # rows that do exist are checked here.
    staff_roles = {member["role"] for member in data["staff"] if member.get("role")}
    seen_level_roles = set()
    for cue in data.get("level_intros", []):
        lid = cue["level_id"]
        role = cue["role"]
        if lid not in level_ids:
            report.error("Level Intro Cues", f"{lid} is not in the Levels tab")
        if role not in staff_roles:
            report.error(
                "Level Intro Cues",
                f"'{role}' (for {lid}) is not a role in the Staff tab",
            )
        if (lid, role) in seen_level_roles:
            report.warn(
                "Level Intro Cues",
                f"{lid} has more than one row for '{role}' — the first one wins",
            )
        seen_level_roles.add((lid, role))

    # --- special levels (2026-10-18) -----------------------------------------
    # A Levels row with a Special Trigger is a Special Level: at most one level
    # per trigger, and the trigger must be one the game knows.
    seen_triggers = {}
    for level in data["levels"]:
        trig = (level.get("special_trigger") or "").strip()
        if not trig:
            continue
        if trig not in ("Town Hall", "Steering Committee"):
            report.error("Levels", f"{level['level_id']} has Special Trigger '{trig}', which must be Town Hall, Steering Committee or blank")
        elif trig in seen_triggers:
            report.error("Levels", f"{level['level_id']} and {seen_triggers[trig]} both have Special Trigger '{trig}'")
        seen_triggers[trig] = level["level_id"]

    # --- level_intro_thoughts ----------------------------------------------
    # The player's own internal thought about a level — one optional row
    # per level_id, shown only on bill levels (LevelIntroScreen.gd decides
    # that, not this check).
    seen_thought_levels = set()
    for thought in data.get("level_intro_thoughts", []):
        lid = thought["level_id"]
        if lid not in level_ids:
            report.error("Level Intro Thoughts", f"{lid} is not in the Levels tab")
        seen_thought_levels.add(lid)  # several rows per level are allowed: one is picked at random

    # --- transition_cast / transition_backgrounds / transition_dialogue ----
    # The Stage Transition screen's three pools (§7.9). A blank Stage ID is
    # a deliberate wildcard (PoolPicker.gd), not an omission, so it is never
    # flagged here.
    def _character_kind(character_id):
        if character_id.startswith("OP"):
            return "opponent"
        if character_id.startswith("SF"):
            return "staff"
        return None

    for row in data.get("transition_cast", []):
        tcid = row["transition_cast_id"]
        stage_id = row.get("stage_id")
        if stage_id and stage_id not in stage_ids:
            report.error("Transition Cast", f"{tcid} names stage '{stage_id}', which is not in the Stages tab")
        character_id = row.get("character_id") or ""
        kind = _character_kind(character_id)
        if kind == "opponent" and character_id not in opp_ids:
            report.error("Transition Cast", f"{tcid} names opponent '{character_id}', which is not in the Opponents tab")
        elif kind == "staff" and character_id not in staff_ids:
            report.error("Transition Cast", f"{tcid} names staff '{character_id}', which is not in the Staff tab")
        elif kind is None:
            report.error(
                "Transition Cast",
                f"{tcid} has Character ID '{character_id}' — expected an OPxx opponent or an SFxx staff ID",
            )

    for row in data.get("transition_backgrounds", []):
        tbid = row["transition_background_id"]
        stage_id = row.get("stage_id")
        if stage_id and stage_id not in stage_ids:
            report.error(
                "Transition Backgrounds", f"{tbid} names stage '{stage_id}', which is not in the Stages tab")
        if not row.get("background_id"):
            report.error("Transition Backgrounds", f"{tbid} has no Background ID")

    for row in data.get("transition_dialogue", []):
        tdid = row["transition_dialogue_id"]
        if row.get("bill_id") and row["bill_id"] not in bill_ids_all:
            report.error("Transition Dialogue", f"{tdid} names bill '{row['bill_id']}', which is not in Floor Vote Bills")
        if row.get("stance") and row["stance"] not in ("Support", "Oppose"):
            report.error("Transition Dialogue", f"{tdid} has Stance '{row['stance']}', which must be Support, Oppose or blank")
        if row.get("stance") and not row.get("bill_id"):
            report.error("Transition Dialogue", f"{tdid} has a Stance but no Bill ID")
        for stage_id in [x.strip() for x in str(row.get("stage_id") or "").split(";") if x.strip()]:
            if stage_id not in stage_ids:
                report.error("Transition Dialogue", f"{tdid} names stage '{stage_id}', which is not in the Stages tab")
        character_id = row.get("character_id") or ""
        if character_id == "OPPONENT":
            # A line any opponent may say (2026-12-02): it must be about a bill, or every opponent in every room would say it.
            if not row.get("bill_id"):
                report.error("Transition Dialogue", f"{tdid} has Character ID OPPONENT but no Bill ID")
            continue
        kind = _character_kind(character_id)
        if kind == "opponent" and character_id not in opp_ids:
            report.error("Transition Dialogue", f"{tdid} names opponent '{character_id}', which is not in the Opponents tab")
        elif kind == "staff" and character_id not in staff_ids:
            report.error("Transition Dialogue", f"{tdid} names staff '{character_id}', which is not in the Staff tab")
        elif kind is None and character_id not in ("PLAYER", "BRIEFING_STAFF", "BRIEFING_WHIP", "AMENDMENT"):
            # PLAYER = the protagonist's own internal thought, shown when no
            # staff or opponent is available to speak (2026-10-14).
            # BRIEFING_STAFF / BRIEFING_WHIP = what the hired Policy Research Assistant, or a party whip, says when the vote projection is
            # shown in the middle of a bill level (2026-12-07).
            report.error(
                "Transition Dialogue",
                f"{tdid} has Character ID '{character_id}' — expected an OPxx opponent, an SFxx staff ID, PLAYER, BRIEFING_STAFF, BRIEFING_WHIP or AMENDMENT",
            )

    # --- vote_influence_triggers -------------------------------------------
    # The Floor Vote influence swing's own gate (§7.7): each row names either
    # a meta value (STANDING_NAMES' own four) or a real booster_id. A typo
    # here would silently make that row's own check always fail (0 < any
    # threshold), so it's caught as a readable error instead.
    for row in data.get("vote_influence_triggers", []):
        variable = row["variable"]
        if variable not in STANDING_NAMES and variable not in booster_ids:
            report.error(
                "Vote Influence Triggers",
                f"'{variable}' is neither a meta value ({', '.join(STANDING_NAMES)}) "
                "nor a booster_id in the Boosters tab",
            )
        if row["enabled"] not in (None, "Yes", "No"):
            report.error(
                "Vote Influence Triggers",
                f"'{variable}' has Enabled = '{row['enabled']}' — expected Yes, No, or blank",
            )
        for scoped_party in row.get("applies_to_parties") or []:
            if scoped_party not in party_ids:
                report.error(
                    "Vote Influence Triggers",
                    f"'{variable}' names party '{scoped_party}' in Applies To Parties, "
                    "which is not a party_id in the Parties tab",
                )

    # --- awareness_effects ---------------------------------------------------
    awareness_types = {"DUES_REDUCTION", "FREE_TRAINING_COUPON", "STAGE_START_BONUS",
                       "STANDING_CHANGE", "XP_CHANGE"}
    for row in data.get("awareness_effects", []):
        eid = row["effect_id"]
        if row["meter"] not in ("District", "National"):
            report.error("Awareness Effects", f"{eid} has Meter '{row['meter']}' — expected District or National")
        if row["condition"] not in ("At least", "At most"):
            report.error("Awareness Effects", f"{eid} has Condition '{row['condition']}' — expected At least or At most")
        if row["effect_type"] not in awareness_types:
            report.error("Awareness Effects", f"{eid} has Effect Type '{row['effect_type']}' — expected one of {', '.join(sorted(awareness_types))}")
        if row["timing"] not in ("State", "Week end"):
            report.error("Awareness Effects", f"{eid} has Timing '{row['timing']}' — expected State or Week end")
        if row["stacking"] not in (None, "Flat", "Escalating"):
            report.error("Awareness Effects", f"{eid} has Stacking '{row['stacking']}' — expected Flat, Escalating or blank")
        if row.get("once_per") not in (None, "week", "month"):
            report.error("Awareness Effects", f"{eid} has Once Per '{row['once_per']}' — expected week, month or blank")
        for target in [t.strip() for t in str(row.get("target") or "").split(";") if t.strip()]:
            if row["effect_type"] == "STAGE_START_BONUS" and not room_target_known(target, data["stages"]):
                report.error("Awareness Effects", f"{eid} targets '{target}', which is not a stage, a TYPE: or a COMMITTEE: in the Stages tab")
            if row["effect_type"] == "STANDING_CHANGE" and target not in booster_ids and not target.startswith("TIER:"):
                report.error("Awareness Effects", f"{eid} targets '{target}', which is not a booster_id or TIER:<tier>")

    # --- events --------------------------------------------------------------
    event_ids = set()
    for row in data.get("events", []):
        eid = row["event_id"]
        event_ids.add(eid)
        if row["trigger"] not in ("Buyable", "Random", "Dated", "Followup", "Train", "Campaign", BAR_EXTREME_TRIGGER, *PROMISE_TRIGGERS):
            report.error("Events", f"{eid} has Trigger '{row['trigger']}' — expected Buyable, Random, Dated, Followup, Train, Campaign, {BAR_EXTREME_TRIGGER} or {', '.join(PROMISE_TRIGGERS)}")
        # A broken promise's scene is filled from the promise (RunBrokenPromises.fill); no other event has these words to give.
        texts = [str(row.get("flavor") or "")] + [str(c.get(k) or "") for c in data.get("event_choices", []) if c["event_id"] == eid for k in ("choice_text", "result_text")]
        slots = {m for t in texts for m in re.findall(r"\{(?:[Tt]he )?([a-z_]+)\}", t)}
        if row["trigger"] not in PROMISE_TRIGGERS and any(e.get("kind") == "donation" for c in data.get("event_choices", []) if c["event_id"] == eid for e in c.get("commitment") or []):
            report.error("Events", f"{eid} has a Donation, which only a broken promise's scene can ask for")
        for slot in sorted(slots & PROMISE_SLOTS if row["trigger"] not in PROMISE_TRIGGERS else slots - PROMISE_SLOTS):
            report.error("Events", f"{eid} uses {{{slot}}}, which an event with Trigger '{row['trigger']}' cannot fill")
        if row["trigger"] == "Dated":
            ok_date = False
            try:
                y, m, d = (int(x) for x in str(row.get("on_date") or "").split("."))
                datetime.date(_full_year(y), m, d)
                ok_date = True
            except ValueError:
                pass
            if not ok_date:
                report.error("Events", f"{eid} is Dated but its On Date '{row.get('on_date')}' is not a real YYYY.MM.DD date")
        if row.get("speaker_title"):
            wanted = str(row["speaker_title"]).strip().lower()
            titles = {t.strip().lower() for o in data.get("opponents", []) for t in str(o.get("title") or "").split(";")}
            if wanted not in titles:
                report.error("Events", f"{eid} has Speaker Title '{row['speaker_title']}', which no opponent carries in the Title column")
        if row["available"] not in ("Weekday", "Weekend", "Both"):
            report.error("Events", f"{eid} has Available '{row['available']}' — expected Weekday, Weekend or Both")
        if row["hours"] is None or row["hours"] < 0:
            report.error("Events", f"{eid} needs Hours (0 or more)")
        if row["trigger"] == "Random" and not row.get("weight"):
            report.warn("Events", f"{eid} is Random but has no Weight, so it never arrives")
        repeat = row.get("is_repeatable")
        if repeat is not None and str(repeat).strip().lower() != "no":
            try:
                if int(float(str(repeat))) < 1:
                    raise ValueError
            except ValueError:
                report.error("Events", f"{eid} has Is Repeatable '{repeat}' — expected No or a whole number of repeats (1 or more)")
        if row.get("activation_duration"):
            check_date_window(row["activation_duration"], "Events", eid, report)
        if row.get("repeat_gap_weeks") is not None and row["repeat_gap_weeks"] < 1:
            report.error("Events", f"{eid} has a Repeat Duration Gap below 1 week")
    letters_seen = {}
    level_ids_here = {lv["level_id"] for lv in data["levels"]}
    for lv in data["levels"]:
        if lv.get("activation_duration"):
            check_date_window(lv["activation_duration"], "Levels", lv["level_id"], report)
    staff_roles = {str(r.get("role")) for r in data.get("staff", [])}
    for row in data.get("event_choices", []):
        eid = row["event_id"]
        if row.get("delegate_role") not in (None, "") and row["delegate_role"] not in staff_roles:
            report.error("Event Choices", f"{eid} {row.get('choice')}: Delegate Role '{row['delegate_role']}' is not a Staff role")
        if row.get("delegate_blocks") is not None and not (1 <= int(row["delegate_blocks"]) <= 8):
            report.error("Event Choices", f"{eid} {row.get('choice')}: Delegate Hours must be 1 to 8")
        if eid not in event_ids:
            report.error("Event Choices", f"{eid} is not an Event ID in the Events tab")
        optional_scene_events = {str(s.get("event_id")) for s in data.get("decision_scenes", []) if s.get("kind") == "Optional"}
        if row["choice"] == "L":
            # Reserved (2026-11-21): the penalty an Optional Decision! scene applies when its window closes unopened.
            if eid not in optional_scene_events:
                report.error("Event Choices", f"{eid} has Choice 'L', which is reserved for the lapse penalty of an Optional scene's event")
        elif row["choice"] not in ("A", "B", "C", "D"):
            report.error("Event Choices", f"{eid} has Choice '{row['choice']}' — expected A to D (or L for an Optional scene's lapse penalty)")
        key = (eid, row["choice"])
        if key in letters_seen:
            report.error("Event Choices", f"{eid} has two choices lettered {row['choice']}")
        letters_seen[key] = True
        if row.get("unlocks_level") and row["unlocks_level"] not in level_ids_here:
            report.error("Event Choices", f"{eid} {row['choice']} unlocks '{row['unlocks_level']}', which is not a Level ID")
    for eid in event_ids:
        if not any(k[0] == eid for k in letters_seen):
            report.error("Events", f"{eid} has no choices in the Event Choices tab")

    # --- gated levels (2026-10-23) -------------------------------------------
    # A level marked Needs Discovery stays hidden until an event choice reveals
    # it (Unlocks Level) or hosting its Host Org (a National organization via
    # the dinner, a Constituency one via the walking tour) does. One with
    # neither could never be played, so it is an error.
    revealed_by_event = {row["unlocks_level"] for row in data.get("event_choices", []) if row.get("unlocks_level")}
    for scene in data.get("decision_scenes", []):   # a scene may open several (Activates unlock:LVxx)
        revealed_by_event.update(re.findall(r"unlock:(LV\d+)", str(scene.get("activates") or "")))
    tier_of = {b["booster_id"]: b.get("tier") for b in data["boosters"]}
    for lv in data["levels"]:
        lid = lv["level_id"]
        gated = (lv.get("needs_discovery") or "").strip().lower() == "yes"
        org = (lv.get("host_org") or "").strip()
        if org:
            if org not in tier_of:
                report.error("levels", f"{lid} has Host Org '{org}', which is not a booster_id")
            elif tier_of[org] not in ("National", "Constituency"):
                report.error("levels", f"{lid} has Host Org '{org}', but only National (dinner) and Constituency (walking tour) organizations can be hosted")
            if not gated:
                report.warn("levels", f"{lid} has a Host Org but is not marked Needs Discovery, so hosting reveals nothing")
        if gated and not org and lid not in revealed_by_event:
            report.error("levels", f"{lid} needs discovery but no event choice unlocks it and it has no Host Org")

    # --- hosted events ---------------------------------------------------------
    shop_ids = {row["item_id"] for row in data.get("shop", [])}
    hosted_ids = set()
    for row in data.get("hosted_events", []):
        hid = row["hosted_id"]
        hosted_ids.add(hid)
        if row["item_id"] not in shop_ids:
            report.error("Hosted Events", f"{hid} names item '{row['item_id']}', which is not in the Shop tab")
        if row["meter"] not in ("District", "National"):
            report.error("Hosted Events", f"{hid} has Awareness Meter '{row['meter']}' — expected District or National")
        if row.get("promise_about") not in (None, "Bill", "Topic"):
            report.error("Hosted Events", f"{hid} has Promise About '{row['promise_about']}' — expected Bill, Topic or blank")
    topic_ids = {str(t.get("topic_id")) for t in data.get("topics", [])}
    by_topic = {}
    for row in data.get("event_options", []):
        if row.get("topic") is not None:
            by_topic.setdefault((row["hosted_id"], row["topic"]), []).append(row["option_id"])
            if row["topic"] not in topic_ids:
                report.error("Event Options", f"{row['option_id']} names topic '{row['topic']}', which is not in the Topics tab")
            if not row.get("commitment"):
                report.error("Event Options", f"{row['option_id']} answers a topic but promises nothing (Commitment is blank)")
    for (hid, topic), options in by_topic.items():
        if len(options) < 2:
            report.error("Event Options", f"{hid} has only one promise for topic {topic}; a topic needs at least two to choose between")
    option_steps = {}
    for row in data.get("event_options", []):
        if row["hosted_id"] not in hosted_ids:
            report.error("Event Options", f"{row['option_id']} names hosted event '{row['hosted_id']}', which is not in Hosted Events")
        if row["step"] not in (1, 2, 3):
            report.error("Event Options", f"{row['option_id']} has Step {row['step']} — expected 1, 2 or 3")
        option_steps.setdefault(row["hosted_id"], set()).add(row["step"])
        if not row.get("tags"):
            report.warn("Event Options", f"{row['option_id']} has no Tags, so every guest reacts neutrally")
    for hid in hosted_ids:
        if option_steps.get(hid, set()) != {1, 2, 3}:
            report.error("Hosted Events", f"{hid} needs options for steps 1, 2 and 3 in Event Options")
    taste_ids = set()
    for row in data.get("organization_tastes", []):
        taste_ids.add(row["booster_id"])
        if row["booster_id"] not in booster_ids:
            report.error("Organization Tastes", f"'{row['booster_id']}' is not a booster_id in the Boosters tab")
    cared = set()
    for row in data.get("organization_tastes", []):
        cared.update(row.get("likes") or [])
        cared.update(row.get("dislikes") or [])
    for row in data.get("event_options", []):
        for tag in row.get("tags") or []:
            if tag not in cared:
                report.warn("Event Options", f"{row['option_id']} has tag '{tag}', which no organization likes or dislikes")
    for level in ("Delighted", "Pleased", "Neutral", "Uneasy", "Offended"):
        if not any(r["level"] == level for r in data.get("reaction_lines", [])):
            report.warn("Reaction Lines", f"no line for the level '{level}'")

    # --- vote_influence_cues -------------------------------------------------
    # The optional cutscene line for a bill the influence swing flipped —
    # entirely optional per (Bill ID, Outcome Direction) pair, the same
    # "nothing written yet" bargain Level Intro Cues keeps.
    # Kept in sync by hand with VoteInfluenceCues.gd's own two constants.
    valid_directions = {"Flipped to Pass", "Flipped to Fail"}
    seen_bill_directions = set()
    for cue in data.get("vote_influence_cues", []):
        bid = cue["bill_id"]
        direction = cue["outcome_direction"]
        if bid not in bill_ids:
            report.error("Vote Influence Cues", f"{bid} is not in the Floor Vote Bills tab")
        if direction not in valid_directions:
            report.error(
                "Vote Influence Cues",
                f"{bid} has Outcome Direction '{direction}' — expected "
                "'Flipped to Pass' or 'Flipped to Fail'",
            )
        if (bid, direction) in seen_bill_directions:
            report.warn(
                "Vote Influence Cues",
                f"{bid} has more than one row for '{direction}' — the first one wins",
            )
        seen_bill_directions.add((bid, direction))

    # --- shop ------------------------------------------------------------------
    for item in data["shop"]:
        if item["cost_xp"] is None and item["cost_yen"] is None:
            report.warn("shop", f"{item['item_id']} has no XP or Yen cost set")
        # A Card ID in Grants puts a one-use card into the hand (Word Kept, 2026-12-24).
        for grant in item.get("grants") or []:
            target = str(grant.get("target") or "")
            if re.fullmatch(r"C\d+", target):
                card = next((c for c in data["cards"] if c["card_id"] == target), None)
                if card is None or (card.get("special") != "one_use" and card.get("one_use") != "Yes"):
                    report.error("shop", f"{item['item_id']} Grants card '{target}', which must be a Cards row with Special one_use or One Use Yes")

    # --- sanban ------------------------------------------------------------
    for variable in data["sanban"]:
        label = variable["name_en"]
        if variable["start"] is None or variable["min"] is None or variable["max"] is None:
            report.error("sanban", f"{label} is missing a start, min or max")
        elif not (variable["min"] <= variable["start"] <= variable["max"]):
            report.error(
                "sanban",
                f"{label} starts at {variable['start']}, outside its range of "
                f"{variable['min']}-{variable['max']}",
            )

    missing_special = [c["card_id"] for c in data["cards"]
                       if c.get("special") is None and "if " in (c.get("effect_text") or "").lower()]
    if missing_special:
        report.warn(
            "cards",
            f"{len(missing_special)} card(s) describe a conditional effect but have no "
            f"'special' value, so the condition does nothing: {', '.join(missing_special)}",
        )

    # --- rules.json --------------------------------------------------------
    expected_flags = {
        "turn_limit_outcome": ["loss", "highest_support_wins", "tie_retry"],
        "opponent_can_win_by_threshold": [True, False],
        "opponent_engine": ["intent_patterns", "deck_ai"],
        "press_answer_timer": [True, False],
        "discard_hand_end_of_turn": [True, False],
        "open_card_collection": [True, False],
        "level_gating_enabled": [True, False],
    }
    flags = data.get("rules", {})
    for flag, allowed in expected_flags.items():
        if flag not in flags:
            report.error("rules.json", f"flag '{flag}' is missing")
        elif flags[flag] not in allowed:
            report.error(
                "rules.json",
                f"flag '{flag}' is set to {flags[flag]!r}; allowed values are {allowed}",
            )

    # Every opponent without a pattern of their own falls back to this one, so
    # a mistake here would break every battle in the game at the same time.
    known_verbs = {"attack", "gain", "block"}
    pattern = flags.get("default_intent_pattern")
    if pattern is None:
        report.error("rules.json", "flag 'default_intent_pattern' is missing")
    elif not isinstance(pattern, list) or not pattern:
        report.error("rules.json", "'default_intent_pattern' must be a non-empty list of moves")
    else:
        for index, move in enumerate(pattern, start=1):
            if not isinstance(move, list) or len(move) < 2:
                report.error(
                    "rules.json",
                    f"default_intent_pattern move {index} should be a verb and a "
                    'number, such as ["attack", 6]',
                )
            elif move[0] not in known_verbs:
                report.error(
                    "rules.json",
                    f"default_intent_pattern move {index} uses '{move[0]}', which is "
                    f"not one of {sorted(known_verbs)}",
                )


# ---------------------------------------------------------------------------
# Derived fields
# ---------------------------------------------------------------------------
# A couple of places in the workbook name a segment in words ("Press") where
# the engine wants its ID ("SG01"). Resolving that here, once, keeps the
# lookup out of the game code.

# ---------------------------------------------------------------------------
# Does every line the code asks for actually exist?
# ---------------------------------------------------------------------------

TEXT_KEY_CALLS = [
    re.compile(r'Text\.say\(\s*"([^"]+)"'),      # GDScript
    re.compile(r'Text\.has\(\s*"([^"]+)"'),
    re.compile(r"\bT\(\s*'([^']+)'"),           # the browser build's shorthand
    # A key handed to a helper rather than straight to the lookup — the room
    # brief passes its labels to _bullet(), for instance. Recognised by the
    # shape of a key (dotted, lower case) rather than by the call around it,
    # because there is no end of helpers a key might travel through. The
    # worst a false match can do is suppress a "nothing asks for this" note.
    re.compile(r'["\']([a-z][a-z0-9_]*(?:\.[a-z0-9_]+)+)["\']'),
]

# Where a key is built at runtime rather than written out, the code says so
# with this marker and the check skips the line instead of guessing.
TEXT_DYNAMIC = "text-key-built-at-runtime"


# Event Choices cells may hold "@text.key" instead of wording: the exporter
# swaps in the Text tab's English for that key (2026-10-29, so one line, such
# as the shared "Decline" label, is edited in one place). Keys used this way
# count as asked-for in check_text_keys.
TEXT_KEYS_FROM_DATA = set()


def fold_event_text(data, report):
    strings = {str(r.get("key", "")): r.get("english") for r in data.get("strings") or []}
    for row in data.get("event_choices", []):
        for field in ("choice_text", "result_text"):
            value = row.get(field)
            if isinstance(value, str) and value.startswith("@"):
                key = value[1:].strip()
                if strings.get(key) is None:
                    report.error("Event Choices", f"{row.get('event_id')} {row.get('choice')} {field} "
                                 f"asks for Text key '{key}', which is not in the Text tab")
                else:
                    TEXT_KEYS_FROM_DATA.add(key)
                    row[field] = strings[key]


def check_rooms(data, report):
    """Two mistakes the other checks cannot see (2026-10-29).

    1. A Non-combat (Office Hours style) room needs visitors: one whose Stage
       cell lists it, or the level that holds it cannot be played. Fewer
       visitors than the room's seats is a warning. Rooms in rules.json's
       rooms_without_visitors (the patron visit) are exempt.
    2. A stage's Background ID (one picture, or several separated by
       semicolons) must be a stage, an outside scene (the art.json prefix,
       OUT_) or a file in assets/backgrounds; anything else is a typo that
       would otherwise show a placeholder with no warning.
    """
    stages = data.get("stages") or []
    stage_ids = {s["stage_id"] for s in stages}
    exempt = set(data.get("rules", {}).get("rooms_without_visitors") or [])
    seated = {}
    for visitor in data.get("visitors") or []:
        for sid in visitor.get("stages") or []:
            seated[sid] = seated.get(sid, 0) + 1
        if not visitor.get("stages"):
            report.warn("Visitors", f"{visitor.get('visitor_id')} ({visitor.get('name_en')}) has no Stage cell, so it never appears in any room")
    art_path = DATA_DIR / "art.json"
    prefix = ""
    if art_path.exists():
        prefix = str(json.loads(art_path.read_text(encoding="utf-8")).get("outdoor_background_prefix", ""))
    bg_dir = REPO_ROOT / "assets" / "backgrounds"
    for column, label in (("stage_type", "Stage Type"), ("committee", "Committee")):
        for one, other in near_duplicate_words({str(s.get(column) or "").strip() for s in stages} - {""}):
            report.error("Stages", f"{label} has both '{one}' and '{other}': if they are the same kind of room, spell them the same way")
    for stage in stages:
        sid = stage["stage_id"]
        if stage.get("mode") == "Non-combat" and sid not in exempt:
            seats = stage.get("opponent_count")
            seats = seats["max"] if isinstance(seats, dict) else (seats or 1)
            if not seated.get(sid):
                report.error("Stages", f"{sid} is a Non-combat room but no visitor lists it in the Visitors tab Stage cell")
            elif seated[sid] < seats:
                report.warn("Stages", f"{sid} seats {seats} visitors but only {seated[sid]} list it")
        kind = str(stage.get("stage_type") or "").strip()
        if stage.get("mode") == "Combat" and not kind:
            report.error("Stages", f"{sid} is a battle room with no Stage Type: use the same word as the generic room it was built from")
        if kind == "Committee" and not str(stage.get("committee") or "").strip():
            report.error("Stages", f"{sid} is a Committee room with no Committee (which one it is: Finance, Agriculture ...)")
        plays_if = str(stage.get("plays_if") or "").strip().lower()
        if plays_if and plays_if not in PLAYS_IF_WORDS:
            report.error("Stages", f"{sid} Plays If '{plays_if}' must be one of: {', '.join(PLAYS_IF_WORDS)}, or blank")
        elif plays_if and stage.get("mode") != "Combat":
            report.error("Stages", f"{sid} Plays If '{plays_if}' is for a Combat room (a whip fight)")
        flip_at = stage.get("flip_vote_pct")
        if flip_at is not None and not (1 <= int(flip_at) <= 100):
            report.error("Stages", f"{sid} Flip Vote At (% of bar) must be a whole number from 1 to 100, or blank")
        elif flip_at is not None and stage.get("mode") != "Combat":
            report.error("Stages", f"{sid} Flip Vote At (% of bar) is for a Combat room (a lobbyist meeting)")
        raw = str(stage.get("background_id") or "").replace("|", ";")
        for pic in [x.strip() for x in raw.split(";") if x.strip()]:
            if pic in stage_ids or (prefix and pic.startswith(prefix)) or (bg_dir / f"{pic}.png").exists():
                continue
            report.error("Stages", f"{sid} Background ID '{pic}' is not a stage, an outside scene or a picture in assets/backgrounds")


def check_yen_sign(data, report):
    """Yen is written 30,000円, never with the yen sign (Cameron, 2026-12-28)."""
    def walk(value, where):
        if isinstance(value, dict):
            name = next((str(value[k]) for k in value if k == "key" or k.endswith("_id")), where)
            for item in value.values():
                walk(item, name)
        elif isinstance(value, list):
            for item in value:
                walk(item, where)
        elif isinstance(value, str) and ("\u00a5" in value or "\uffe5" in value):
            report.error(where, "write yen as 30,000円, not with the yen sign: %s" % value[:80])
    for name, rows in data.items():
        walk(rows, name)


def check_text_keys(data, report):
    """Every key the code asks for must be a row in the Text tab.

    This is the safety net that makes the wording safe to hand over. A key
    that has no row shows up on screen as the key itself, which is the kind
    of thing a playtester finds and nobody else does — so it is an ERROR
    here, in the report Cameron already reads after every export.

    A row nothing asks for is only a warning: it is probably a typo in the
    Key column, but it might equally be a line written ahead of the screen
    that will use it.
    """
    rows = data.get("strings")
    if rows is None:
        return

    in_sheet = {str(row.get("key", "")) for row in rows}
    asked_for = {}

    searched = list(REPO_ROOT.glob("scripts/**/*.gd"))
    for path in searched:
        text = path.read_text(encoding="utf-8")
        for number, line in enumerate(text.splitlines(), 1):
            if TEXT_DYNAMIC in line:
                continue
            # Comments explain the lookup and quote example keys, so reading
            # them would report lines nothing actually asks for. A docstring
            # showing Text.say("narration.gaffe") is documentation, not a use.
            stripped = line.lstrip()
            if stripped.startswith("#") or stripped.startswith("//"):
                continue
            for pattern in TEXT_KEY_CALLS:
                for key in pattern.findall(line):
                    asked_for.setdefault(key, []).append(
                        f"{path.relative_to(REPO_ROOT)}:{number}")

    # A plural is two rows, key.one and key.other, and the code asks for the
    # bare key. Either shape satisfies the other, so fold them together
    # before comparing or every plural reads as both missing and unused.
    def satisfied(key):
        return key in in_sheet or (
            key + ".one" in in_sheet and key + ".other" in in_sheet)

    def wanted(row_key):
        if row_key in asked_for or row_key in TEXT_KEYS_FROM_DATA:
            return True
        base, _, suffix = row_key.rpartition(".")
        return suffix in ("one", "other") and base in asked_for

    for key in sorted(k for k in asked_for if not satisfied(k)):
        report.error("Text tab",
                     f"the code asks for '{key}' and the tab has no such Key "
                     f"({asked_for[key][0]})")

    for key in sorted(k for k in in_sheet if not wanted(k)):
        report.note(f"Text tab: nothing asks for '{key}' yet")

    # A placeholder the row uses but does not declare is a warning, because
    # the Placeholders column is what tells Cameron what he may move around.
    for row in rows:
        used = set(re.findall(r"\{(?:[Tt]he )?(\w+)\}", str(row.get("english", ""))))   # {the bill} asks for the bill with "the"
        declared = {p.strip() for p in str(row.get("placeholders") or "").split(",") if p.strip()}
        for name in sorted(used - declared):
            report.warn("Text tab",
                        f"'{row.get('key')}' uses {{{name}}} but does not list it "
                        f"in Placeholders")

    if in_sheet:
        report.note(f"Text tab: {len(in_sheet)} lines, {len(asked_for)} asked for by the code")


# ---------------------------------------------------------------------------
# The wording snapshot
# ---------------------------------------------------------------------------
# tests/wording_snapshot.json is a copy of every line the game says, as it
# read the last time somebody deliberately accepted a change.
#
# Its job is to make an ACCIDENTAL reword loud and a DELIBERATE one easy. A
# code change that quietly alters what the player reads shows up as a failing
# test naming the line. Cameron rewording a line on purpose runs
#
#     python3 tools/export_data.py --accept-wording
#
# which records the new wording, and git then shows exactly what changed.

SNAPSHOT = REPO_ROOT / "tests" / "wording_snapshot.json"


# The four standing names are BOTH display text and lookup keys. They are
# shown on screen, and they are how the code reaches into sanban.json and
# into the run's meta dictionary — GameState asks for meta["Funds"],
# MetaRules files a win delta under "Reputation", and so on.
#
# So renaming one in the Sanban tab is not a wording change: it silently
# disconnects the code from the variable. Checked here so a rename is an
# error at Cameron's desk with a readable message, rather than a stage
# quietly paying out nothing.
#
# To rename one for real, change it here and in the Sanban tab together,
# and say so — the files that use each name are listed beside it.
STANDING_NAMES = {
    "Constituency support": "MetaRules, LevelRunner",
    "Reputation": "MetaRules, LevelRunner, BattleSetup, BattleEngine",
    "Funds": "MetaRules, LevelRunner, GameState, OfficeScreen",
    "Party support": "MetaRules, LevelRunner",
}


def _starting_items(cell, player_id, data, report):
    """ "SH21 x1; SH15 x2" -> {"SH21": 1, "SH15": 2}. A bare ID means one."""
    items = {}
    shop_ids = {str(r.get("item_id")) for r in data.get("shop", [])}
    for clause in str(cell or "").split(";"):
        clause = clause.strip()
        if not clause:
            continue
        match = re.match(r"^(SH\d+)(?:\s*[x×]\s*(\d+))?$", clause, re.IGNORECASE)
        if not match:
            report.error(f"Player {player_id} Starting Items", f"{clause!r} is not 'SHxx x2'")
            continue
        item_id = match.group(1).upper()
        if item_id not in shop_ids:
            report.error(f"Player {player_id} Starting Items", f"{item_id} is not a Shop item")
            continue
        items[item_id] = items.get(item_id, 0) + int(match.group(2) or 1)
    return items


OFFICES = ("Capitol", "District", "Either")

# The 24 place types of the catalog (design/proposals/TWO_OFFICES_SPEC_2026-11-19.md). district_office has no Places rows:
# the District office town is the Player tab's District Office column.
PLACE_TYPES = ("district_office", "station", "travel_route", "town_hall", "harbor", "onsen_town", "mountain", "farmland",
               "fishing_grounds", "school", "university", "hospital", "shrine_temple", "market", "festival", "factory",
               "energy_site", "island", "landmark", "ainu_site", "beach", "ski_area", "park", "community_hall")
PLACE_TOKEN = re.compile(r"\{place:([a-z_]+)\}")


def check_places(data, report):
    """Places (2026-11-20): every row names a real protagonist and a known type; a place token in an event's text names a
    known type and the event lists it in Needs Place (so it is never drawn where the district lacks the type)."""
    pids = {str(p.get("player_id")) for p in data.get("player", {}).get("protagonists", [])}
    have = {}
    for row in data.get("places", []):
        where = f"Places {row.get('protagonist')} {row.get('place_type')}"
        if row.get("protagonist") not in pids:
            report.error(where, "names a protagonist who is not in the Player tab")
        if row.get("place_type") not in PLACE_TYPES or row.get("place_type") == "district_office":
            report.error(where, f"{row.get('place_type')!r} is not a place type with rows (see PLACE_TYPES)")
        if not row.get("name"):
            report.error(where, "has no name")
        have.setdefault(row.get("protagonist"), set()).add(row.get("place_type"))
    choices = {}
    for row in data.get("event_choices", []):
        choices.setdefault(row.get("event_id"), []).append(row)
    # A level's purpose may use tokens too: the protagonists it is offered to must have those types (slice 6).
    for level in data.get("levels", []):
        who = [str(p) for p in (level.get("protagonist") or [])]
        for pid in who:
            if pid not in pids:
                report.error(f"Levels {level.get('level_id')}", f"Protagonist '{pid}' is not in the Player tab")
        for kind in {m for m in PLACE_TOKEN.findall(str(level.get("purpose") or ""))}:
            if kind not in PLACE_TYPES:
                report.error(f"Levels {level.get('level_id')}", f"Level Purpose asks for the place type '{kind}', which is not in the catalog")
            elif not who:
                report.error(f"Levels {level.get('level_id')}", f"Level Purpose uses {{place:{kind}}} but the level has no Protagonist, so some protagonists have no '{kind}'")
            else:
                for pid in who:
                    if kind not in have.get(pid, set()):
                        report.error(f"Levels {level.get('level_id')}", f"Level Purpose uses {{place:{kind}}} but {pid} has no '{kind}' in the Places tab")
    # An arena's name may end with a place in the player's district (2026-12-27): any protagonist may play it, so each needs that type.
    for stage in data.get("stages", []):
        for kind in {m for m in PLACE_TOKEN.findall(str(stage.get("name_en") or ""))}:
            lacking = sorted(str(pid) for pid in pids if kind not in have.get(pid, set()))
            if lacking:
                report.error(f"Stages {stage.get('stage_id')}", f"its name uses {{place:{kind}}} but {', '.join(lacking)} has no '{kind}' in the Places tab")
    for event in data.get("events", []):
        eid = event.get("event_id")
        texts = [str(event.get("title") or ""), str(event.get("flavor") or "")]
        for choice in choices.get(eid, []):
            texts += [str(choice.get("choice_text") or ""), str(choice.get("result_text") or ""), str(choice.get("promise_kept_text") or "")]
        needed = set(event.get("needs_place") or [])
        used = {m for text in texts for m in PLACE_TOKEN.findall(text)}
        for kind in used:
            if kind not in PLACE_TYPES:
                report.error(f"Events {eid}", f"asks for the place type '{kind}', which is not in the catalog")
            elif kind not in needed:
                report.error(f"Events {eid}", f"uses {{place:{kind}}} but Needs Place does not list '{kind}'")
        for kind in needed:
            if kind not in PLACE_TYPES:
                report.error(f"Events {eid}", f"Needs Place names '{kind}', which is not in the catalog")
            elif kind != "district_office" and not any(kind in kinds for kinds in have.values()):
                report.error(f"Events {eid}", f"needs '{kind}', which no protagonist has in the Places tab")


GROUP_TOKEN = re.compile(r"\{group:([^}]*)\}")


def check_local_groups(data, report):
    """Local Groups (2026-12-29): every row names a real organization and a real protagonist (or none), and every {group:BO06} chip asks for
    an organization that has a group for every protagonist, so no player reads the national name by accident."""
    orgs = {str(b.get("booster_id")) for b in data.get("boosters", [])}
    pids = {str(p.get("player_id")) for p in data.get("player", {}).get("protagonists", [])}
    reach, names = {}, set()
    for row in data.get("local_groups", []):
        where, home = f"Local Groups {row.get('name')}", row.get("protagonist")
        if row.get("organization") not in orgs:
            report.error(where, f"Organization ID '{row.get('organization')}' is not an organization")
        if home and home not in pids:
            report.error(where, f"Protagonist '{home}' is not in the Player tab")
        if not row.get("name") or row["name"] in names:
            report.error(where, "has no name, or one that is used twice")
        names.add(row.get("name"))
        reach.setdefault(row.get("organization"), set()).update([home] if home else pids)
    for table, key, fields in (("events", "event_id", ("title", "flavor")), ("event_choices", "event_id", ("choice_text", "result_text", "promise_kept_text")),
                               ("levels", "level_id", ("purpose",)), ("claims", "claim_id", ("story",))):
        for row in data.get(table, []):
            for org in {m for field in fields for m in GROUP_TOKEN.findall(str(row.get(field) or ""))}:
                lacking = sorted(pids - reach.get(org, set()))
                if lacking:
                    report.error(f"{table} {row.get(key)}", f"uses {{group:{org}}} but the Local Groups tab has none for {', '.join(lacking)}")


MAX_EVENT_LEADS = 2


def check_event_leads(data, report):
    """Lead Organizations (2026-11-21): at most two per event, each an organization that exists, and each named in the event's
    own title or flavor text (a warning when it is not, since an organization can be named by another phrase)."""
    names = {str(b.get("booster_id")): str(b.get("name_en") or "") for b in data.get("boosters", [])}
    for event in data.get("events", []):
        eid = event.get("event_id")
        leads = [str(x) for x in (event.get("lead_organizations") or [])]
        if len(leads) > MAX_EVENT_LEADS:
            report.error(f"Events {eid}", f"Lead Organizations lists {len(leads)}; at most {MAX_EVENT_LEADS} may lead an event")
        own_text = (str(event.get("title") or "") + " " + str(event.get("flavor") or "")).lower()
        for lead in leads:
            if lead not in names:
                report.error(f"Events {eid}", f"Lead Organizations names '{lead}', which is not an organization")
            elif names[lead] and ("constituen" if lead == "BO18" else names[lead].lower()) not in own_text and "{group:%s}" % lead.lower() not in own_text:
                report.warn(f"Events {eid}", f"lead {lead} ({names[lead]}) is not named in the event's own title or flavor text")


SCENE_KINDS = ("Mandatory", "Optional", "Random")
MAX_SCENE_FOLLOW_UPS = 5
SCENE_ACTIVATIONS = ("level", "stage", "vote", "event", "unlock", "venue", "campaign_staff", "challenge", "accusation")
SCENE_CARDS = ("Decision", "Campaign")
CAMPAIGN_PHASES = ("any", "building", "mustering", "campaign")
CAMPAIGN_NEEDS = ("office_open", "van", "van_speech_done", "campaign_staff_hired", "campaign_staff_free", "office_staff_hired")
CHALLENGE_FOLLOW_IF = ("challenge_met", "challenge_failed")
# Follow If: "law_passed" = the vote the earlier scene started has passed (2026-12-15); the Stages tab's Plays If words (PlaysIf.gd).
LAW_PASSED_FOLLOW_IF = "law_passed"
# Follow If: "level_not_played" = the level the earlier scene unlocked has not been played when the follow-up is due (2026-12-17).
LEVEL_NOT_PLAYED_FOLLOW_IF = "level_not_played"
PLAYS_IF_WORDS = ("lean_against_party",)
CAMPAIGN_ROLES = ("Campaign Organizer", "Campaign Fundraiser", "Campaign Van Announcer")
CAMPAIGN_AVAILABLE = ("office", "chain")
SCENE_FACES = ("neutral", "attacking", "gaining")


def check_date_window(cell, where, who, report):
    """An Activation Duration cell: two real dates, "YYYY.MM.DD to YYYY.MM.DD", the first not after the last (DateWindow.gd reads it)."""
    span = [part.strip() for part in str(cell).split(" to ")]
    if len(span) != 2 or not all(_real_date(part) for part in span):
        report.error(where, f"{who} has Activation Duration '{cell}' — expected 'YYYY.MM.DD to YYYY.MM.DD'")
    elif _day_number(span[0]) > _day_number(span[1]):
        report.error(where, f"{who} has an Activation Duration that ends before it starts")


def _full_year(year):
    """2018 for 2018 and for the older two-digit 18 (dates are YYYY.MM.DD since 2026-12-28)."""
    return year if year >= 100 else 2000 + year


def _day_number(text):
    """A real date's place on the calendar, so a four-digit year compares with an older two-digit one."""
    y, m, d = (int(x) for x in str(text).split("."))
    return datetime.date(_full_year(y), m, d).toordinal()


def _real_date(text):
    """True when text is a real YYYY.MM.DD date."""
    try:
        y, m, d = (int(x) for x in str(text or "").split("."))
        datetime.date(_full_year(y), m, d)
        return True
    except ValueError:
        return False


def check_visit_members(data, report):
    """Visit Members (2026-12-15): a workbook level's Member Visit stages (ST260 or a bill's own Visit-mode stage) each name a real opponent whose party exists,
    and a Visit Topic gives the questions their phrase. Sponsored and drafted bills draw their own and are not checked here."""
    opponents = {str(o.get("opp_id")): o for o in data.get("opponents", [])}
    parties = {str(p.get("name")) for p in data.get("parties", [])}
    visit_stages = {str(s.get("stage_id")) for s in data.get("stages", []) if s.get("mode") == "Visit"}
    for level in data.get("levels", []):
        slots = [level.get(f"stage_{n}") for n in range(1, 11)]
        visits = sum(1 for stage in slots if stage in visit_stages)
        names = level.get("visit_members") or []
        where = f"Levels {level.get('level_id')}"
        if not names and not visits:
            continue
        if not names:
            continue   # only sponsored levels (built at run time) lack the column
        if len(names) != visits:
            report.error(where, f"Visit Members lists {len(names)} people but the level has {visits} Member Visit stages")
        if not level.get("visit_topic"):
            report.error(where, "Visit Members needs a Visit Topic (the phrase the questions are about)")
        for name in names:
            member = opponents.get(str(name))
            if member is None:
                report.error(where, f"Visit Members names {name!r}, which is not an opponent")
            elif str(member.get("party", "")).strip() not in parties:
                report.error(where, f"{name} has no party row, so a visit cannot say whose seat is won")


def check_protagonists_as_colleagues(data, report):
    """The four protagonists also have Opponents rows (Cameron, 2026-12-16). A level may name one of them (Visit Members,
    a room's cast or its cue rows; a transition cast is skipped for the player at play time) only when its Protagonist column is set and leaves that person out,
    so the player can never meet themselves. A shared room that names one makes every open level using it an error."""
    protagonists = (data.get("player", {}) or {}).get("protagonists", [])
    opp_by_name = {str(o.get("name", "")).strip(): str(o.get("opp_id")) for o in data.get("opponents", [])}
    opp_of = {str(p.get("player_id")): opp_by_name.get(str(p.get("name_en", "")).strip()) for p in protagonists}
    opp_of = {pc: opp for pc, opp in opp_of.items() if opp}
    if not opp_of:
        return
    named_in = {}   # opp id -> {stage id: where it is named}
    def note(opp, stage, how):
        named_in.setdefault(opp, {}).setdefault(str(stage), how)
    wanted = set(opp_of.values())
    for o in data.get("opponents", []):
        if str(o.get("opp_id")) in wanted:
            for st in o.get("stages") or []:
                note(str(o["opp_id"]), st, "its Stage cell in Opponents")
    # A transition cast is left out on purpose: the transition never seats the protagonist being played (StageTransition.without_character).
    for row in data.get("opponent_cues", []):
        for opp in row.get("opponent_ids") or []:
            if str(opp) in wanted:
                for st in row.get("stage_ids") or []:
                    note(str(opp), st, f"cue row {row.get('cue_id')}")
    for level in data.get("levels", []):
        locked = [str(x) for x in (level.get("protagonist") or [])]
        slots = [str(level.get(f"stage_{n}")) for n in range(1, 11) if level.get(f"stage_{n}")]
        for pc, opp in opp_of.items():
            uses = [f"{opp} is in {how} of {st}" for st in slots for how in [named_in.get(opp, {}).get(st)] if how]
            if opp in [str(x) for x in (level.get("visit_members") or [])]:
                uses.append(f"{opp} is a Visit Member")
            if uses and (not locked or pc in locked):
                why = "the level is open to every protagonist" if not locked else f"the level is locked to {', '.join(locked)}"
                report.error(f"Levels {level.get('level_id')}", f"{uses[0]}, but {pc} plays this level ({why}); name a protagonist only in a level that leaves them out")


# What a law condition may ask for (LawGate.gd): "passed" is either way it passed, "amended" with its amendment, "unamended" as written.
LAW_WORDS = ("passed", "failed", "amended", "unamended")
# Ticker lines and venue lines may also ask for an open bill with no result yet (2026-12-25; RunTalk.gd).
LAW_LINE_WORDS = LAW_WORDS + ("pending",)


def check_law_gates(data, report):
    """After Law (Version C, 2026-12-15): `BIxx passed` (LAW_WORDS), with an optional `aye` or `nay`, on a Decision! scene, an event or a level."""
    bills = {str(k) for k in data.get("floor_votes", {})}
    for table, key, label in (("decision_scenes", "scene_id", "Decision Scenes"), ("events", "event_id", "Events"), ("levels", "level_id", "Levels")):
        for row in data.get(table, []):
            cell = row.get("after_law")
            if not cell:
                continue
            parts = str(cell).split()
            if len(parts) not in (2, 3) or parts[0] not in bills or parts[1] not in LAW_WORDS or parts[2:] not in ([], ["aye"], ["nay"]):
                report.error(f"{label} {row.get(key)}", f"After Law {cell!r} must be 'BIxx' and one of {', '.join(LAW_WORDS)}, with a real bill, "
                             "and may end with 'aye' or 'nay' (only when the player voted that way)")


def check_decision_scenes(data, report):
    """Decision Scenes (2026-11-21): each row names a real event that is Dated on the scene's Opens day, a Kind (Mandatory or
    Optional), an office, speakers that exist (opponent, staff or visitor IDs) and a face. A picture with no file is only a
    warning. Follow-ups and Activates are checked in the later phases that build them."""
    events = {str(e.get("event_id")): e for e in data.get("events", [])}
    campaign_staff = {str(s.get("staff_id")) for s in data.get("campaign_staff", [])}
    people = {str(o.get("opp_id")) for o in data.get("opponents", [])} | {str(s.get("staff_id")) for s in data.get("staff", [])} \
        | {str(v.get("visitor_id")) for v in data.get("visitors", [])} | campaign_staff | {"colleague"}
    bg_dir = REPO_ROOT / "assets" / "backgrounds"
    cities = {str(r.get("zone")) for r in data.get("regions", [])}
    at_extremes = set()   # the scenes a bar at an extreme opens
    landings = {}   # scene -> (city, protagonists, days) of the scenes that open on a landing (2026-12-24)
    protagonists = [str(p.get("player_id")) for p in data.get("player", {}).get("protagonists", [])]
    seen_ids, seen_events = set(), set()
    for scene in data.get("decision_scenes", []):
        sid = str(scene.get("scene_id"))
        where = f"Decision Scenes {sid}"
        if sid in seen_ids:
            report.error(where, "Scene ID appears twice")
        seen_ids.add(sid)
        eid = str(scene.get("event_id") or "")
        event = events.get(eid)
        if event is None:
            report.error(where, f"Event ID '{eid}' is not in the Events tab")
        else:
            if eid in seen_events:
                report.error(where, f"Event {eid} already belongs to another scene")
            seen_events.add(eid)
            if scene.get("kind") == "Random":
                if str(event.get("trigger")) != "Campaign":
                    report.error(where, f"Event {eid} has Trigger '{event.get('trigger')}'; a Random scene's event must be Campaign")
                if scene.get("follows") or scene.get("opens"):
                    report.error(where, "A Random scene is a first scene with no Opens; it is drawn by Weight")
            elif str(event.get("trigger")) == "Campaign":
                report.error(where, f"Event {eid} has Trigger Campaign, which only a Random scene may use")
            elif str(event.get("trigger")) == BAR_EXTREME_TRIGGER:
                # A folder or the announcement of an emergency motion: the bar decides its day (the Bar Extremes tab names it).
                if scene.get("opens") or scene.get("follows") or scene.get("after_law") or scene.get("kind") != "Mandatory":
                    report.error(where, f"Event {eid} has Trigger {BAR_EXTREME_TRIGGER}: its scene is Mandatory, with no Opens, Follows or After Law")
                at_extremes.add(sid)
            elif scene.get("after_law"):
                if str(event.get("trigger")) != "Followup":
                    report.error(where, f"Event {eid} has Trigger '{event.get('trigger')}'; a scene that waits on a law needs a Followup event")
                if scene.get("opens") or scene.get("follows"):
                    report.error(where, "A scene with After Law has no Opens and no Follows; its day is the law's day plus Delay")
                if scene.get("kind") != "Mandatory":
                    report.error(where, "After Law is for Mandatory scenes only")
                if scene.get("delay") is not None and scene["delay"] < 0:
                    report.error(where, "Delay cannot be negative")
            elif scene.get("follows"):
                if str(event.get("trigger")) != "Followup":
                    report.error(where, f"Event {eid} has Trigger '{event.get('trigger')}'; a follow-up's event must be Followup")
                if scene.get("opens"):
                    report.error(where, "A follow-up has no Opens; its day comes from Delay (days after the earlier scene is answered)")
                if scene.get("delay") is not None and scene["delay"] < 0:
                    report.error(where, "Delay cannot be negative")
            elif scene.get("office") in cities and not scene.get("opens"):
                # A scene abroad with no day of its own opens when the player first lands there: they choose the week by flying.
                if str(event.get("trigger")) != "Followup":
                    report.error(where, f"Event {eid} has Trigger '{event.get('trigger')}'; a scene that opens on landing needs a Followup event")
                if scene.get("kind") != "Mandatory":
                    report.error(where, "A scene that opens on landing must be Mandatory")
                # One scene meets the player on a landing: two for the same city must be for different protagonists or different days.
                first, _, last = str(event.get("activation_duration") or "00.01.01 to 99.12.31").partition(" to ")
                mine = set(scene.get("protagonist") or protagonists)
                for other, (city, theirs, start, end) in landings.items():
                    if city == scene["office"] and mine & theirs and first <= end and start <= last:
                        report.error(where, f"{other} already opens on landing in {city} for the same protagonist on the same days; one scene meets the player there")
                landings[sid] = (scene["office"], mine, first, last)
            elif str(event.get("trigger")) != "Dated":
                report.error(where, f"Event {eid} has Trigger '{event.get('trigger')}'; a first scene's event must be Dated")
            elif str(event.get("on_date") or "") != str(scene.get("opens") or ""):
                report.error(where, f"Opens is {scene.get('opens')!r} but Event {eid}'s On Date is {event.get('on_date')!r}; they must match")
        for who in scene.get("protagonist") or []:
            if who not in protagonists:
                report.error(where, f"Protagonist {who!r} is not one of {', '.join(protagonists)}")
        if scene.get("kind") not in SCENE_KINDS:
            report.error(where, f"Kind is {scene.get('kind')!r}; it must be Mandatory, Optional or Random")
        if scene.get("follows") and not scene.get("delay") and scene.get("delay") != 0:
            report.warn(where, "A follow-up with no Delay comes due the day the earlier scene is answered")
        if not scene.get("follows") and not scene.get("after_law") and scene.get("kind") != "Random" and sid not in landings and sid not in at_extremes \
                and not _real_date(scene.get("opens")):
            report.error(where, f"Opens {scene.get('opens')!r} is not a real YYYY.MM.DD date")
        # P20 columns: the card, the Random draw (Weight, Weight Late, Repeat, Cooldown Weeks), the phases it may appear in and what it needs.
        if scene.get("card") not in (None, "") and scene["card"] not in SCENE_CARDS:
            report.error(where, f"Card is {scene.get('card')!r}; it must be Decision or Campaign")
        for column in ("phase", "needs"):
            allowed = CAMPAIGN_PHASES if column == "phase" else CAMPAIGN_NEEDS
            for token in scene.get(column) or []:
                if str(token) not in allowed:
                    report.error(where, f"{column.title()} '{token}' is not one of {', '.join(allowed)}")
        if scene.get("kind") == "Random":
            if not scene.get("weight") or int(scene["weight"]) < 1:
                report.error(where, "A Random scene needs a Weight of 1 or more")
            if scene.get("weight_late") is not None and int(scene["weight_late"]) < 0:
                report.error(where, "Weight Late cannot be negative")
            if scene.get("repeat") not in (None, "", "Y"):
                report.error(where, f"Repeat is {scene.get('repeat')!r}; it must be Y or blank")
            if scene.get("cooldown_weeks") is not None and int(scene["cooldown_weeks"]) < 0:
                report.error(where, "Cooldown Weeks cannot be negative")
        else:
            for column in ("weight", "weight_late", "repeat", "cooldown_weeks", "phase"):
                if scene.get(column) not in (None, "", []):
                    report.error(where, f"{column.replace('_', ' ').title()} is only for Random scenes")
        if scene.get("kind") == "Optional":
            if not _real_date(scene.get("closes")):
                report.error(where, f"An Optional scene needs a real Closes date; it has {scene.get('closes')!r}")
            elif _real_date(scene.get("opens")) and _day_number(scene["closes"]) < _day_number(scene["opens"]):
                report.error(where, "Closes is before Opens")
        elif scene.get("closes"):
            report.warn(where, "Closes is only used by Optional scenes")
        if scene.get("office") not in ("Capitol", "District") and scene.get("office") not in cities:
            report.error(where, f"Office is {scene.get('office')!r}; it must be Capitol, District or a Zone of the Regions tab")
        elif event is not None and event.get("location") not in (None, "", "Either", scene.get("office")):
            report.error(where, f"Office is {scene.get('office')!r} but Event {eid}'s Location is {event.get('location')!r}; they must match")
        for column in ("speaker", "second_speaker"):
            if scene.get(column) and str(scene[column]) not in people:
                report.error(where, f"{column.replace('_', ' ').title()} '{scene[column]}' is not an opponent, staff or visitor ID")
        if scene.get("speaker_face") not in (None, "") and scene["speaker_face"] not in SCENE_FACES:
            report.error(where, f"Speaker Face is {scene.get('speaker_face')!r}; it must be neutral, attacking or gaining")
        for pic in scene.get("scene_picture") or []:
            if not (bg_dir / f"{pic}.png").exists():
                report.warn(where, f"Scene Picture '{pic}' has no file in assets/backgrounds")
    letters_by_event = {}
    for row in data.get("event_choices", []):
        letters_by_event.setdefault(str(row.get("event_id")), set()).add(str(row.get("choice")))
    # Activates (phase 3): `kind:ID` entries separated by ";", each optionally limited to choices with "@A,B".
    level_ids = {str(l.get("level_id")): l for l in data.get("levels", [])}
    stage_ids = {str(s.get("stage_id")) for s in data.get("stages", [])}
    bill_ids = {str(k) for k in data.get("floor_votes", {})}
    for scene in data.get("decision_scenes", []):
        where = f"Decision Scenes {scene.get('scene_id')} Activates"
        event_letters = letters_by_event.get(str(scene.get("event_id")), set())
        for piece in [p_.strip() for p_ in str(scene.get("activates") or "").split(";") if p_.strip()]:
            body, _, limit = piece.partition("@")
            kind, _, ident = body.partition(":")
            kind, ident = kind.strip().lower(), ident.strip()
            if kind not in SCENE_ACTIVATIONS or not ident:
                report.error(where, f"'{piece}' is not kind:ID with a kind of {', '.join(SCENE_ACTIVATIONS)}")
                continue
            if kind == "challenge":
                # P20: challenge:<activity>x<count>in<days>, e.g. challenge:CM01x3in14 (three CM01 actions within 14 days of the choice).
                m = re.fullmatch(r"([A-Z]+\d+)x(\d+)in(\d+)", ident)
                if not m or int(m.group(2)) < 1 or int(m.group(3)) < 1:
                    report.error(where, f"'{piece}' is not challenge:<activity>x<count>in<days> with a count and days of 1 or more")
                elif m.group(1) not in {str(a.get("activity_id")) for a in data.get("venue_activities", []) if str(a.get("kind", "")).startswith("campaign_")}:
                    report.error(where, f"challenge:{ident} names '{m.group(1)}', which is not a campaign activity")
                continue
            if kind == "accusation":
                # P21 phase D: accusation:H01 names a Claims row with Source Hand-made.
                hand = {str(c.get("claim_id")) for c in data.get("claims", []) if c.get("source") == "Hand-made"}
                if ident not in hand:
                    report.error(where, f"accusation:{ident} is not a Claims row with Source Hand-made")
                continue
            known = {"level": set(level_ids), "unlock": set(level_ids), "stage": stage_ids, "vote": bill_ids,
                     "event": {str(e.get('event_id')) for e in data.get('events', [])},
                     "venue": {str(v.get("venue_id")) for v in data.get("venues", [])}, "campaign_staff": campaign_staff}[kind]
            if ident not in known:
                label = {"vote": "bill", "venue": "venue", "campaign_staff": "campaign staff ID"}.get(kind, kind)
                report.error(where, f"{kind}:{ident} is not a known {label}")
            for letter in [x.strip().upper() for x in limit.split(",") if x.strip()]:
                if letter not in event_letters:
                    report.error(where, f"'@{letter}' is not a choice of event {scene.get('event_id')}")
    # Chains (phase 2): Follows names a real scene, never loops, Follow If letters are choices of the earlier scene's event, and
    # one first scene has at most the first scene plus five follow-ups in total, down every branch.
    by_id = {str(s.get("scene_id")): s for s in data.get("decision_scenes", [])}
    letters = letters_by_event

    roots = {}
    for sid, scene in by_id.items():
        where = f"Decision Scenes {sid}"
        if not scene.get("follows"):
            roots.setdefault(sid, [])
            continue
        parent = by_id.get(str(scene["follows"]))
        if parent is None:
            report.error(where, f"Follows '{scene['follows']}', which is not a Scene ID")
            continue
        for letter in scene.get("follow_if") or []:
            if str(letter).lower() == LAW_PASSED_FOLLOW_IF:
                if not (parent.get("vote_bill") or "vote:" in str(parent.get("activates") or "")):
                    report.error(where, f"Follow If '{letter}' needs {parent.get('scene_id')} to start a Floor Vote (a Vote Bill or Activates vote:...)")
                continue
            if str(letter).lower() == LEVEL_NOT_PLAYED_FOLLOW_IF:
                if "unlock:" not in str(parent.get("activates") or ""):
                    report.error(where, f"Follow If '{letter}' needs {parent.get('scene_id')} to unlock a level (Activates unlock:LVxx)")
                continue
            if str(letter).lower() in CHALLENGE_FOLLOW_IF:
                if "challenge:" not in str(parent.get("activates") or ""):
                    report.error(where, f"Follow If '{letter}' needs {parent.get('scene_id')} to start a challenge (Activates challenge:...)")
                continue
            if str(letter).upper() not in letters.get(str(parent.get("event_id")), set()):
                report.error(where, f"Follow If '{letter}' is not a choice of {parent.get('scene_id')}'s event {parent.get('event_id')}")
        seen, cursor = {sid}, parent
        while cursor is not None and cursor.get("follows"):
            if str(cursor.get("scene_id")) in seen:
                report.error(where, "Follows loops back on itself")
                cursor = None
                break
            seen.add(str(cursor.get("scene_id")))
            cursor = by_id.get(str(cursor["follows"]))
        if cursor is not None:
            roots.setdefault(str(cursor.get("scene_id")), []).append(sid)
    for root, members in roots.items():
        allowed = MAX_SCENE_FOLLOW_UPS
        approved = (by_id.get(root) or {}).get("max_follow_ups")
        if approved is not None:
            if approved < MAX_SCENE_FOLLOW_UPS:
                report.warn(f"Decision Scenes {root}", f"Max Follow-Ups is {approved}; the usual limit of {MAX_SCENE_FOLLOW_UPS} still applies")
            allowed = max(MAX_SCENE_FOLLOW_UPS, approved)
        # A shared first scene (the committee invitation) counts the follow-ups that one player can see.
        count = max(sum(1 for m in members if p in (by_id[m].get("protagonist") or [p])) for p in protagonists or [""])
        if count > allowed:
            report.error(f"Decision Scenes {root}", f"has {count} follow-ups in all; at most {allowed} are allowed"
                         + ("" if approved is not None else " (Cameron may approve more with the Max Follow-Ups cell)"))
    check_whip_and_vote_scenes(data, report, by_id, roots)


def _scene_days(by_id, root):
    """Day of each scene in a chain if the player answers each on the day it opens."""
    number = _day_number
    days = {}
    first = by_id[root]
    if not _real_date(first.get("opens")):
        return days
    days[root] = number(first["opens"])
    changed = True
    while changed:
        changed = False
        for sid, scene in by_id.items():
            parent = str(scene.get("follows") or "")
            if sid not in days and parent in days:
                days[sid] = days[parent] + int(scene.get("delay") or 0)
                changed = True
    return days


def check_whip_and_vote_scenes(data, report, by_id, roots):
    """P15 (2026-11-23): Whip Bill, Whip Line, Minister, Vote Bill, Must End By and the whip rules.
    A whip scene names a real bill; a whip with no Speaker picks by Party support, so it needs the Rules whip_bands (covering 0 to
    100 once) and every party's whip cells; a Whip Line is Aye or Nay; a Minister is an opponent and only on a banded whip scene;
    a Vote Bill and the Floor Votes tab's Decision Scene name each other; and no vote scene of a chain falls after Must End By."""
    bills = data.get("floor_votes", {})
    opponents = {str(o.get("opp_id")): o for o in data.get("opponents", [])}
    banded = False
    for sid, scene in by_id.items():
        where = f"Decision Scenes {sid}"
        whip_bill, vote_bill = scene.get("whip_bill"), scene.get("vote_bill")
        if whip_bill and str(whip_bill) not in bills:
            report.error(where, f"Whip Bill '{whip_bill}' is not in Floor Vote Bills")
        if vote_bill:
            if str(vote_bill) not in bills:
                report.error(where, f"Vote Bill '{vote_bill}' is not in Floor Vote Bills")
            elif str(bills[str(vote_bill)].get("decision_scene") or "") != sid:
                report.error(where, f"Vote Bill {vote_bill} must name this scene in the Floor Vote Bills tab's Decision Scene cell")
            if whip_bill:
                report.error(where, "A scene is a whip scene or a vote scene, not both")
        if scene.get("whip_line") and not whip_bill:
            report.error(where, "A Whip Line needs a Whip Bill")
        if scene.get("whip_line") and str(scene["whip_line"]).strip().lower() not in ("aye", "nay"):
            report.error(where, f"Whip Line is {scene['whip_line']!r}; it must be Aye or Nay")
        if scene.get("minister"):
            if not whip_bill:
                report.error(where, "A Minister needs a Whip Bill")
            elif scene.get("speaker"):
                report.error(where, "A Minister is only for a whip picked by Party support; a scene with a Speaker has its own whip")
            if str(scene["minister"]) not in opponents:
                report.error(where, f"Minister '{scene['minister']}' is not an opponent ID")
        if whip_bill and not scene.get("speaker"):
            banded = True
            if scene.get("whip_line"):
                report.warn(where, "A Whip Line on a whip picked by Party support applies to every party; leave it blank to use each party's line")
        if whip_bill and not any(str(a).startswith("stage:") for a in str(scene.get("activates") or "").split(";")):
            report.error(where, "A whip scene needs a stage: activation (the Whipped into Line stage) on the choices that push back")
    for bid, bill in bills.items():
        named = bill.get("decision_scene")
        if named and not (str((by_id.get(str(named)) or {}).get("vote_bill") or "") == bid):
            report.error(f"Floor Vote Bills {bid}", f"Decision Scene {named!r} must be a scene whose Vote Bill is {bid}")
    if banded:
        bands = (data.get("rules") or {}).get("whip_bands")
        ok = isinstance(bands, dict)
        if ok:
            for value in range(0, 101):
                hits = sum(1 for span in bands.values() if isinstance(span, list) and len(span) == 2 and span[0] <= value <= span[1])
                if hits != 1:
                    report.error("Rules whip_bands", f"Party support {value} is in {hits} bands; the bands must cover 0 to 100 once each")
                    break
            for role in bands:
                if role not in ("assistant", "deputy", "chief", "minister", "leader"):
                    report.error("Rules whip_bands", f"'{role}' is not a whip role (assistant, deputy, chief, minister, leader)")
        else:
            report.error("Rules whip_bands", "Missing: a whip scene picked by Party support needs the whip_bands block")
        for party in data.get("parties", []):
            for key in ("assistant_whip_opp_id", "deputy_whip_opp_id", "chief_whip_opp_id", "leader_opp_id"):
                if not party.get(key):
                    report.error(f"Parties {party.get('party_id')}", f"{key.replace('_', ' ')} is blank; a whip scene picked by Party support needs it")
                elif str(party[key]) not in opponents:
                    report.error(f"Parties {party.get('party_id')}", f"{key.replace('_', ' ')} '{party[key]}' is not an opponent")
    raw_stage = (data.get("rules") or {}).get("whip_stage")
    stage = raw_stage.get("value") if isinstance(raw_stage, dict) else raw_stage
    if any(s.get("whip_bill") for s in by_id.values()) and str(stage) not in {str(s.get("stage_id")) for s in data.get("stages", [])}:
        report.error("Rules whip_stage", f"'{stage}' is not a Stage ID; whip scenes need the Whipped into Line stage")
    # The deadline: every vote scene of a chain falls on or before its first scene's Must End By.
    for root, members in roots.items():
        first = by_id[root]
        deadline = first.get("must_end_by")
        for sid in members:
            if by_id[sid].get("must_end_by"):
                report.error(f"Decision Scenes {sid}", "Must End By belongs on the first scene of a chain")
        if not deadline:
            continue
        if not _real_date(deadline):
            report.error(f"Decision Scenes {root}", f"Must End By {deadline!r} is not a real YYYY.MM.DD date")
            continue
        days = _scene_days(by_id, root)
        limit = _day_number(deadline)
        for sid, day in days.items():
            if by_id[sid].get("vote_bill") and day > limit:
                report.error(f"Decision Scenes {sid}", f"is a vote on {datetime.date.fromordinal(day).strftime('%y.%m.%d')}, after {root}'s Must End By {deadline}")


VENUE_KINDS = ("chat", "read", "watch", "train", "show", "travel", "act", "research", "office", "listen", "perform", "learn",
               "campaign_fundraise", "campaign_letters", "campaign_mailings", "campaign_van", "shop")
# The pseudo-venue of an activity done at the player's own office (Catch Up on Paperwork): no Venues row.
OFFICE_VENUE = "OFFICE"
CHOICE_STEPS = ("seat", "meal")
EXTRA_TIPS = ("stage", "opponent")
VENUE_ZONES = ("Capitol Building", "Capital Area", "District")
VENUE_HINT_KINDS = ("stage_suit", "opponent_suit")
VENUE_POOLS = ("cafeteria", "gardens", "dry")
# Lines drawn when the player goes to a place (2026-11-25): their Where column names the places; they are no activity's pool.
OVERHEARD_POOL = "overheard"
VENUE_CONDITIONS = ("meta", "law", "staff_role", "party", "seen", "news", "topic", "always")
# The playable characters: never a speaker in a venue line (P16).
PROTAGONIST_OPPONENTS = ("OP06", "OP22", "OP35", "OP40")


# Law, record and organization joined on 2026-12-07 (and place on 2026-12-25) under Cameron's canon rulings (a Text row codex.category_<name> gives each its heading).
LIBRARY_CATEGORIES = ("party_platform", "ne3", "songs", "history", "minister_profile", "law", "record", "organization", "place", "performer")
LIBRARY_UNLOCKS = ("start", "own_party", "line", "law", "performance")


def check_library_documents(data, report):
    """Library Documents (P18, 2026-11-24): IDs, categories and unlocks; a `line` document is named by some venue line's Unlocks Doc and
    every Unlocks Doc names a real document; a `law` Unlock Value is 'BIxx passed' or 'BIxx failed' for a real bill; an own_party
    row has a real Party."""
    docs = {str(d.get("doc_id")): d for d in data.get("library_documents", [])}
    parties = {str(p.get("party_id")) for p in data.get("parties", [])}
    bills = {str(k) for k in data.get("floor_votes", {})}
    people = {str(p.get("character_id")) for p in data.get("area_characters", [])}
    named = {}
    for line in data.get("venue_lines", []):
        target = line.get("unlocks_doc")
        if target:
            named.setdefault(str(target), []).append(str(line.get("line_id")))
            if str(target) not in docs:
                report.error(f"Venue Lines {line.get('line_id')}", f"Unlocks Doc '{target}' is not a Library Documents row")
    for doc in docs.values():
        where = f"Library Documents {doc.get('doc_id')}"
        if doc.get("category") not in LIBRARY_CATEGORIES:
            report.error(where, f"Category {doc.get('category')!r} must be one of {', '.join(LIBRARY_CATEGORIES)}")
        unfinished = not str(doc.get("body") or "").strip() and not doc.get("unlock")
        if unfinished:
            report.warn(where, "No Body and no Unlock yet: hidden from players until both are filled in")
        elif doc.get("unlock") not in LIBRARY_UNLOCKS:
            report.error(where, f"Unlock {doc.get('unlock')!r} must be one of {', '.join(LIBRARY_UNLOCKS)}")
        if not doc.get("title"):
            report.error(where, "Title is blank")
        if doc.get("order") is None:
            report.error(where, "Order is blank")
        if doc.get("unlock") == "line" and str(doc.get("doc_id")) not in named:
            report.error(where, "Unlock is line but no venue line's Unlocks Doc names this document")
        if doc.get("unlock") == "law":
            match = re.fullmatch(r"(BI\d+) (passed|failed|amended)", str(doc.get("unlock_value") or ""))
            if not match:
                report.error(where, f"Unlock Value {doc.get('unlock_value')!r} must be 'BIxx passed', 'BIxx amended' or 'BIxx failed'")
            elif match.group(1) not in bills:
                report.error(where, f"Unlock Value names bill {match.group(1)}, which is not a Floor Vote bill")
        if doc.get("unlock") == "performance" and str(doc.get("unlock_value") or "") not in people:
            report.error(where, f"Unlock Value {doc.get('unlock_value')!r} must be the Area Character ID of the performer")
        if doc.get("unlock") == "own_party" and str(doc.get("party") or "") not in parties:
            report.error(where, f"own_party needs a real Party ID, not {doc.get('party')!r}")
        if doc.get("party") and str(doc.get("party")) not in parties:
            report.error(where, f"Party {doc.get('party')!r} is not a party ID")
        if str(doc.get("note") or "").upper().startswith("DRAFT"):
            report.warn(where, "A draft row: hidden from players until its Note stops beginning with DRAFT")
        for video in [v.strip() for v in str(doc.get("video") or "").split(";") if v.strip()]:
            # Video (2026-12-09): a file name in assets/video/ without its extension; lowercase ASCII, an .ogv, and a .png poster beside it.
            # Several names with ";" between them are several clips on one page (2027-01-02).
            if not re.fullmatch(r"[a-z0-9_]+", video):
                report.error(where, f"Video {video!r} must be lowercase ASCII letters, digits and underscores (the file name without .ogv)")
            elif not (REPO_ROOT / "assets" / "video" / (video + ".ogv")).exists():
                report.error(where, f"Video {video!r} has no file assets/video/{video}.ogv")
            elif not (REPO_ROOT / "assets" / "video" / (video + ".png")).exists():
                report.warn(where, f"Video {video!r} has no poster picture assets/video/{video}.png")


AREA_PREFIX_ZONES = {"CA": "Capital Area", "CB": "Capitol Building", "DI": "District"}


def area_allowed(character, venue):
    """Whether an Area Characters row appears at a venue row: a VEN person only at the venues in Site; a CA/CB/DI person in their zone,
    narrowed to Site when Site is filled."""
    cid = str(character.get("character_id"))
    sites = [s.strip() for s in str(character.get("site") or "").replace(",", ";").split(";") if s.strip()]
    if sites and str(venue.get("venue_id")) not in sites:
        return venue.get("zone") in sites   # a Site may name a whole zone (2026-12-31)
    if set(sites) & set(AREA_PREFIX_ZONES.values()):
        return True   # the zone, and this place besides
    if cid.startswith("VEN"):
        return bool(sites)
    return venue.get("zone") == AREA_PREFIX_ZONES.get(cid[:2])


WEEKDAY_NAMES = ("sun", "mon", "tue", "wed", "thu", "fri", "sat")


def check_schedule_cells(row, where, report):
    """Days ("Wed; Sun": weekday names) and Months ("10-12; 4-7": numbers 1 to 12, a range may wrap past December) of an Area Characters row."""
    for part in [p.strip() for p in str(row.get("days") or "").replace(",", ";").split(";") if p.strip()]:
        if part.lower()[:3] not in WEEKDAY_NAMES:
            report.error(where, f"Days '{part}' is not a weekday name (Mon, Tue, Wed, Thu, Fri, Sat, Sun)")
    for part in [p.strip() for p in str(row.get("months") or "").replace(",", ";").split(";") if p.strip()]:
        ends = part.split("-")
        if len(ends) > 2 or not all(e.strip().isdigit() and 1 <= int(e) <= 12 for e in ends):
            report.error(where, f"Months '{part}' must be a month number 1 to 12 or a range such as 10-12 or 8-3")


def check_election_cycles(data, report):
    """Election Cycles (P20, 2026-11-26): three real dates in order (Banners < Campaign Open < Election Day), the next cycle after the one before,
    Player Runs Y or N, and exactly one cycle with N, which must be the last (the run ends on its Election Day)."""
    cycles = data.get("election_cycles", [])
    if not cycles:
        return
    runs = []
    for row in cycles:
        where = f"Election Cycles {row.get('cycle_id')}"
        dates = []
        for column, label in (("banners_date", "Banners Date"), ("campaign_open_date", "Campaign Open Date"), ("election_day", "Election Day")):
            if not _real_date(row.get(column)):
                report.error(where, f"{label} {row.get(column)!r} is not a real YYYY.MM.DD date")
            dates.append(str(row.get(column)))
        if all(_real_date(d) for d in dates) and not (_day_number(dates[0]) < _day_number(dates[1]) < _day_number(dates[2])):
            report.error(where, "Banners Date, Campaign Open Date and Election Day must be in that order")
        if row.get("player_runs") not in ("Y", "N"):
            report.error(where, f"Player Runs is {row.get('player_runs')!r}; it must be Y or N")
        runs.append((dates[2], row.get("player_runs"), str(row.get("cycle_id"))))
    for earlier, later in zip(cycles, cycles[1:]):
        if str(later.get("banners_date")) <= str(earlier.get("election_day")):
            report.error(f"Election Cycles {later.get('cycle_id')}", f"Banners Date must come after the Election Day of {earlier.get('cycle_id')}")
    stepping_aside = [c for c in cycles if c.get("player_runs") == "N"]
    if len(stepping_aside) > 1:
        report.error("Election Cycles", "At most one cycle may have Player Runs N")
    elif stepping_aside and str(stepping_aside[0].get("cycle_id")) != str(max(cycles, key=lambda c: str(c.get("election_day"))).get("cycle_id")):
        report.error(f"Election Cycles {stepping_aside[0].get('cycle_id')}", "The cycle with Player Runs N must be the last one")


def check_street_campaign(data, report):
    """The street campaign's tabs (2026-12-26): every ID named exists, each protagonist has five rivals and six areas (two of each length),
    a site is used by the area it names, times and weather are known, and each season's chances add up to 100."""
    listed = data.get("player") or []
    listed = listed.get("protagonists", list(listed.values())) if isinstance(listed, dict) else listed
    protagonists = {str(p.get("player_id")) for p in listed if isinstance(p, dict) and p.get("player_id")}
    parties = {str(p.get("party_id")) for p in data.get("parties", [])}
    people = {str(v.get("visitor_id")) for v in data.get("visitors", [])} | {str(a.get("character_id")) for a in data.get("area_characters", [])}
    orgs = {str(b.get("booster_id")) for b in data.get("boosters", [])}
    rivals, areas, sites = data.get("rivals") or [], data.get("drive_areas") or [], data.get("drive_sites") or []
    if not rivals and not areas:
        return
    for who in sorted(protagonists):
        if sum(r.get("protagonist") == who for r in rivals) != 5:
            report.error("Rivals", f"{who} needs exactly five rivals (a list seat is the top three of six)")
        lengths = sorted(a.get("hours") or 0 for a in areas if a.get("protagonist") == who)
        if lengths != [1, 1, 2, 2, 3, 3]:
            report.error("Drive Areas", f"{who} needs six areas, two each of 1, 2 and 3 hours; found {lengths}")
    for row in rivals:
        where = f"Rivals {row.get('rival_id')}"
        if row.get("party_id") and row["party_id"] not in parties:
            report.error(where, f"Party ID {row['party_id']} is not in the Parties tab")
        if row.get("gender") not in ("M", "F", "G"):
            report.error(where, "Gender must be M, F or G")
        for number in (1, 2, 3):
            if row.get(f"suit_{number}") not in {str(s.get("element")) for s in data.get("suits") or []}:
                report.error(where, f"Suit {number} must be one of the six suits")
        if not (row.get("lowest") or 0) <= (row.get("usual") or 0) <= (row.get("highest") or 0) <= 100:
            report.error(where, "Lowest, Usual Strength and Highest must be in that order, at most 100")
    by_id = {str(s.get("site_id")): s for s in sites}
    times = {str(t.get("name")) for t in data.get("times_of_day") or []}
    for area in areas:
        where = f"Drive Areas {area.get('area_id')}"
        own = area.get("sites") or []
        if len(own) < 2 * (area.get("hours") or 0):
            report.error(where, "has fewer sites than its drive needs (two an hour)")
        for site in own:
            if str(by_id.get(site, {}).get("area_id")) != str(area.get("area_id")):
                report.error(where, f"lists {site}, which is missing or belongs to another area")
        for person in area.get("pool") or []:
            if person not in people:
                report.error(where, f"Visitor Pool names {person}, which is not in Visitors or Area Characters")
    for site in sites:
        where = f"Drive Sites {site.get('site_id')}"
        for org in site.get("regulars") or []:
            if org not in orgs:
                report.error(where, f"Regulars names {org}, which is not an organization")
        for time in site.get("best_times") or []:
            if time not in times:
                report.error(where, f"Best Times names '{time}', which is not in Times of Day")
        if site.get("shelter") not in ("Open", "Sheltered"):
            report.error(where, "Shelter must be Open or Sheltered")
    kinds = {str(k.get("kind")) for k in data.get("site_kinds") or []}
    for site in sites:
        if site.get("kind") not in kinds:
            report.error(f"Drive Sites {site.get('site_id')}", f"Kind '{site.get('kind')}' is not in Site Kinds")
    asked = {str(q.get("id")) for pool in (data.get("questions") or {}).values() if isinstance(pool, list) for q in pool}
    for row in data.get("street_questions") or []:
        if asked and row.get("question_id") not in asked:
            report.error("Street Questions", f"{row.get('question_id')} is not a question in the workbook")
        if row.get("organization") and row["organization"] not in orgs:
            report.error("Street Questions", f"{row.get('question_id')} names {row['organization']}, which is not an organization")
    weathers = {str(w.get("name")) for w in data.get("weather_effects") or []}
    ids = {str(w.get("weather_id")) for w in data.get("weather_effects") or []}
    chances = {}
    for row in data.get("weather_seasons") or []:
        chances[row.get("season")] = chances.get(row.get("season"), 0) + (row.get("chance") or 0)
        if row.get("weather") not in weathers:
            report.error(f"Weather by Season {row.get('row_id')}", f"'{row.get('weather')}' is not in Weather Effects")
    for season, total in chances.items():
        if total != 100:
            report.error("Weather by Season", f"{season}'s chances add up to {total}, not 100")
    for row in data.get("weather_effects") or []:
        for column in ("at_lunch", "after_dark"):
            if row.get(column) and row[column] not in ids:
                report.error(f"Weather Effects {row.get('weather_id')}", f"names '{row[column]}', which is not a Weather ID")


ACCUSER_GENDERS = ("Male", "Female")   # blank reads they/their/them
CLAIM_KINDS = ("Rumor!", "Scandal!")
CLAIM_TARGETS = ("Player", "Colleague", "Either")
# The events that answer a broken promise (2026-12-24, Cameron), and the words they may use.
PROMISE_TRIGGERS = ("Promise Late", "Promise Expired", "Promise Voted Against", "Promise Not Voted")
PROMISE_SLOTS = {"person", "organization", "promise", "occasion"}
CLAIM_SOURCES = ("Blunder!", "Hand-made")
# The accuser's pronouns (they, their, them, themself, and the capitalized They, Their, Them) follow the Gender column (2026-12-13).
CLAIM_SLOTS = {"player", "accuser", "accuser_title", "group", "accuser_full", "outlet", "colleague",
               "they", "their", "them", "themself", "They", "Their", "Them"}


def check_accusation_pool(data, report):
    """Accusers, Claims and Outlets (P21 phase D): known statuses, real organizations, Fits tags that an organization really likes or dislikes (or `any`),
    claim text that uses only the slots the game fills, and a Colleague slot only in a claim a colleague can be the target of."""
    boosters = {str(b.get("booster_id")) for b in data.get("boosters", [])}
    tags = set()
    for row in data.get("organization_tastes", []):
        tags.update(row.get("likes") or [])
        tags.update(row.get("dislikes") or [])
    for row in data.get("accusers", []):
        aid = row.get("accuser_id")
        if row.get("gender") not in (None, *ACCUSER_GENDERS):
            report.error("Accusers", f"{aid} has Gender '{row.get('gender')}' — expected {' or '.join(ACCUSER_GENDERS)} or blank")
        org = row.get("tracked_org")
        if org and org not in boosters:
            report.error("Accusers", f"{aid} tracks {org}, which is not an organization")
        # The Status column is gone (2026-12-12): every row is in the pool, so every row needs what the card shows.
        for field, label in (("accuser", "Accuser (EN)"), ("title", "Title"), ("group", "Group (EN)"), ("tracked_org", "Tracked Org ID")):
            if not row.get(field):
                report.error("Accusers", f"{aid} has no {label}")
    for row in data.get("claims", []):
        cid = row.get("claim_id")
        if row.get("kind") not in CLAIM_KINDS:
            report.error("Claims", f"{cid} has Kind '{row.get('kind')}' — expected {' or '.join(CLAIM_KINDS)}")
        if cid and cid[0] == "R" and row.get("kind") != "Rumor!":
            report.error("Claims", f"{cid} starts with R but its Kind is '{row.get('kind')}'")
        if cid and cid[0] == "S" and row.get("kind") != "Scandal!":
            report.error("Claims", f"{cid} starts with S but its Kind is '{row.get('kind')}'")
        if row.get("accuser"):
            if row.get("source") != "Hand-made":
                report.error("Claims", f"{cid} names an Accuser, which only a Hand-made claim may do")
            if str(row["accuser"]) not in {str(x.get("accuser_id")) for x in data.get("accusers", [])}:
                report.error("Claims", f"{cid} names Accuser '{row['accuser']}', who is not in the Accusers tab")
        if row.get("target") not in (None, *CLAIM_TARGETS):
            report.error("Claims", f"{cid} has Target '{row.get('target')}' — expected {', '.join(CLAIM_TARGETS)} or blank")
        if row.get("source") not in (None, *CLAIM_SOURCES):
            report.error("Claims", f"{cid} has Source '{row.get('source')}' — expected {' or '.join(CLAIM_SOURCES)} or blank")
        if cid and cid[0] == "H" and row.get("source") not in (None, "Hand-made"):
            report.error("Claims", f"{cid} starts with H (hand-made) but its Source is '{row.get('source')}'")
        for tag in row.get("fits") or []:
            if tag != "any" and tag not in tags:
                report.error("Claims", f"{cid} Fits '{tag}', which no organization likes or dislikes (Organization Tastes) and is not 'any'")
        text = str(row.get("claim_en") or "")
        used = set(re.findall(r"\{([A-Za-z_]+)\}", text + " " + str(row.get("story") or "")))
        for slot in sorted(used - CLAIM_SLOTS):
            report.error("Claims", f"{cid} text uses {{{slot}}}, which the game does not fill")
        if "colleague" in used and row.get("target") not in ("Colleague", "Either"):
            report.error("Claims", f"{cid} text uses {{colleague}} but its Target is '{row.get('target')}'")
        if not text:
            report.warn("Claims", f"{cid} has no Claim (EN) yet: it is not drawn until it has text")
    # Rules accusation_triggers (temporary, 2026-11-29): "H01:Reputation<5; H01>H02", each a Hand-made claim and one of the four meters.
    hand = {str(c.get("claim_id")) for c in data.get("claims", []) if c.get("source") == "Hand-made"}
    metas = {str(r.get("name_en")) for r in data.get("sanban", [])} if isinstance(data.get("sanban"), list) else set()
    trigger_row = (data.get("rules") or {}).get("accusation_triggers")
    trigger_cell = str((trigger_row.get("value") if isinstance(trigger_row, dict) else trigger_row) or "")
    for piece in [p_.strip() for p_ in trigger_cell.split(";") if p_.strip()]:
        m = re.fullmatch(r"([A-Z]\d+):([A-Za-z ]+)<(\d+)", piece)
        growth = re.fullmatch(r"([A-Z]\d+)\s*>\s*([A-Z]\d+)", piece)
        if growth:   # an unanswered hand-made Rumor! grows into this hand-made Scandal! (2026-12-25)
            for cid, kind in ((growth.group(1), "Rumor!"), (growth.group(2), "Scandal!")):
                if not any(c.get("claim_id") == cid and c.get("source") == "Hand-made" and c.get("kind") == kind and c.get("target") == "Player" for c in data.get("claims", [])):
                    report.error("Rules accusation_triggers", f"'{piece}': {cid} is not a Hand-made {kind} about the player")
            continue
        if not m:
            report.error("Rules accusation_triggers", f"'{piece}' is not claim ID:meter<number or Rumor ID>Scandal ID")
        elif m.group(1) not in hand:
            report.error("Rules accusation_triggers", f"{m.group(1)} is not a Claims row with Source Hand-made")
        elif metas and m.group(2).strip() not in metas:
            report.error("Rules accusation_triggers", f"'{m.group(2).strip()}' is not one of the four meters")
    for row in data.get("outlets", []):
        oid = row.get("outlet_id")
        if row.get("reach") not in (None, "National", "District"):
            report.error("Outlets", f"{oid} has Reach '{row.get('reach')}' — expected National, District or blank")
        if row.get("lodges") not in (None, "Rumor!", "Scandal!", "Both"):
            report.error("Outlets", f"{oid} has Lodges '{row.get('lodges')}' — expected Rumor!, Scandal!, Both or blank")


def check_segment_map(data, report):
    """Segment Map (P21 phase C): every segment is in the Segments tab, has one suit from the Suits tab, and names real organizations."""
    segments = {str(s.get("segment_id")) for s in data.get("segments", [])}
    suits = {str(s.get("element")) for s in data.get("suits", [])}
    boosters = {str(b.get("booster_id")) for b in data.get("boosters", [])}
    for row in data.get("segment_map", []):
        sid = row.get("segment_id")
        if sid not in segments:
            report.error("Segment Map", f"{sid} is not a segment in the Segments tab")
        if str(row.get("suit")) not in suits:
            report.error("Segment Map", f"{sid} has Suit '{row.get('suit')}', which is not in the Suits tab")
        if not row.get("organizations"):
            report.error("Segment Map", f"{sid} names no organizations")
        for org in row.get("organizations") or []:
            if org not in boosters:
                report.error("Segment Map", f"{sid} names {org}, which is not an organization")


def check_party_weekly_targets(data, report):
    """Party Weekly Targets: each row names a party and an organization that exist, an opinion range 'lo-hi' inside 0 to 100, a target change
    that is not 0 and fits the range (+ must still be reachable below 100, - above 0), a cue that only uses {Booster Name} and {Party Leader},
    and a reward and a penalty that name organizations. A pair of party and organization appears once."""
    parties = {str(p.get("party_id")) for p in data.get("parties", [])}
    boosters = {str(b.get("booster_id")): str(b.get("name_en")) for b in data.get("boosters", [])}
    seen = set()
    for index, row in enumerate(data.get("party_weekly_targets", []), 1):
        where = f"Party Weekly Targets row {index + 1} ({row.get('party_id')} {row.get('booster_id')})"
        if row.get("party_id") not in parties:
            report.error(where, f"{row.get('party_id')} is not a party in the Parties tab")
        if row.get("booster_id") not in boosters:
            report.error(where, f"{row.get('booster_id')} is not an organization")
        elif str(row.get("booster_name")) != boosters[row["booster_id"]]:
            report.warn(where, f"Booster Name '{row.get('booster_name')}' differs from the Boosters tab ('{boosters[row['booster_id']]}'); the game shows the Boosters tab's")
        pair = (row.get("party_id"), row.get("booster_id"))
        if pair in seen:
            report.error(where, "this party and organization already have a Directive; keep one row for each pair")
        seen.add(pair)
        match = re.fullmatch(r"(\d{1,3})-(\d{1,3})", str(row.get("range") or "").strip())
        if not match or not (0 <= int(match.group(1)) <= int(match.group(2)) <= 100):
            report.error(where, f"Trigger Opinion Range '{row.get('range')}' must look like 40-100 (low to high, 0 to 100)")
        else:
            high = int(match.group(2))
            low = int(match.group(1))
            change = row.get("target_change")
            if not change:
                report.error(where, "Target Opinion Change must be a number other than 0")
            elif change > 0 and high + change > 100 + 0 and low + change > 100:
                report.error(where, f"a rise of {change} cannot be reached from {low} to {high}: standing stops at 100")
            elif change < 0 and low + change < 0 and high + change < 0:
                report.error(where, f"a fall of {-change} cannot be reached from {low} to {high}: standing stops at 0")
        placeholders = set(re.findall(r"\{([^}]*)\}", str(row.get("directive_cue") or "")))
        if not row.get("directive_cue"):
            report.error(where, "the Directive Cue is empty")
        for name in placeholders - {"Booster Name", "Party Leader"}:
            report.error(where, f"the cue uses {{{name}}}; only {{Booster Name}} and {{Party Leader}} are filled in")
        for column in ("reward", "penalty"):
            entries = row.get(column) or []
            if not entries:
                report.error(where, f"{column.title()} is empty")
            for entry in entries:
                if str(entry.get("target")) not in boosters:
                    report.error(where, f"{column.title()} names {entry.get('target')}, which is not an organization")


def check_people_in_two_tabs(data, report):
    """A person who is in the Visitors tab and in the Area Characters tab (VI177 to VI194 are Area Characters promoted to visitors) is kept
    by hand in both: when a visitor shares the English name, the Japanese name or the romaji with an area character, all three and the
    title must match, or the export warns (Cameron, 2026-11-29: leave both tabs, add a check)."""
    area = data.get("area_characters", [])
    for visitor in data.get("visitors", []):
        v_keys = {"name": visitor.get("name_en"), "name_jp": visitor.get("name_jp"), "romaji": visitor.get("romaji")}
        for person in area:
            a_keys = {"name": person.get("name"), "name_jp": person.get("name_jp"), "romaji": person.get("romaji")}
            shared = [k for k in v_keys if v_keys[k] and str(v_keys[k]).strip() == str(a_keys[k] or "").strip()]
            if not shared:
                continue
            differs = [k for k in v_keys if str(v_keys[k] or "").strip() != str(a_keys[k] or "").strip()]
            if str(visitor.get("title") or "").strip() != str(person.get("title") or "").strip():
                differs.append("title")
            if differs:
                report.warn(f"Visitors {visitor.get('visitor_id')} / Area Characters {person.get('character_id')}",
                            f"the same person (they share {', '.join(shared)}) but {', '.join(differs)} differ: keep both tabs in step")


def check_campaign_staff(data, report):
    """Campaign Staff (P20): CS IDs, one of the three campaign roles, tiers 0 to 2 with the starting tier not above the highest, Available
    office or chain, and gift likes and dislikes that are shop items. Prices and rewards are Balance rows, so no such columns exist."""
    items = {str(i.get("item_id")) for i in data.get("shop", [])}
    for row in data.get("campaign_staff", []):
        where = f"Campaign Staff {row.get('staff_id')}"
        if row.get("role") not in CAMPAIGN_ROLES:
            report.error(where, f"Role {row.get('role')!r} must be one of {', '.join(CAMPAIGN_ROLES)}")
        low, high = row.get("starting_tier"), row.get("highest_tier")
        if low is None or high is None or not (0 <= int(low) <= int(high) <= 2):
            report.error(where, "Starting Tier and Highest Tier must be 0 to 2, the starting tier not above the highest")
        if row.get("available") not in CAMPAIGN_AVAILABLE:
            report.error(where, f"Available is {row.get('available')!r}; it must be office or chain")
        for column in ("gift_likes", "gift_dislikes"):
            for item in row.get(column) or []:
                if str(item) not in items:
                    report.error(where, f"{column.replace('_', ' ').title()} '{item}' is not an item in the Shop tab")


def check_campaign_choices(data, report):
    """Event Choices (P20): Needs names known conditions, Favor Owed is Y or blank, and the campaign amounts are sensible."""
    for row in data.get("event_choices", []):
        where = f"Event Choices {row.get('event_id')} {row.get('choice')}"
        for token in row.get("needs") or []:
            if str(token) not in CAMPAIGN_NEEDS:
                report.error(where, f"Needs '{token}' is not one of {', '.join(CAMPAIGN_NEEDS)}")
        if row.get("favor_owed") not in (None, "", "Y"):
            report.error(where, f"Favor Owed is {row.get('favor_owed')!r}; it must be Y or blank")
        if row.get("donate_funds") is not None and int(row["donate_funds"]) < 0:
            report.error(where, "Donate Funds cannot be negative")
        if row.get("lend_weeks") is not None and int(row["lend_weeks"]) < 1:
            report.error(where, "Lend Campaign Staff Weeks must be 1 or more")


def check_stage_events(data, report):
    """Stage Events (2026-11-25): an ID, a Kind (event or performance), real dates (YYYY.MM.DD, Date From not after Date To) and a Performer that is an
    Area Characters VEN ID; a DRAFT row is reported as a warning."""
    people = {str(c.get("character_id")) for c in data.get("area_characters", [])}
    for row in data.get("stage_events", []):
        where = f"Stage Events {row.get('event_id')}"
        if not row.get("name"):
            report.error(where, "Name is blank")
        if row.get("kind") not in ("event", "performance"):
            report.error(where, f"Kind {row.get('kind')!r} must be event or performance")
        days = []
        for field in ("date_from", "date_to"):
            if row.get(field):
                if not _real_date(str(row[field])):
                    report.error(where, f"{field.replace('_', ' ').title()} '{row[field]}' must be a date as YYYY.MM.DD")
                else:
                    days.append(_day_number(row[field]))
        if len(days) == 2 and days[0] > days[1]:
            report.error(where, "Date From is after Date To")
        if row.get("performer") and str(row["performer"]) not in people:
            report.error(where, f"Performer '{row['performer']}' is not an Area Characters ID")
        note = str(row.get("note") or "")
        if note.strip().upper().startswith("DRAFT"):
            report.warn(where, "A draft row: hidden from players until its Note stops beginning with DRAFT")


def fold_area_visitors(data, report):
    """A Visitors row whose ID is not a VI ID borrows its blank Visitor (EN), Visitor (JP), Romaji, Role and Gender from the tab that owns that
    ID (Cameron, 2026-12-13, widened 2026-12-18): CA, CB, DI and VEN from Area Characters, AC from Accusers (Role is "Title, Group"; Female and
    Male read F and M), OP from Opponents (Title; no Japanese name there). The picture already follows the ID's prefix. A row still without a
    name after that is a placeholder: it is left out of visitors.json until it is named, like an unnamed Area Characters row."""
    area = {str(c.get("character_id")): c for c in data.get("area_characters", [])}
    accusers = {str(a.get("accuser_id")): a for a in data.get("accusers", [])}
    opponents = {str(o.get("opp_id")): o for o in data.get("opponents", [])}
    gender_letter = {"Female": "F", "Male": "M", "F": "F", "M": "M", "G": "G"}
    kept, hidden = [], []
    for row in data.get("visitors", []):
        vid = str(row.get("visitor_id"))
        if not vid.startswith("VI"):
            if vid.startswith("AC"):
                a = accusers.get(vid, {})
                title = ", ".join(x for x in (a.get("title"), a.get("group")) if x)
                borrowed = {"name_en": a.get("accuser"), "name_jp": a.get("name_jp"), "romaji": a.get("romaji"),
                            "title": title, "gender": gender_letter.get(str(a.get("gender")))}
            elif vid.startswith("OP"):
                o = opponents.get(vid, {})
                borrowed = {"name_en": o.get("name"), "title": o.get("title") or o.get("role"),
                            "gender": gender_letter.get(str(o.get("gender")))}
            else:
                person = area.get(vid, {})
                borrowed = {mine: person.get(theirs) for mine, theirs in
                            (("name_en", "name"), ("name_jp", "name_jp"), ("romaji", "romaji"), ("title", "title"), ("gender", "gender"))}
            for mine, value in borrowed.items():
                if not row.get(mine) and value:
                    row[mine] = value
            if not row.get("name_en"):
                hidden.append(vid)
                continue
        kept.append(row)
    if hidden:
        report.warn("Visitors", f"{len(hidden)} rows borrow from another tab but have no name yet and are left out until named ({hidden[0]} to {hidden[-1]})")
    data["visitors"] = kept


def check_area_characters(data, report):
    """Area Characters (2026-11-25): a VEN## person names the venues they stand in (Site, required); a CA##, CB## or DI## person belongs to
    their zone (Capital Area, Capitol Building, District), and a Site, if filled, narrows them to venues of that zone. Every Site names
    real venues (semicolon-separated)."""
    rows = data.get("area_characters", [])
    venues = {str(v.get("venue_id")): v for v in data.get("venues", [])}
    # A row with no Name yet is a placeholder (a picture and a Note waiting for the character to be written): like an unfinished Library
    # Document it is hidden from players, not an error. The file keeps it (so its picture still has a row) and DataDB leaves it out until it is named (2026-12-13).
    unnamed = [str(r.get("character_id")) for r in rows if not r.get("name")]
    if unnamed:
        report.warn("Area Characters", f"{len(unnamed)} rows have no Name yet and are hidden from players until named ({unnamed[0]} to {unnamed[-1]})")
        rows = [r for r in rows if r.get("name")]   # the checks below look at named people only; the file keeps every row
    for row in data.get("area_characters", []) + data.get("visitors", []):
        if row.get("gender") not in (None, "M", "F", "G"):
            report.error("Gender", f"{row.get('character_id') or row.get('visitor_id')} has Gender '{row.get('gender')}': expected M, F or G, or blank")
    for row in rows:
        cid = str(row.get("character_id"))
        where = f"Area Characters {cid}"
        sites = [s.strip() for s in str(row.get("site") or "").replace(",", ";").split(";") if s.strip()]
        prefix = "VEN" if cid.startswith("VEN") else cid[:2]
        if prefix == "VEN" and not sites:
            report.error(where, "A VEN## person needs a Site: the venue ID(s) they stand in, such as VN04")
        check_schedule_cells(row, where, report)
        own_zone = AREA_PREFIX_ZONES.get(prefix)
        for site in sites:
            if own_zone and site == own_zone:
                continue   # "District; VN03": the whole zone, and places besides (2026-12-31)
            if site not in venues:
                report.error(where, f"Site '{site}' is not a venue ID in the Venues tab")
            elif own_zone and own_zone not in sites and venues[site].get("zone") != own_zone:
                report.error(where, f"Site '{site}' is in the {venues[site].get('zone')}, but a {prefix}## person belongs to the {AREA_PREFIX_ZONES[prefix]}")


def check_venue_choices(data, report):
    """Venue Choices (2026-11-25): seats and meals at a venue. A row names a real venue and a Step (seat or meal); a party seat names a real
    party; Chance (1 in N) is needed for Extra Rewards, an Extra Party Opinion or an Extra Tip; an Extra Tip is stage or opponent (opponent needs
    a Party); a venue that has seats has at least three of them to draw from, and a seat step needs a meal step to follow it."""
    rows = data.get("venue_choices", [])
    venues = {str(v.get("venue_id")) for v in data.get("venues", [])}
    parties = {str(p.get("party_id")) for p in data.get("parties", [])}
    by_venue = {}
    for row in rows:
        where = f"Venue Choices {row.get('choice_id')}"
        if str(row.get("venue_id")) not in venues:
            report.error(where, f"Venue ID {row.get('venue_id')!r} is not in the Venues tab")
        if row.get("step") not in CHOICE_STEPS:
            report.error(where, f"Step {row.get('step')!r} must be seat or meal")
        if not row.get("name"):
            report.error(where, "Name is blank")
        if row.get("party") and str(row["party"]) not in parties:
            report.error(where, f"Party {row['party']!r} is not a party ID in the Parties tab")
        extras = row.get("extra_rewards") or row.get("extra_party_opinion") or row.get("extra_tip")
        if extras and not row.get("chance"):
            report.error(where, "An extra reward needs a Chance (1 in N)")
        if row.get("chance") is not None and int(row["chance"]) < 1:
            report.error(where, "Chance must be 1 or more (1 in N)")
        if row.get("extra_tip") and row["extra_tip"] not in EXTRA_TIPS:
            report.error(where, f"Extra Tip {row['extra_tip']!r} must be stage or opponent")
        if row.get("extra_tip") == "opponent" and not row.get("party"):
            report.error(where, "An opponent tip needs the seat's Party")
        if row.get("weight") is not None and int(row["weight"]) < 1:
            report.error(where, "Weight must be 1 or more")
        by_venue.setdefault(str(row.get("venue_id")), {"seat": 0, "meal": 0})
        if row.get("step") in CHOICE_STEPS:
            by_venue[str(row["venue_id"])][row["step"]] += 1
    for venue_id, counts in by_venue.items():
        if counts["seat"] and counts["seat"] < 3:
            report.error(f"Venue Choices {venue_id}", "A venue with seats needs at least 3 to draw from")
        if counts["seat"] and not counts["meal"]:
            report.error(f"Venue Choices {venue_id}", "A venue with seats needs at least one meal")


def overheard_places(where_cell, venues, activities):
    """The venues an overheard line can come up at, and the tokens of its Where cell that name nothing. A token is a zone name (every venue of
    that zone), a venue ID, or a venue ID and /tracks for a station's tracks screen (a Kind travel venue)."""
    kinds = {str(a.get("venue_id")): str(a.get("kind")) for a in activities}
    found, bad = [], []
    for token in [t.strip() for t in str(where_cell or "").replace(",", ";").split(";") if t.strip()]:
        base = token.split("/")[0].strip()
        if token in VENUE_ZONES:
            found.extend(v for v in venues.values() if v.get("zone") == token)
        elif base in venues and token == base:
            found.append(venues[base])
        elif base in venues and token.lower() == base.lower() + "/tracks" and kinds.get(base) == "travel":
            found.append(venues[base])
        else:
            bad.append(token)
    return found, bad


def check_overheard_line(line, where, venues, activities, area_characters, report):
    """An overheard line (2026-11-25): Where names places that exist, it is not a hint row, and an Area Characters speaker can appear at
    every place it can come up at."""
    if not line.get("where"):
        report.error(where, "An overheard line needs a Where: venue IDs, zone names or VNxx/tracks, separated by semicolons")
        return
    places, bad = overheard_places(line.get("where"), venues, activities)
    for token in bad:
        report.error(where, f"Where '{token}' is not a venue ID, a zone name (Capitol Building, Capital Area, District) or VNxx/tracks of a travel venue")
    if line.get("hint_kind"):
        report.error(where, "An overheard line cannot be a hint row")
    speaker = str(line.get("speaker") or "")
    for each in [s for s in speaker.split("|") if s]:   # "VEN04|VEN05": whichever is about
        if each in area_characters:
            for venue in places:
                if not area_allowed(area_characters[each], venue):
                    report.error(where, f"Speaker '{each}' does not appear at {venue.get('name')} (its zone and Site rule them out)")


def check_venues(data, report):
    """Capitol venues (P16, 2026-11-23): IDs, kinds and zones; an activity names a real venue and a pool that has lines; a line's Pool,
    Speaker (opponent, staff, visitor, a Capital Area ID, 'colleague' or blank, never a protagonist), dates (YYYY.MM.DD, From not after
    To), Seasons, After Law (BIxx passed or failed), condition and hint columns; and every hint Text row keeps its token."""
    venues = {str(v.get("venue_id")): v for v in data.get("venues", [])}
    activities = data.get("venue_activities", [])
    lines = data.get("venue_lines", [])
    if not venues and not lines:
        return
    people = {str(o.get("opp_id")) for o in data.get("opponents", [])} | {str(s.get("staff_id")) for s in data.get("staff", [])} \
        | {str(v.get("visitor_id")) for v in data.get("visitors", [])}
    protagonists = set(PROTAGONIST_OPPONENTS)
    player_names = {str(p.get("name_en")) for p in (data.get("player") or {}).get("protagonists", [])}
    for o in data.get("opponents", []):
        if str(o.get("name")) in player_names:
            protagonists.add(str(o.get("opp_id")))
    area_characters = {str(c.get("character_id")): c for c in data.get("area_characters", [])}
    area_ids = set(area_characters) | {"area"}   # 'area' = someone from the venue's zone pool (P: Area Characters, 2026-11-25)
    bills = {str(k) for k in data.get("floor_votes", {})}
    topic_ids = {t.get("topic_id") for t in data.get("topics", [])}
    stages = {str(s.get("stage_id")): s for s in data.get("stages", [])}
    opponent_ids = {str(o.get("opp_id")) for o in data.get("opponents", [])}
    season_table = (data.get("rules") or {}).get("seasons")
    season_table = season_table.get("value") if isinstance(season_table, dict) and "value" in season_table else season_table
    seasons = set(season_table.keys()) if isinstance(season_table, dict) else set()
    cities = {str(r.get("zone")) for r in data.get("regions", [])}   # a place abroad (2026-12-24)
    # A venue abroad brings its own pools with it: any pool one of its activities names.
    pools_abroad = {str(a["pool"]) for a in activities if a.get("pool") and (venues.get(str(a.get("venue_id"))) or {}).get("zone") in cities}
    for venue in venues.values():
        where = f"Venues {venue.get('venue_id')}"
        if venue.get("overheard_every") is not None and int(venue["overheard_every"]) < 0:
            report.error(where, "Overheard Every must be 0 (never), 1 or more, or blank (the Balance default)")
        if venue.get("zone") not in VENUE_ZONES and venue.get("zone") not in cities:
            report.error(where, f"Zone is {venue.get('zone')!r}; it must be Capitol Building, Capital Area, District or a Zone of the Regions tab")
        if venue.get("order") is None:
            report.error(where, "Order is blank")
        if venue.get("unlock") and str(venue["unlock"]) != "scene":
            report.error(where, f"Unlock is {venue.get('unlock')!r}; the only value is 'scene' (opened by a Decision Scene's venue:{venue.get('venue_id')})")
    activity_pools = set()
    for activity in activities:
        where = f"Venue Activities {activity.get('activity_id')}"
        if str(activity.get("venue_id")) not in venues and not (activity.get("kind") == "office" and str(activity.get("venue_id")) == OFFICE_VENUE):
            report.error(where, f"Venue ID {activity.get('venue_id')!r} is not in the Venues tab")
        if activity.get("kind") == "office" and str(activity.get("venue_id")) != OFFICE_VENUE:
            report.error(where, f"An office activity's Venue ID must be {OFFICE_VENUE}")
        if activity.get("extra_rewards") and not activity.get("chance"):
            report.error(where, "Extra Rewards needs a Chance (1 in N)")
        if activity.get("chance") is not None and int(activity["chance"]) < 1:
            report.error(where, "Chance must be 1 or more (1 in N)")
        if activity.get("kind") not in VENUE_KINDS:
            report.error(where, f"Kind {activity.get('kind')!r} must be one of {', '.join(VENUE_KINDS)}")
        if activity.get("kind") == "learn" and (activity.get("condition_type") or "") not in ("", "cool_off"):
            report.error(where, f"A lesson's Condition Type is {activity.get('condition_type')!r}; it must be blank (a gaffe lesson) or 'cool_off'")
        if activity.get("pool"):
            activity_pools.add(str(activity["pool"]))
            if str(activity["pool"]) not in VENUE_POOLS and str(activity["pool"]) not in pools_abroad:
                report.error(where, f"Pool {activity['pool']!r} must be one of {', '.join(VENUE_POOLS)}")
    milestones = data.get("venue_milestones", [])
    for activity in activities:
        if activity.get("kind") == "act":
            where = f"Venue Activities {activity.get('activity_id')}"
            if not activity.get("result_text"):
                report.warn(where, "A costed activity has no Result Text")
            for column in ("hours", "funds", "per_day", "staff_hours", "bonus_after_uses", "bonus_staff_hours"):
                if activity.get(column) is not None and int(activity[column]) < 0:
                    report.error(where, f"{column.replace('_', ' ').title()} cannot be negative")
            if (activity.get("bonus_after_uses") is None) != (activity.get("bonus_staff_hours") is None):
                report.error(where, "Bonus After Uses and Bonus Staff Hours go together")
    acts = {str(a.get("activity_id")): a for a in activities}
    seen_counts = set()
    for row in milestones:
        where = f"Venue Milestones {row.get('milestone_id')}"
        activity = acts.get(str(row.get("activity_id")))
        if activity is None:
            report.error(where, f"Activity ID {row.get('activity_id')!r} is not a row in Venue Activities")   # any Kind may have milestones (Cameron, 2026-11-29)
        count = row.get("count")
        if count is None or int(count) < 1:
            report.error(where, "Count must be 1 or more")
        elif (str(row.get("activity_id")), int(count)) in seen_counts:
            report.error(where, f"Activity {row.get('activity_id')} already has a milestone at {count}")
        else:
            seen_counts.add((str(row.get("activity_id")), int(count)))
        if not row.get("result_text"):
            report.error(where, "Result Text is blank")
    for pool in activity_pools:
        if not any(str(l.get("pool")) == pool for l in lines):
            report.error("Venue Activities", f"Pool '{pool}' has no Venue Lines")
    for line in lines:
        where = f"Venue Lines {line.get('line_id')}"
        if str(line.get("pool")) == OVERHEARD_POOL:
            check_overheard_line(line, where, venues, activities, area_characters, report)
        elif str(line.get("pool")) not in VENUE_POOLS and str(line.get("pool")) not in pools_abroad:
            report.error(where, f"Pool {line.get('pool')!r} must be one of {', '.join(VENUE_POOLS + (OVERHEARD_POOL,))}")
        elif line.get("where"):
            report.warn(where, "Where is only used by overheard lines (Pool 'overheard'); it is ignored here")
        speaker = str(line.get("speaker") or "")
        alternatives = [s for s in speaker.split("|") if s]
        if len(alternatives) > 1 and not all(s in area_characters for s in alternatives):
            report.error(where, f"Speaker '{speaker}': a list with | may name only Area Characters IDs (whichever is about speaks)")
        elif len(alternatives) > 1 and str(line.get("pool")) != OVERHEARD_POOL:
            report.error(where, "A list of speakers with | is only for overheard lines")
        elif speaker and len(alternatives) <= 1 and speaker != "colleague" and speaker not in people and speaker not in area_ids:
            report.error(where, f"Speaker '{speaker}' is not an opponent, staff, visitor or Area Characters ID, 'area', 'colleague' or blank")
        if speaker in protagonists:
            report.error(where, f"Speaker '{speaker}' is a protagonist; a player character never speaks in a venue line")
        if speaker in area_characters and str(line.get("pool")) != OVERHEARD_POOL:
            # The person must be allowed at every venue whose activity deals this line's pool.
            for activity in activities:
                if str(activity.get("pool")) == str(line.get("pool")) and str(activity.get("venue_id")) in venues:
                    venue = venues[str(activity["venue_id"])]
                    if not area_allowed(area_characters[speaker], venue):
                        report.error(where, f"Speaker '{speaker}' does not appear at {venue.get('name')} (its zone and Site rule them out)")
        hint = line.get("hint_kind")
        if not hint and not line.get("text"):
            report.error(where, "A line with no Text must be a hint (Hint Kind)")
        # A hint row (P16b, 2026-11-23) fills a tip slot and is never dealt as an ordinary line: its Topic is `hint` and its words
        # come from the hint.* Text rows, so its own Text stays blank.
        if hint and str(line.get("topic") or "") != "hint":
            report.error(where, f"A hint row (Hint Kind {hint!r}) must have Topic 'hint', not {line.get('topic')!r}")
        if hint and line.get("text"):
            report.error(where, "A hint row must have a blank Text; its words come from the hint.* Text rows")
        parsed = {}
        for column in ("on_date", "date_from", "date_to"):
            if line.get(column):
                if not _real_date(line[column]):
                    report.error(where, f"{column.replace('_', ' ').title()} {line[column]!r} is not a real YYYY.MM.DD date")
                else:
                    parsed[column] = _day_number(line[column])
        if "date_from" in parsed and "date_to" in parsed and parsed["date_from"] > parsed["date_to"]:
            report.error(where, "Date From is after Date To")
        for season in line.get("seasons") or []:
            if seasons and season not in seasons:
                report.error(where, f"Seasons names '{season}', which is not one of the Rules tab's seasons")
        if line.get("after_law"):
            parts = str(line["after_law"]).split()
            if len(parts) != 2 or parts[0] not in bills or parts[1] not in LAW_LINE_WORDS:
                report.error(where, f"After Law {line['after_law']!r} must be 'BIxx' and one of {', '.join(LAW_LINE_WORDS)}, with a real bill")
        if line.get("condition_type") and line["condition_type"] not in VENUE_CONDITIONS:
            report.error(where, f"Condition Type {line['condition_type']!r} must be one of {', '.join(VENUE_CONDITIONS)}")
        if line.get("condition_type") == "topic" and line.get("condition_target") not in topic_ids:
            report.error(where, f"names the topic {line.get('condition_target')!r}, which is not in the Topics tab")
        if line.get("condition_type") == "news" and line.get("condition_target") not in news_stories(data):
            report.error(where, f"names news story '{line.get('condition_target')}'; it must be visit_success, lobbyist_work or a Moment ID")
        if hint:
            if hint not in VENUE_HINT_KINDS:
                report.error(where, f"Hint Kind {hint!r} must be stage_suit or opponent_suit")
            target = str(line.get("hint_target") or "")
            if target:
                if hint == "stage_suit" and not (target in stages and stages[target].get("favored_suit")):
                    report.error(where, f"Hint Target '{target}' must be a stage with a Favored Suit")
                if hint == "opponent_suit" and target not in opponent_ids:
                    report.error(where, f"Hint Target '{target}' must be an opponent")
    strings = data.get("strings")
    for row in strings if isinstance(strings, list) else []:
        key = str(row.get("key") or "")
        text = str(row.get("english") or "")
        if key.startswith("hint.stage_suit.") and "{stage}" not in text:
            report.error(f"Text {key}", "a stage hint keeps its {stage} token")
        if key.startswith("hint.opponent_suit.") and "{name}" not in text:
            report.error(f"Text {key}", "an opponent hint keeps its {name} token")


def check_offices(data, report):
    """Two offices (2026-11-20): every Location cell is Capitol, District, Either or blank; Travel Trips is 0, 1
    or 2 and only on a level that has a real office; a protagonist's travel hours are Balance rows."""
    cities = {str(r.get("zone")) for r in data.get("regions", [])}
    for table, key in (("levels", "level_id"), ("events", "event_id"), ("bill_level_templates", "template_id"),
                       ("office_notices", "notice_id"), ("office_ticker", "ticker_id"), ("visitors", "visitor_id"),
                       ("hosted_events", "hosted_id")):
        for row in data.get(table, []):
            where = f"{table} {row.get(key)}"
            value = row.get("location")
            if value not in (None, "") and value not in OFFICES and value not in cities:
                report.error(where, f"Location is {value!r}; it must be Capitol, District, Either (or blank) or a Zone of the Regions tab")
    for row in data.get("levels", []):
        trips = row.get("travel_trips")
        if trips in (None, 0):
            continue
        if trips not in (1, 2):
            report.error(f"levels {row.get('level_id')}", f"Travel Trips is {trips}; it must be 0, 1 or 2")
        if row.get("location") in (None, "", "Either"):
            report.error(f"levels {row.get('level_id')}", "has Travel Trips but is not a Capitol or District level")
    for item in data.get("shop", []):
        mode = item.get("travel_mode")
        if mode not in (None, "", "ticket", "car", "plane", "region"):
            report.error(f"Shop {item.get('item_id')}", f"Travel Mode is {mode!r}; it must be ticket, car, plane or region")
    balance = data.get("balance", {})
    for protagonist in data.get("player", {}).get("protagonists", []):
        pid = str(protagonist.get("player_id", "")).lower()
        if f"travel_hours_train_{pid}" not in balance:
            report.error(f"Balance {protagonist.get('player_id')}", f"has no 'Travel Hours: Train {protagonist.get('player_id')}' row")
        if f"travel_hours_car_{pid}" not in balance and f"travel_hours_plane_{pid}" not in balance:
            report.error(f"Balance {protagonist.get('player_id')}", "has no 'Travel Hours: Car' or 'Travel Hours: Plane' row")
        if not protagonist.get("district_office"):
            report.warn(f"Player {protagonist.get('player_id')}", "has no District Office name yet")


def check_commitments(data, report):
    """A commitment's item must be a Shop item, and every event and visitor
    question keeps at least one choice that costs nothing, so the player is
    never stuck with nothing they can choose."""
    shop_ids = {str(r.get("item_id")) for r in data.get("shop", [])}
    by_event = {}
    for row in data.get("event_choices", []):
        by_event.setdefault(row.get("event_id"), []).append(row.get("commitment") or [])
        # Funds Cost and a Funds commitment are both charged, so having both
        # bills the player twice (EV14 C did, mechanics audit 2026-10-31).
        if row.get("funds_cost") and any(e.get("kind") == "funds" for e in row.get("commitment") or []):
            report.error(f"Event Choices {row.get('event_id')} {row.get('choice')}",
                         "has both a Funds Cost and a Funds commitment; the player would pay twice, keep one")
        for entry in row.get("commitment") or []:
            if entry.get("kind") in ("item", "promise_item") and entry.get("item_id") not in shop_ids:
                report.error(f"Event Choices {row.get('event_id')} {row.get('choice')} Commitment",
                             f"{entry.get('item_id')} is not a Shop item")
    booster_ids = {str(b.get("booster_id")) for b in data.get("boosters", [])}
    for row in data.get("event_choices", []):
        where = f"Event Choices {row.get('event_id')} {row.get('choice')}"
        has_promise = any(str(e.get("kind", "")).startswith("promise") for e in row.get("commitment") or [])
        for column in ("promise_kept", "promise_broken", "promise_kept_text"):
            if row.get(column) and not has_promise:
                report.error(where, f"{column} is filled in but the Commitment has no Promise")
        for entry in (row.get("promise_kept") or []) + (row.get("promise_broken") or []):
            if str(entry["target"]).startswith("BO") and entry["target"] not in booster_ids:
                report.error(where, f"promise effect names {entry['target']}, which is not in the Boosters tab")
    # 2026-12-24: a promised vote names its bill: the cell's own "on BIxx", else the one Bill ID of the visitor question it stands on.
    bill_ids = set(data.get("floor_votes") or {})
    def vote_promise_check(where, commitment, row_bills):
        for entry in commitment or []:
            if entry.get("kind") != "promise_vote":
                continue
            if not entry.get("bill_id") and len(row_bills) == 1:
                entry["bill_id"] = row_bills[0]
            if entry.get("bill_id") not in bill_ids:
                report.error(where, "promises a vote but names no bill: write 'Promise Vote Aye on BIxx', or give the row exactly one Bill ID")
            if entry.get("for") and entry["for"] not in booster_ids:
                report.error(where, f"promises a vote to {entry['for']}, which is not in the Boosters tab")
    for row in data.get("event_choices", []):
        vote_promise_check(f"Event Choices {row.get('event_id')} {row.get('choice')}", row.get("commitment"), [])
    for row in data.get("event_options", []):
        vote_promise_check(f"Event Options {row.get('option_id')}", row.get("commitment"), [])
    for row in data.get("visitor_questions", []):
        for c in "abcd":
            vote_promise_check(f"Visitor Questions {row.get('question_id')} {c.upper()}", row.get("commitment_" + c), row.get("bill_ids") or [])
    # 2026-10-31 (Cameron): every promise says what keeping it looks like. A promised vote is kept on the Floor Vote screen, which says so itself.
    def promise_text_check(where, commitment, text):
        promised = any(str(e.get("kind", "")).startswith("promise") and e.get("kind") != "promise_vote" for e in commitment or [])
        if promised and not text:
            report.warn(where, "makes a promise but has no Promise Kept Text")
        if text and not promised:
            report.error(where, "has Promise Kept Text but makes no promise")
    for row in data.get("event_choices", []):
        promise_text_check(f"Event Choices {row.get('event_id')} {row.get('choice')}", row.get("commitment"), row.get("promise_kept_text"))
    for row in data.get("visitor_questions", []):
        for c in "abcd":
            promise_text_check(f"Visitor Questions {row.get('question_id')} {c.upper()}",
                               row.get("commitment_" + c), row.get("promise_kept_text_" + c))
    for row in data.get("event_options", []):
        promise_text_check(f"Event Options {row.get('option_id')}", row.get("commitment"), row.get("promise_kept_text"))
    for row in data.get("event_options", []):
        for entry in row.get("commitment") or []:
            if entry.get("kind") in ("item", "promise_item") and entry.get("item_id") not in shop_ids:
                report.error(f"Event Options {row.get('option_id')} Commitment",
                             f"{entry.get('item_id')} is not a Shop item")
    for event_id, lists in by_event.items():
        # A follow-up is a later visit, not a price (2026-12-25).
        if lists and all(any(entry.get("kind") != "followup" for entry in one) for one in lists):
            report.error(f"Event Choices {event_id}", "every choice has a Commitment; keep one that costs nothing")
    for row in data.get("visitor_questions", []):
        lists = [row.get("commitment_" + c) or [] for c in "abcd"]
        for entry in [e for lst in lists for e in lst]:
            if entry.get("kind") in ("item", "promise_item") and entry.get("item_id") not in shop_ids:
                report.error(f"Visitor Questions {row.get('question_id')} Commitment",
                             f"{entry.get('item_id')} is not a Shop item")
        if all(lists):
            report.error(f"Visitor Questions {row.get('question_id')}", "every choice has a Commitment; keep one that costs nothing")


# "The state" for the government is not the game's wording (Cameron, 2026-12-24): "the national government" or "the government of Yezo".
THE_STATE = re.compile(r"\bthe state\b|\bstate[- ](?:paid|run|owned|written|funded|money|control|insurance)\b", re.IGNORECASE)
THE_STATE_ALLOWED = re.compile(r"symbol of the state", re.IGNORECASE)


def check_the_state(data, report):
    """Warns on every line that calls the government "the state"."""
    def walk(value, where):
        if isinstance(value, dict):
            name = next((str(v) for k, v in value.items() if k.endswith("_id") and v), where[1])
            for key, inner in value.items():
                walk(inner, (where[0], name))
        elif isinstance(value, list):
            for inner in value:
                walk(inner, where)
        elif isinstance(value, str) and "tate" in value and THE_STATE.search(THE_STATE_ALLOWED.sub("", value)):
            report.warn(where[0], f"{where[1]} says \"the state\"; write \"the national government\" or \"the government of Yezo\": {value[:90]}")
    for group, rows in data.items():
        walk(rows, (group, ""))


def check_followups(data, report):
    """A Followup commitment names a real event whose Trigger is Followup, and a
    Followup event is only ever reached that way."""
    events = {str(e.get("event_id")): e for e in data.get("events", [])}
    named = set()
    rows = [(f"Event Choices {r.get('event_id')} {r.get('choice')}", r.get("commitment") or [])
            for r in data.get("event_choices", [])]
    rows += [(f"Visitor Questions {q.get('question_id')}", q.get("commitment_" + c) or [])
             for q in data.get("visitor_questions", []) for c in "abcd"]
    for where, lst in rows:
        for entry in lst:
            if entry.get("kind") != "followup":
                continue
            event = events.get(entry.get("event_id"))
            named.add(entry.get("event_id"))
            if event is None:
                report.error(where, f"Followup names {entry.get('event_id')}, which is not an event")
            elif str(event.get("trigger")) != "Followup":
                report.error(where, f"Followup names {entry.get('event_id')}, whose Trigger is not Followup")
    scene_events = {str(s.get("event_id")) for s in data.get("decision_scenes", [])}
    for trigger in PROMISE_TRIGGERS:
        if data.get("events") and not any(e.get("trigger") == trigger for e in events.values()):
            report.warn("Events", f"no event has Trigger '{trigger}', so that broken promise has no scene")
    for event_id, event in events.items():
        if str(event.get("trigger")) == "Followup" and event_id not in named and event_id not in scene_events:
            report.warn("Events", f"{event_id} is a Followup event that no choice schedules")


def check_event_levels(data, report):
    """An Event Choices row's Starts Level must be a real level marked Event Only."""
    levels = {str(l.get("level_id")): l for l in data.get("levels", [])}
    for row in data.get("event_choices", []):
        target = str(row.get("starts_level") or "").strip()
        if not target:
            continue
        where = f"Event Choices {row.get('event_id')} {row.get('choice')} Starts Level"
        level = levels.get(target)
        if level is None:
            report.error(where, f"{target} is not a level")
            continue
        if str(level.get("event_only") or "").strip().lower() != "yes":
            report.error(where, f"{target} is not marked Event Only, so it would also show in the level list")
        slots = [level.get(f"stage_{i}") for i in range(1, 11)]
        if sum(1 for s in slots if s not in (None, "", "N/A")) > 1:
            report.warn(where, f"{target} has more than one stage; event levels are meant to be one stage")


def check_inventory_tabs(data, report):
    """A Shop row's Inventory cell is Personal, Office or blank."""
    for row in data.get("shop", []):
        value = str(row.get("inventory") or "").strip()
        if value and value not in ("Personal", "Office"):
            report.error(f"Shop {row.get('item_id')} Inventory (Personal/Office)",
                         f"'{value}' is not Personal or Office (blank = Personal)")


def check_visitor_question_bills(data, report):
    """A Visitor Questions Bill ID must be a bill in Floor Vote Bills or a topic (the question is then asked only in that level)."""
    bills = set((data.get("floor_votes") or {}).keys()) | {t.get("topic_id") for t in data.get("topics", [])}
    for row in data.get("visitor_questions", []):
        for bid in row.get("bill_ids") or []:
            if bills and bid not in bills:
                report.error(f"visitor_questions {row.get('question_id')} Bill ID", f"{bid!r} is not in Floor Vote Bills")


def check_seasons(data, report):
    """Every name in a Levels or Events Seasons cell must be one of rules.json's seasons."""
    try:
        rules = json.loads((DATA_DIR / "rules.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return
    names = set((rules.get("seasons", {}).get("value") or {}).keys())
    for table, key in (("levels", "level_id"), ("events", "event_id"), ("visitor_questions", "question_id")):
        for row in data.get(table, []):
            for season in row.get("seasons") or []:
                if season not in names:
                    report.error(f"{table} {row.get(key)} Seasons",
                                 f"{season!r} is not a season in rules.json ({', '.join(sorted(names))})")


def fold_player(data, report):
    """The Player tab (2026-09-26 pull) becomes {"protagonists": [...]},
    with the four meta columns folded into one starting_meta dict per row —
    the shape DataDB._load_protagonists() has always expected, back when
    data/player.json was written by hand. No default_protagonist: the first
    row is the default, the same fallback _load_protagonists() already uses
    when one is missing or names an unknown player_id.
    """
    rows = data.pop("player_raw", [])
    protagonists = []
    for row in rows:
        protagonists.append({
            "player_id": row["player_id"],
            "name_en": row["name_en"],
            "party": row["party"],
            "blurb": row["blurb"],
            "starting_meta": {
                "Constituency support": row["starting_jiban"],
                "Reputation": row["starting_kanban"],
                "Funds": row["starting_yen"],
                "Party support": row["starting_party_support"],
            },
            "starting_xp": row["starting_xp"],
            "gender": row["gender"],
            "committee": row["committee"],
            "positioning": row["positioning"],
            "element_1": row["element_1"],
            "element_2": row["element_2"],
            "region": row["region"],
            "district_name": row["district_name"],
            "district_type": row["district_type"],
            "district_office": row.get("district_office") or "",
            "starting_items": _starting_items(row.get("starting_items"), row["player_id"], data, report),
        })
    if not protagonists:
        report.error("Player", "no protagonists found")
    data["player"] = {"protagonists": protagonists}


AMENDED_KEYS = ("amended_yes", "amended_no", "amended_abstain", "amended_disposition", "amended_cue_text")
BILL_DISPOSITIONS = ("Supportive", "Neutral", "Opposed")


def check_amendments(by_bill, seats, data, report):
    """A bill's amendment (2026-12-23) is offered only when it is whole: its sentence, its room, and an amended position for every
    party that has a position on the bill, each adding up to that party's seats. Anything half-written is an error, so the game never
    offers an amendment it cannot vote on."""
    stages = {str(s.get("stage_id")): s for s in data.get("stages", []) if isinstance(s, dict)}
    rooms = {}
    for bill_id, bill in by_bill.items():
        text, room = (str(bill.get(k) or "").strip() for k in ("amendment_text", "amendment_stage"))
        filled = [p for p in bill["positions"] if any(p.get(k) is not None for k in AMENDED_KEYS)]
        if not text and not room and not filled:
            continue
        if not text or not room:
            report.error("Floor Vote Bills", f"{bill_id} has an amendment but its "
                         f"{'Amendment Text' if not text else 'Amendment Stage'} is blank")
        if room:
            stage = stages.get(room)
            if stage is None:
                report.error("Floor Vote Bills", f"{bill_id} Amendment Stage '{room}' is not a stage")
            elif stage.get("mode") != "Combat":
                report.error("Floor Vote Bills", f"{bill_id} Amendment Stage '{room}' must be a Combat room")
            if room in rooms:
                report.error("Floor Vote Bills", f"{bill_id} and {rooms[room]} share the Amendment Stage '{room}'")
            rooms[room] = bill_id
        for position in bill["positions"]:
            party_id = str(position.get("party_id"))
            blank = [k for k in AMENDED_KEYS if position.get(k) is None or str(position.get(k)).strip() == ""]
            if blank:
                report.error("Floor Vote Party Positions",
                             f"{bill_id} {party_id}: the bill has an amendment but {', '.join(blank)} is blank")
                continue
            split = sum(int(position[k]) for k in AMENDED_KEYS[:3])
            if seats.get(party_id) is not None and split != int(seats[party_id]):
                report.error("Floor Vote Party Positions", f"{bill_id} {party_id}: Amended Yes+No+Abstain is {split} "
                             f"but the party holds {int(seats[party_id])} seats")
            if position["amended_disposition"] not in BILL_DISPOSITIONS:
                report.error("Floor Vote Party Positions", f"{bill_id} {party_id}: Amended Disposition "
                             f"'{position['amended_disposition']}' must be one of: {', '.join(BILL_DISPOSITIONS)}")


def fold_floor_votes(data, report):
    """Folds Floor Vote Bills + Floor Vote Party Positions into
    data/floor_votes.json, keyed by bill_id (BIxx) — {"BI01": {bill
    fields..., "positions": [{party fields...}, ...]}}. Same bill-plus-rows
    shape fold_questions() gives each question its "asked_by".

    No level_id here: a level names its own bill directly in its stage
    sequence (a "BIxx" value where another slot would hold an "STxx"), so
    the level -> bill link is read off levels.json by BattleSetup, not off
    this file — see this file's own SHEETS entry comment and validate()'s
    "floor vote slots" section below.
    """
    bills = data.pop("floor_vote_bills_raw", [])
    positions = data.pop("floor_vote_positions_raw", [])

    by_bill = {}
    for bill in bills:
        bill_id = bill["bill_id"]
        if bill_id in by_bill:
            report.error("Floor Vote Bills", f"bill_id '{bill_id}' appears more than once")
        entry = dict(bill)
        entry["positions"] = []
        by_bill[bill_id] = entry

    for position in positions:
        bill_id = position.get("bill_id")
        if bill_id not in by_bill:
            report.error(
                "Floor Vote Party Positions",
                f"names bill '{bill_id}', which has no row in Floor Vote Bills",
            )
            continue
        # Most bills have no amendment: their blank amended cells are left out of the file rather than written as nulls.
        for key in AMENDED_KEYS:
            if position.get(key) is None:
                position.pop(key, None)
        by_bill[bill_id]["positions"].append(position)

    # A bill's seat splits must add up to each party's real seat count (and so
    # to the 101-seat chamber, CLAUDE.md section 4). A warning, not an error:
    # the vote still runs, it just runs in a chamber of the wrong size.
    seats = {str(p.get("party_id")): p.get("seats") for p in data.get("parties", [])
             if isinstance(p, dict)}
    for bill_id, bill in by_bill.items():
        for position in bill["positions"]:
            party_id = str(position.get("party_id"))
            split = sum(int(position.get(k) or 0)
                        for k in ("votes_yes", "votes_no", "votes_abstain"))
            if seats.get(party_id) is not None and split != int(seats[party_id]):
                report.warn(
                    "Floor Vote Party Positions",
                    f"{bill_id} {party_id}: Yes+No+Abstain is {split} but the party "
                    f"holds {int(seats[party_id])} seats")

    check_amendments(by_bill, seats, data, report)

    # Proponent Party and Stakeholders Override (2026-10-18).
    party_ids = {str(p.get("party_id")) for p in data.get("parties", []) if isinstance(p, dict)}
    booster_ids = {str(b.get("booster_id")) for b in data.get("boosters", []) if isinstance(b, dict)}
    for bill_id, bill in by_bill.items():
        proponent = bill.get("proponent_party")
        if proponent and proponent not in party_ids:
            report.error("Floor Vote Bills", f"{bill_id} Proponent Party '{proponent}' is not a party_id")
        override = bill.get("stakeholders_override")
        if override:
            for part in str(override).split(";"):
                part = part.strip()
                if not part:
                    continue
                if part[-1] not in "+-" or part[:-1] not in booster_ids:
                    report.error("Floor Vote Bills", f"{bill_id} Stakeholders Override entry "
                                 f"'{part}' must be a booster_id followed by + or -")

    data["floor_votes"] = by_bill


# Which stage type each question tab belongs to. The tabs are named for the
# room; each pool is named for its kind of room. One place holds the join.
QUESTION_TABS = {
    "q_press": "press_conference",
    "q_town_hall": "town_hall",
    "q_lobbyist": "lobbyist_meeting",
    "q_study_session": "policy_study",
    "q_media_ambush": "media_ambush",
    # Not a room's pool: each question names its own stage(s) in stage_ids.
    "q_stage": "stage",
}

SUIT_COLUMNS = ["earnest", "emotional", "appeal", "data_driven",
                "divisive", "duplicitous"]


def fold_questions(data, report):
    """Five question tabs become one questions.json, keyed by stage type.

    A stage draws its questions from the pool for its type rather than
    naming them itself, so a new question is one row in the workbook.
    Each question grades all six suits S (strong), M (medium) or W (weak).
    """
    suit_names = {row["element"].lower().replace(" ", "_"): row["element"]
                  for row in data.get("suits", []) if row.get("element")}

    by_theme = {row["theme"]: (row.get("pleases_boosters") or [])
                for row in data.get("question_themes", [])}
    opposed_by_theme = {row["theme"]: (row.get("displeases_boosters") or [])
                        for row in data.get("question_themes", [])}
    booster_ids = {row["booster_id"] for row in data.get("boosters", [])}
    for theme, boosters in sorted(opposed_by_theme.items()):
        for booster in boosters:
            if booster not in booster_ids:
                report.error("Question Themes",
                             f"'{theme}' annoys organisation '{booster}', "
                             f"which is not in the Boosters tab")
    for theme, boosters in sorted(by_theme.items()):
        for booster in boosters:
            if booster not in booster_ids:
                report.error("Question Themes",
                             f"'{theme}' names organisation '{booster}', "
                             f"which is not in the Boosters tab")

    # Party Standing rows (2026-10-10): both IDs must exist, and a pair listed
    # twice would be counted twice, so say so.
    party_ids_ps = {r["party_id"] for r in data.get("parties", []) if r.get("party_id")}
    seen_pairs = set()
    for row in data.get("party_stakeholders", []):
        pid, bid = row.get("party_id"), row.get("booster_id")
        if pid != "OWN" and pid not in party_ids_ps:
            report.error("Party Standing", f"'{pid}' is neither a party_id nor OWN (for {bid})")
        if bid not in booster_ids:
            report.error("Party Standing", f"'{bid}' (for {pid}) is not in the Boosters tab")
        if row.get("weight") is None:
            report.warn("Party Standing", f"{pid}/{bid} has no weight, so it counts as 0")
        if (pid, bid) in seen_pairs:
            report.warn("Party Standing", f"{pid}/{bid} is listed twice; both weights add up")
        seen_pairs.add((pid, bid))

    sanban_names = {row.get("name_en") for row in data.get("sanban", [])}
    for row in data.get("standing_links", []):
        lid = row.get("link_id")
        if row.get("source") not in booster_ids and row.get("source") not in sanban_names:
            report.error("Standing Links", f"{lid}: source '{row.get('source')}' is neither a booster ID nor a Sanban variable")
        if row.get("target") not in booster_ids:
            report.error("Standing Links", f"{lid}: target '{row.get('target')}' is not in the Boosters tab")
        if row.get("source") == row.get("target"):
            report.error("Standing Links", f"{lid}: an organization cannot link to itself")
        if row.get("weight") is None:
            report.warn("Standing Links", f"{lid} has no weight, so it counts as 0")

    # --- Patron Bills and Custom Bills (2026-10-19) ---------------------------
    # Schema only so far: nothing in the game reads these tabs yet, so these
    # checks are what keep the data coherent while it is being written.
    stage_ids_pb = {row["stage_id"] for row in data.get("stages", [])}
    components = {c["component_id"]: c for c in data.get("bill_components", [])}
    booster_rows = {b.get("booster_id"): b for b in data.get("boosters", [])}
    party_ids_pv = {r["party_id"] for r in data.get("parties", []) if r.get("party_id")}
    pv_rows = data.get("party_values", [])
    pv_dims = {r.get("dimension") for r in pv_rows}
    for r in pv_rows:
        if r.get("party_id") not in party_ids_pv:
            report.error("Party Values", f"'{r.get('party_id')}' is not a party_id (dimension {r.get('dimension')})")
        if None not in (r.get("value"), r.get("priority"), r.get("salience")) \
                and r["value"] * r["priority"] != r["salience"]:
            report.warn("Party Values", f"{r.get('party_id')} / {r.get('dimension')}: salience "
                        f"{r['salience']} is not value x priority ({r['value'] * r['priority']})")
    if pv_rows:
        per_party = {}
        for r in pv_rows:
            per_party.setdefault(r.get("party_id"), set()).add(r.get("dimension"))
        for pid_, dims in per_party.items():
            if dims != pv_dims:
                report.warn("Party Values", f"{pid_} is missing dimensions: {', '.join(sorted(pv_dims - dims))}")

    def _non_party_org(oid):
        b = booster_rows.get(oid)
        return b is not None and str(b.get("tier") or "").strip() != "Party"

    seen_slots = set()
    # Slots (2026-10-19): X, Y and V are the Favor pool (a Favor uses two, the
    # third is the Amend spare); Z and W are the Flagship's own two; A-D are
    # offers other organizations' Flagships may use as their ally component.
    COMPONENT_SLOTS = ("X", "Y", "V", "Z", "W", "A", "B", "C", "D")
    FAVOR_SLOTS = ("X", "Y", "V")
    OWN_FLAGSHIP_SLOTS = ("Z", "W")
    OFFER_SLOTS = ("A", "B", "C", "D")
    for cid, c in components.items():
        owner = c.get("owner")
        if owner not in booster_rows:
            report.error("Bill Components", f"{cid}: owner '{owner}' is not in the Boosters tab")
        elif not _non_party_org(owner):
            report.error("Bill Components", f"{cid}: {owner} is a Party Body; party bodies have no bills (Cameron, 2026-10-19)")
        if c.get("slot") not in COMPONENT_SLOTS:
            report.error("Bill Components", f"{cid}: Slot '{c.get('slot')}' must be one of {', '.join(COMPONENT_SLOTS)}")
        if (owner, c.get("slot")) in seen_slots:
            report.error("Bill Components", f"{cid}: {owner} already has a component in slot {c.get('slot')}")
        seen_slots.add((owner, c.get("slot")))
        if not c.get("phrase"):
            report.error("Bill Components", f"{cid} has no Phrase (it fills 'A bill to ...')")
        if c.get("hearing_stage") not in stage_ids_pb:
            report.error("Bill Components", f"{cid}: Hearing Committee '{c.get('hearing_stage')}' is not in the Stages tab")
        tags = [t.strip() for t in str(c.get("value_tags") or "").split(";") if t.strip()]
        if not tags:
            report.warn("Bill Components", f"{cid} has no Value Tags, so every party will read it as Neutral")
        for t in tags:
            dim, _, num = t.rpartition(" ")
            try:
                weight = float(num)
            except ValueError:
                report.error("Bill Components", f"{cid}: Value Tag '{t}' must read 'Dimension 0.8'")
                continue
            if pv_dims and dim not in pv_dims:
                report.error("Bill Components", f"{cid}: Value Tag dimension '{dim}' is not in Party Values")
            if abs(weight) > 1:
                report.warn("Bill Components", f"{cid}: Value Tag '{t}' is outside -1 to 1")
        for col, positive in (("gains", True), ("loses", False)):
            for entry in c.get(col) or []:
                if entry.get("target") not in booster_rows:
                    report.error("Bill Components", f"{cid}: {col} names '{entry.get('target')}', which is not in the Boosters tab")
                elif (entry.get("delta") or 0) * (1 if positive else -1) <= 0:
                    report.warn("Bill Components", f"{cid}: {col} entry {entry.get('target')} {entry.get('delta')} has the wrong sign")
        for col in ("excludes", "amend_options"):
            for other in c.get(col) or []:
                if other not in components:
                    report.error("Bill Components", f"{cid}: {col} names '{other}', which is not a component")
                elif other == cid:
                    report.error("Bill Components", f"{cid}: {col} names itself")
    # An event's Image cell may list several background IDs (semicolons). A
    # picture that is not drawn is only a warning: an OUT_ scene shows the
    # fallback, anything else shows a labelled placeholder.
    bg_dir = REPO_ROOT / "assets" / "backgrounds"
    for ev in data.get("events", []):
        for pic in [p_.strip() for p_ in str(ev.get("image") or "").replace("|", ";").split(";") if p_.strip()]:
            if not (bg_dir / f"{pic}.png").exists() and not pic.startswith("OUT_"):
                report.warn("Events", f"{ev.get('event_id')}: Image '{pic}' has no file in assets/backgrounds")
    template_rows = {t["template_id"]: t for t in data.get("bill_level_templates", [])}
    template_tokens = {"PATRON_MEETING", "PATRON_VISIT", "HEARING", "PUBLIC", "CAUCUS", "FLOOR_DEBATE", "VOTE", "MP_VISIT", "LOBBYIST_TRADE"}
    for tid, t in template_rows.items():
        if t.get("kind") not in ("Favor", "Flagship"):
            report.error("Bill Level Templates", f"{tid}: Kind '{t.get('kind')}' must be Favor or Flagship")
        slots = [t.get(f"stage_{i}") for i in range(1, 9) if t.get(f"stage_{i}")]
        for party in t.get("visit_parties") or []:
            if party not in {p_.get("party_id") for p_ in data.get("parties", [])}:
                report.error("Bill Level Templates", f"{tid}: Visit Parties names '{party}', which is not a party_id")
        if "MP_VISIT" in slots and not t.get("visit_parties"):
            report.warn("Bill Level Templates", f"{tid} has MP_VISIT but no Visit Parties, so no visit will ever be offered")
        for tok in slots:
            if tok not in template_tokens:
                report.error("Bill Level Templates", f"{tid}: '{tok}' is not one of {', '.join(sorted(template_tokens))}")
        if slots and slots[-1] != "VOTE":
            report.error("Bill Level Templates", f"{tid}: the last stage must be VOTE")
        stage_ids = {st.get("stage_id") for st in data.get("stages", [])} if isinstance(data.get("stages"), list) else set()
        for col in ("public_room_constituency", "public_room_national"):
            if "PUBLIC" in slots and not t.get(col):
                report.warn("Bill Level Templates", f"{tid} has PUBLIC but no {col.replace('_', ' ')}, so a patron of that tier gets no level")
            elif t.get(col) and stage_ids and t.get(col) not in stage_ids:
                report.error("Bill Level Templates", f"{tid}: {col.replace('_', ' ')} names '{t.get(col)}', which is not a stage")
    visit_styles = {s.get("element") or s.get("suit") for s in data.get("suits", [])} if isinstance(data.get("suits"), list) else set()
    for ans in data.get("visit_answers", []):
        if visit_styles and ans.get("style") not in visit_styles:
            report.error("Visit Answers", f"{ans.get('answer_id')}: Style '{ans.get('style')}' is not a rhetorical style")
    for style_name in visit_styles:
        if data.get("visit_answers") and sum(1 for a_ in data["visit_answers"] if a_.get("style") == style_name) < 2:
            report.warn("Visit Answers", f"{style_name} has fewer than two answers, so a visit can repeat a line")
    # Every question names a Reply Kind, and every kind a question uses has at least two
    # answers in every style, so a visit never falls back to a line that ignores the question.
    used_kinds = set()
    for tab_name, key in (("Visit Questions", "visit_questions"), ("Trade Questions", "trade_questions")):
        for q in data.get(key, []):
            kind_ = q.get("reply_kind")
            if not kind_:
                report.warn(tab_name, f"{q.get('question_id')} has no Reply Kind, so it can only be answered with the generic lines")
            else:
                used_kinds.add(kind_)
    for kind_ in sorted(used_kinds):
        for style_name in sorted(visit_styles):
            have = sum(1 for a_ in data.get("visit_answers", []) if a_.get("reply_kind") == kind_ and a_.get("style") == style_name)
            if have < 2:
                report.error("Visit Answers", f"Reply Kind '{kind_}' has {have} {style_name} answer(s); a question of that kind needs at least two")
    for r in data.get("lobbyist_lines", []):
        lid = r.get("line_id")
        if r.get("organization") not in {b["booster_id"] for b in data.get("boosters", [])}:
            report.error("Lobbyist Lines", f"{lid}: Organization ID '{r.get('organization')}' is not in the Boosters tab")
        if r.get("kind") not in ("Protect", "Deal"):
            report.error("Lobbyist Lines", f"{lid}: Kind '{r.get('kind')}' must be Protect or Deal")
        if len(str(r.get("line_en") or "").split()) > 20:
            report.error("Lobbyist Lines", f"{lid}: the line is longer than 20 words")
    patron_pairs = set()
    for r in data.get("patron_bills", []):
        pid_ = r["patron_bill_id"]; org = r.get("organization"); kind = r.get("kind")
        if not _non_party_org(org):
            report.error("Patron Bills", f"{pid_}: organization '{org}' is missing or a Party Body")
        if kind not in ("Favor", "Flagship"):
            report.error("Patron Bills", f"{pid_}: Kind '{kind}' must be Favor or Flagship")
        if (org, kind) in patron_pairs:
            report.error("Patron Bills", f"{pid_}: {org} already has a {kind} bill")
        patron_pairs.add((org, kind))
        comp_list = r.get("components") or []
        want = 2 if kind == "Favor" else 3
        if len(comp_list) != want:
            report.error("Patron Bills", f"{pid_}: a {kind} bill has {want} components, not {len(comp_list)}")
        for cid in comp_list:
            if cid not in components:
                report.error("Patron Bills", f"{pid_}: component '{cid}' does not exist")
        owners = [components[c].get("owner") for c in comp_list if c in components]
        slots_used = [components[c].get("slot") for c in comp_list if c in components]
        if kind == "Favor" and any(o != org for o in owners):
            report.error("Patron Bills", f"{pid_}: a Favor bill uses only {org}'s own components")
        if kind == "Favor" and any(s not in FAVOR_SLOTS for s in slots_used):
            report.error("Patron Bills", f"{pid_}: a Favor bill uses slots {', '.join(FAVOR_SLOTS)} only")
        if kind == "Flagship" and len(slots_used) == 3 and (
                any(s not in OWN_FLAGSHIP_SLOTS for s in slots_used[:2]) or slots_used[2] not in OFFER_SLOTS):
            report.error("Patron Bills", f"{pid_}: a Flagship uses {org}'s Z and W, then one of the ally's offers (A-D)")
        if kind == "Flagship":
            ally = r.get("ally")
            if not _non_party_org(ally) or ally == org:
                report.error("Patron Bills", f"{pid_}: Ally '{ally}' must be a different non-party organization")
            if len(owners) == 3 and not (owners[0] == org and owners[1] == org and owners[2] == ally):
                report.error("Patron Bills", f"{pid_}: a Flagship uses two of {org}'s components, then one of {ally}'s")
        for cid in comp_list:
            for other in (components.get(cid, {}).get("excludes") or []):
                if other in comp_list:
                    report.error("Patron Bills", f"{pid_}: {cid} excludes {other}, but both are in the bill")
        t = template_rows.get(r.get("template_id"))
        if t is None:
            report.error("Patron Bills", f"{pid_}: Template ID '{r.get('template_id')}' is not in Bill Level Templates")
        elif t.get("kind") != kind:
            report.error("Patron Bills", f"{pid_}: template {t['template_id']} is for {t.get('kind')} bills, not {kind}")
        for col, label in (("request_line", "Request Line"), ("accept_line", "Accept Line"), ("decline_line", "Decline Line"),
                           ("pass_line", "Pass Line"), ("fail_line", "Fail Line")):
            if not r.get(col):
                report.warn("Patron Bills", f"{pid_} has no {label}")
    # Option A coverage (2026-10-19): enough alternatives that every patron
    # bill can arise whatever order requests are accepted in, and can be
    # amended. A Favor pool needs three (two used, one Amend spare); a
    # Flagship needs its own two; an ally needs one offer per Flagship that
    # names it plus one spare, so a repeat can always be swapped out.
    if data.get("patron_bills"):
        by_owner_slots = {}
        for cid, c in components.items():
            by_owner_slots.setdefault(c.get("owner"), []).append(c.get("slot"))
        patrons = {r.get("organization") for r in data["patron_bills"]}
        for org in sorted(patrons):
            slots_here = by_owner_slots.get(org, [])
            if sum(1 for s in slots_here if s in FAVOR_SLOTS) < 3:
                report.error("Patron Bills", f"{org} needs three Favor-pool components (X, Y, V): two for the Favor, one spare for Amend")
            if sum(1 for s in slots_here if s in OWN_FLAGSHIP_SLOTS) < 2:
                report.error("Patron Bills", f"{org} needs its two Flagship components (Z, W)")
        demand = {}
        for r in data["patron_bills"]:
            if r.get("kind") == "Flagship" and r.get("ally"):
                demand[r["ally"]] = demand.get(r["ally"], 0) + 1
        for ally, n in sorted(demand.items()):
            have = sum(1 for s in by_owner_slots.get(ally, []) if s in OFFER_SLOTS)
            if have < n + 1:
                report.error("Patron Bills", f"{ally} is the ally of {n} Flagship bill(s) and needs {n + 1} offer components (A-D), has {have}")
    if data.get("patron_bills"):
        covered = {o for o, _ in patron_pairs}
        missing = [b for b, row in booster_rows.items() if _non_party_org(b) and b not in covered]
        if missing:
            report.note(f"Patron Bills: {len(missing)} of {sum(1 for b in booster_rows if _non_party_org(b))} "
                        "non-party organizations have no patron bills yet")
    # Content tagged with a component must name a real one.
    for table in ("player_cues", "opponent_cues", "transition_dialogue", "q_stage"):
        for row in data.get(table, []):
            for cid in row.get("component_ids") or []:
                if cid not in components:
                    report.error(table, f"{row.get('cue_id') or row.get('transition_dialogue_id') or row.get('q_id')} "
                                 f"names component '{cid}', which is not in Bill Components")

    # Who asks (2026-09-26, Cameron: "the databook is the governing data" —
    # call an opponent up by their own Stage ID, never a hand-maintained
    # placeholder roster or a text description). Every opponent whose own
    # Stage list names the room's STxx is eligible to ask there, the exact
    # same dynamic pool BattleSetup._opponents_for() draws FIGHTERS from —
    # a press conference draws its questioners from ordinary committee MPs
    # this way (most have ST04 alongside their real committee), a Town Hall
    # from constituents (ST05), Media Ambush from journalists (ST19), a
    # Lobbyist Meeting from lobbyists (ST20). No Role check: the Stage ID is
    # what governs eligibility everywhere else in this project, so it is
    # what governs it here too.
    stage_id_by_pool = {}
    for stage in data.get("stages", []):
        pool_name = stage.get("question_pool")
        if pool_name:
            # The FIRST room with the pool is its family's own (ST04, ST05,
            # ...); a later copy with a narrower cast (2026-10-31: Campus Q&A
            # seats only students) must not decide who asks the whole pool.
            stage_id_by_pool.setdefault(pool_name, stage["stage_id"])
    # ST05 Town Hall has no "question_pool" column of its own in the
    # workbook (BattleSetup.QUESTION_POOL_BY_STAGE's own fallback covers the
    # same gap on the GDScript side) — the one stage_type this can't read
    # off data["stages"] today.
    stage_id_by_pool.setdefault("town_hall", "ST05")

    reporters_by_pool = {}
    for stage_type, stage_id in stage_id_by_pool.items():
        askers = sorted(
            row["opp_id"] for row in data.get("opponents", [])
            if stage_id in (row.get("stages") or [])
        )
        reporters_by_pool[stage_type] = askers

    stage_ids_known = {row["stage_id"] for row in data.get("stages", [])}

    def askers_for_stage(stage_id):
        return sorted(row["opp_id"] for row in data.get("opponents", [])
                      if stage_id in (row.get("stages") or []))

    party_name_by_id = {str(p.get("party_id")): str(p.get("name", ""))
                        for p in data.get("parties", []) if isinstance(p, dict)}
    party_by_opp = {row["opp_id"]: str(row.get("party") or "")
                    for row in data.get("opponents", [])}
    booster_ids_known = {b.get("booster_id") for b in data.get("boosters", [])}
    org_by_opp = {row["opp_id"]: str(row.get("affiliation") or "")
                  for row in data.get("opponents", [])}

    pools = {}
    for source, stage_type in QUESTION_TABS.items():
        reporters = reporters_by_pool.get(stage_type, [])
        rows = data.pop(source, [])
        pool = []
        for row in rows:
            grades = {}
            for column in SUIT_COLUMNS:
                grade = str(row.get(column) or "").strip().upper()
                if grade not in ("S", "M", "W"):
                    report.error(stage_type,
                                 f"question {row.get('q_id')} grades "
                                 f"{column} as '{grade}' — it must be S, M or W")
                    continue
                # Back under the suit's own name, so the engine can look a
                # card's suit up directly.
                grades[suit_names.get(column, column)] = grade
            if len(grades) == len(SUIT_COLUMNS):
                theme = row.get("theme", "")
                question = {
                    "id": row["q_id"],
                    "text": row.get("text", ""),
                    "theme": theme,
                    "grades": grades,
                }
                if by_theme.get(theme):
                    question["pleases_boosters"] = by_theme[theme]
                elif theme:
                    report.warn(stage_type,
                                f"question {row['q_id']} has the theme "
                                f"'{theme}', which no row in Question Themes "
                                f"maps to an organisation — a strong answer "
                                f"will please nobody")
                if opposed_by_theme.get(theme):
                    question["displeases_boosters"] = opposed_by_theme[theme]
                if stage_type == "stage":
                    # A stage question asks in its own stage(s), and is asked
                    # by someone who sits in the first of them.
                    stages_named = row.get("stage_ids") or []
                    bills_named = row.get("bill_ids") or []
                    components_named = row.get("component_ids") or []
                    if not stages_named and not bills_named and not components_named:
                        report.error("Stage Questions",
                                     f"question {row['q_id']} names no Stage ID, Bill ID or Component ID")
                    if row.get("reply_kind"):
                        question["reply_kind"] = str(row["reply_kind"]).strip()
                    if components_named:
                        question["component_ids"] = components_named
                    if bills_named:
                        question["bill_ids"] = bills_named
                        known_bills = {b.get("bill_id") for b in data.get("floor_vote_bills_raw", [])} \
                            | {t.get("topic_id") for t in data.get("topics", [])}
                        for bid in bills_named:
                            if bid not in known_bills:
                                report.error("Stage Questions", f"question {row['q_id']} names bill "
                                             f"'{bid}', which is not in Floor Vote Bills")
                    for sid in stages_named:
                        if sid not in stage_ids_known:
                            report.error("Stage Questions",
                                         f"question {row['q_id']} names stage "
                                         f"'{sid}', which is not in the Stages tab")
                    question["stage_ids"] = stages_named
                    askers = askers_for_stage(stages_named[0]) if stages_named else []
                else:
                    askers = reporters
                # Asked By Party (2026-10-12): only someone from one of these
                # parties may ask. OWN (the player's own party) can only be
                # settled in the game, so it leaves the choice to BattleSetup.
                parties = [p.strip() for p in (row.get("asked_by_parties") or []) if p.strip()]
                if parties:
                    question["asked_by_parties"] = parties
                    for party_id in parties:
                        if party_id != "OWN" and party_id not in party_name_by_id:
                            report.error(source, f"question {row['q_id']} Asked By Party names "
                                         f"'{party_id}', which is not a party_id (or OWN)")
                    named = {party_name_by_id.get(p) for p in parties if p != "OWN"}
                    matching = [a for a in askers if party_by_opp.get(a) in named]
                    if matching:
                        askers = matching
                    elif "OWN" not in parties:
                        report.error(source, f"question {row['q_id']} may only be asked by "
                                     f"{', '.join(parties)}, but nobody from that party sits "
                                     f"in the room it is asked in")
                        askers = []
                # Asked By Organization (2026-10-25): narrow to opponents who
                # belong to a named organization.
                orgs = [o.strip() for o in (row.get("asked_by_orgs") or []) if o.strip()]
                if orgs:
                    question["asked_by_orgs"] = orgs
                    for org_id in orgs:
                        if org_id not in booster_ids_known:
                            report.error(source, f"question {row['q_id']} Asked By Organization "
                                         f"names '{org_id}', which is not a booster_id")
                    belonging = [a for a in askers if org_by_opp.get(a) in orgs]
                    if belonging:
                        askers = belonging
                    else:
                        report.warn(source, f"question {row['q_id']} wants an asker from "
                                    f"{', '.join(orgs)}, but nobody from there sits in its room; "
                                    f"the usual rotation is used")
                if askers:
                    question["asked_by"] = askers[len(pool) % len(askers)]
                pool.append(question)
        pools[stage_type] = pool
        report.note(f"{stage_type}: {len(pool)} questions in the pool")

    data["questions"] = pools
    # Player Cues check their Theme column against these names, and that check
    # runs after this point; keep the names before the mapping is dropped
    # (2026-12-01: every real theme row was reported unknown without this).
    KNOWN_THEME_NAMES.update(row["theme"] for row in data.get("question_themes", []))
    # The mapping has been folded in; it is not a file of its own.
    data.pop("question_themes", None)


# What a city's look must say for itself (2026-12-25); anything else it leaves out is Living Office's.
CITY_TOKENS = {
    "colour": ["ground", "panel", "ink_on_dark", "paper", "ink_on_paper", "ink_quiet", "brief_ground", "brief_on_ground", "brief_on_ground_muted", "brief_card", "brief_ink",
               "brief_muted", "brief_tile", "brief_accent", "brief_on_accent", "brief_hot", "frame_up", "frame_down", "line_a", "fill_a", "line_b", "fill_b",
               "quiet_fill", "quiet_edge", "label", "label_b", "title", "sign", "button", "button_ink", "button_two", "button_two_ink", "button_two_edge", "label_ground",
               "blocked_fill", "blocked_edge", "blocked_ink", "letter", "letter_ink", "picture_edge", "goal_ring", "intent_edge",
               "energy_on", "energy_off", "bar_player", "bar_undecided", "bar_opponent", "bar_edge", "intent", "intent_ink"],
    "font": ["display", "heading", "body", "strong", "sign"], "shape": ["place", "energy", "bar", "line_px", "glow_px"], "art": ["ground", "map", "window", "home", "district"]}

# What a city's row must bring with it: the light of a neon city, the colour of an extra (a lip, an inner line, a ring), the second colour of
# a patterned bar and the marks of its places. Without them the game would draw a missing colour in magenta.
CITY_NEEDS = {
    "glow_px": ["glow_a", "glow_b", "title_glow", "sign_glow", "button_glow"], "lip_px": ["lip"], "inner_px": ["inner"], "ring_px": ["ring"],
    "button_lip_px": ["button_lip"], "button_inner_px": ["button_inner"], "button_ring_px": ["button_ring"], "button_line_px": ["button_edge"],
    "button_two_lip_px": ["button_two_lip"], "button_two_inner_px": ["button_two_inner"], "button_two_ring_px": ["button_two_ring"]}
CITY_SHAPES = {"place": ("sign", "numeral", "rosette", "woven", "studs", "shutter"), "energy": ("lamp", "coin", "star", "diamond", "lantern", "tile"),
               "bar": ("neon", "bricks", "engraved", "woven", "studs", "tiles")}


def _city_number(text):
    try:
        return float(text)
    except ValueError:
        return 0.0


def check_city_shapes(look, rows, report):
    """The names in a city's shape rows are ones the game can draw, and every colour a shape needs is there."""
    shape = {token: value for (group, token), value in rows.items() if group == "shape"}
    needed = [colour for token, colours in CITY_NEEDS.items() if _city_number(shape.get(token, "")) for colour in colours]
    if shape.get("glow_px", "0") == "0":
        needed.append("title_shadow")
    if shape.get("bar", "neon") != "neon":
        needed += ["bar_mark_a", "bar_mark_b"]
    if shape.get("place") in ("woven", "shutter"):
        needed += ["mark_a", "mark_b", "mark_c", "mark_d"]
    if shape.get("energy") == "tile":
        needed.append("energy_core")
    sides = int(_city_number(shape.get("sides", "2")))
    if not 1 <= sides <= 4:
        report.error("UI Styles", f"{look}: shape sides must be 1 to 4")
    needed += [f"{kind}_{side}" for side in "abcd"[:max(min(sides, 4), 0)] for kind in ("fill", "line")]
    for colour in needed:
        if ("colour", colour) not in rows:
            report.error("UI Styles", f"{look} lacks the colour token '{colour}', which its shape rows ask for")
    for token, names in CITY_SHAPES.items():
        if shape.get(token) and shape[token] not in names:
            report.error("UI Styles", f"{look}: shape {token} is '{shape[token]}', not one of {', '.join(names)}")


def check_city_looks(data, report, city_styles):
    """Every look a region names carries the tokens the city screens draw with, its fonts are in assets/fonts/city, and its rooms are named."""
    for region in data.get("regions", []):
        look = region.get("look")
        if not look:
            continue
        where = f"Regions {region.get('region_id')}"
        if not str(look).startswith("city_"):
            report.error(where, f"Look '{look}' must start with city_ (the game reads what it leaves out from Living Office)")
        for column in ("hall_picture", "media_picture", "caucus_picture"):
            if not region.get(column):
                report.error(where, f"has a Look but no {column.replace('_', ' ').title()}")
        rows = {(str(r.get("group")), str(r.get("token"))): str(r.get("value") or "") for r in data.get("ui_styles", []) if r.get("style") == look}
        for group, tokens in CITY_TOKENS.items():
            for token in tokens:
                if (group, token) not in rows:
                    report.error("UI Styles", f"{look} lacks the {group} token '{token}'")
        check_city_shapes(str(look), rows, report)
        for (group, token), value in rows.items():
            if group == "font" and not (REPO_ROOT / "assets/fonts/city" / f"{value}.ttf").exists():
                report.error("UI Styles", f"{look}: the font '{value}' ({token}) has no file in assets/fonts/city")


def check_ui_styles(data, report):
    """UI Styles (2026-11-17): known styles, colours that are hex, one row per token,
    and every UI Style a package names must be a style with tokens."""
    # The two campaign skins (P22, 2026-11-26) are styles with tokens but never a choice: no package carries them and the player cannot pick them.
    campaign_styles = {"campaign_samurai", "campaign_gladiator"}
    # A city's look (2026-12-25) is named by a row of the Regions tab. Its package (2026-12-27) is earned at the top of its country's bar.
    city_styles = {str(r.get("look")) for r in data.get("regions", []) if r.get("look")}
    styles = {"living_office", "broadcast", "woodblock", "shared"} | campaign_styles | city_styles
    seen = set()
    for row in data.get("ui_styles", []):
        tid = row.get("token_id")
        style, group, token = str(row.get("style") or ""), str(row.get("group") or ""), str(row.get("token") or "")
        if style not in styles:
            report.error("UI Styles", f"{tid}: Style '{style}' must be one of {sorted(styles)}")
        if (style, group, token) in seen:
            report.error("UI Styles", f"{tid}: a second row for {style} {group} {token}")
        seen.add((style, group, token))
        value = str(row.get("value") or "")
        if group == "colour" and value != "party colour" and not re.fullmatch(r"#[0-9A-Fa-f]{6}", value):
            report.error("UI Styles", f"{tid}: colour '{value}' must be #RRGGBB or 'party colour'")
    for package in data.get("cosmetic_packages", []):
        style = package.get("ui_style")
        if style not in (None, "") and style not in styles - {"shared"} - campaign_styles:
            report.error("Cosmetic Packages", f"{package.get('package_id')}: UI Style '{style}' must be living_office, broadcast, woodblock or a Look of the Regions tab")
        if style in city_styles and (package.get("cost_xp") or package.get("cost_yen")):
            report.error("Cosmetic Packages", f"{package.get('package_id')}: a city's look is earned, never sold: leave its costs blank")
    # Each campaign skin carries every token of the design spec (P22): colours are #RRGGBB, the party family names real colour tokens.
    required = {
        "colour": ["ground", "paper", "ink", "ink_quiet", "accent", "on_accent", "tab_on", "button", "button_ink", "shadow", "bar_fill", "bar_track", "phase_bar",
                   "phase_bar_ink", "phase_rule", "card_label", "card_label_ink", "emblem_fill", "emblem_ink", "stamp", "jp", "brief_ground", "brief_on_ground",
                   "brief_on_ground_muted", "brief_card", "brief_ink", "brief_muted", "brief_tile", "brief_accent", "brief_on_accent", "brief_hot"],
        "font": ["display"], "type": ["title_case", "title_tracking_em", "heading_tracking_em", "numerals"],
        "art": ["emblem", "banner", "van", "texture", "texture_direction", "texture_step", "texture_alpha"], "shape": ["stamp_tilt_deg"], "party": ["accent_family"]}
    for campaign in sorted(campaign_styles):
        carried_tokens = {(str(r.get("group")), str(r.get("token"))): str(r.get("value") or "") for r in data.get("ui_styles", []) if r.get("style") == campaign}
        for group, tokens in required.items():
            for token in tokens:
                if (group, token) not in carried_tokens:
                    report.error("UI Styles", f"{campaign} lacks the {group} token '{token}'")
        for token in carried_tokens.get(("party", "accent_family"), "").split(";"):
            if token and ("colour", token) not in carried_tokens:
                report.error("UI Styles", f"{campaign}: the party accent family names '{token}', which is not one of its colour tokens")
    check_city_looks(data, report, city_styles)
    # Every style is a package now (2026-11-21): the default is the Rules tab's default_ui_style, and each style has exactly one.
    carried = [str(p.get("ui_style")) for p in data.get("cosmetic_packages", []) if p.get("ui_style")]
    for style in sorted(styles - {"shared"} - campaign_styles):
        if carried.count(style) != 1:
            report.error("Cosmetic Packages", f"UI style '{style}' must be carried by exactly one package; it is carried by {carried.count(style)}")
    default_style = (data.get("rules") or {}).get("default_ui_style")
    if default_style not in styles - {"shared"} - campaign_styles - city_styles:
        report.error("Rules", f"default_ui_style '{default_style}' must be living_office, broadcast or woodblock")


def check_move_flashes(data, report):
    """Move Flashes (2026-11-13): known sides and moves, one row for each,
    a readable colour, and numbers in range."""
    sides = {"player", "opponent"}
    moves = {"attack", "gain", "guard", "hit", "defeat", "victory"}
    seen = set()
    for row in data.get("move_flashes", []):
        fid = row.get("flash_id")
        side, move = str(row.get("side") or ""), str(row.get("move") or "")
        if side not in sides:
            report.error("Move Flashes", f"{fid}: Side '{side}' must be one of {sorted(sides)}")
        if move not in moves:
            report.error("Move Flashes", f"{fid}: Move '{move}' must be one of {sorted(moves)}")
        if (side, move) in seen:
            report.error("Move Flashes", f"{fid}: a second row for {side} {move}")
        seen.add((side, move))
        colour = row.get("colour")
        if colour not in (None, ""):
            parts = [p.strip() for p in str(colour).split(",")]
            if len(parts) != 3 or not all(p.isdigit() and 0 <= int(p) <= 255 for p in parts):
                report.error("Move Flashes", f"{fid}: Colour '{colour}' must be blank or 'R, G, B' (0-255)")
        for key, low, high in (("width_px", 0, 40), ("strength", 0, 1), ("hold_seconds", 0, 5), ("fade_seconds", 0, 5)):
            value = row.get(key)
            if value is None or not (low <= float(value) <= high):
                report.error("Move Flashes", f"{fid}: {key} must be a number from {low} to {high}")
    if data.get("move_flashes"):
        for side in sorted(sides):
            for move in sorted(moves):
                if (side, move) not in seen:
                    report.warn("Move Flashes", f"no row for {side} {move}, so it will not flash")


def check_staff_tasks(data, report):
    """Staff Assignments (2026-11-16): known kinds, roles that are real Staff
    roles and all three different, a neutral LL## icon code, and rewards that
    read as "Name:amount; Name:amount" with known names."""
    kinds = {"plain", "organization", "committee", "official", "time_off"}
    roles = {str(r.get("role")) for r in data.get("staff", [])}
    effects = {"Constituency support", "Reputation", "Funds", "Party support", "XP",
               "District awareness", "National awareness", "Standing", "Loyalty", "Loyalty all"}
    family_of_icon = {}
    for row in data.get("staff_tasks", []):
        tid = row.get("task_id")
        word = str(row.get("family") or "").strip()
        if not word or " " in word:
            report.error("Staff Assignments", f"{tid}: Family must be one word")
        elif family_of_icon.setdefault(row.get("icon"), word) != word:
            report.error("Staff Assignments", f"{tid}: icon {row.get('icon')} is named '{word}' here but '{family_of_icon[row.get('icon')]}' on another task")
        if row.get("kind") not in kinds:
            report.error("Staff Assignments", f"{tid}: Kind '{row.get('kind')}' must be one of {sorted(kinds)}")
        blocks = row.get("blocks")
        if blocks is None or not (1 <= int(blocks) <= 8):
            report.error("Staff Assignments", f"{tid}: Blocks must be 1 to 8")
        if not re.match(r"^LL\d\d$", str(row.get("icon") or "")):
            report.error("Staff Assignments", f"{tid}: Icon '{row.get('icon')}' must look like LL01")
        if not row.get("title") or not row.get("context") or not row.get("work"):
            report.error("Staff Assignments", f"{tid}: Task, Context and Work Performed need text")
        if row.get("kind") != "time_off":
            # Each Staff role at most once: Strong, Fair, Poor, plus Moderate
            # when a fourth role (Chief of Staff) exists. A role a task leaves
            # out is read as fair by the game, so only the first three are
            # required.
            fits = [row.get("strong_role"), row.get("fair_role"), row.get("moderate_role"), row.get("poor_role")]
            named = [str(f) for f in fits if f not in (None, "")]
            if len(set(named)) != len(named) or not set(named) <= roles or len(named) < 3:
                report.error("Staff Assignments", f"{tid}: Strong, Fair, Moderate and Poor Fit must each name a different Staff role (Strong, Fair and Poor are required), not {fits}")
        for column in ("strong_reward", "poor_penalty", "due_penalty"):
            text = row.get(column)
            if text in (None, ""):
                continue
            for part in str(text).split(";"):
                name, _, amount = part.strip().rpartition(":")
                if name not in effects or not re.match(r"^-?\d+$", amount.strip()):
                    report.error("Staff Assignments", f"{tid}: {column} '{part.strip()}' must be Name:amount with Name one of {sorted(effects)}")
        if row.get("kind") in ("organization", "committee", "official") and "{target}" not in str(row.get("title") or ""):
            report.error("Staff Assignments", f"{tid}: a {row.get('kind')} task needs {{target}} in its Task title")
        if int(row.get("weight") or 0) < 0:
            report.error("Staff Assignments", f"{tid}: Weight cannot be negative")


def check_staff_task_tables(data, report):
    """Staff Task Families and Staff Task Ramp (2026-11-16): every family a task
    names has a row, ranges make sense, and the ramp starts at week 1."""
    named = {str(r.get("family")) for r in data.get("staff_tasks", []) if r.get("family")}
    rows = data.get("staff_task_families", [])
    listed = set()
    for row in rows:
        family = str(row.get("family") or "")
        if family in listed:
            report.error("Staff Task Families", f"{family} appears twice")
        listed.add(family)
        low, high, cap = row.get("min"), row.get("max"), row.get("cap")
        if low is None or high is None or cap is None or not (0 <= int(low) <= int(high) <= int(cap)):
            report.error("Staff Task Families", f"{family}: Min, Max and Cap must be numbers with 0 <= Min <= Max <= Cap")
        factor = row.get("weekend_factor")
        if factor is None or not (0 <= int(factor) <= 100):
            report.error("Staff Task Families", f"{family}: Weekend Factor must be 0 to 100")
    if data.get("staff_tasks"):
        for family in sorted(named - listed):
            report.error("Staff Task Families", f"tasks use the family '{family}', which has no row here")
        for family in sorted(listed - named):
            report.warn("Staff Task Families", f"the family '{family}' has no task, so it never appears")
    ramp = data.get("staff_task_ramp", [])
    weeks = [int(r["week"]) for r in ramp if r.get("week") is not None]
    if data.get("staff_tasks") and (not weeks or weeks[0] != 1 or weeks != sorted(set(weeks))):
        report.error("Staff Task Ramp", "Week must start at 1 and rise one row at a time")
    for row in ramp:
        if row.get("max_tasks") is None or int(row["max_tasks"]) < 0:
            report.error("Staff Task Ramp", f"week {row.get('week')}: Max Tasks must be 0 or more")
        factor = row.get("weekend_factor")
        if factor is None or not (0 <= int(factor) <= 100):
            report.error("Staff Task Ramp", f"week {row.get('week')}: Weekend Factor must be 0 to 100")


def check_staff_roles(data, report):
    """Staff Roles (2026-12-18): one row for every role in the Staff tab, Y or N for the two jobs, and at most one role for each job."""
    rows = data.get("staff_roles", [])
    if not rows:
        return
    listed = [str(r.get("role")) for r in rows]
    for role in sorted({str(s.get("role")) for s in data.get("staff", [])} - set(listed)):
        report.error("Staff Roles", f"the Staff role '{role}' has no row here")
    for role in sorted(set(listed) - {str(s.get("role")) for s in data.get("staff", [])}):
        report.warn("Staff Roles", f"'{role}' has a row but no one in the Staff tab holds it")
    for column, label in (("briefs", "Briefs Votes And Visits"), ("handles_blunders", "Handles Blunders")):
        holders = []
        for row in rows:
            value = row.get(column)
            if value not in ("Y", "N"):
                report.error("Staff Roles", f"{row.get('role')}: {label} must be Y or N")
            elif value == "Y":
                holders.append(str(row.get("role")))
        if len(holders) > 1:
            report.error("Staff Roles", f"{label} is Y for {', '.join(holders)}: only one role can hold that job")
        if not holders:
            report.warn("Staff Roles", f"no role has {label} = Y, so nobody does that job")


def check_staff_item_and_driver_tables(data, report):
    """Staff Task Drivers, the Shop's Staff Effect columns, gift tastes and the
    event task-pool columns (2026-11-16)."""
    families = {str(r.get("family")) for r in data.get("staff_task_families", [])}
    variables = {"dues_owed", "open_promises", "district_awareness", "national_awareness", "reputation",
                 "constituency_support", "party_support", "level_in_progress", "avg_staff_loyalty", "weekday"}
    tests = {"At least", "At most", "Is true", "Per", "Equals"}
    for row in data.get("staff_task_drivers", []):
        did = row.get("driver_id")
        if row.get("variable") not in variables:
            report.error("Staff Task Drivers", f"{did}: Variable '{row.get('variable')}' must be one of {sorted(variables)}")
        if row.get("test") not in tests:
            report.error("Staff Task Drivers", f"{did}: Test '{row.get('test')}' must be one of {sorted(tests)}")
        if row.get("test") in ("At least", "At most", "Per", "Equals") and row.get("threshold") is None:
            report.error("Staff Task Drivers", f"{did}: Test '{row.get('test')}' needs a Threshold")
        if row.get("family") != "MAX" and row.get("family") not in families:
            report.error("Staff Task Drivers", f"{did}: Family '{row.get('family')}' is not on the Staff Task Families tab (or MAX)")
        low, high = row.get("add_min"), row.get("add_max")
        if low is None or high is None or int(low) > int(high):
            report.error("Staff Task Drivers", f"{did}: Add Min and Add Max must be numbers with Add Min <= Add Max")
    effects = {"HOURS", "HOURS_ALL", "STRONG_FAMILY", "REWARD_MULT", "QUIET", "GIFT", "POOL_FAMILY", "POOL_MAX",
               "ADD_TASKS", "CLEAR_TASKS", "RESHUFFLE", "DOUBLE_BEST", "NO_PENALTY"}
    office_effects = ("POOL_FAMILY", "POOL_MAX", "HOURS_ALL", "ADD_TASKS", "CLEAR_TASKS", "RESHUFFLE")
    for row in data.get("shop", []):
        effect = row.get("staff_effect")
        if effect in (None, ""):
            continue
        sid = row.get("item_id")
        if effect not in effects:
            report.error("Shop", f"{sid}: Staff Effect '{effect}' must be one of {sorted(effects)}")
        if row.get("staff_slot") not in ("Person", "Office"):
            report.error("Shop", f"{sid}: Staff Slot must be Person or Office")
        if effect in ("STRONG_FAMILY", "POOL_FAMILY") and row.get("staff_target") not in families:
            report.error("Shop", f"{sid}: Staff Target '{row.get('staff_target')}' is not a task family")
        if effect in ("HOURS", "HOURS_ALL", "REWARD_MULT", "POOL_FAMILY", "POOL_MAX", "ADD_TASKS", "CLEAR_TASKS", "DOUBLE_BEST") and row.get("staff_value") is None:
            report.error("Shop", f"{sid}: Staff Effect {effect} needs a Staff Value")
        if effect in office_effects and row.get("staff_slot") != "Office":
            report.error("Shop", f"{sid}: {effect} items go in the Office box (Staff Slot = Office)")
        if effect not in office_effects and row.get("staff_slot") != "Person":
            report.error("Shop", f"{sid}: {effect} items are given to a person (Staff Slot = Person)")
    for row in data.get("shop", []):
        uses = row.get("uses")
        if uses is not None and int(uses) < 1:
            report.error("Shop", f"{row.get('item_id')}: Uses must be a whole number from 1 up (or blank)")
    shop_ids = {r.get("item_id") for r in data.get("shop", [])}
    for row in data.get("staff", []):
        for column in ("gift_likes", "gift_dislikes"):
            for item_id in row.get(column) or []:
                if item_id not in shop_ids:
                    report.error("Staff", f"{row.get('staff_id')} {column} names '{item_id}', which is not a Shop item")
    for row in data.get("event_choices", []):
        family = row.get("task_pool_family")
        if family not in (None, "") and family != "MAX" and family not in families:
            report.error("Event Choices", f"{row.get('event_id')} {row.get('choice')}: Task Pool Family '{family}' is not a task family (or MAX)")
        if family not in (None, "") and row.get("task_pool_change") is None:
            report.error("Event Choices", f"{row.get('event_id')} {row.get('choice')}: a Task Pool Family needs a Task Pool Change")
    # Links to other mechanics (2026-12-17): a hand-made claim and a Loyalty change for every hired person.
    hand_made = {str(c.get("claim_id")) for c in data.get("claims", []) if c.get("source") == "Hand-made"}
    staff_ids_and_roles = {str(r.get("staff_id")) for r in data.get("staff", [])} | {str(r.get("role")) for r in data.get("staff", [])}
    for row in data.get("event_choices", []):
        where = f"{row.get('event_id')} {row.get('choice')}"
        claim = row.get("accusation")
        if claim not in (None, "") and str(claim) not in hand_made:
            report.error("Event Choices", f"{where}: Accusation '{claim}' is not a hand-made claim (a Claims row with Source Hand-made)")
        loyalty = row.get("staff_loyalty")
        if loyalty is not None and not -30 <= int(loyalty) <= 15:
            report.error("Event Choices", f"{where}: Staff Loyalty {loyalty} is outside the week's own limit (-30 to +15)")
        who = row.get("staff_loyalty_who")
        if who not in (None, ""):
            if loyalty is None:
                report.error("Event Choices", f"{where}: Staff Loyalty Who '{who}' needs a Staff Loyalty number")
            elif str(who).lower() == "delegate":
                if not row.get("delegate_role"):
                    report.error("Event Choices", f"{where}: Staff Loyalty Who 'delegate' needs a Delegate Role (someone has to be sent)")
            elif str(who) not in staff_ids_and_roles:
                report.error("Event Choices", f"{where}: Staff Loyalty Who '{who}' is not a staff ID, a staff role or 'delegate'")
    for row in data.get("law_effects", []):
        who = row.get("staff_loyalty_who")
        if who not in (None, ""):
            if row.get("staff_loyalty") is None:
                report.error("Law Effects", f"{row.get('law_id')}: Staff Loyalty Who '{who}' needs a Staff Loyalty number")
            elif str(who) not in staff_ids_and_roles:
                report.error("Law Effects", f"{row.get('law_id')}: Staff Loyalty Who '{who}' is not a staff ID or a staff role")


def check_audit_gaps(data, report):
    """Five mistakes the audit (2026-11-16, audit/followup.md) showed the
    exporter let through: a Balance lever a script asks for that the workbook
    lacks, a blank English cell in the Text tab, an Icon naming a file that is
    not in assets/icons, a visitor naming a stage that does not exist."""
    # 1. Levers the scripts ask for. A lever removed from the workbook used to
    #    fall back, silently, to a number typed in the script.
    balance = data.get("balance", {})
    if balance:
        patterns = [
            # `balance.get("key"` covers DataDB.balance and the `balance` dictionary
            # that rules files are handed (PartyDues.settings(balance), ...).
            re.compile(r'\bbalance(?:_base)?\.get\("([A-Za-z_0-9]+)"'),
            re.compile(r'Levers\.(?:num|whole)\("([A-Za-z_0-9]+)"'),
        ]
        missing = {}
        for path in sorted((REPO_ROOT / "scripts").rglob("*.gd")):
            for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                if line.lstrip().startswith("#"):
                    continue
                for pattern in patterns:
                    for key in pattern.findall(line):
                        if key not in balance:
                            missing.setdefault(key, f"{path.relative_to(REPO_ROOT)}:{number}")
        for key, where in sorted(missing.items()):
            report.error("Balance", f"a script asks for the lever '{key}' ({where}) and the Balance tab has no row for it")
    # 2. Blank English in the Text tab.
    for row in data.get("strings", []):
        if row.get("key") and not str(row.get("english") or "").strip():
            report.error("Text", f"{row['key']} has no English text")
    # 3. Icons that name a missing file.
    icon_dir = REPO_ROOT / "assets" / "icons"
    if icon_dir.exists():
        have = {p.stem for p in icon_dir.glob("*.png")}
        for tab, key, id_field in (("shop", "icon", "item_id"), ("cosmetic_packages", "icon", "package_id")):
            for row in data.get(tab, []):
                icon = row.get(key)
                if icon and str(icon).strip() not in have:
                    report.error(tab, f"{row.get(id_field)} names icon '{icon}', which is not a file in assets/icons")
    # 3b. Picture and icon names are file names the code pulls, so they stay plain ASCII capitals: "Hokkaidō" belongs in the
    # display name, never in the file name (a global find-and-replace once put it in SH27's icon, 2026-11-29).
    for tab, fields, id_field in (("shop", ("icon",), "item_id"), ("cosmetic_packages", ("icon",), "package_id"),
                                  ("venues", ("icon", "background"), "venue_id"), ("venue_activities", ("icon",), "activity_id")):
        for row in data.get(tab, []):
            for field in fields:
                value = str(row.get(field) or "")
                if any(ord(ch) > 127 for ch in value):
                    report.error(tab, f"{row.get(id_field)} {field} '{value}' has an accent mark: file names are plain ASCII (the accent belongs in the display name)")
    # 4. Visitors that name a stage that does not exist.
    stage_ids = {row.get("stage_id") for row in data.get("stages", [])}
    for row in data.get("visitors", []):
        for stage_id in row.get("stages") or []:
            if stage_id not in stage_ids:
                report.error("Visitors", f"{row.get('visitor_id')} names stage '{stage_id}', which is not in the Stages tab")


def check_standing_names(data, report):
    in_sheet = {str(row.get("name_en", "")).strip() for row in data.get("sanban", [])}
    if not in_sheet:
        return
    for name, used_by in STANDING_NAMES.items():
        if name not in in_sheet:
            report.error("Sanban",
                         f"'{name}' is not in the tab any more. That name is a "
                         f"lookup key as well as display text — {used_by} reach "
                         f"the variable by it — so renaming it here alone stops "
                         f"the code finding it. Ask for the rename rather than "
                         f"making it in the workbook.")


def check_wording_snapshot(data, report, accept=False):
    lines = {str(row.get("key", "")): str(row.get("english", ""))
             for row in data.get("strings", []) if row.get("key")}
    if not lines:
        return

    if accept:
        SNAPSHOT.parent.mkdir(exist_ok=True)
        write_json(SNAPSHOT, dict(sorted(lines.items())))
        report.note(f"Wording: snapshot updated — {len(lines)} lines recorded")
        return

    if not SNAPSHOT.exists():
        report.note("Wording: no snapshot yet — run with --accept-wording to record one")
        return

    recorded = json.loads(SNAPSHOT.read_text(encoding="utf-8"))
    changed = sorted(k for k in lines if k in recorded and lines[k] != recorded[k])
    added = sorted(k for k in lines if k not in recorded)
    gone = sorted(k for k in recorded if k not in lines)

    if not (changed or added or gone):
        return

    for key in changed:
        report.note(f"Wording: '{key}' now reads \"{lines[key]}\" "
                    f"(was \"{recorded[key]}\")")
    for key in added:
        report.note(f"Wording: '{key}' is new")
    for key in gone:
        report.note(f"Wording: '{key}' is gone")
    report.note("Wording: if those were your edits, run "
                "'python3 tools/export_data.py --accept-wording' to record them")


def add_segment_ids(data, report):
    by_name = {r["name_en"]: r["segment_id"] for r in data["segments"] if r.get("name_en")}

    # Stages: turn the "% Press"-style columns into one keyed object. "%
    # Other" has no matching Segments row — it's the audience share outside
    # the 5 tracked segments, so it stays a plain field on the stage rather
    # than joining the mix.
    for stage in data["stages"]:
        mix = {}
        for name, segment_id in by_name.items():
            column = f"pct_{slugify(name)}"
            if column in stage:
                if stage[column] is not None:
                    mix[segment_id] = stage.pop(column)
                else:
                    stage.pop(column)
        stage["segment_mix"] = mix

    # Modifiers: "Trigger segment or booster" already holds one or more SGxx
    # / BOxx IDs directly, so each is sorted by its own prefix rather than a
    # name being resolved. A modifier is active if ANY of its segments meets
    # its trigger_min_pct (MetaRules.active_modifiers) — "SG03; SG05" means
    # either audience, not both at once.
    for mod in data["modifiers"]:
        triggers = mod.get("trigger_segment_or_booster") or []
        mod["trigger_segment_ids"] = [t for t in triggers if t.startswith("SG")]
        mod["trigger_booster_ids"] = [t for t in triggers if t.startswith("BO")]

    # Cards: same, with "Any" meaning no particular segment.
    for card in data["cards"]:
        segment = card.get("target_segment")
        card["target_segment_id"] = None if segment in (None, "Any") else by_name.get(segment)


def apply_staff_names(data, report):
    """Fill in blank Staff names from the hand-written data/staff_names.json.

    The workbook's Name column is empty for all 21 Staff rows today (see
    data/staff_names.json's _README). The workbook always wins: a row whose
    Name cell is non-blank is left exactly as read. A row that is still blank
    is filled from the fallback file and NOTEd, not warned about — this is
    expected until Cameron types names into the workbook, not a gap.
    """
    staff = data.get("staff")
    if not staff:
        return

    names_path = DATA_DIR / "staff_names.json"
    if not names_path.exists():
        report.warn("staff", "data/staff_names.json is missing — every blank Name stays blank")
        return

    fallback = json.loads(names_path.read_text(encoding="utf-8")).get("names", {})
    used_fallback = []
    for member in staff:
        if is_null(member.get("name")):
            sfid = member["staff_id"]
            if sfid in fallback:
                member["name"] = fallback[sfid]
                used_fallback.append(sfid)
            else:
                report.warn("staff", f"{sfid} has no Name in the workbook and no "
                            "fallback in data/staff_names.json")
    if used_fallback:
        report.note(
            f"staff: {len(used_fallback)} name(s) came from data/staff_names.json "
            f"(the workbook's own Name column is still blank for these): "
            f"{', '.join(used_fallback)}",
        )


def reshape_affinity(rows):
    """
    Turns the affinity grid into one row per suit with its stage multipliers
    grouped together, which is how the battle engine looks them up.
    """
    reshaped = []
    for row in rows:
        multipliers = {key: value for key, value in row.items()
                       if key != "element" and value is not None}
        reshaped.append({"element": row["element"], "multipliers": multipliers})
    return reshaped


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

# A file whose readable form is bigger than this is written compact (no
# indentation): the game reads the same data, just faster and smaller. Small
# files stay readable for anyone who opens them (2026-12-18).
COMPACT_ABOVE_BYTES = 300_000


def write_json(path, payload):
    readable = json.dumps(payload, ensure_ascii=False, indent=2)
    if len(readable.encode("utf-8")) > COMPACT_ABOVE_BYTES:
        text = json.dumps(payload, ensure_ascii=False, separators=(",", ":"))
    else:
        text = readable
    path.write_text(text + "\n", encoding="utf-8")


def main():
    report = Report()

    if not WORKBOOK.exists():
        sys.exit(f"Cannot find the workbook at {WORKBOOK}")

    print(f"Reading {WORKBOOK.relative_to(REPO_ROOT)}")
    # data_only=True gives us the values Excel calculated, so formula columns
    # such as Power Score and Difficulty mod come across as numbers.
    workbook = openpyxl.load_workbook(WORKBOOK, data_only=True, read_only=True)

    present = set(workbook.sheetnames)
    # Balance, Affinity and Lists are expected too — they just have their own
    # readers below rather than an entry in SHEETS.
    expected = set(SHEETS) | set(NOT_EXPORTED) | {"Balance", "Affinity", "Lists", "Rules", "Standing Rules", "Party Start Standing"}
    for tab in sorted(present - expected):
        report.warn("workbook", f"tab '{tab}' is not recognised and was not exported")
    for tab in sorted(expected - present):
        if SHEETS.get(tab, {}).get("optional_sheet") or tab in NOT_EXPORTED or tab in ("Rules", "Standing Rules", "Party Start Standing"):
            # NOT_EXPORTED tabs were never required to exist — only skipped
            # when they do.
            report.note(f"{tab}: tab not in the workbook — see design/proposals/")
        elif tab == "Lists":
            # Dropped from the workbook (2026-09-22). Every validation check
            # that used it already degrades to "skipped" without it.
            report.note("Lists: tab not in the workbook — checks that used it were skipped")
        else:
            report.error("workbook", f"tab '{tab}' is missing from the workbook")

    data = {}
    DATA_DIR.mkdir(exist_ok=True)

    # The ordinary table tabs.
    for sheet_name, config in SHEETS.items():
        if sheet_name not in present:
            continue
        records = read_table(workbook[sheet_name], config, sheet_name, report)
        data[config["out"].replace(".json", "")] = records

    # The three tabs that need their own reader.
    data["balance"] = read_balance(workbook["Balance"], report) if "Balance" in present else {}
    data["lists"] = read_lists(workbook["Lists"], report) if "Lists" in present else {}

    affinity_config = {
        "columns": [("Element", "element", "id")],
        "drop_rows": {"Stage name →", "Column average"},
    }
    if "Affinity" in present:
        # The stage columns aren't known ahead of time — they're whatever
        # stages the tab has — so they're read from the header row.
        header = [normalise_header(c) for c in next(workbook["Affinity"].iter_rows(values_only=True))]
        for index, cell in enumerate(header):
            if index == 0 or not cell:
                continue
            affinity_config["columns"].append((cell.upper(), cell.upper(), "num"))
        data["affinity"] = reshape_affinity(
            read_table(workbook["Affinity"], affinity_config, "Affinity", report)
        )
    else:
        data["affinity"] = []

    # rules.json is written by hand, not generated. It is read here only so
    # the validator can check its flags.
    # (2026-11-16) The Rules, Standing Rules and Party Standing tabs now write
    # rules.json, booster_standing.json and party_standing.json. A workbook
    # without the tabs falls back to the files on disk, as before.
    generated_files = {}
    rules_path = DATA_DIR / "rules.json"
    if "Rules" in present:
        full = read_rules_tab(workbook["Rules"], report)
        generated_files["rules"] = full
        data["rules"] = {k: v["value"] if isinstance(v, dict) and "value" in v else v
                         for k, v in full.items() if not k.startswith("_")}
    elif rules_path.exists():
        raw = json.loads(rules_path.read_text(encoding="utf-8"))
        data["rules"] = {k: v["value"] if isinstance(v, dict) and "value" in v else v
                         for k, v in raw.items() if not k.startswith("_")}
    else:
        report.error("rules.json", "is missing — it holds the open-design switches")
        data["rules"] = {}
    if "Standing Rules" in present:
        generated_files["booster_standing"] = read_standing_rules_tab(workbook["Standing Rules"], report)
    if "Party Start Standing" in present:
        generated_files["party_standing"] = read_party_standing_tab(workbook["Party Start Standing"], report)

    add_segment_ids(data, report)
    apply_staff_names(data, report)
    fold_player(data, report)
    fold_area_visitors(data, report)
    fold_questions(data, report)
    fold_floor_votes(data, report)
    fold_topic_positions(data, report)
    fold_event_text(data, report)
    validate(data, report)
    check_rooms(data, report)
    check_seasons(data, report)
    check_visitor_question_bills(data, report)
    check_inventory_tabs(data, report)
    check_staff_roles(data, report)
    check_event_levels(data, report)
    check_commitments(data, report)
    check_offices(data, report)
    check_event_leads(data, report)
    check_decision_scenes(data, report)
    check_law_gates(data, report)
    check_visit_members(data, report)
    check_protagonists_as_colleagues(data, report)
    check_area_characters(data, report)
    check_stage_events(data, report)
    check_election_cycles(data, report)
    check_street_campaign(data, report)
    check_campaign_staff(data, report)
    check_segment_map(data, report)
    check_party_weekly_targets(data, report)
    check_people_in_two_tabs(data, report)
    check_accusation_pool(data, report)
    check_campaign_choices(data, report)
    check_venue_choices(data, report)
    check_venues(data, report)
    check_library_documents(data, report)
    check_places(data, report)
    check_local_groups(data, report)
    check_followups(data, report)
    check_the_state(data, report)
    check_text_keys(data, report)
    check_yen_sign(data, report)
    check_standing_names(data, report)
    check_move_flashes(data, report)
    check_ui_styles(data, report)
    check_staff_tasks(data, report)
    check_staff_task_tables(data, report)
    check_staff_item_and_driver_tables(data, report)
    check_audit_gaps(data, report)
    check_wording_snapshot(data, report, accept="--accept-wording" in sys.argv)

    workbook.close()
    written = 0
    for name, payload in sorted(generated_files.items()):
        write_json(DATA_DIR / f"{name}.json", payload)
        print(f"  wrote data/{name}.json  ({len(payload)} entries, from its workbook tab)")
        written += 1
    for name, payload in sorted(data.items()):
        if name == "rules":
            continue  # written above from the Rules tab, or hand-kept in a workbook without it
        write_json(DATA_DIR / f"{name}.json", payload)
        count = len(payload) if isinstance(payload, list) else len(payload.keys())
        print(f"  wrote data/{name}.json  ({count} {'rows' if isinstance(payload, list) else 'entries'})")
        written += 1

    for tab, reason in NOT_EXPORTED.items():
        report.note(f"{tab}: not exported — {reason}")
    report.note(f"{written} JSON files written to data/")

    report.print()
    return 1 if report.errors else 0


if __name__ == "__main__":
    sys.exit(main())
