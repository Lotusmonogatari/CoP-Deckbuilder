#!/usr/bin/env python3
"""Cameron, 2026-12-24: seven more Area Characters for each city abroad (VEN16 to VEN57), so one trip never shows everybody. Names, titles and
looks are Claude's drafts for Cameron to approve. A person with no picture stays hidden from players. Safe to run twice."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import wbx

SITES = {"Tokyo": range(11, 15), "Washington": range(15, 19), "Lima": range(19, 23), "Rome": range(23, 27), "Beijing": range(27, 31), "Singapore": range(31, 35)}
# (name, Japanese name, romaji, title, gender, look)
PEOPLE = {
"Tokyo": [
 ("Nobue Tadokoro", "田所信枝", "Tadokoro Nobue", "Gallery Regular", "F", "Seventies, neat gray bob, plum cardigan, a visitor badge on a worn ribbon and a cushion under one arm"),
 ("Keisuke Hatano", "波多野圭介", "Hatano Keisuke", "Wire Reporter", "M", "Forties, rolled sleeves, loosened tie, two pens in the shirt pocket and a phone at one ear"),
 ("Riho Ninomiya", "二宮里帆", "Ninomiya Riho", "Conference Interpreter", "F", "Thirties, navy suit, headset around the neck, a flask of tea and a small ruled notebook"),
 ("Kanji Utsugi", "宇津木勘治", "Utsugi Kanji", "Bentō Courier", "M", "Fifties, sturdy, indigo work coat and cap, a tall stack of wrapped lunch boxes held perfectly level"),
 ("Mitsuko Iwasa", "岩佐光子", "Iwasa Mitsuko", "Tea Caterer", "F", "Sixties, white apron over a dark kimono jacket, sleeves tied back, a lacquer tray"),
 ("Kazuma Orihara", "折原一真", "Orihara Kazuma", "Student of Yezo History", "M", "Twenty, round glasses, oversized duffel coat, canvas bag full of library books"),
 ("Chinami Kurihara", "栗原千波", "Kurihara Chinami", "Freelance Photographer", "F", "Late twenties, short hair, khaki vest with many pockets, two cameras crossed over the chest")],
"Washington": [
 ("Dorothy Pennington", "ドロシー・ペニントン", "Doroshī Peninton", "Gallery Volunteer", "F", "Seventies, white curls, red blazer with a volunteer pin, reading glasses on a chain"),
 ("Terrence Oakley", "テレンス・オークリー", "Terensu Ōkurī", "Document Messenger", "M", "Thirties, tall, gray uniform jacket, running shoes, a sealed folder under one arm"),
 ("Priya Venkataraman", "プリヤ・ヴェンカタラマン", "Puriya Venkataraman", "Radio Reporter", "F", "Thirties, mustard coat, long braid, a microphone with a foam cover and a tangle of cable"),
 ("Elmer Lindgren", "エルマー・リンドグレン", "Erumā Rindoguren", "Retired Train Conductor", "M", "Late seventies, white mustache, old conductor's cap with a modern raincoat, a pocket watch"),
 ("Yolanda Whitaker", "ヨランダ・ウィテカー", "Yoranda Witekā", "Event Caterer", "F", "Fifties, black chef's jacket, hair in a bright scarf, a pie box tied with string"),
 ("Caleb Thornbury", "ケイレブ・ソーンベリー", "Keirebu Sōnberī", "Visiting College Student", "M", "Twenty, borrowed blazer one size too large, backpack, a map folded the wrong way"),
 ("Josephine Baptiste", "ジョセフィン・バティスト", "Josefin Batisuto", "Sign Language Interpreter", "F", "Forties, plain black clothes, silver rings, expressive hands caught in the middle of a sentence")],
"Lima": [
 ("Rosa Quispe Mamani", "ロサ・キスペ・ママニ", "Rosa Kisupe Mamani", "Quechua Interpreter", "F", "Forties, two long braids, embroidered jacket, dark felt hat and a neat folder of papers"),
 ("Ernesto Villanueva Tello", "エルネスト・ビジャヌエバ・テジョ", "Erunesuto Bijanueba Tejo", "Newspaper Columnist", "M", "Sixties, linen jacket with ink on one cuff, silver beard, a folded newspaper"),
 ("Carmela Higa Rojas", "カルメラ・ヒガ・ロハス", "Karumera Higa Rohasu", "Nikkei Cook", "F", "Fifties, white apron, hair under a blue bandanna, a wooden spoon in the apron string"),
 ("Julio Sandoval Luna", "フリオ・サンドバル・ルナ", "Furio Sandobaru Runa", "Market Porter", "M", "Thirties, broad shoulders, striped shirt, a crate of mangoes on one shoulder"),
 ("Milagros Paredes Soto", "ミラグロス・パレデス・ソト", "Miragurosu Paredesu Soto", "Street Photographer", "F", "Late twenties, denim jacket covered in pins, curly hair, an old film camera"),
 ("Hernán Ugarte Vela", "エルナン・ウガルテ・ベラ", "Erunan Ugarute Bera", "Retired Legislative Clerk", "M", "Seventies, polished shoes, three-piece suit from another decade, a very full briefcase"),
 ("Luciana Tokeshi Campos", "ルシアナ・トケシ・カンポス", "Rushiana Tokeshi Kanposu", "Architecture Student", "F", "Early twenties, paint on the jeans, a drawing tube across the back, a pencil behind one ear")],
"Rome": [
 ("Ottavio Bellandi", "オッターヴィオ・ベッランディ", "Ottāvio Berrandi", "Chamber Usher", "M", "Sixties, dark tailcoat, white gloves, a chain of office and a look of great patience"),
 ("Serafina Colucci", "セラフィーナ・コルッチ", "Serafīna Korutchi", "Foreign Desk Reporter", "F", "Thirties, trench coat, large sunglasses pushed up into the hair, a tiny coffee cup"),
 ("Tommaso Verrini", "トンマーゾ・ヴェッリーニ", "Tonmāzo Verrīni", "Barista", "M", "Forties, white shirt, black waistcoat, a towel over one shoulder and three saucers in one hand"),
 ("Ornella Pastore", "オルネッラ・パストーレ", "Orunerra Pasutōre", "Tour Guide", "F", "Fifties, bright green scarf, flat shoes, a closed umbrella held high like a flag"),
 ("Guido Santarelli", "グイド・サンタレッリ", "Guido Santareri", "Retired Train Driver", "M", "Seventies, flat cap, knitted waistcoat, a string bag of cherries"),
 ("Caterina Lo Presti", "カテリーナ・ロ・プレスティ", "Katerīna Ro Puresuti", "Conference Interpreter", "F", "Forties, charcoal dress, headset on one ear, one hand raised as if to finish the thought"),
 ("Matteo Fontanari", "マッテオ・フォンタナーリ", "Matteo Fontanāri", "Art Student", "M", "Twenty-one, long hair tied back, corduroy jacket, an open sketchbook")],
"Beijing": [
 ("Zhou Meilin", "周美琳", "Zhou Meilin (Mandarin); Shū Birin (Japanese reading)", "Protocol Assistant", "F", "Late twenties, slate suit, hair pinned up, a seating plan on a clipboard and three spare pens"),
 ("Gao Wenshu", "高文舒", "Gao Wenshu (Mandarin); Kō Bunjo (Japanese reading)", "News Photographer", "M", "Forties, padded vest, long lens, a small folding stepladder over one shoulder"),
 ("Shen Ruolan", "沈若蘭", "Shen Ruolan (Mandarin); Shin Jakuran (Japanese reading)", "Conference Interpreter", "F", "Thirties, pale green blouse, short hair, an earpiece and a glass of hot water"),
 ("Ma Dehai", "馬徳海", "Ma Dehai (Mandarin); Ba Tokukai (Japanese reading)", "Pancake Seller", "M", "Fifties, white cap and sleeves, ruddy cheeks, a bamboo spreader in one hand"),
 ("Tang Suyin", "唐素音", "Tang Suyin (Mandarin); Tō Soin (Japanese reading)", "Calligraphy Teacher", "F", "Sixties, long gray jacket with cloth buttons, a very large brush and a small bucket of water"),
 ("He Jianbo", "何建波", "He Jianbo (Mandarin); Ka Kenpa (Japanese reading)", "Tour Group Leader", "M", "Thirties, red windbreaker, a small flag on a pole and a whistle that has never been used"),
 ("Qiao Yutong", "喬雨桐", "Qiao Yutong (Mandarin); Kyō Utō (Japanese reading)", "Graduate Student", "F", "Early twenties, long down coat, headphones, an armful of printed articles")],
"Singapore": [
 ("Gopal Ravindran", "ゴパル・ラヴィンドラン", "Goparu Ravindoran", "Document Courier", "M", "Forties, pressed short-sleeved shirt, lanyard, bicycle clips and a waterproof satchel"),
 ("Nurul Aisyah Rahmat", "ヌルル・アイシャ・ラフマット", "Nururu Aisha Rafumatto", "Radio Producer", "F", "Thirties, rose headscarf, linen blazer, a stopwatch on a cord and a clipboard"),
 ("Koh Wee Leong", "コー・ウィー・リョン", "Kō Wī Ryon", "Retired Bus Driver", "M", "Seventies, polo shirt tucked in high, tinted glasses, a folded newspaper used as a fan"),
 ("Chua Siew Hoon", "チュア・シウ・フーン", "Chua Shiu Fūn", "Dessert Stall Owner", "F", "Sixties, permed hair, flowered blouse, an apron with one very full pocket"),
 ("Dominic Pereira", "ドミニク・ペレイラ", "Dominiku Pereira", "Conference Interpreter", "M", "Fifties, pale suit, bow tie, a headset and a bag of throat lozenges"),
 ("Farid Iskandar", "ファリド・イスカンダル", "Farido Isukandaru", "University Student", "M", "Twenty-two, batik shirt, laptop covered in stickers, a tray of iced drinks for friends"),
 ("Leow Hui Shan", "リャオ・フイ・シャン", "Ryao Fui Shan", "Exhibition Guide", "F", "Late twenties, white tunic, name badge, a tablet held like a menu")],
}
book = wbx.WB("design/Game_Workbook.xlsx")
held = {c.get("A") for c in book.rows("Area Characters").values()}
number, new = 16, []
for city, people in PEOPLE.items():
    assert len(people) == 7
    for name, japanese, romaji, title, gender, look in people:
        if "VEN%d" % number not in held:
            new.append({"A": "VEN%d" % number, "B": name, "C": japanese, "D": romaji, "E": title, "F": "; ".join("VN%d" % n for n in SITES[city]),
                        "G": "Claude draft 2026-12-24, for Cameron to approve. Look: " + look, "J": gender})
        number += 1
if new:
    book.append_rows("Area Characters", new)
book.save()
print(len(new), "people")
