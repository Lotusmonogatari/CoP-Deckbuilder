"""Arena names that say what and where (Cameron, 2026-12-27: no generic "the town" or "the lake"). A town hall is "Town Hall on <the subject>,
<the place>": a real place the topic is about, or a place in the player's own district ({place:...}, the Places tab). Every other arena names
its subject in full. Also his three places (casino, carbon storage, toll) and the reserves held primarily in dollars. Run once."""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, "tools", "workbook"))
from wbx import WB  # noqa: E402

# T Town Hall, H Hearing, P Press Conference, V TV Debate, L Lobbyist Meeting, S Policy Study, O Office Hours, M Media Ambush
KIND = {"T": "Town Hall on ", "H": "Hearing on ", "P": "Press Conference on ", "V": "TV Debate on ", "L": "Lobbyist Meeting on ",
        "S": "Policy Study on ", "O": "Office Hours: ", "M": "Media Ambush on ", "F": "Floor Debate on ", "D": "Delegation Debate on "}
NAMES = """
443 T Bear Sightings, {community_hall}
447 M the Construction Minister's Remark
450 V Fast-Track Permits
451 T Park Noise, {park}
452 S Quiet Hours in Parks
453 P Open Play in Parks
454 L Buying Yezo Timber
455 S Yezo's Forest Supply
456 P Buying Yezo Timber
458 T Video Game Studios, {community_hall}
459 V Public Money for Video Games
461 H Deer and Fox Control
462 P Farm Wildlife Damage
463 S Apple Orchard Succession
465 T Apple Orchards, Aomori
466 H Commercial Port Expansion
467 T Commercial Port Expansion, {harbor}
468 P Commercial Port Expansion
470 T Ski Industry Support, {ski_area}
472 T Hot Spring Water, {onsen_town}
473 S Hot Spring Groundwater
474 P Hot Spring Water Rights
476 T Shopping-Street Shops, {market}
478 P Protecting Shopping Streets
480 T Student Rents, {university}
483 T School Lunches, {school}
484 S School Lunch Programs
487 S Craft Sake Brewing
488 T Sake Breweries, {community_hall}
492 T Shrine Festivals, {shrine_temple}
493 S Shrine Festival Costs
494 P Shrine Festivals
496 M Open Assembly Data
499 T Remote Work, {town_hall}
500 L Shared Offices in Rural Towns
501 L Car-Free Shopping Streets
502 T Car-Free Shopping Streets, {market}
505 T Digital Town Offices, {town_hall}
509 V Unpaid Internships
510 T Parks Shared by All Ages, {park}
511 S Parks Shared by All Ages
512 P Parks Shared by All Ages
513 L Late-Night Shop Hours
514 T Late-Night Shop Hours, {market}
515 V Late-Night Shop Hours
516 H Congestion Tolls in Sapporo and Aomori
517 L Congestion Tolls in Sapporo and Aomori
518 T Congestion Tolls, Aomori Station
519 T Old Wooden Townhouses, {community_hall}
520 S Old Wooden Townhouses
521 H Protecting Old Wooden Townhouses
522 H Building Permit Deadlines
523 L Building Permit Deadlines
524 T Building Permits, {town_hall}
526 T Snow Removal, {town_hall}
527 H Shared Snow-Removal Budgets
528 T Timber Jobs, {community_hall}
531 T Family Noodle Shops, {market}
532 L Noodle Shop Rents
533 S Family Noodle Shops
535 T Aging Bridges, {town_hall}
537 F the Seafood Processing Package
538 T Seafood Processing, {harbor}
539 L Seafood Processing Loans
540 H Commuter Rail Fares
541 T Commuter Rail Fares, {station}
542 S Commuter Rail Timetables
543 S Fishing Limits
544 T Fishing Limits, {harbor}
545 H Fishing Limits
547 P Film Subsidies
548 S Yezo's Film Trade
550 L the Semiconductor Fabricator
551 T the Semiconductor Fabricator, {farmland}
552 T Stray Animals, {community_hall}
553 S Stray Animal Programs
554 P Stray Animals
555 L Health Device Incentives
556 T Health Devices, {hospital}
558 T Electronics Plant Layoffs, {community_hall}
559 L Electronics Plant Layoffs
560 H Electronics Plant Layoffs
561 T Live-Music Licenses, {community_hall}
562 L Live-Music Licenses
563 S Live-Music Venues
565 T Gasoline Prices, {town_hall}
566 L the Gasoline Tax
568 T Harbor Dredging, {harbor}
569 S Harbor Dredging Costs
570 T Student Work Hours, {university}
571 L Student Work Hours
572 S Student Work Hours
574 T the Sōya Line, Wakkanai Station
575 S Replacing the Sōya Line with Buses
576 H the Kunashiri Ferry
577 T the Kunashiri Ferry, {community_hall}
578 S the Kunashiri Sea Route
579 S Carbon Storage Under Harbors
580 T Carbon Storage, {harbor}
581 H Carbon Storage Under Harbors
582 T the Casino Resort, Lake Utonai
583 L the Lake Utonai Casino Resort
584 S Casino Resort Towns
586 T Offshore Wind, Ishikari Bay New Port
587 L Ishikari Bay Offshore Wind
589 T the Teine Tunnel, Teine Station
590 S the Teine Tunnel
591 H Rokkasho Nuclear Fuel
592 T Nuclear Fuel, Rokkasho Village Office
593 P Rokkasho Nuclear Fuel
595 T the Bluefin Tuna Quota, Ōma Port
596 H Bluefin Tuna Stocks
597 T Seasonal Worker Housing, {farmland}
598 L Seasonal Worker Housing
599 S Seasonal Worker Housing
600 H Disaster Preparedness
601 T Disaster Preparedness, {town_hall}
605 T Nikkei Worker Permits, {community_hall}
614 T Winter Heating Aid, Asahikawa
618 T Trail and Hut Fees, Daisetsuzan
619 S Daisetsuzan Park Funding
621 T Greener Winter Resorts, {ski_area}
624 T Weekend Clinic Hours, Kitami
626 T Market Day Traffic, Hakodate Station
630 T Early Childhood Pay, Kushiro Kindergarten Hall
633 T Teacher Overtime, Teshikaga School Hall
637 T Apprentice Pay, Muroran Works
639 T Shared Harvest Crews, Iwamizawa Grain Hall
642 T Farm Succession, Tokachi Farm Hall
644 T Local Food in School Kitchens, Nakashibetsu
649 T Farm Surplus, Memuro Potato Hall
650 T Snow-Day Rules, Otaru
653 H Ainu Co-Management of Akan and Daisetsuzan
654 T Ainu Co-Management, Akan Community Hall
655 S Managing the Akan and Daisetsuzan Range
656 L Ainu Park Ranger Posts
657 T Ainu Park Rangers, Lake Mashu Lookout
658 S Hiring Ainu Park Rangers
659 L Ainu Craft Labels
660 T Ainu Craft Labels, {ainu_site}
664 T Ainu-Speaking Reporters, {ainu_site}
756 O Japanese Language Requirements
757 P Japanese Language Requirements
759 P a Donation Register with Japan
761 O Shared Parole with Japan
762 D Shared Parole with Japan
763 D a Shared Cargo Tag with Japan
765 O Shared Patrols in the Tsugaru Strait
767 D Shared Bank Rules with Japan
769 P a Common Food Market with Japan
770 O A Farm Reserve Shared with Japan
774 S Floor Time in Two Chambers
778 H Strategic Disentanglement from Japan
779 P Strategic Disentanglement from Japan
780 T Disentanglement from Japan, {harbor}
781 H Strategic Conformity with Japan
782 P Strategic Conformity with Japan
783 T Matching Japan's Rules, {community_hall}
785 L Second Suppliers Beyond Japan
789 L Shared Standards with Japan
793 P American Bases in Yezo
794 S a Chip Pact with the USA
795 V a Chip Pact with the USA
796 O American Approval of Medicines
799 T American Bases, Misawa
810 O Copper from Peru
811 H Peruvian Copper Contracts
812 S a Direct Route to Peru
813 V a Direct Route to Peru
814 P Mining Payments Abroad
817 T Peruvian Copper, Muroran Refinery
819 P a Pacific Partnership with Peru
829 T Protected Food Names, {market}
830 S Property Seized from Organized Crime
831 H Property Seized from Organized Crime
832 O Power Chips with Catania
833 H the Power-Chip Line with Catania
835 T European Rules, {market}
846 S Rare Earths from China
847 H the Rare Earths Contract with China
848 P Chip Sales to China
850 O A Fishing Register with China
851 H a Fishing Register with China
853 T Trade with China, Port of Tomakomai
855 P Joining China's Port Systems
864 S an Anti-Corruption Bureau
867 H Digital Banks from Singapore
868 O Medical Devices with Singapore
869 H Medical Devices with Singapore
871 T Bringing Yezo's Data Home, {community_hall}
873 P Adopting Singapore's Rules
894 T Boats Without Names, Nemuro
895 P Coast Guard Night Patrols
896 H Coast Guard Night Patrols
898 L Half the Reserves in Yen
"""

book = WB(os.path.join(ROOT, "design", "Game_Workbook.xlsx"))
rows = {str(cells.get("A")): (row, cells) for row, cells in book.rows("Stages").items()}
new = {}
for line in NAMES.strip().split("\n"):
    number, kind, words = line.split(" ", 2)
    words = re.sub(r"\{(\w+)\}", r"{place:\1}", words)
    new["ST" + number] = KIND[kind] + words
# "Study Session on", "Policy Study Session on" and "Policy Study on" were three names for one arena.
for key, (row, cells) in rows.items():
    name = new.get(key, str(cells.get("B") or ""))
    name = re.sub(r"^(Policy Study Session|Study Session|Policy Study) on ", "Policy Study on ", name)
    if name != str(cells.get("B") or "") and cells.get("B"):
        book.set_cells("Stages", [(row, "B", name)])
missing = [key for key in new if key not in rows]
assert not missing, missing


def put(tab, key, **cells):
    row = book.find_row(tab, key)
    book.set_cells(tab, [(row, column, value) for column, value in cells.items()])


def swap(tab, key, column, old, words):
    row = book.find_row(tab, key)
    text = str(book.rows(tab)[row][column])
    assert text.count(old) == 1, (key, old, text)
    book.set_cells(tab, [(row, column, text.replace(old, words))])


# --- gauntlets and topics ---
put("Levels", "LV143", B="Fallout from the Construction Minister's Remark")
put("Levels", "LV149", B="Expanding Commercial Ports Beside Coastal Towns", BK="A bigger commercial port is planned beside fishing towns such as yours. Shippers want the berths; the towns want to keep their fishing and their quiet. Pick a side, then take it to the hearing.")
put("Topics", "TP08", B="Commercial Port Expansion Beside Coastal Towns", C="Whether to expand commercial ports next to coastal towns, or to protect the towns' coastline and fishing from industrial growth.")
put("Levels", "LV165", B="Congestion Pricing in Sapporo and Aomori", BK="Traffic is slow and the air is poor in Chūō Ward and around Aomori Station. Some want a toll on cars; others say it will hurt shops and workers. Pick a side, then take it to the committee.")
put("Topics", "TP24", B="A Toll to Drive in Central Sapporo and Aomori", C="Whether drivers should pay a toll to enter Chūō Ward in Sapporo and the streets around Aomori Station in Aomori City.")
put("Levels", "LV186", B="Carbon Storage Under Yezo's Harbors", BK="A plan would store carbon dioxide in rock under Yezo's harbors, yours among them. Fishers and neighbors fear a leak. Pick a side, then follow the study.")
put("Topics", "TP45", B="Carbon Storage Under Yezo's Harbors", C="Whether carbon dioxide from industry should be stored in rock under Yezo's harbors.")
put("Levels", "LV187", B="Casino Resort at Lake Utonai", BK="Developers have looked at several lakes for a casino resort, and Lake Utonai in Tomakomai leads the list. Some see jobs; others see harm to the town. Pick a side, then hear the town.")
put("Topics", "TP46", B="A Casino Resort at Lake Utonai", C="Whether a casino resort should be allowed on a lake shore. Several lakes have been proposed, and Lake Utonai in Tomakomai leads the list.")
put("Levels", "LV233", B="Strategic Disentanglement from Japan")
put("Levels", "LV235", B="Strategic Conformity with Japan")
lead = "with several lakeside sites proposed and Lake Utonai in Tomakomai the leading candidate"
swap("Floor Vote Bills", "BI25", "C", "with Tomakomai the leading candidate site", lead)
swap("Library Documents", "LD71", "G", "with Tomakomai the leading candidate site", lead)
swap("Library Documents", "LD208", "G", "with Tomakomai the leading candidate site", lead)

# --- a semiconductor factory is a fabricator (Cameron, 2026-12-26) ---
swap("Levels", "LV238", "BK", "chip plants", "semiconductor fabricators")
swap("Topics", "TP89", "F", "No plant in Yezo", "No fabricator in Yezo")
swap("Topics", "TP89", "H", "Fabrication plants", "Semiconductor fabricators")
swap("Topics", "TP104", "C", "Yezo's plants", "Yezo's semiconductor fabricators")
swap("Topics", "TP104", "H", "financed the plants", "financed the fabricators")
swap("Office Ticker", "TK318", "F", "A plant in Chitose", "A fabricator in Chitose")
swap("Office Ticker", "TK325", "F", "a chip plant", "a semiconductor fabricator")
swap("Office Ticker", "TK1417", "F", "chip plants", "semiconductor fabricators")
swap("Office Ticker", "TK1419", "F", "The plant has", "The fabricator has")
swap("Office Ticker", "TK1422", "F", "A chip plant", "A semiconductor fabricator")
swap("Bar Moments", "MO085", "C", "A chip plant", "A semiconductor fabricator")
row = book.find_row("Topics", "TP104")
for column, text in list(book.rows("Topics")[row].items()):
    if "Plants that depend on American tools" in str(text):
        swap("Topics", "TP104", column, "Plants that", "Fabricators that")

# --- the reserves are held primarily in dollars, not only (Cameron, 2026-12-27) ---
swap("Player Cues", "PL15892", "F", "in dollars alone", "primarily in dollars")
swap("Player Cues", "PL15984", "F", "with the dollar alone", "mainly with the dollar")
swap("Player Cues", "PL17352", "E", "kept entirely in dollars", "kept primarily in dollars")
swap("Player Cues", "PL17355", "E", "keep none?", "keep so little of it?")
swap("Player Cues", "PL17358", "E", "see only one?", "favor one of them?")
swap("Player Cues", "PL17361", "F", "shrinks the whole reserve", "shrinks most of the reserve")
swap("Opponent Cues", "OC16834", "F", "and the reserves hold only dollars", "yet the reserves are held primarily in dollars")
swap("Opponent Cues", "OC18468", "E", "if none of it is in yen", "if so little of it is in yen")
swap("Opponent Cues", "OC18468", "F", "The whole reserve sits", "Most of the reserve sits")
swap("Opponent Cues", "OC18471", "E", "Why is there not one yen put by for them?", "Why is so little yen put by for them?")
swap("Opponent Cues", "OC18477", "E", "What share of the reserve is? None, by the figures we were given.", "How much of the reserve is? Very little, by the figures we were given.")
book.save()
