#!/usr/bin/env python3
"""Cameron, 2026-12-25: SE16's Japanese name; the Winter Crane (VEN08) is a man and has seven lines (VL3502 to VL3508); the three placeholder rows
LD01, LD03 and SE01 get drafted content. The two pages use only facts already in the Library (LD14 to LD27, LD30, LD107, LD119).
Then: python3 tools/export_data.py --accept-wording"""
import sys
sys.path.insert(0, "tools/workbook")
from wbx import WB

NOTE = "Claude's draft 2026-12-25"
w = WB("design/Game_Workbook.xlsx")


def put(tab, row_id, values):
    rows = w.rows(tab)
    header = {v: k for k, v in rows[1].items()}
    number = next(n for n, r in rows.items() if r.get("A") == row_id)
    for name, value in values.items():
        w.set_cell(tab, number, header[name], value)


# 白夜 is the midnight sun of summer; 雪の夜 is a snowy night.
put("Stage Events", "SE16", {"Name JP": "冬の鶴「長き雪の夜」"})
put("Stage Events", "SE01", {
    "Name": "The Season Opens", "Name JP": "秋の幕開け", "Date To": "18.10.03", "Performer": "VEN03",
    "Blurb": "Ume Oho opens the autumn season in person and reads out who plays when. Questions are welcome, and requests are considered.",
    "Note": NOTE + " (community day). Japanese name for Cameron to check."})

put("Area Characters", "VEN08", {"Gender": "M"})
LINES = [
    "A crane stands on one leg to keep the other warm. I do it because the stage is ice.",
    "Fresh snow is an honest audience. It keeps every step I would rather forget.",
    "White sleeves on white snow are difficult to see. Please trust that they are doing something.",
    "The hardest part of the dance is the part where nothing happens. I rehearse it the most.",
    "People ask how I stay warm. I do not. I only stay in motion.",
    "When the last bell stops, breathe first and clap second. The snow and I are in no hurry.",
    "I do not dance in summer. A crane in July is only a man in a heavy coat.",
]
w.append_rows("Venue Lines", [
    {"A": "VL%d" % (3502 + i), "B": "overheard", "C": "gossip", "D": "VEN08", "E": text, "O": "1", "P": "N",
     "U": NOTE + ": the Winter Crane, a dancer", "V": "VN05"} for i, text in enumerate(LINES)])

put("Library Documents", "LD01", {
    "Order": 0, "Title": "The Parties of the National Assembly", "Title JP": "国会の政党", "Note": NOTE,
    "Body": "\n\n".join([
        "Six parties hold the 101 seats of the National Assembly after the general election of September 2018. A majority is 51. No party comes near it alone, so Yezo is governed by coalition.",
        "In government, with 65 seats between them:",
        "The Frontier Party (27 seats), the largest, speaks for the valleys, ports and farm plains, and joined with the Liberal Party in 2018.",
        "The Butsutou (19) stands for compassionate care, good governance and the protection of land and water.",
        "The Yezo Heritage Party (14) leads the coalition. It speaks for the Ainu and holds eight of the ten Ainu quota blocks. Prime Minister Aki Rono is its leader.",
        "The Five Point Independents (5) want fiscal decisions made by towns and prefectures, and public money spent in the open.",
        "In opposition, with 36 seats:",
        "Keizaijiyuutou (25) stands for low taxes, light regulation and open markets, and governed from 1976 to 1997.",
        "The Country Initiative (11) puts Yezo's own industries, customs and communities first.",
        "By convention a bill needs support from more than one party to advance. Only the Five Point Independents and members without a party are excused."])})
put("Library Documents", "LD03", {
    "Order": 0, "Title": "Yezo by the Years", "Title JP": "エゾ年表", "Note": NOTE,
    "Body": "\n\n".join([
        "After 1945. The Allied Powers part Yezo from Japan. American and Soviet control is shared at first, and the Soviet share lapses.",
        "1952 (昭和27年). The first general election. The first National Assembly sits, and five parties form a coalition under Daitori Otsumotoruji.",
        "1964 to 1976. The Historical Revivalists govern. Yoshinori Kanemoto serves nine years, the longest premiership in the country's history.",
        "1976 to 1997. Keizaijiyuutou governs through the free-market years. In 1982 the Constitution is amended to make open, global markets the central economic policy.",
        "1997 to 2009. Three parties lead in turn: the Country Initiative, the Butsutou and the Historical Revivalists.",
        "2009 to 2012 (平成21年 to 24年). Naridane Hosokawa of the Liberal Party is Prime Minister, and trade defines the term.",
        "2012. Aki Rono becomes Prime Minister, the first from the Yezo Heritage Party.",
        "March 2018 (平成30年). The CPTPP trade pact is signed. Yezo can ratify it only with the approval of the Assembly.",
        "September 2018. A general election. The Frontier Party, joined by the Liberal Party, comes in as the largest party, and the coalition holds 65 of 101 seats."])})
w.save()
