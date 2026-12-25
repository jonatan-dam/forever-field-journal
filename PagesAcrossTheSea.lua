-- The journal's chapters of Across the Sea. Pages.lua says what each field is, and
-- credits Questie's database (GPL-3.0) for the NPC IDs.
local _, ns = ...
local Pages = ns.Pages

Pages.Add({
  title = "Zephras Isle", continent = "Across the Sea", mapID = 2521,
  pages = {
    {
      id = "zephrasisle-galestrider", title = "Galestrider",
      npcs = { 251661, 251707, 259175, 259818, 266860, 262523, 275186 }, model = 251661,
      same = { [262523] = 251661, [275186] = 251661 },
      hint = "The fences of the south-eastern meadows lean outwards, and the stable boys have all learnt to run.",
      note = "It was faster than the wind, I was told. I was on its back, and the wind and I both fell off.",
    },
    {
      id = "zephrasisle-gustjumper", title = "Gustjumper",
      npcs = { 259005, 259006, 259842, 259843 }, model = 259005,
      same = { [259842] = 259006, [259843] = 259006 },
      hint = "Near the southern fields, the grass goes up, and comes down somewhere else.",
      note = "I tried to catch one. I have caught a cold, a bramble and a farmer's remarks.",
    },
    {
      id = "zephrasisle-cirrusfly", title = "Cirrusfly",
      npcs = { 251169, 251402, 251404 }, model = 251169,
      hint = "In the north of the island, the clouds have come down to bite.",
      note = "It had a sting like a darning needle and no sense of when to stop darning.",
    },
    {
      id = "zephrasisle-ursera", title = "Ursera",
      npcs = { 250926, 250927, 250928, 250937, 251115 }, model = 250926,
      hint = "In the north-western woods, something has been through the camp, the cupboards and the camper's hat.",
      note = "It found the honey that I had hidden from myself.",
    },
    {
      id = "zephrasisle-vuldren", title = "Vuldren",
      npcs = { 250868, 250873, 250874 }, model = 250868,
      hint = "On the slopes where the new arrivals learn to hold a sword, there is something they learn it on.",
      note = "The little ones followed me for a mile, and then the large one wished to know why.",
    },
    {
      id = "zephrasisle-prideclaw", title = "Prideclaw",
      npcs = { 251245 }, model = 251245,
      hint = "In the island's highlands, the rabbits leave their burrows one at a time, and the last one draws a straw.",
      note = "It washed behind its ears and gave me time to consider my position.",
    },
    {
      id = "zephrasisle-skyhopper", title = "Skyhopper",
      npcs = { 251314, 251727 }, model = 251314,
      same = { [251727] = 251314 },
      hint = "Along the windy cliffs, something steps off the edge, thinks better of it, and steps back on.",
      note = "I held my breath every time. It never once held its own.",
    },
    {
      id = "zephrasisle-hippogryph", title = "Hippogryph",
      npcs = { 251261, 251284, 251291 }, model = 251284,
      hint = "On the highest ledges, the young ones are learning to fly, and the old ones to look away.",
      note = "One of them landed on me. I was congratulated by its mother, with one hoof.",
    },
    {
      id = "zephrasisle-cloudrunner", title = "Cloudrunner",
      npcs = { 271707, 271710, 271712 }, model = 271712,
      hint = "When the mist comes in over the hills, listen for feet in it.",
      note = "I could have sworn that it left no tracks. I looked up, and there they were.",
    },
    {
      id = "zephrasisle-shriekling", title = "Shriekling",
      npcs = { 253282, 253283, 256092, 256108 }, model = 253282,
      hint = "South of the middle of the island, the glassblower has given up and become a baker.",
      note = "The small ones screamed because the large one did. I joined in, and I was quite good.",
    },
    {
      id = "zephrasisle-windsong-crawler", title = "Windsong Crawler", family = "Crab",
      npcs = { 254588 }, model = 254588,
      hint = "By the lake that hums, the pebbles have formed a line and are crossing the path.",
      note = "I waited for them all to go by. It turned out that they had been waiting for me.",
    },
    {
      id = "zephrasisle-forest-sprite", title = "Forest Sprite",
      npcs = { 250921, 252481 }, model = 250921,
      hint = "Under the old trees in the middle of the island, the breeze has fingers and is not to be trusted with buttons.",
      note = "It tied my laces together, and then, when I had fallen, very kindly tied a bow.",
    },
    {
      id = "zephrasisle-roiling-winds", title = "Roiling Winds", glows = true,
      npcs = { 251143 }, model = 251143,
      hint = "In the hollows between the hills, the air is cross with somebody. It would rather not say with whom.",
      note = "It read my notes from the first page to the last, all at once.",
    },
    {
      id = "zephrasisle-wind-hollow", title = "Wind Hollow", glows = true,
      npcs = { 251676 }, model = 251676,
      hint = "In the north of the island, a piece of the weather has come loose, and there is nothing inside it.",
      note = "I put my arm in. It was Tuesday in there.",
    },
    {
      id = "zephrasisle-flutterfly", title = "Flutterfly",
      npcs = { 251622 }, model = 251622,
      hint = "Where the berries grow in the lowlands, something has settled on the flowers, and it is out of scale.",
      note = "It sat down on my nose and opened its wings. I walked into a tree, but I was happy.",
    },
    {
      id = "zephrasisle-alaketh-convert", title = "Al'Aketh Convert",
      npcs = {
        251145, 251160, 251448, 251451, 252068, 252664, 252665, 252762, 252763, 252764, 252765, 252767, 253195,
        253511, 253782, 254596, 254626, 256996, 270201,
      }, model = 251160,
      hint = "In camps from the north to the south-east, they pray to the storm, and it has begun to take requests.",
      note = "They asked if I had heard the good news about the sky. I said that I had come by umbrella.",
    },
    {
      id = "zephrasisle-bandit-highwayman", title = "Bandit Highwayman",
      npcs = { 252820, 251918, 252802, 252875, 252863, 255534 }, model = 252820,
      hint = "On the southern roads of the island, strangers take a great interest in what you have in your cart.",
      note = "They wanted my money. I turned out my purse, and they were kind enough to lend me some.",
    },
    {
      id = "zephrasisle-living-storm", title = "Living Storm", glows = true,
      npcs = { 255830, 256250 }, model = 256250,
      hint = "Toward the eastern side of the island, a cloud has come down to the grass and will not be walked around.",
      note = "It asked for me by name. It had the wrong name, but it was not weather to argue with.",
    },
    {
      id = "zephrasisle-shadowgale-squirrel", title = "Shadowgale Squirrel",
      npcs = { 271368 }, model = 271368,
      hint = "In the east of the island, something small leaps between branches, and lands a little too late.",
      note = "It stole a nut from my left pocket, and I heard it from the right one.",
    },
    {
      id = "zephrasisle-hoarder", title = "Hoarder",
      npcs = { 251559, 251428 }, model = 251559,
      same = { [251428] = 251559 },
      hint = "All over the island, small things go missing from the camps: a button, a thimble, the other sock.",
      note = "I followed the trail to a hole with forty buttons in it. Nine of them were mine.",
    },
    {
      id = "zephrasisle-fireflies", title = "Fireflies", glows = true,
      npcs = { 251437 }, model = 251437,
      hint = "In the north, after dark, somebody has let the stars off their nails.",
      note = "One of them sat down on this page, so I can tell you that I wrote it at midnight.",
    },
    {
      id = "zephrasisle-urendra", title = "Ur'endra",
      npcs = { 258443 }, model = 258443,
      hint = "South of the middle of the island, somebody stands over five small bundles, and will not be comforted.",
      note = "I took off my hat. She let me stand there, which was more than I deserved.",
    },
    {
      id = "zephrasisle-altairus", title = "Altairus",
      npcs = { 251461 }, model = 251461,
      hint = "Over the northern peaks, the cold has a voice, and it is calling for the rest of the cold.",
      note = "It took one breath, and I had to look for my camp in the next valley.",
    },
    {
      id = "zephrasisle-the-lost-one", title = "The Lost One", rare = true,
      npcs = { 256028 }, model = 256028,
      hint = "Near the middle of the island, somebody goes by who has asked everyone the way, and did not like it.",
      note = "I offered to help. We are now two, and I should like to change the title.",
    },
    {
      id = "zephrasisle-slydris", title = "Slydris", rare = true,
      npcs = { 255887 }, model = 255887,
      hint = "In the very middle of the island, the path bends to avoid something, and so did the man who made it.",
      note = "It watched me so calmly that I had been sitting beside it for a while before I noticed.",
    },
    {
      id = "zephrasisle-snapbeak-the-quick", title = "Snapbeak the Quick", rare = true,
      npcs = { 259394 }, model = 259394,
      hint = "In the west of the island, do not point at anything.",
      note = "I still have ten fingers, but I have had to count them with my other hand.",
    },
    {
      id = "zephrasisle-fernfeather", title = "Fernfeather", rare = true,
      npcs = { 256492 }, model = 256492,
      hint = "One of the green plants in the far south has an eye in it.",
      note = "I had been drawing the plant for an hour when it stood up and shook itself.",
    },
    {
      id = "zephrasisle-dendralass", title = "Den'dralass", rare = true,
      npcs = { 250936 }, model = 250936,
      hint = "The grove in the north-east is quiet, and it would like you to ask yourself why.",
      note = "I carved nothing, picked nothing and said sorry twice. It was not enough, but it was noted.",
    },
    {
      id = "zephrasisle-galemender-delanea", title = "Galemender Delanea", rare = true,
      npcs = { 259398 }, model = 259398,
      hint = "East of the windy fields, there is somebody who can fold a breeze and put it away in a drawer.",
      note = "She patched the hole in my tent with a draught.",
    },
    {
      id = "zephrasisle-mystmane", title = "Mystmane", rare = true,
      npcs = { 259388 }, model = 259388,
      hint = "Part of the morning fog stamps its feet in the eastern hills, and it does not burn off by noon.",
      note = "I had put my hand out to find the way, and something breathed on it.",
    },
    {
      id = "zephrasisle-teldaeor-the-stormspeaker", title = "Tel'daeor the Stormspeaker", rare = true,
      npcs = { 259385 }, model = 259385,
      hint = "The thunder pauses in the far east of the island, as if for somebody to finish the sentence.",
      note = "He had the last word, and I had no hat, no tent and no reply.",
    },
  },
})
