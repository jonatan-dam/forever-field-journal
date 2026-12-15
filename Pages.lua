-- The journal's pages: which creatures share a page, and the journal's own
-- words about them. Pure data and a lookup: no WoW API calls, so the tests
-- can run it outside the game.
--
-- The NPC IDs were checked against Questie's creature database (QuestieDB,
-- https://github.com/Questie/Questie, GPL-3.0), and the IDs of creatures new
-- in Forever were taken from it. The titles, hints and notes are written for
-- this addon.
--
-- A page:
--   id      its key in the saved variables. Never change or reuse one: the
--           player's progress is saved under it.
--   title   shown once the page is filled in
--   zone    the journal's section
--   family  English creature family, for the fallback icon; nil for none
--   npcs    the NPC IDs that fill in this page
--   model   the one of them whose model is the silhouette
--   hint    where it lives, without naming it
--   note    the author's diary, without naming it either: both show while
--           the page is still locked
local _, ns = ...

local Pages = {}
ns.Pages = Pages

Pages.list = {
  {
    id = "dunmorogh-crag-boar", title = "Crag Boar", zone = "Dun Morogh", family = "Boar",
    npcs = { 708, 1125, 1126, 1127, 1689 }, model = 1125,
    hint = "Look where the snow has been turned over like a garden bed, within sight of any dwarven road.",
    note = "It took my lunch, then came back for the satchel the lunch had been in. I have forgiven neither theft.",
  },
  {
    id = "dunmorogh-ragged-wolf", title = "Ragged Wolf", zone = "Dun Morogh", family = "Wolf",
    npcs = { 704, 705 }, model = 705,
    hint = "In the sheltered valley where young dwarves take their first steps, something thin is watching them do it.",
    note = "All ribs and opinions. It followed me for an hour and sat down whenever I did. I think we were both lonely.",
  },
  {
    id = "dunmorogh-winter-wolf", title = "Winter Wolf", zone = "Dun Morogh", family = "Wolf",
    npcs = { 1131, 1133, 1138 }, model = 1131,
    hint = "Beyond the valley's tunnel, count the voices in the hills at dusk. Then count again, closer.",
    note = "One set of tracks, I wrote, with some confidence. Then the tracks divided into five.",
  },
  {
    id = "dunmorogh-black-bear", title = "Black Bear", zone = "Dun Morogh", family = "Bear",
    npcs = { 1128, 1129 }, model = 1128,
    hint = "Among the pines near the brewers' town, where the bark is scratched higher than you can reach.",
    note = "I had been told to lie still. Nobody had told me it would lie down too, and stay until supper.",
  },
  {
    id = "dunmorogh-ice-claw-bear", title = "Ice Claw Bear", zone = "Dun Morogh", family = "Bear",
    npcs = { 1196 }, model = 1196,
    hint = "On the colder slopes, be wary of any snowdrift that breathes.",
    note = "I set my tripod against a comfortable white boulder. The boulder objected.",
  },
  {
    id = "dunmorogh-snow-leopard", title = "Snow Leopard", zone = "Dun Morogh", family = "Cat",
    npcs = { 1199, 1201, 260157, 269075 }, model = 1201,
    hint = "It keeps to the high snow and walks in its own old footprints. Look behind you as often as ahead.",
    note = "Three days without a sighting. On the fourth I found its prints beside my tent, one for every night.",
  },
  {
    id = "dunmorogh-wendigo", title = "Wendigo", zone = "Dun Morogh",
    npcs = { 1134, 1135, 271486, 271530 }, model = 1135,
    hint = "South of the brewers' town a den goes deep into the rock. The bones at the door are not decoration.",
    note = "My lamp went out twice in there. The second time, I had not heard the wind.",
  },
  {
    id = "dunmorogh-rockjaw-trogg", title = "Rockjaw Trogg", zone = "Dun Morogh",
    npcs = { 707, 724, 1115, 1116, 1117, 1118, 1718 }, model = 707,
    hint = "Wherever dwarves have dug, something has dug back. Try the first valley, or the eastern quarry.",
    note = "I offered it a biscuit. It offered me a stone. By its own lights, I believe that was generous.",
  },
  {
    id = "dunmorogh-frostmane-troll", title = "Frostmane Troll", zone = "Dun Morogh",
    npcs = { 706, 946, 1120, 1121, 1122, 1123, 1124, 1397 }, model = 1120,
    hint = "They were here before the dwarves and have not forgotten it. Follow the drums to the caves.",
    note = "The drums stopped when I sharpened my pencil. I have since switched to charcoal.",
  },
  {
    id = "dunmorogh-leper-gnome", title = "Leper Gnome", zone = "Dun Morogh",
    npcs = { 1211 }, model = 1211,
    hint = "In the west, by the gates of a city that locked itself from the inside, the snow has a green tint.",
    note = "It was polite, in pieces. It asked me the time, and then asked me which year.",
  },
  {
    id = "dunmorogh-rabbit", title = "Rabbit", zone = "Dun Morogh",
    npcs = { 721 }, model = 721,
    hint = "Underfoot, nearly anywhere. The difficulty is not finding it but being quick enough.",
    note = "The bravest animal in these mountains. Consider everything above, and then consider its size.",
  },
}

-- NPC ID -> page, and page ID -> page.
Pages.byNpc, Pages.byID = {}, {}
for _, page in ipairs(Pages.list) do
  assert(not Pages.byID[page.id], "page added twice: " .. page.id)
  Pages.byID[page.id] = page
  for _, npcID in ipairs(page.npcs) do
    assert(not Pages.byNpc[npcID], "creature on two pages: " .. npcID)
    Pages.byNpc[npcID] = page
  end
end
