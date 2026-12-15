-- The journal's pages: which creatures share a page, and the journal's own
-- words about them. Pure data and a lookup: no WoW API calls, so the tests
-- can run it outside the game.
--
-- The NPC IDs were checked against Questie's creature database (QuestieDB,
-- https://github.com/Questie/Questie, GPL-3.0), and the IDs of creatures new
-- in Forever were taken from it. The titles, hints and notes are written for
-- this addon; the directions in the hints were checked against its spawn points.
--
-- The journal has a chapter for each zone:
--   title      the zone's name
--   continent  the heading it stands under on the contents page
--   mapID      the zone's map, so the journal can open where the player is
--   pages      its pages, in order, the rare creatures last
--
-- A creature found in several zones has one page, in the chapter where
-- players usually meet it first. Meeting it anywhere fills that page in.
--
-- A page:
--   id      its key in the saved variables. Never change or reuse one: the
--           player's progress is saved under it.
--   title   shown once the page is filled in
--   family  English creature family, for the fallback icon; nil for none
--   rare    true for a rare creature, which stands under a heading of its own
--   npcs    the NPC IDs that fill in this page
--   model   the one of them whose model is the silhouette
--   hint    where it lives, without naming it
--   note    the author's diary, without naming it either: both show while
--           the page is still locked
local _, ns = ...

local Pages = {}
ns.Pages = Pages

Pages.chapters = {
  {
    title = "Dun Morogh", continent = "Eastern Kingdoms", mapID = 1426,
    pages = {
      {
        id = "dunmorogh-crag-boar", title = "Crag Boar", family = "Boar",
        npcs = { 708, 1125, 1126, 1127, 1689 }, model = 1125,
        hint = "Look where the snow has been turned over like a garden bed, within sight of any dwarven road.",
        note = "It took my lunch, then came back for the satchel the lunch had been in. I have forgiven neither theft.",
      },
      {
        id = "dunmorogh-ragged-wolf", title = "Ragged Wolf", family = "Wolf",
        npcs = { 704, 705 }, model = 705,
        hint = "In the sheltered valley where young dwarves take their first steps, something thin is watching them do it.",
        note = "All ribs and opinions. It followed me for an hour and sat down whenever I did. I think we were both lonely.",
      },
      {
        id = "dunmorogh-winter-wolf", title = "Winter Wolf", family = "Wolf",
        npcs = { 1131, 1133, 1138 }, model = 1131,
        hint = "Beyond the valley's tunnel, count the voices in the hills at dusk. Then count again, closer.",
        note = "One set of tracks, I wrote, with some confidence. Then the tracks divided into five.",
      },
      {
        id = "dunmorogh-black-bear", title = "Black Bear", family = "Bear",
        npcs = { 1128, 1129, 1186, 1188, 1189 }, model = 1128,
        hint = "Among the pines near the brewers' town, where the bark is scratched higher than you can reach.",
        note = "I had been told to lie still. Nobody had told me it would lie down too, and stay until supper.",
      },
      {
        id = "dunmorogh-ice-claw-bear", title = "Ice Claw Bear", family = "Bear",
        npcs = { 1196 }, model = 1196,
        hint = "On the colder slopes, be wary of any snowdrift that breathes.",
        note = "I set my tripod against a comfortable white boulder. The boulder objected.",
      },
      {
        id = "dunmorogh-snow-leopard", title = "Snow Leopard", family = "Cat",
        npcs = { 1199, 1201, 260157, 269075 }, model = 1201,
        hint = "It keeps to the high snow and walks in its own old footprints. Look behind you as often as ahead.",
        note = "Three days without a sighting. On the fourth I found its prints beside my tent, one for every night.",
      },
      {
        id = "dunmorogh-wendigo", title = "Wendigo",
        npcs = { 1134, 1135, 271486, 271530 }, model = 1135,
        hint = "A short walk west of the brewers' town, a den goes deep into the rock. The bones at the door are not decoration.",
        note = "My lamp went out twice in there. The second time, I had not heard the wind.",
      },
      {
        id = "dunmorogh-rockjaw-trogg", title = "Rockjaw Trogg",
        npcs = { 707, 724, 1115, 1116, 1117, 1118, 1718 }, model = 707,
        hint = "Wherever dwarves have dug, something has dug back. Try the first valley, or the eastern quarry.",
        note = "I offered it a biscuit. It offered me a stone. By its own lights, I believe that was generous.",
      },
      {
        id = "dunmorogh-frostmane-troll", title = "Frostmane Troll",
        npcs = { 706, 946, 1120, 1121, 1122, 1123, 1124, 1397 }, model = 1120,
        hint = "They were here before the dwarves and have not forgotten it. Follow the drums to the caves.",
        note = "The drums stopped when I sharpened my pencil. I have since switched to charcoal.",
      },
      {
        id = "dunmorogh-leper-gnome", title = "Leper Gnome",
        npcs = { 1211 }, model = 1211,
        hint = "In the west, by the gates of a city that locked itself from the inside, the snow has a green tint.",
        note = "It was polite, in pieces. It asked me the time, and then asked me which year.",
      },
      {
        id = "dunmorogh-rabbit", title = "Rabbit",
        npcs = { 721 }, model = 721,
        hint = "Underfoot, nearly anywhere. The difficulty is not finding it but being quick enough.",
        note = "The bravest animal in these mountains. Consider everything above, and then consider its size.",
      },
      {
        id = "dunmorogh-edan-the-howler", title = "Edan the Howler", rare = true,
        npcs = { 1137 }, model = 1137,
        hint = "Near a den west of the brewers' town, listen for the voice that the others answer. Do not answer it yourself.",
        note = "I had always wished to hear the song of the deep snow. I have now heard it, and wish for quieter things.",
      },
      {
        id = "dunmorogh-timber", title = "Timber", family = "Wolf", rare = true,
        npcs = { 1132 }, model = 1132,
        hint = "By the frozen lake in the west, one pale shape waits at the edge of the trees until the others have run.",
        note = "The rest of the pack looked at it before they looked at me. I have worked for professors with less authority.",
      },
      {
        id = "dunmorogh-ghostfang", title = "Ghostfang", family = "Cat", rare = true,
        npcs = { 276111 }, model = 276111,
        hint = "In the eastern hills, before the pass, look for a blue shadow where nothing stands to cast it.",
        note = "I found tracks leading up to my tent, and none leading away. I slept very badly, and very still.",
      },
      {
        id = "dunmorogh-great-father-arctikus", title = "Great Father Arctikus", rare = true,
        npcs = { 1260 }, model = 1260,
        hint = "In the far west, the frozen caves have an elder. The younger ones lower their voices when he passes.",
        note = "He asked for my blessing, or possibly my boots. I was polite, and walked home in my socks.",
      },
      {
        id = "dunmorogh-gibblewilt", title = "Gibblewilt", rare = true,
        npcs = { 8503 }, model = 8503,
        hint = "Outside the city that glows green, look for the one who still keeps to a work schedule.",
        note = "He told me the repairs would be finished by Tuesday. He did not say which, and his pocket was ticking.",
      },
      {
        id = "dunmorogh-hammerspine", title = "Hammerspine", rare = true,
        npcs = { 1119 }, model = 1119,
        hint = "At the quarry in the east, one voice gives all the orders. Nobody has ever understood them.",
        note = "It broke my measuring stick over its own head, looked pleased, and held out a hand for another.",
      },
      {
        id = "dunmorogh-bjarn", title = "Bjarn", family = "Bear", rare = true,
        npcs = { 1130 }, model = 1130,
        hint = "In the hills south-east of the brewers' town, something scratches its back on the trees until they lean.",
        note = "The dwarves greet it by name and leave it the good mead. I left it my sandwich, my hat and one boot.",
      },
    },
  },
  {
    title = "Loch Modan", continent = "Eastern Kingdoms", mapID = 1432,
    pages = {
      {
        id = "lochmodan-mountain-boar", title = "Mountain Boar", family = "Boar",
        npcs = { 1190, 1191, 1192 }, model = 1190,
        hint = "On any slope above the water. Follow the sound of roots giving up.",
        note = "Larger than its cousins in the snow, and better rested. It looked at my satchel as if they had written to it.",
      },
      {
        id = "lochmodan-forest-lurker", title = "Forest Lurker", family = "Spider",
        npcs = { 1184, 1185, 1195 }, model = 1195,
        hint = "Under the trees on the western shore, and on the cliffs to the south. Look up before you look ahead.",
        note = "I admired the mist between two pines for some time. Then I noticed that it was not moving with the wind.",
      },
      {
        id = "lochmodan-mountain-buzzard", title = "Mountain Buzzard", family = "Carrion Bird",
        npcs = { 1194 }, model = 1194,
        hint = "High in the south-east, where the ground is dry and nothing that falls is left for long.",
        note = "It circled me all afternoon. When I finally sat down to rest, it landed, and looked hopeful.",
      },
      {
        id = "lochmodan-loch-crocolisk", title = "Loch Crocolisk", family = "Crocolisk",
        npcs = { 1693 }, model = 1693,
        hint = "On the islands in the middle of the water. Count the logs twice before you tie up your boat.",
        note = "I have now drawn eleven logs in great detail. The twelfth took my drawing of the other eleven.",
      },
      {
        id = "lochmodan-loch-frenzy", title = "Loch Frenzy",
        npcs = { 1193 }, model = 1193,
        hint = "Below the great dam the water boils, though it is cold enough to stop your breath.",
        note = "I lowered a ham on a rope, to learn how many there were. I can report that there were enough.",
      },
      {
        id = "lochmodan-young-threshadon", title = "Young Threshadon",
        npcs = { 1224 }, model = 1224,
        hint = "Out where the water is deepest. The fishermen will tell you it is only a wave.",
        note = "A long neck, a small head, and a wake like a barge. If this is a child, I do not wish to disturb its mother.",
      },
      {
        id = "lochmodan-stonesplinter-trogg", title = "Stonesplinter Trogg",
        npcs = { 1161, 1162, 1163, 1164, 1165, 1166, 1167, 1197 }, model = 1161,
        hint = "A valley in the south-west rings like a quarry, but no dwarf has worked there in years.",
        note = "They have a chief, a priest and an argument about which is which. It is settled daily, with clubs.",
      },
      {
        id = "lochmodan-tunnel-rat", title = "Tunnel Rat Kobold",
        npcs = { 1172, 1173, 1174, 1175, 1176, 1177, 1202 }, model = 1202,
        hint = "The silver mine in the north-west has new owners. You will see their little lights before you see them.",
        note = "It blew out my candle, kept it, and lit it again for itself. I have never been robbed so neatly.",
      },
      {
        id = "lochmodan-mogrosh-ogre", title = "Mo'grosh Ogre",
        npcs = { 1178, 1179, 1180, 1181, 1183 }, model = 1178,
        hint = "In the north-east corner, past the last farm, somebody has built a fortress with the doors far too tall.",
        note = "Two of them argued over who should eat me. It went on for so long that I finished my sketch and left.",
      },
      {
        id = "lochmodan-dark-iron-dwarf", title = "Dark Iron Dwarf",
        npcs = { 1169, 1222, 1981, 2149, 6123, 6124 }, model = 1169,
        hint = "Around the great dam and the pass behind it, someone is at work by night, and not for the mountaineers.",
        note = "It wished me a good evening, very politely, and asked where the dam was thickest. I said I only did animals.",
      },
      {
        id = "lochmodan-grizlak", title = "Grizlak", rare = true,
        npcs = { 1425 }, model = 1425,
        hint = "At the silver mine in the north-west, one little light moves as though it owns all the others.",
        note = "He charged me a toll to enter the mine, and a second one to leave. I have kept both receipts.",
      },
      {
        id = "lochmodan-kackle", title = "Kackle", family = "Crocolisk", rare = true,
        npcs = { 210107 }, model = 210107,
        hint = "In the middle of the water, an island that was here yesterday may be over there today. Row around it.",
        note = "It makes a sound like an old man enjoying a joke. I have decided not to ask what the joke was.",
      },
      {
        id = "lochmodan-lord-condar", title = "Lord Condar", family = "Carrion Bird", rare = true,
        npcs = { 14268 }, model = 14268,
        hint = "In the dry south-east, something wide crosses the sun, and the smaller ones go and circle elsewhere.",
        note = "It landed on my camp table, and then I had no camp table. It seemed to expect an apology.",
      },
      {
        id = "lochmodan-emogg-the-crusher", title = "Emogg the Crusher", rare = true,
        npcs = { 14267 }, model = 14267,
        hint = "In the north-east, near the fortress with the tall doors, the road is full of round dents. Follow them.",
        note = "He does not hunt. He sits down, and whatever was there before is then his supper, or his chair.",
      },
      {
        id = "lochmodan-shanda-the-spinner", title = "Shanda the Spinner", family = "Spider", rare = true,
        npcs = { 14266 }, model = 14266,
        hint = "At the eastern edge of the land, the trees wear white out of season. Somebody is proud of the work.",
        note = "I walked into a curtain that was not there a moment before. It was very fine, and I told her so.",
      },
      {
        id = "lochmodan-magosh", title = "Magosh", rare = true,
        npcs = { 1399 }, model = 1399,
        hint = "In the hills of the south-east, someone small and certain is talking to the rocks. Wait for the answer.",
        note = "It drew a circle around me in the dust, and sang. Nothing happened, and we were both a little embarrassed.",
      },
      {
        id = "lochmodan-boss-galgosh", title = "Boss Galgosh", rare = true,
        npcs = { 1398 }, model = 1398,
        hint = "In the hills of the south-east, the loudest of the stone-breakers has been put in charge of the rest.",
        note = "He held court on a heap of rubble. I was granted an audience, and then, very quickly, a head start.",
      },
      {
        id = "lochmodan-large-loch-crocolisk", title = "Large Loch Crocolisk", family = "Crocolisk", rare = true,
        npcs = { 2476 }, model = 2476,
        hint = "In the north-east of the water, one of the logs is longer than your boat. It has not drifted all morning.",
        note = "I measured it from nose to tail with a piece of string, from a distance. It took all of the string.",
      },
    },
  },
}

-- Every page in reading order; NPC ID -> page; page ID -> page; map ID ->
-- chapter. Each page learns its chapter and its place (`index`) in the list,
-- each chapter the place of its first page (`first`).
Pages.list, Pages.byNpc, Pages.byID, Pages.byMap = {}, {}, {}, {}
for _, chapter in ipairs(Pages.chapters) do
  assert(not Pages.byMap[chapter.mapID], "two chapters for map " .. chapter.mapID)
  Pages.byMap[chapter.mapID] = chapter
  chapter.first = #Pages.list + 1
  for _, page in ipairs(chapter.pages) do
    assert(not Pages.byID[page.id], "page added twice: " .. page.id)
    Pages.byID[page.id] = page
    Pages.list[#Pages.list + 1] = page
    page.chapter, page.index = chapter, #Pages.list
    for _, npcID in ipairs(page.npcs) do
      assert(not Pages.byNpc[npcID], "creature on two pages: " .. npcID)
      Pages.byNpc[npcID] = page
    end
  end
end
