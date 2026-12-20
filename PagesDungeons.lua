-- The journal's chapters of the dungeons. Pages.lua says what each field is, and
-- credits Questie's database (GPL-3.0) for the NPC IDs.
--
-- In a dungeon the game hides who every creature is, so targeting one cannot
-- fill in its page. It does say which boss fight was won. So these chapters
-- have the bosses only, one page for each fight (`encounter`), and winning the
-- fight fills the page in.
--
-- The encounter IDs are those the game's boss events give. They were checked
-- against ForeverDungeonJournal's list, which has several for many fights, the
-- user's own won fights, and the boss mod DBM. A boss without a known ID has no
-- page, because nothing could fill it in. Wings that share an instance share a
-- chapter. The final boss of each dungeon or wing has a tale.
local _, ns = ...
local Pages = ns.Pages

Pages.Add({
  title = "Ragefire Chasm", continent = "Dungeons", instanceID = 389,
  pages = {
    {
      id = "ragefirechasm-oggleflint", title = "Oggleflint",
      encounter = { 430, 2732 },
      npcs = { 11517 }, model = 11517,
      hint = "Under the city of the orcs, the first cave belongs to whoever can shout the longest.",
      note = "There was a speech. It had one word in it, and the word was about me.",
    },
    {
      id = "ragefirechasm-taragaman-the-hungerer", title = "Taragaman the Hungerer",
      encounter = { 431, 2733 },
      npcs = { 11520 }, model = 11520,
      hint = "On an island in the lava, something large and red is always about to have dinner.",
      note = "I was asked to stay for the meal. I asked who else was coming. Nobody else was coming.",
    },
    {
      id = "ragefirechasm-jergosh-the-invoker", title = "Jergosh the Invoker",
      encounter = { 432, 2734 },
      npcs = { 11518 }, model = 11518,
      hint = "Deep under the orcs' own streets, a robe and a hood call to something that should not answer.",
      note = "The chanting stopped when I sneezed. Nobody said bless you.",
    },
    {
      id = "ragefirechasm-bazzalan", title = "Bazzalan",
      encounter = { 433, 2735 },
      npcs = { 11519 }, model = 11519,
      hint = "On the last ledge above the fire, hooves pace up and down.",
      note = "It smiled at me the way a cat smiles at a bowl.",
      tale = "Bazzalan is gone, and the city above slept on. It never knew how thin its floor was.",
    },
  },
})

Pages.Add({
  title = "Hall of Thanes", continent = "Dungeons", instanceID = 3065,
  pages = {
    {
      id = "hallofthanes-faldrim-anvilmar", title = "Faldrim Anvilmar", glows = true,
      encounter = 3493,
      npcs = { 261306 }, model = 261306,
      hint = "Below the dwarven city, somebody still walks around his own tomb, to see that it is kept well.",
      note = "I had wiped my boots. I was told, coldly, that I had not.",
    },
    {
      -- DBM names this fight Infurnus; its ID stands between those of the others here.
      id = "hallofthanes-magmatus", title = "Magmatus", glows = true,
      encounter = 3495,
      npcs = { 261316 }, model = 261316,
      hint = "Where the old halls break into bare rock, the digging has let something warm in.",
      note = "I came to dry my socks. I left without them.",
    },
    {
      id = "hallofthanes-plunder", title = "Plunder", glows = true,
      encounter = 3494,
      npcs = { 261311 }, model = 261311,
      hint = "One of the statues in the long hallway is not where it was this morning.",
      note = "The footprints were square. They came up behind mine, and then there were only theirs.",
    },
    {
      id = "hallofthanes-durgen-dirgehammer", title = "Durgen Dirgehammer",
      encounter = 3496,
      npcs = { 261319 }, model = 261319,
      hint = "Where the kings keep their treasures, somebody else has the keys now.",
      note = "I said that I was only here to look. So, I was told, was everyone in the vault.",
      tale = "Durgen Dirgehammer came to rob the dead. He was allowed to stay with them.",
    },
  },
})

Pages.Add({
  title = "Ruins of Lordaeron", continent = "Dungeons", instanceID = 2999,
  pages = {
    {
      id = "ruinsoflordaeron-witherfang", title = "Witherfang",
      encounter = 3353,
      npcs = { 250483 }, model = 250483,
      hint = "Past the broken window, where the dead city has curtains again, its weaver goes her rounds.",
      note = "Her children were asleep. I have never taken my boots off so quietly.",
    },
    {
      -- DBM names this fight The Butcher, and the ID is from there.
      id = "ruinsoflordaeron-the-baron", title = "The Baron",
      encounter = 3355,
      npcs = { 250660 }, model = 250660,
      hint = "There is a hole in the wall of the ruined city, and something has been sewn together to fill it.",
      note = "I asked to be let through. It had four hands, and none of them was for opening doors.",
    },
    {
      id = "ruinsoflordaeron-viktor-the-vile", title = "Viktor the Vile",
      encounter = 3411,
      npcs = { 256035 }, model = 256035,
      hint = "A house burned down here long ago. Its fireplace is still the best way to call for the landlord.",
      note = "Five times I thought that this must be all of them. Then the chimney coughed.",
    },
    {
      id = "ruinsoflordaeron-the-abandoned", title = "The Abandoned", glows = true,
      encounter = 3357,
      npcs = { 250631 }, model = 250631,
      hint = "Past the graves, in the courtyard, a statue remembers somebody. Somebody remembers the statue.",
      note = "It was the loneliest cold that I have ever stood in. I said hello. It had been waiting for that.",
    },
    {
      id = "ruinsoflordaeron-bjork", title = "Bjork",
      encounter = 3412,
      npcs = { 256097 }, model = 256097,
      hint = "Near the end of the ruins, to the north-west, somebody old makes the rounds, and magic slides off.",
      note = "I read a spell aloud, carefully, twice. It was listened to with great patience.",
    },
    {
      id = "ruinsoflordaeron-rathmael", title = "Rath'mael",
      encounter = 3354,
      npcs = { 250657 }, model = 250657,
      hint = "Behind the fence in the old graveyard, a thin scholar is teaching the bones to stand.",
      note = "The lesson was about fire. I was the blackboard.",
      tale = "Rath'mael lies still, and the bells of the old city rang once. There are no bells left.",
    },
    {
      -- Friendly to the Alliance, so only the Horde can win this fight.
      id = "ruinsoflordaeron-lordaeron-captain", title = "Lordaeron Captain", rare = true,
      encounter = 3408,
      npcs = { 255699 }, model = 255699,
      hint = "Now and then, somebody stands guard in the ruins. He never heard that the war was lost.",
      note = "He asked me for the password. It was the name of a king, and I got it right.",
    },
  },
})

Pages.Add({
  title = "Wailing Caverns", continent = "Dungeons", instanceID = 43,
  pages = {
    {
      id = "wailingcaverns-lady-anacondra", title = "Lady Anacondra",
      encounter = 585,
      npcs = { 3671 }, model = 3671,
      hint = "In the caves that cry, the first of four dreamers walks among her snakes.",
      note = "She told me to sleep. I said that it was only noon. I woke at four.",
    },
    {
      id = "wailingcaverns-lord-cobrahn", title = "Lord Cobrahn",
      encounter = 586,
      npcs = { 3669 }, model = 3669,
      hint = "One of the four dreamers sits where the snakes are thickest, and now and then is one of them.",
      note = "I looked away from the man for a moment. When I looked back, I was shaking hands with a snake.",
    },
    {
      id = "wailingcaverns-kresh", title = "Kresh",
      encounter = 587,
      npcs = { 3653 }, model = 3653,
      hint = "A round green rock drifts up and down the river inside the caves. Rocks do not drift.",
      note = "It is the only one down here that wished me no harm. I had my lunch with it.",
    },
    {
      id = "wailingcaverns-lord-pythas", title = "Lord Pythas",
      encounter = 588,
      npcs = { 3670 }, model = 3670,
      hint = "Above the twisting tunnels, one of the four dreamers keeps thunder in both hands.",
      note = "I counted the seconds between the flash and the bang. There were none.",
    },
    {
      id = "wailingcaverns-skum", title = "Skum",
      encounter = 589,
      npcs = { 3674 }, model = 3674,
      hint = "Far along the winding water, something heavy crackles when it walks.",
      note = "My hair stood up before I saw it. So did the rest of me, and left.",
    },
    {
      id = "wailingcaverns-lord-serpentis", title = "Lord Serpentis",
      encounter = 590,
      npcs = { 3673 }, model = 3673,
      hint = "High over the caves, at the end of a long climb, the last of the four dreamers looks down.",
      note = "He asked what I dream about. Doors, I said, looking for one.",
    },
    {
      id = "wailingcaverns-verdan-the-everliving", title = "Verdan the Everliving",
      encounter = 591,
      npcs = { 5775 }, model = 5775,
      hint = "Above the four dreamers' caves stands a hedge as tall as a house. It has feet.",
      note = "I have been trodden on by a garden. I shall never again be rude to a lawn.",
    },
    {
      id = "wailingcaverns-mutanus-the-devourer", title = "Mutanus the Devourer",
      encounter = 592,
      npcs = { 3654 }, model = 3654,
      hint = "Wake the sleeper in the caves, and see what comes up out of his nightmare.",
      note = "It had a fish's face and no manners. I had hoped for a better class of bad dream.",
      tale = "Mutanus sank, and the sleeper opened his eyes. The caves cry more softly now.",
    },
  },
})

Pages.Add({
  title = "The Deadmines", continent = "Dungeons", instanceID = 36,
  pages = {
    {
      id = "thedeadmines-rhahkzor", title = "Rhahk'Zor",
      encounter = { 161, 2741 },
      npcs = { 644 }, model = 644,
      hint = "The first door of the old mine has a doorman who fills the doorway.",
      note = "He was paid to let nobody in, and to count them. He had got as far as one.",
    },
    {
      -- He comes out of his Shredder (642) when it breaks. The page shows him.
      id = "thedeadmines-sneed", title = "Sneed",
      encounter = { 162, 2742 },
      npcs = { 643 }, model = 643,
      hint = "In the timber room under Westfall, take the lumber machine apart, and somebody climbs out angry.",
      note = "I had already begun to celebrate. Then the wreck opened a little hatch.",
    },
    {
      id = "thedeadmines-gilnid", title = "Gilnid",
      encounter = { 163, 2743 },
      npcs = { 1763 }, model = 1763,
      hint = "Where the stolen ore is melted, a small voice shouts at machines, and they shout back.",
      note = "He offered me a job. The last man's gloves were still warm. So was the last man.",
    },
    {
      id = "thedeadmines-mr-smite", title = "Mr. Smite",
      encounter = { 164, 2745 },
      npcs = { 646 }, model = 646,
      hint = "On the gangway of a ship that has never seen the sea, the first mate changes weapons twice.",
      note = "He hit the planks with his hoof, and I sat down. When I got up he had a bigger hammer.",
    },
    {
      id = "thedeadmines-captain-greenskin", title = "Captain Greenskin",
      encounter = { 166, 2744 },
      npcs = { 647 }, model = 647,
      hint = "High on the deck of the ship in the cave, somebody short has the biggest hat.",
      note = "I was told to walk the plank. The plank, I noticed, was also stolen.",
    },
    {
      id = "thedeadmines-cookie", title = "Cookie",
      encounter = { 165, 2746 },
      npcs = { 645 }, model = 645,
      hint = "Behind the cabin on the ship under the hill, something gurgles over a pot.",
      note = "I have eaten worse. I have not, however, been chased by it.",
    },
    {
      id = "thedeadmines-edwin-vancleef", title = "Edwin VanCleef",
      encounter = { 167, 2747 },
      npcs = { 639 }, model = 639,
      hint = "On the top deck, behind a red mask, a stonemason is still waiting to be paid.",
      note = "He had built a city once. He asked me if the roofs still held. I said that they did.",
      tale = "VanCleef fell on the deck of his ship. In his coat was a letter that he never sent.",
    },
  },
})

Pages.Add({
  title = "Shadowfang Keep", continent = "Dungeons", instanceID = 33,
  pages = {
    {
      id = "shadowfangkeep-rethilgore", title = "Rethilgore",
      encounter = { 464, 2748 },
      npcs = { 3914 }, model = 3914,
      hint = "In the keep above the village that howls, the cells have a keeper with a wet nose.",
      note = "Two prisoners begged me to be quiet. The third, I noticed, had the keys and a tail.",
    },
    {
      id = "shadowfangkeep-razorclaw-the-butcher", title = "Razorclaw the Butcher",
      encounter = { 465, 2749 },
      npcs = { 3886 }, model = 3886,
      hint = "Go through the kitchen of the keep on the hill. You will not want supper.",
      note = "There was a menu on the wall. I was on it, under Thursday.",
    },
    {
      id = "shadowfangkeep-baron-silverlaine", title = "Baron Silverlaine", glows = true,
      encounter = { 466, 2750 },
      npcs = { 3887 }, model = 3887,
      hint = "The master of the keep still sits down to dinner. He has not noticed that he is dead.",
      note = "I was shown to a chair. The soup had gone cold some years ago.",
    },
    {
      id = "shadowfangkeep-commander-springvale", title = "Commander Springvale", glows = true,
      encounter = { 467, 2751 },
      npcs = { 4278 }, model = 4278,
      hint = "In a side hall of the keep, a company stands in line, and daylight falls through all of them.",
      note = "He inspected my uniform. He put a finger on the stain, and then through it.",
    },
    {
      id = "shadowfangkeep-odo-the-blindwatcher", title = "Odo the Blindwatcher",
      encounter = { 468, 2752 },
      npcs = { 4279 }, model = 4279,
      hint = "High on the walls of the keep, somebody who cannot see listens to the wings.",
      note = "I held my breath. Two bats told on me.",
    },
    {
      id = "shadowfangkeep-fenrus-the-devourer", title = "Fenrus the Devourer",
      encounter = { 469, 2753 },
      npcs = { 4274 }, model = 4274,
      hint = "Before the last stairs of the keep lies a favorite pet, with a collar wide enough for a barrel.",
      note = "I threw it a bone. It looked at the bone, then at where I keep mine.",
    },
    {
      id = "shadowfangkeep-wolf-master-nandos", title = "Wolf Master Nandos",
      encounter = { 470, 2754 },
      npcs = { 3927 }, model = 3927,
      hint = "Near the top of the keep, somebody whistles, and the whole pack comes up the stairs.",
      note = "The whistle was too high for me to hear. I worked it out from the paws.",
    },
    {
      id = "shadowfangkeep-archmage-arugal", title = "Archmage Arugal",
      encounter = { 471, 2755 },
      npcs = { 4275 }, model = 4275,
      hint = "In the highest room of the keep, somebody regrets nothing, and loves his children.",
      note = "He vanished and spoke from the other side of the room. I apologized to both corners.",
      tale = "Arugal called the worgen his sons. When he fell, they howled, and not one of them came.",
    },
  },
})

Pages.Add({
  title = "Blackfathom Deeps", continent = "Dungeons", instanceID = 48,
  pages = {
    {
      id = "blackfathomdeeps-ghamoo-ra", title = "Ghamoo-ra",
      encounter = { 219, 2761, 2916 },
      npcs = { 4887 }, model = 4887,
      hint = "In the first pool of the sunken temple, an island holds its breath.",
      note = "I stood on it to look at the map. The map was right. The island moved.",
    },
    {
      id = "blackfathomdeeps-lady-sarevess", title = "Lady Sarevess",
      encounter = { 220, 2762, 2915 },
      npcs = { 4831 }, model = 4831,
      hint = "On the far side of the drowned hall, somebody with scales and a bow dislikes visitors with dry hair.",
      note = "She asked me to leave, three times, with arrows. I left after the second.",
    },
    {
      id = "blackfathomdeeps-gelihast", title = "Gelihast",
      encounter = { 221, 2763, 2914 },
      npcs = { 6243 }, model = 6243,
      hint = "Where the fishmen have made a chapel of their own, the largest of them leads the gurgling.",
      note = "I gurgled back, to be polite. Something that I said made all of them stand up.",
    },
    {
      id = "blackfathomdeeps-lorgus-jett", title = "Lorgus Jett",
      encounter = 222,
      npcs = { 12902 }, model = 12902,
      hint = "Among the cultists of the drowned temple, one commands the water to rise, and has several places to stand.",
      note = "He prayed for a wave. I have never seen a prayer answered so quickly.",
    },
    {
      id = "blackfathomdeeps-old-serrakis", title = "Old Serra'kis",
      encounter = { 224, 2765, 2912 },
      npcs = { 4830 }, model = 4830,
      hint = "Dive to the bottom of the temple's deepest pool. The light goes first.",
      note = "I saw the teeth from the side, like a fence. Then the fence turned around.",
    },
    {
      id = "blackfathomdeeps-twilight-lord-kelris", title = "Twilight Lord Kelris",
      encounter = { 225, 2766, 2911 },
      npcs = { 4832 }, model = 4832,
      hint = "Before the last gate of the temple, somebody sits with eyes shut, and dreams of the end.",
      note = "He told me to sleep well. I have not, since.",
    },
    {
      id = "blackfathomdeeps-akumai", title = "Aku'mai",
      encounter = { 226, 2767, 2910 },
      npcs = { 4829 }, model = 4829,
      hint = "Light the four fires, stand your ground, and the last gate under the sea opens.",
      note = "I counted three heads. They had counted me first.",
      tale = "They fed Aku'mai for years, and called her a god. Her three heads sank one by one.",
    },
  },
})

Pages.Add({
  title = "The Stockade", continent = "Dungeons", instanceID = 34,
  pages = {
    {
      id = "thestockade-targorr-the-dread", title = "Targorr the Dread",
      encounter = 2756,
      npcs = { 1696 }, model = 1696,
      hint = "Below the human capital, the cells stand open. One of the first has an orc who was to hang.",
      note = "He had one day left. He seemed determined to fill it.",
    },
    {
      id = "thestockade-kam-deepfury", title = "Kam Deepfury",
      encounter = 2757,
      npcs = { 1666 }, model = 1666,
      hint = "A dwarf in the city's prison is proud of what he did to a bridge, and will tell you about it.",
      note = "I have nothing against bridges. I said so, several times, as I backed away.",
    },
    {
      id = "thestockade-hamhock", title = "Hamhock",
      encounter = 2758,
      npcs = { 1717 }, model = 1717,
      hint = "One cell in the city's prison was built for two. He has it to himself, and is still cramped.",
      note = "He took my lantern, and looked into it for the rest of the evening.",
    },
    {
      id = "thestockade-dextren-ward", title = "Dextren Ward",
      encounter = 2759,
      npcs = { 1663 }, model = 1663,
      hint = "In the city's cellar of thieves, one man is shunned even by the thieves. Ask in Duskwood why.",
      note = "He told me that I had good bones. I have thanked people for worse. I did not thank him.",
    },
    {
      id = "thestockade-bazil-thredd", title = "Bazil Thredd",
      encounter = 2760,
      npcs = { 1716 }, model = 1716,
      hint = "At the end of the cells, behind the riot, stands the man who started it.",
      note = "He had a red mask and a plan. I had a ticket for the tour.",
      tale = "With Bazil Thredd gone, the cells grew quiet. Somebody had bought him a key. Who?",
    },
  },
})

Pages.Add({
  title = "Excavation Site", continent = "Dungeons", instanceID = 2998,
  pages = {
    {
      id = "excavationsite-saltspine", title = "Saltspine",
      encounter = 3480,
      npcs = { 260322 }, model = 260322,
      hint = "Below the old dig, in a marsh that time has mislaid, the whitest of the logs has teeth.",
      note = "I took it for driftwood. It took me for lunch. We were both a little wrong.",
    },
    {
      id = "excavationsite-shadetooth", title = "Shadetooth",
      encounter = 3481,
      npcs = { 260325 }, model = 260325,
      hint = "In the lost thicket, the ferns whisper to each other. The violet one is giving the orders.",
      note = "Two of them let me see them. That was how I learned that there were three.",
    },
    {
      -- Only Alliance players on the quest for it may meet it.
      id = "excavationsite-highland-horror", title = "Highland Horror",
      encounter = 3644,
      npcs = { 260808 }, model = 260808,
      hint = "North of the lost dig, among the oil, something has put down roots, and takes them along.",
      note = "I tied my horse to it. I am told that the horse is doing well, further north.",
    },
    {
      id = "excavationsite-relic-guardian", title = "Relic Guardian", glows = true,
      encounter = 3482,
      npcs = { 260326 }, model = 260326,
      hint = "At the last of the digging, a panel asks a question. A statue knows the answer.",
      note = "I pressed the button marked with a hand. Then came a much larger hand.",
      tale = "The Guardian stopped in mid step. It was told to wait, once, and nobody came back.",
    },
  },
})

Pages.Add({
  title = "City of Dalaran", continent = "Dungeons", instanceID = 2959,
  pages = {
    {
      id = "cityofdalaran-atrexis-the-grave-knight", title = "Atrexis the Grave Knight",
      encounter = 3311,
      npcs = { 247126 }, model = 247126,
      hint = "Under the city of wizards, where the sewers are wide, there is a circle, and bones are getting up.",
      note = "He took my sword before he said good evening. I was glad of the order.",
    },
    {
      id = "cityofdalaran-arcane-anomaly", title = "Arcane Anomaly", glows = true,
      encounter = 3298,
      npcs = { 245999 }, model = 245999,
      hint = "On a round terrace above the sewers, a mistake in somebody's homework has come out for air.",
      note = "I could see straight through it, to a street that is not there.",
    },
    {
      id = "cityofdalaran-fel-ancient", title = "Fel Ancient", glows = true,
      encounter = 3299,
      npcs = { 246003 }, model = 246003,
      hint = "Among the sick green trees of the wizards' streets stands one that nobody dares to water.",
      note = "The leaves drifted upwards. I took that as my sign to go.",
    },
    {
      id = "cityofdalaran-mana-devourer", title = "Mana Devourer", glows = true,
      encounter = 3300,
      npcs = { 246008 }, model = 246008,
      hint = "Where the wizards lock things up, one prisoner has been eating the locks.",
      note = "It drank my lantern, my compass and one spell that I was saving.",
    },
    {
      id = "cityofdalaran-unstable-sentinel", title = "Unstable Sentinel", glows = true,
      encounter = 3302,
      npcs = { 246017 }, model = 246017,
      hint = "Outside the wizards' market, a watchman of metal argues with the books.",
      note = "It greeted me, arrested me, forgave me and fell over. I had not yet spoken.",
    },
    {
      -- The game names this fight Mana Elemental.
      id = "cityofdalaran-arcanic-enigma", title = "Arcanic Enigma", glows = true,
      encounter = 3301,
      npcs = { 246016 }, model = 246016,
      hint = "On the path to the north-east of the wizards' city floats a riddle, with two phantoms to ask it.",
      note = "I gave my answer. I gave it as a sheep, for reasons that were not explained.",
    },
    {
      id = "cityofdalaran-lyn-the-ignored", title = "Lyn the Ignored",
      encounter = 3310,
      npcs = { 247032 }, model = 247032,
      hint = "Somewhere in the wizards' city, a square room holds a circle. The right book, read aloud, is an invitation.",
      note = "Nobody remembered him, he said. I wrote down the name. He watched me spell it.",
    },
    {
      id = "cityofdalaran-shade-of-the-archmage", title = "Shade of the Archmage", glows = true,
      encounter = 3303,
      npcs = { 246020 }, model = 246020,
      hint = "High in the violet tower, somebody who is not quite there still keeps the best parlor.",
      note = "I was told to sit, and then to be a rabbit. The carpet was very soft.",
      tale = "The Shade thinned, and the parlor was only a room. Somewhere below, a clock began to tick.",
    },
  },
})

Pages.Add({
  title = "Gnomeregan", continent = "Dungeons", instanceID = 90,
  pages = {
    {
      id = "gnomeregan-grubbis", title = "Grubbis",
      encounter = { 379, 2768 },
      npcs = { 7361 }, model = 7361,
      hint = "In a cave off the gnomes' lost city, light the fuses and stand back. Somebody will object to the noise.",
      note = "He had a pet. The pet had a spoon. I did not ask whose spoon.",
    },
    {
      id = "gnomeregan-viscous-fallout", title = "Viscous Fallout", glows = true,
      encounter = { 378, 2769 },
      npcs = { 7079 }, model = 7079,
      hint = "In the gnomes' lost city, below the great gears, the puddle in the middle is the one to watch.",
      note = "I lost a boot in it. The boot came after me.",
    },
    {
      id = "gnomeregan-electrocutioner", title = "Electrocutioner 6000", glows = true,
      encounter = { 380, 2770 },
      npcs = { 6235 }, model = 6235,
      hint = "In the gnomes' laboratories, something hums, and wears a key.",
      note = "I shook it by the hand. I have had curly hair ever since.",
    },
    {
      -- The user's saved fights have 2768, 2769, 2770 and 2772 from this dungeon; 2771 is
      -- the one between.
      id = "gnomeregan-crowd-pummeler", title = "Crowd Pummeler 9-60",
      encounter = { 381, 2771 },
      npcs = { 6229 }, model = 6229,
      hint = "In the launch bay of the lost city stands a machine that was built to keep order. There is nobody left to order.",
      note = "I formed a queue, as the sign said. It was not enough.",
    },
    {
      id = "gnomeregan-mekgineer-thermaplugg", title = "Mekgineer Thermaplugg",
      encounter = { 382, 2772 },
      npcs = { 7800 }, model = 7800,
      hint = "In the deepest workshop, count the faces on the wall. Each of them has a button.",
      note = "Something ticked past my boots. Then something else did. I pressed every button I saw.",
      tale = "Thermaplugg won his city in a day. Nobody has lived in it since, himself included.",
    },
  },
})

Pages.Add({
  title = "Razorfen Kraul", continent = "Dungeons", instanceID = 47,
  pages = {
    {
      id = "razorfenkraul-roogug", title = "Roogug",
      encounter = 2773,
      npcs = { 6168 }, model = 6168,
      hint = "Near the mouth of the great thorn maze, somebody with tusks is on good terms with the ground.",
      note = "He called, and the ground got up. I have not trusted it since.",
    },
    {
      id = "razorfenkraul-aggem-thorncurse", title = "Aggem Thorncurse",
      encounter = { 439, 2774 },
      npcs = { 4424 }, model = 4424,
      hint = "Among the great roots of the Barrens, an old voice calls on the ancestors, and the ancestors have tusks.",
      note = "He introduced me to his great-grandfather. I had to duck.",
    },
    {
      id = "razorfenkraul-death-speaker-jargba", title = "Death Speaker Jargba",
      encounter = { 440, 2775 },
      npcs = { 4428 }, model = 4428,
      hint = "In the thorn maze, one of the tusked priests listens to people who have stopped talking.",
      note = "He gave me a message from somebody I used to know. It was a bill.",
    },
    {
      id = "razorfenkraul-overlord-ramtusk", title = "Overlord Ramtusk",
      encounter = { 441, 2776 },
      npcs = { 4420 }, model = 4420,
      hint = "Deep among the roots, the loudest boots belong to somebody who was never asked to take them off.",
      note = "He ordered his warriors to attack. Then he ordered me to. It nearly worked.",
    },
    {
      id = "razorfenkraul-agathelos-the-raging", title = "Agathelos the Raging",
      encounter = { 883, 2777 },
      npcs = { 4422 }, model = 4422,
      hint = "At the bottom of the thorn maze, they keep a pen shut with their own shoulders.",
      note = "It ran through the gate, then the fence, then the tree. It slowed a little for the tree.",
    },
    {
      id = "razorfenkraul-charlga-razorflank", title = "Charlga Razorflank",
      encounter = { 443, 2778 },
      npcs = { 4421 }, model = 4421,
      hint = "At the heart of the great roots, an old crone has made a bargain, and a throne.",
      note = "She said that my fate was in the bones. I recognized one of the bones.",
      tale = "Charlga sold her people to the cold for a little power. The roots remember the price.",
    },
  },
})

Pages.Add({
  title = "Scarlet Monastery", continent = "Dungeons", instanceID = 189,
  pages = {
    {
      id = "scarletmonastery-interrogator-vishas", title = "Interrogator Vishas",
      encounter = 444,
      npcs = { 3983 }, model = 3983,
      hint = "Before the graves of the red monastery, there is a room where everyone tells the truth in the end.",
      note = "He asked if I was dead. I said no. He said that they all say that.",
    },
    {
      id = "scarletmonastery-bloodmage-thalnos", title = "Bloodmage Thalnos",
      encounter = { 445, 2779 },
      npcs = { 4543 }, model = 4543,
      hint = "Past the red monks' graves, in the best tomb, somebody has not finished studying.",
      note = "He complained that he had no rest. I offered him my pillow. He was quite rude about it.",
      tale = "Thalnos asked for rest, and got it. I closed the tomb, and for once it stayed closed.",
    },
    {
      id = "scarletmonastery-houndmaster-loksey", title = "Houndmaster Loksey",
      encounter = 446,
      npcs = { 3974 }, model = 3974,
      hint = "On the way to the red monks' books, you must first pass the kennels.",
      note = "He said that they could smell guilt. I had bought sausages. They could also smell sausages.",
    },
    {
      id = "scarletmonastery-arcanist-doan", title = "Arcanist Doan",
      encounter = 447,
      npcs = { 6487 }, model = 6487,
      hint = "Behind the last shelves of the red monks' library, somebody objects to being interrupted.",
      note = "He asked for silence, and I fell silent. Then he set fire to the room, loudly.",
      tale = "Behind Doan stood a locked box, and in it a red key. All that fire, for one small key.",
    },
    {
      id = "scarletmonastery-herod", title = "Herod",
      encounter = 448,
      npcs = { 3975 }, model = 3975,
      hint = "In the armory of the red monks, the champion turns on the spot. Keep away from the spot.",
      note = "He shouted, and began to spin. I stood behind a pillar. It is a shorter pillar now.",
      tale = "When Herod fell, his pupils ran in, all of them at once. I have never seen a sadder class.",
    },
    {
      id = "scarletmonastery-high-inquisitor-fairbanks", title = "High Inquisitor Fairbanks",
      encounter = 449,
      npcs = { 4542 }, model = 4542,
      hint = "In the red monks' chapel, a torch on the wall is not a torch. Somebody behind it was right too soon.",
      note = "He had tried to warn them about one of their own. They thanked him with a locked door.",
    },
    {
      -- Scarlet Commander Mograine (3976) is in the same fight. The page shows her.
      id = "scarletmonastery-high-inquisitor-whitemane", title = "High Inquisitor Whitemane",
      encounter = 450,
      npcs = { 3977 }, model = 3977,
      hint = "Beat the commander at the altar, and listen for the door behind it.",
      note = "I thought that it was over. A voice told the dead man to get up, and he did.",
      tale = "Whitemane called her champion back from death once. There was nobody left to call for her.",
    },
  },
})

Pages.Add({
  title = "The Drowned City", continent = "Dungeons", instanceID = 2970,
  pages = {
    {
      id = "thedrownedcity-zulalai", title = "Zul'Alai",
      encounter = 3474,
      npcs = { 258905 }, model = 258905,
      hint = "Come up for air inside the risen city, and look to the top of the hill. Somebody did not drown well enough.",
      note = "He was dead, and angry about it, and had been for long enough to get good at both.",
    },
    {
      id = "thedrownedcity-vartaka", title = "Var'Taka",
      encounter = 3475,
      npcs = { 258924 }, model = 258924,
      hint = "Up the stairs of the risen city, the scaled ones have a leader, and two sisters who mend what you break.",
      note = "I cut him once, and it closed. I cut him again. One of the sisters yawned.",
    },
    {
      id = "thedrownedcity-captain-dreadrise", title = "Captain Dreadrise",
      encounter = 3476,
      npcs = { 260042 }, model = 260042,
      hint = "North of the pool in the middle of the risen city, somebody paces like a man whose ship is stuck.",
      note = "He put me in a bubble. I floated over the fight, and had the best view of anyone.",
    },
    {
      -- The game names this fight Deathless Guardians.
      id = "thedrownedcity-deathless-marrow", title = "Deathless Marrow", glows = true,
      encounter = 3478,
      npcs = { 260202 }, model = 260202,
      hint = "In the west of the risen city, an altar calls its watchmen. Each one that falls makes the last one worse.",
      note = "I beat the small ones first, as one does. It was counting.",
    },
    {
      id = "thedrownedcity-primeval-elemental", title = "Primeval Elemental", glows = true,
      encounter = 3511,
      npcs = { 263886 }, model = 263886,
      hint = "In the south of the risen city lies a pool older than the city. Bring your own air.",
      note = "The water looked at me. I do not know how else to write it down.",
    },
    {
      id = "thedrownedcity-minloth-the-serpent", title = "Min'loth the Serpent",
      encounter = 3479,
      npcs = { 260274 }, model = 260274,
      hint = "West in the risen city, under the worst of the storm, a witch doctor holds his seat.",
      note = "I saw him fall. Then I saw what stood up, and it had no legs to fall from.",
      tale = "Min'loth had his city up from the sea at last. The storm broke, and the sea wants it back.",
    },
  },
})

Pages.Add({
  title = "Razorfen Downs", continent = "Dungeons", instanceID = 129,
  pages = {
    {
      id = "razorfendowns-tutenkash", title = "Tuten'kash",
      encounter = { 434, 2780 },
      npcs = { 7355 }, model = 7355,
      hint = "Where the thorns wind upwards, there is a gong. Ring it, and ring it, and ring it.",
      note = "The third time, I was sorry. The third time is always when I am sorry.",
    },
    {
      id = "razorfendowns-plaguemaw-the-rotting", title = "Plaguemaw the Rotting",
      encounter = 2781,
      npcs = { 7356 }, model = 7356,
      hint = "Among the spoiled graves of the tusked ones, somebody sick has taken charge of the prisoners.",
      note = "He coughed on me. I have boiled everything that I own, and one thing that I borrowed.",
    },
    {
      id = "razorfendowns-mordresh-fire-eye", title = "Mordresh Fire Eye", glows = true,
      encounter = { 435, 2782 },
      npcs = { 7357 }, model = 7357,
      hint = "In the cave with the hill of bones, skulls circle in the air, and somebody keeps them lit.",
      note = "They danced for him in the dark. Then he looked around for somebody who was not dancing.",
    },
    {
      id = "razorfendowns-glutton", title = "Glutton",
      encounter = { 436, 2784 },
      npcs = { 8567 }, model = 8567,
      hint = "On the path up to the top of the thorns, something large is between meals.",
      note = "It ate my sandwich, the paper, and the bench.",
    },
    {
      id = "razorfendowns-amnennar-the-coldbringer", title = "Amnennar the Coldbringer",
      encounter = { 437, 2785 },
      npcs = { 7358 }, model = 7358,
      hint = "At the top of the thorn spiral, winter has moved in, and looks down on the desert.",
      note = "The ink froze while I wrote this. I breathed on it, and the page breathed back.",
      tale = "When Amnennar broke, the frost ran off the thorns like rain. The desert drank it.",
    },
    {
      id = "razorfendowns-ragglesnout", title = "Ragglesnout", rare = true,
      encounter = 2783,
      npcs = { 7354 }, model = 7354,
      hint = "Now and then, near the top of the thorn spiral, one of the tusked priests has not changed sides. He has no side.",
      note = "He was muttering to himself, and winning.",
    },
  },
})

Pages.Add({
  title = "Krol'dok Stronghold", continent = "Dungeons", instanceID = 3039,
  pages = {
    {
      id = "kroldokstronghold-slavecrusher-grox", title = "Slavecrusher Grox",
      encounter = 3450,
      npcs = { 258966 }, model = 258966,
      hint = "Down to the right of the ogres' gate is a quarry, where nobody swings a pick because he wants to.",
      note = "I was handed a shovel. I dug for an hour before I found the courage to leave.",
    },
    {
      id = "kroldokstronghold-twilight-commander-zarmok", title = "Twilight Commander Zarmok",
      encounter = 3452,
      npcs = { 258972 }, model = 258972,
      hint = "In a yard of the ogres' fortress, an officer drills people who look forward to the end of the world.",
      note = "He was running late, he told me, and so was the end of the world.",
    },
    {
      id = "kroldokstronghold-war-handler-ashka", title = "War Handler Ashka",
      encounter = 3453,
      npcs = { 259281 }, model = 259281,
      hint = "Past the ogres' parade ground, there is a pen. The wolves are on the right side of the fence. You are not.",
      note = "She said one word to them. I had hoped that it would be a longer word.",
    },
    {
      id = "kroldokstronghold-nargurk", title = "Nar'gurk",
      encounter = 3449,
      npcs = { 258964 }, model = 258964,
      hint = "Near the top of the ogres' road, somebody chants in a circle, and is very good at changing minds.",
      note = "I was made an offer. I had accepted it before I heard what it was.",
    },
    {
      id = "kroldokstronghold-overlord-mugg", title = "Overlord Mugg",
      encounter = 3451,
      npcs = { 258968 }, model = 258968,
      hint = "At the very end of the ogres' winding road stands a house. Do not stand near the door.",
      note = "He jumped, and the sky went dark. He came down by way of me.",
      tale = "Mugg wore the crown, and others gave him the orders. The chanting stopped a day later.",
    },
  },
})

Pages.Add({
  title = "Uldaman", continent = "Dungeons", instanceID = 70,
  pages = {
    {
      id = "uldaman-revelosh", title = "Revelosh",
      encounter = 547,
      npcs = { 6910 }, model = 6910,
      hint = "In the first caves of the buried vault, the chief of the diggers has half of somebody's walking stick.",
      note = "He would not sell it. He would not say what it was. He hit me with it, which was a clue.",
    },
    {
      -- Friendly to the Alliance, so only the Horde can win this fight.
      id = "uldaman-the-lost-dwarves", title = "The Lost Dwarves",
      encounter = 548,
      npcs = { 6906, 6907, 6908 }, model = 6906,
      hint = "Three prospectors went down into the vault, and took a wrong turn. They are tired of visitors.",
      note = "One was quick, one was large, and one had a plan. I met them in that order.",
    },
    {
      id = "uldaman-ironaya", title = "Ironaya",
      encounter = 549,
      npcs = { 7228 }, model = 7228,
      hint = "In the room with the map of the world, put the staff together, and a door opens that was shut from your side.",
      note = "I had been looking for a key for an hour. She was what the lock was for.",
    },
    {
      id = "uldaman-ancient-stone-keeper", title = "Ancient Stone Keeper", glows = true,
      encounter = 551,
      npcs = { 7206 }, model = 7206,
      hint = "In the hall of the buried temple, the sand on the floor is holding its breath.",
      note = "It had been told to guard the door until somebody came. I was, at last, somebody.",
    },
    {
      id = "uldaman-galgann-firehammer", title = "Galgann Firehammer",
      encounter = 552,
      npcs = { 7291 }, model = 7291,
      hint = "In the third dig, the dark dwarves are looking for something, and one of them brings his own light.",
      note = "He lit the tunnel, and then me. I could at least see where I was running.",
    },
    {
      id = "uldaman-grimlok", title = "Grimlok",
      encounter = 553,
      npcs = { 4854 }, model = 4854,
      hint = "Past the sealed doors, the diggers have a king. He has a shiny thing, and will not be parted from it.",
      note = "He told me his name nine times. I think it was the only word that he was sure of.",
    },
    {
      id = "uldaman-archaedas", title = "Archaedas",
      encounter = 554,
      npcs = { 2748 }, model = 2748,
      hint = "In the deepest chamber of the vault, touch the altar. The statue has been listening.",
      note = "It asked who had woken the makers' house. All of us pointed at each other.",
      tale = "Archaedas had kept his post since before any king. The discs behind him still turn.",
    },
  },
})

Pages.Add({
  title = "Zul'Farrak", continent = "Dungeons", instanceID = 209,
  pages = {
    {
      id = "zulfarrak-antusul", title = "Antu'sul",
      encounter = 595,
      npcs = { 8127 }, model = 8127,
      hint = "In the desert city, the pit with the lizards has somebody in it whom they obey.",
      note = "He called his children in to meet me. They were all very pleased to meet me.",
    },
    {
      id = "zulfarrak-theka-the-martyr", title = "Theka the Martyr",
      encounter = 596,
      npcs = { 7272 }, model = 7272,
      hint = "In the sand of the troll city, one of the dead keeps a piece of an old prophecy, and beetles.",
      note = "I asked if he would lend me the tablet. He went hard as a shell, and so did the talks.",
    },
    {
      id = "zulfarrak-witch-doctor-zumrah", title = "Witch Doctor Zum'rah",
      encounter = 597,
      npcs = { 7271 }, model = 7271,
      hint = "Among the graves of the desert city, walk softly. He will wake them, if you do not.",
      note = "He told me that I would be at home there. He had already picked the spot.",
    },
    {
      id = "zulfarrak-nekrum-gutchewer", title = "Nekrum Gutchewer",
      encounter = 598,
      npcs = { 7796 }, model = 7796,
      hint = "Free the prisoners on top of the pyramid, hold the stairs, and wait for the one who comes last.",
      note = "There was a great deal of him missing. He seemed to want some of it back.",
    },
    {
      id = "zulfarrak-shadowpriest-sezzziz", title = "Shadowpriest Sezz'ziz",
      encounter = 599,
      npcs = { 7275 }, model = 7275,
      hint = "When the steps of the desert pyramid are heaped with the fallen, the healer comes down to see.",
      note = "Everything that we broke, he mended. I have never been so angry with a doctor.",
    },
    {
      id = "zulfarrak-hydromancer-velratha", title = "Hydromancer Velratha",
      encounter = 593,
      npcs = { 7795 }, model = 7795,
      hint = "Beside the only water in the desert city, somebody walks in circles and guards it, and a tiara.",
      note = "I asked for a drink. I was given all of it, at once.",
    },
    {
      id = "zulfarrak-gahzrilla", title = "Gahz'rilla",
      encounter = 594,
      npcs = { 7273 }, model = 7273,
      hint = "At the pool in the desert city hangs a gong that fits only one mallet.",
      note = "I had expected a fish. I counted to three, then held on to the gong.",
      tale = "The trolls called Gahz'rilla a god. The pool is still now. I do not ring gongs any more.",
    },
    {
      id = "zulfarrak-chief-ukorz-sandscalp", title = "Chief Ukorz Sandscalp",
      encounter = 600,
      npcs = { 7267 }, model = 7267,
      hint = "Behind the gate that only a goblin's powder opens, the lord of the desert city waits.",
      note = "I said that the door was open. He said that it had been a very good door.",
      tale = "Ukorz fell on his own steps, and the sand came in by the open gate. It is in no hurry.",
    },
  },
})

Pages.Add({
  title = "Maraudon", continent = "Dungeons", instanceID = 349,
  pages = {
    {
      id = "maraudon-noxxion", title = "Noxxion", glows = true,
      encounter = 422,
      npcs = { 13282 }, model = 13282,
      hint = "In the orange half of the sacred caves, the pool at the end has a temper, and splits over small things.",
      note = "I struck it, and there were several. I do not recommend arithmetic with a sword.",
    },
    {
      id = "maraudon-razorlash", title = "Razorlash",
      encounter = 423,
      npcs = { 12258 }, model = 12258,
      hint = "In the orange caves, near the poisoned pool, the weeds have had enough of being stepped on.",
      note = "I had brought shears. They were taken, I believe, as an insult.",
    },
    {
      id = "maraudon-lord-vyletongue", title = "Lord Vyletongue",
      encounter = 424,
      npcs = { 12236 }, model = 12236,
      hint = "In the purple half of the sacred caves, hooves click somewhere above you, then somewhere else.",
      note = "He was behind me, then across the bridge, then behind me. I stopped turning around.",
    },
    {
      id = "maraudon-celebras-the-cursed", title = "Celebras the Cursed",
      encounter = 425,
      npcs = { 12225 }, model = 12225,
      hint = "Where the two colored paths meet, a son of the forest has forgotten which side he was on.",
      note = "He fought us to the last. Then he got up, thanked us, and asked after his stick.",
    },
    {
      id = "maraudon-landslide", title = "Landslide", glows = true,
      encounter = 426,
      npcs = { 12203 }, model = 12203,
      hint = "Past the grotto of the forgetful one, part of the cave comes down on visitors, and goes up again.",
      note = "I had been warned about falling rocks. Nobody had said that they aim.",
    },
    {
      id = "maraudon-tinkerer-gizlock", title = "Tinkerer Gizlock",
      encounter = 427,
      npcs = { 13601 }, model = 13601,
      hint = "In the deep caves of the centaur, somebody small has set up shop, with a dragon made of tin.",
      note = "He had traveled very far from any customers. I bought a spring, out of pity.",
    },
    {
      id = "maraudon-rotgrip", title = "Rotgrip",
      encounter = 428,
      npcs = { 13596 }, model = 13596,
      hint = "Jump from the waterfall in the deep caves. Something at the bottom has been hoping that you would.",
      note = "The water was lovely. I remember thinking so on the way down.",
    },
    {
      id = "maraudon-princess-theradras", title = "Princess Theradras", glows = true,
      encounter = 429,
      npcs = { 12201 }, model = 12201,
      hint = "Where the water falls under the earth, love has gone bad, and grown to the size of a hill.",
      note = "I had read that it was a sad old love story. Nobody had mentioned her elbows.",
      tale = "Theradras fell, and somebody whom she had kept for an age stood there, free, and wept.",
    },
  },
})

Pages.Add({
  title = "Alcaz Prison", continent = "Dungeons", instanceID = 2994,
  pages = {
    {
      id = "alcazprison-tidemistress-cazass", title = "Tidemistress Ca'zass",
      encounter = 3410,
      npcs = { 255997 }, model = 255997,
      hint = "Straight in through the gate of the island jail, the sea has sent somebody to take it over.",
      note = "She had two ladies in waiting. They did not have to wait for long.",
    },
    {
      id = "alcazprison-overseer-wrex", title = "Overseer Wrex",
      encounter = 3403,
      npcs = { 255391 }, model = 255391,
      hint = "Left of the jail's entrance is a round room, and somebody goes round it with all the keys.",
      note = "I followed him for three rounds before he turned. I had only wanted to see the garden.",
    },
    {
      id = "alcazprison-katerina-the-cleaner", title = "Katerina the Cleaner",
      encounter = 3418,
      npcs = { 257016 }, model = 257016,
      hint = "On the jail's locked side, somebody sees to it that nothing is left lying about. Nor anyone.",
      note = "I felt a tap on the shoulder, and turned around. The next tap was lower, and had a point.",
    },
    {
      id = "alcazprison-blazeroar", title = "Blazeroar",
      encounter = 3409,
      npcs = { 255702 }, model = 255702,
      hint = "In the jail's largest hall, a fire mage with a great temper is hiding a pair of wings.",
      note = "I was told that I would not like her angry. The ceiling was not high enough for how right that was.",
    },
    {
      id = "alcazprison-the-questioner", title = "The Questioner",
      encounter = 3415,
      npcs = { 256236 }, model = 256236,
      hint = "Behind the barred door near the jail's entrance, somebody is patient with the answers.",
      note = "I told him everything that I knew. He thanked me, and turned to the second page.",
      tale = "There was a list in his cell, and most of the names were crossed out. One was a king's.",
    },
  },
})

Pages.Add({
  title = "Sunken Temple", continent = "Dungeons", instanceID = 109,
  pages = {
    {
      id = "sunkentemple-atalalarion", title = "Atal'alarion",
      encounter = 3582,
      npcs = { 8580 }, model = 8580,
      hint = "On the upper ring of the drowned pyramid stand six snakes of stone. There is an order to them.",
      note = "I got it right on the last try, and the middle of the room stood up to congratulate me.",
    },
    {
      id = "sunkentemple-jammalan-the-prophet", title = "Jammal'an the Prophet",
      encounter = { 488, 3589 },
      npcs = { 5710 }, model = 5710,
      hint = "When the six on the balconies have fallen, a door opens on somebody who saw it all coming.",
      note = "He had foreseen everything, he said. I asked him about the axe. He had not foreseen the axe.",
    },
    {
      id = "sunkentemple-dreamscythe-and-weaver", title = "Dreamscythe and Weaver",
      encounter = { 486, 487, 3587, 3588 },
      npcs = { 5721, 5720 }, model = 5721,
      hint = "In the drowned pyramid, two green guards make their rounds. Do not bother one. You will bother two.",
      note = "I tiptoed. I have since learned what a tiptoe sounds like to something with ears that size.",
    },
    {
      id = "sunkentemple-morphaz-and-hazzas", title = "Morphaz and Hazzas",
      encounter = { 490, 491, 3586 },
      npcs = { 5719, 5722 }, model = 5719,
      hint = "Before the lowest lair of the drowned pyramid wait two green watchers, side by side, like a gate.",
      note = "One breathed in, one breathed out, and I was in the draft.",
    },
    {
      id = "sunkentemple-avatar-of-hakkar", title = "Avatar of Hakkar",
      encounter = { 492, 3583 },
      npcs = { 8443 }, model = 8443,
      hint = "Bring the egg to the altar in the middle, put out the fires, and something will look in on the world.",
      note = "It was only the shadow of the thing. I should like to point out that I was only a visitor.",
    },
    {
      id = "sunkentemple-shade-of-eranikus", title = "Shade of Eranikus",
      encounter = { 493, 3584 },
      npcs = { 5709 }, model = 5709,
      hint = "Deep in the drowned pyramid, somebody green is having a dream that is not his own.",
      note = "He talked in his sleep. I was in it, and it did not end well for me.",
      tale = "Eranikus did not die here. The dream let go of him, and he looked up once, quite awake.",
    },
  },
})

Pages.Add({
  title = "Blackrock Depths", continent = "Dungeons", instanceID = 230,
  pages = {
    {
      id = "blackrockdepths-high-interrogator-gerstahn", title = "High Interrogator Gerstahn", encounter = 227,
      npcs = { 9018 }, model = 9018,
      hint = "Among the cells, somebody is always asking, and nobody has ever had the right answer.",
      note = "I was asked the same thing nine times. On the tenth, I confessed to the weather.",
    },
    {
      id = "blackrockdepths-lord-roccor", title = "Lord Roccor", encounter = 228, glows = true,
      npcs = { 9025 }, model = 9025,
      hint = "In the halls near the cells, a piece of the wall goes out for walks.",
      note = "I leaned on it to catch my breath. It leaned back.",
    },
    {
      id = "blackrockdepths-houndmaster-grebmar", title = "Houndmaster Grebmar", encounter = 229,
      npcs = { 9319 }, model = 9319,
      hint = "Follow the barking. One of the voices in it is giving the orders.",
      note = "There was a whistle, and everything with teeth sat down. So did I.",
    },
    {
      -- The arena sends out a different champion each time, and the game only
      -- says that the fight was won. So the page shows the one who is always
      -- there: High Justice Grimstone, who judges.
      id = "blackrockdepths-ring-of-law", title = "Ring of Law", encounter = 230,
      npcs = { 10096 }, model = 10096,
      hint = "Walk out to the middle, where all the seats look at you, and wait for a gate to open.",
      note = "The crowd had come to see a trial. I was the evidence.",
    },
    {
      id = "blackrockdepths-pyromancer-loregrain", title = "Pyromancer Loregrain", encounter = 231,
      npcs = { 9024 }, model = 9024,
      hint = "At the old shrine behind the arena, somebody reads by the light of burning fingers.",
      note = "I was offered something warm. The cup is now part of the table.",
    },
    {
      -- Watchman Doomgrip, who comes when the last coffer is opened. The ID is from
      -- the user's own run (2026-12-20), and so is which fight it was:
      -- ForeverDungeonJournal's list lacks it.
      id = "blackrockdepths-the-vault", title = "The Vault", encounter = 2791,
      npcs = { 9476 }, model = 9476,
      hint = "Twelve locked boxes stand in the dark. Open the last, and you were never alone.",
      note = "I had brought twelve keys and no plan. One of the statues had brought a plan.",
    },
    {
      id = "blackrockdepths-warder-stilgiss", title = "Warder Stilgiss", encounter = 233,
      npcs = { 9041 }, model = 9041,
      hint = "Behind the door that takes six keepers to open, somebody counts the gold, and a pet counts the visitors.",
      note = "The pet was introduced to me by name. I was introduced to the pet by weight.",
    },
    {
      id = "blackrockdepths-fineous-darkvire", title = "Fineous Darkvire", encounter = 234,
      npcs = { 9056 }, model = 9056,
      hint = "Where the masons draw their plans, the chief of them carries a hammer that somebody else is missing.",
      note = "I pointed out a mistake in the drawing. The mistake, it turned out, was me.",
    },
    {
      id = "blackrockdepths-lord-incendius", title = "Lord Incendius", encounter = 232, glows = true,
      npcs = { 9017 }, model = 9017,
      hint = "At the black anvil, the forge has never needed bellows, or a smith.",
      note = "The air tasted of pennies. My eyebrows left first.",
    },
    {
      id = "blackrockdepths-baelgar", title = "Bael'Gar", encounter = 235, glows = true,
      npcs = { 9016 }, model = 9016,
      hint = "At the far end of the great dwarven road, the slag heap has shoulders.",
      note = "Small fires kept falling off it. Each of them got up and looked at me.",
    },
    {
      id = "blackrockdepths-general-angerforge", title = "General Angerforge", encounter = 236,
      npcs = { 9033 }, model = 9033,
      hint = "In the western barracks, an officer shouts for more soldiers when the first ones run out.",
      note = "I saluted. It was the last thing that I did with that arm for a week.",
    },
    {
      id = "blackrockdepths-golem-lord-argelmach", title = "Golem Lord Argelmach", encounter = 237,
      npcs = { 8983 }, model = 8983,
      hint = "Where the walking machines are made, their maker keeps the best ones close.",
      note = "Only two of us in the room were alive, and one of us seemed sorry about it.",
    },
    {
      id = "blackrockdepths-hurley-blackbreath", title = "Hurley Blackbreath", encounter = 238,
      npcs = { 9537 }, model = 9537,
      hint = "Break the wrong kegs in the tavern under the mountain, and somebody will smell it.",
      note = "The shouting arrived second. The smell had run ahead.",
    },
    {
      id = "blackrockdepths-phalanx", title = "Phalanx", encounter = 239, glows = true,
      npcs = { 9502 }, model = 9502,
      hint = "The tavern's doorman has not moved in years. It is waiting for a really good brawl.",
      note = "I showed it my invitation. It showed me the wall.",
    },
    {
      id = "blackrockdepths-ribbly-screwspigot", title = "Ribbly Screwspigot", encounter = 240,
      npcs = { 9543 }, model = 9543,
      hint = "One of the tavern's guests has friends on either side, and a price on his head.",
      note = "He bought me a drink. I paid for it, I found out later, and for his.",
    },
    {
      id = "blackrockdepths-plugger-spazzring", title = "Plugger Spazzring", encounter = 241,
      npcs = { 9499 }, model = 9499,
      hint = "Behind the bar, somebody counts the mugs. Take one without paying, and see.",
      note = "I paid in full, and left a tip, and was still watched to the door.",
    },
    {
      id = "blackrockdepths-ambassador-flamelash", title = "Ambassador Flamelash", encounter = 242, glows = true,
      npcs = { 9156 }, model = 9156,
      hint = "In the room with the runes on its floor, small fires come in from the sides to feed a large one.",
      note = "They went in, one after another, and each time it was a little taller.",
    },
    {
      -- Seven dwarven spirits, who fight one after another.
      id = "blackrockdepths-the-seven", title = "The Seven", encounter = 243, glows = true,
      npcs = { 9034, 9035, 9036, 9037, 9038, 9039, 9040 }, model = 9039,
      hint = "Speak to the one who answers, down in the tomb. The others will wait their turn.",
      note = "They were very polite about it. One at a time, they said, and they had the time.",
    },
    {
      id = "blackrockdepths-magmus", title = "Magmus", encounter = 244, glows = true,
      npcs = { 9938 }, model = 9938,
      hint = "Before the last door lies a long hall, where the braziers breathe out when you walk in.",
      note = "The door before me was shut, and so, by then, was the one behind.",
    },
    {
      -- 2790 is what the user's won fight gave (2026-12-20, with Princess Moira
      -- spared); the lists have only 245.
      id = "blackrockdepths-emperor-dagran-thaurissan", title = "Emperor Dagran Thaurissan",
      encounter = { 245, 2790 },
      npcs = { 9019 }, model = 9019,
      hint = "At the very bottom of the mountain stands a throne, and it is taken.",
      note = "I bowed as low as I could, and was still looked down on.",
      tale = "The Emperor fell, and the mountain had a quiet night. It did not get many more of them.",
    },
  },
})

Pages.Add({
  title = "Dire Maul", continent = "Dungeons", instanceID = 429,
  pages = {
    {
      id = "diremaul-zevrim-thornhoof", title = "Zevrim Thornhoof",
      encounter = 343,
      npcs = { 11490 }, model = 11490,
      hint = "In the overgrown east of the elves' ruined city, an altar is in use, and the priest has a tail.",
      note = "He said that he needed one more. I counted us, and did not like the number.",
    },
    {
      id = "diremaul-hydrospawn", title = "Hydrospawn", glows = true,
      encounter = 344,
      npcs = { 13280 }, model = 13280,
      hint = "Under the bridge in the eastern ruins is a pool. See whether it shows your face, or its own.",
      note = "I dropped a coin in, for luck. It threw the coin back, hard.",
    },
    {
      id = "diremaul-lethtendris", title = "Lethtendris",
      encounter = 345,
      npcs = { 14327 }, model = 14327,
      hint = "In the eastern ruins, somebody is weaving a net to catch magic, and a small red friend holds the thread.",
      note = "She told me not to touch anything. Her friend had already touched my purse.",
    },
    {
      id = "diremaul-alzzin-the-wildshaper", title = "Alzzin the Wildshaper",
      encounter = 346,
      npcs = { 11492 }, model = 11492,
      hint = "Deep in the eastern ruins, something with horns is making the forest grow wrong.",
      note = "He was a tree, then a wolf, then himself. I was frightened by each of them, in turn.",
      tale = "When Alzzin fell, the wall behind him fell too. Something green had been waiting there.",
    },
    {
      id = "diremaul-tendris-warpwood", title = "Tendris Warpwood",
      encounter = 350,
      npcs = { 11489 }, model = 11489,
      hint = "In the western gardens of the elves' ruined city, hurt the saplings, and the oldest of them will hear.",
      note = "I had only leaned on one. It fell. From the far end of the garden, something sighed.",
    },
    {
      id = "diremaul-illyanna-ravenoak", title = "Illyanna Ravenoak",
      encounter = 347,
      npcs = { 11488 }, model = 11488,
      hint = "On the western terraces, a dead huntress still goes out with her bear.",
      note = "She missed. I had a moment to be proud of that. She had been aiming for the way out.",
    },
    {
      id = "diremaul-magister-kalendris", title = "Magister Kalendris",
      encounter = 348,
      npcs = { 11487 }, model = 11487,
      hint = "On the western terraces, one of the dead is still angry about a thing that was said at a party.",
      note = "He got into my head. He did not stay. He said that it was drafty.",
    },
    {
      id = "diremaul-immolthar", title = "Immol'thar",
      encounter = 349,
      npcs = { 11496 }, model = 11496,
      hint = "Put out the five lights in the west, and you may look into the cage. It is the cage that keeps you safe.",
      note = "It had more eyes than I had excuses.",
    },
    {
      id = "diremaul-prince-tortheldrin", title = "Prince Tortheldrin",
      encounter = 361,
      npcs = { 11486 }, model = 11486,
      hint = "Beyond the great cage in the west, among books, the last of a royal house waits.",
      note = "He thanked me for the visit, and for the demon. Then he drew his sword.",
      tale = "Tortheldrin had lived on stolen strength for ages. At the end he only looked tired.",
    },
    {
      id = "diremaul-guard-moldar", title = "Guard Mol'dar",
      encounter = 362,
      npcs = { 14326 }, model = 14326,
      hint = "At the north gate of the ruined city, the first of the ogres on duty has a club, and no curfew.",
      note = "I said that I was expected. He thought about it. I was out of sight before he had finished.",
    },
    {
      id = "diremaul-stomper-kreeg", title = "Stomper Kreeg",
      encounter = 363,
      npcs = { 14322 }, model = 14322,
      hint = "In the north of the ruined city, follow the singing and the smell of hops.",
      note = "He offered me a mug, then a fist. I think that he had mixed up the hands.",
    },
    {
      id = "diremaul-guard-fengus", title = "Guard Fengus",
      encounter = 364,
      npcs = { 14321 }, model = 14321,
      hint = "Out in the north courtyard, an ogre walks around and around with his dogs. He does like a drink.",
      note = "I left the bottle where he would find it. He found it, and then he found me, to say thanks.",
    },
    {
      id = "diremaul-guard-slipkik", title = "Guard Slip'kik",
      encounter = 365,
      npcs = { 14323 }, model = 14323,
      hint = "In the north halls, one ogre watches a corridor. Somebody has left a broken trap right in front of him.",
      note = "I mended the trap. He admired my work from inside it.",
    },
    {
      id = "diremaul-captain-kromcrush", title = "Captain Kromcrush",
      encounter = 366,
      npcs = { 14325 }, model = 14325,
      hint = "Before the ogre king's stairs stands the only one of his soldiers who can read an order.",
      note = "He asked who I was. In the right clothes, it turns out, I am anybody.",
    },
    {
      id = "diremaul-chorush-the-observer", title = "Cho'Rush the Observer",
      encounter = 367,
      npcs = { 14324 }, model = 14324,
      hint = "Beside the ogre king's seat stands somebody who sees everything, and takes the winner's side.",
      note = "He healed the king. Then he looked at the king again, and bowed to me.",
    },
    {
      id = "diremaul-king-gordok", title = "King Gordok",
      encounter = 368,
      npcs = { 11501 }, model = 11501,
      hint = "In the north of the ruined city, the biggest of the ogres has the chair.",
      note = "He asked who had come to take it. I looked behind me. There was only me.",
      tale = "They crowned me when Gordok fell. I was king of the ogres for an hour. The food was good.",
    },
  },
})

Pages.Add({
  title = "Blackrock Spire", continent = "Dungeons", instanceID = 229,
  pages = {
    {
      id = "blackrockspire-highlord-omokk", title = "Highlord Omokk",
      encounter = 267,
      npcs = { 9196 }, model = 9196,
      hint = "In the lower half of the black tower, the ogres' chief lives on a ledge, and dislikes the view.",
      note = "He pointed out the sights to me, by throwing me at them.",
    },
    {
      id = "blackrockspire-shadow-hunter-voshgajin", title = "Shadow Hunter Vosh'gajin",
      encounter = 268,
      npcs = { 9236 }, model = 9236,
      hint = "Among the trolls of the lower tower, somebody in a mask makes frogs, and has no shortage of them.",
      note = "I told her that I was not afraid. What came out was a croak.",
    },
    {
      id = "blackrockspire-war-master-voone", title = "War Master Voone",
      encounter = 269,
      npcs = { 9237 }, model = 9237,
      hint = "Where the trolls of the lower tower practice, the teacher shows each throw once.",
      note = "I asked to see it again. That was the mistake.",
    },
    {
      id = "blackrockspire-mother-smolderweb", title = "Mother Smolderweb",
      encounter = 270,
      npcs = { 10596 }, model = 10596,
      hint = "The bridges of the lower tower end in a tunnel with white walls. The walls are not paint.",
      note = "I was bitten, and a kind of milk came of it. Somebody in town pays well for that. I did not ask.",
    },
    {
      id = "blackrockspire-urok-doomhowl", title = "Urok Doomhowl",
      encounter = 271,
      npcs = { 10584 }, model = 10584,
      hint = "Put the right head on the right pike, in the lower tower, and its friends will come to complain.",
      note = "They came in threes. I took that as a compliment, and the window as a way out.",
    },
    {
      id = "blackrockspire-quartermaster-zigris", title = "Quartermaster Zigris",
      encounter = 272,
      npcs = { 9736 }, model = 9736,
      hint = "In the lower tower's storehouse, somebody counts arrows, and knows how to give them out.",
      note = "I signed for one. He delivered eleven.",
    },
    {
      id = "blackrockspire-halycon", title = "Halycon",
      encounter = 274,
      npcs = { 10220 }, model = 10220,
      hint = "In a den halfway through the lower tower, the mother of the pack has gone gray and slow, though not that slow.",
      note = "I had hoped that she would be asleep. She had hoped that I would be a sheep.",
    },
    {
      id = "blackrockspire-gizrul-the-slavener", title = "Gizrul the Slavener",
      encounter = 273,
      npcs = { 10268 }, model = 10268,
      hint = "When the old one in the den falls, do not sit down to rest. Her mate has only been out.",
      note = "We were sharing a flask when he came home. I have not seen the flask since.",
    },
    {
      id = "blackrockspire-overlord-wyrmthalak", title = "Overlord Wyrmthalak",
      encounter = 275,
      npcs = { 9568 }, model = 9568,
      hint = "At the end of the lower tower, an old warlord still stands. Nobody ever told him to rest.",
      note = "Two of his soldiers ran in to help him. He seemed annoyed that he needed it.",
      tale = "Wyrmthalak was the last order the lower halls ever had. The shouting went on without him.",
    },
    {
      id = "blackrockspire-pyroguard-emberseer", title = "Pyroguard Emberseer", glows = true,
      encounter = { 276, 3062 },
      npcs = { 9816 }, model = 9816,
      hint = "In the upper tower, seven wardens hold something in chains. Deal with them, and it grows.",
      note = "It started out as small as a stove. I warmed my hands at it, for a moment.",
    },
    {
      id = "blackrockspire-solakar-flamewreath", title = "Solakar Flamewreath",
      encounter = 277,
      npcs = { 10264 }, model = 10264,
      hint = "Where the upper tower keeps its eggs, touch the one thing that you should not. The nursery has a guardian.",
      note = "I had never been chased by babies before. Then came the one who looks after them.",
    },
    {
      -- He comes down from his dragon Gyth (10339) in the fight. The page shows him.
      id = "blackrockspire-warchief-rend-blackhand", title = "Warchief Rend Blackhand",
      encounter = { 278, 3063 },
      npcs = { 10429 }, model = 10429,
      hint = "From a balcony in the upper tower, somebody who says that he leads all orcs enjoys a show.",
      note = "He sent in wave after wave to tire us. Then he came himself, on something with wings.",
      tale = "Rend Blackhand fell in his own arena, and for once nobody in the seats was cheering.",
    },
    {
      id = "blackrockspire-the-beast", title = "The Beast",
      encounter = { 279, 3068 },
      npcs = { 10430 }, model = 10430,
      hint = "In the upper tower, past the arena, something has been given a den. Somebody should have used a longer name.",
      note = "Every hair on me was singed. I had been standing behind a door, in the next room.",
    },
    {
      -- He is called with the brazier at the end of the Dungeon Set 2 quests.
      id = "blackrockspire-lord-valthalak", title = "Lord Valthalak", glows = true,
      encounter = 3070,
      npcs = { 16042 }, model = 16042,
      hint = "Put together what was broken, light the brazier in the upper tower, and its owner comes to ask for it.",
      note = "I said that I had only borrowed it. He held out his hand, and I could see the floor through it.",
    },
    {
      id = "blackrockspire-general-drakkisath", title = "General Drakkisath",
      encounter = { 280, 3069 },
      npcs = { 10363 }, model = 10363,
      hint = "In the last hall of the upper tower, somebody in scales keeps his mark warm.",
      note = "He had two guards, in every color. I had two friends, both of them pale.",
      tale = "Drakkisath fell, and his mark still burned. Far above us, somebody lifted his head.",
    },
  },
})

Pages.Add({
  title = "Blackmaw Hold", continent = "Dungeons", instanceID = 2974,
  pages = {
    {
      id = "blackmawhold-impaan-the-imprisoner", title = "Impaan the Imprisoner",
      encounter = 3316,
      npcs = { 247206 }, model = 247206,
      hint = "Uphill from the bear people's grove, a goat-legged jailer keeps small helpers close, and is safe while he has them.",
      note = "I hit him nine times before I noticed who was laughing. They were about as high as my knee.",
    },
    {
      id = "blackmawhold-withermaw", title = "Withermaw",
      encounter = 3315,
      npcs = { 247195 }, model = 247195,
      hint = "In a festering cave, north-east of the grove, a great bear is being eaten, and is still hungry.",
      note = "I felt sorry for it. Something small fell out of it, and felt something for me.",
    },
    {
      id = "blackmawhold-bonesnout-the-unbroken", title = "Bonesnout the Unbroken",
      encounter = 3322,
      npcs = { 247198 }, model = 247198,
      hint = "East of the grove, in a thicket, four robes are chanting so that one animal cannot be hurt.",
      note = "My sword bent. I apologized to the boar. It was not a forgiving boar.",
    },
    {
      id = "blackmawhold-unbound-spirit", title = "Unbound Spirit", glows = true,
      encounter = 3336,
      npcs = { 247231 }, model = 247231,
      hint = "Far to the south in the bear people's city, three foul totems hold up something that nothing can touch.",
      note = "An old friend of the forest cleaned the totems, one by one. I stood in front, as I had been asked to.",
    },
    {
      id = "blackmawhold-elder-shaman-bloodmane", title = "Elder Shaman Bloodmane",
      encounter = 3327,
      npcs = { 247209 }, model = 247209,
      hint = "In a wide chamber near the bottom of the hold, somebody calls on wolves that are not there. Then they are.",
      note = "He took away every blessing that I had. There had been two, and one was soup.",
    },
    {
      -- The small furbolg Clawbert fights beside it. The page shows the large one.
      id = "blackmawhold-blackmaw-behemoth", title = "Blackmaw Behemoth",
      encounter = 3323,
      npcs = { 247207 }, model = 247207,
      hint = "At the edge of a great drop, something huge stands guard. Watch the small one, who stands behind it.",
      note = "I had it nearly beaten, twice. Then I learned to count the little fellow as well.",
    },
    {
      id = "blackmawhold-varrox-bleakhoof", title = "Varrox Bleakhoof",
      encounter = 3334,
      npcs = { 247234 }, model = 247234,
      hint = "In the last cave under Azshara, somebody guards a way down that is not on any map.",
      note = "He reached out, and I was beside him. I had been quite happy where I was.",
      tale = "Behind Varrox the cave went on, down and down, and there was a light that nobody had lit.",
    },
  },
})

Pages.Add({
  title = "Scholomance", continent = "Dungeons", instanceID = 289,
  pages = {
    {
      id = "scholomance-kirtonos-the-herald", title = "Kirtonos the Herald",
      encounter = 2805,
      npcs = { 10506 }, model = 10506,
      hint = "On the porch of the school under the island, offer the right blood. Somebody flies in.",
      note = "He landed as a monster, and spoke like a gentleman. I preferred the monster.",
    },
    {
      id = "scholomance-jandice-barov", title = "Jandice Barov",
      encounter = 2804,
      npcs = { 10503 }, model = 10503,
      hint = "In a cellar room of the school, there are ten of somebody. Nine of them are good company.",
      note = "I hit the wrong one seven times. Each of them thanked me.",
    },
    {
      id = "scholomance-rattlegore", title = "Rattlegore",
      encounter = 2811,
      npcs = { 11622 }, model = 11622,
      hint = "In the school's great bone store, the spare parts have been put together, and nobody has cleaned up the rest.",
      note = "I recognized a cow in it, and a horse, and I think my old landlord.",
    },
    {
      id = "scholomance-marduk-blackpool", title = "Marduk Blackpool",
      encounter = 2809,
      npcs = { 10433 }, model = 10433,
      hint = "In the school's viewing room, one of the two in charge wears a knight's armor. Do not interrupt the class.",
      note = "They all turned around at once. I had dropped a pencil.",
    },
    {
      id = "scholomance-vectus", title = "Vectus",
      encounter = 2813,
      npcs = { 10432 }, model = 10432,
      hint = "In the school's viewing room, a teacher is marking something that still moves.",
      note = "He was pleased with his pupils, he said. One of them waved. The rest of him did not.",
    },
    {
      id = "scholomance-ras-frostwhisper", title = "Ras Frostwhisper",
      encounter = 2810,
      npcs = { 10508 }, model = 10508,
      hint = "Down in the family vault under the school, somebody gave up his life to have more time to read.",
      note = "I held up a thing that he had once loved. He looked at it for a long while, and went pale. Paler.",
    },
    {
      id = "scholomance-instructor-malicia", title = "Instructor Malicia",
      encounter = 2803,
      npcs = { 10505 }, model = 10505,
      hint = "Of the six rooms around the school's last hall, one teaches manners, and has a ruler for it.",
      note = "I was told to hold out my hand. I have written this with the other.",
    },
    {
      id = "scholomance-doctor-theolen-krastinov", title = "Doctor Theolen Krastinov",
      encounter = 2802,
      npcs = { 11261 }, model = 11261,
      hint = "Of the six rooms around the school's last hall, one smells of soap, and it does not help.",
      note = "He was washing his hands when I came in. He was washing them when I left. The water was never clear.",
    },
    {
      id = "scholomance-lorekeeper-polkelt", title = "Lorekeeper Polkelt",
      encounter = 2808,
      npcs = { 10901 }, model = 10901,
      hint = "Of the six rooms around the school's last hall, one is full of books, and something is wrong with the paste.",
      note = "He lent me a book. It had eaten through the table by the time that I found my glasses.",
    },
    {
      id = "scholomance-the-ravenian", title = "The Ravenian",
      encounter = 2812,
      npcs = { 10507 }, model = 10507,
      hint = "Of the six rooms around the school's last hall, one is kept by something that was hired for its arms.",
      note = "It was not much of a teacher. It had one lesson, and it gave that one to the whole front row.",
    },
    {
      id = "scholomance-lord-alexei-barov", title = "Lord Alexei Barov",
      encounter = 2807,
      npcs = { 10504 }, model = 10504,
      hint = "Of the six rooms around the school's last hall, one belongs to the man who once owned the house.",
      note = "He showed me the family portraits. He was standing in front of his own, and looked worse.",
    },
    {
      id = "scholomance-lady-illucia-barov", title = "Lady Illucia Barov",
      encounter = 2806,
      npcs = { 10502 }, model = 10502,
      hint = "Of the six rooms around the school's last hall, one belongs to the wife who signed the house away.",
      note = "She said that they were promised forever. I looked around the room. They had got it.",
    },
    {
      -- He is called with the brazier from the Dungeon Set 2 quests.
      id = "scholomance-kormok", title = "Kormok",
      encounter = 3055,
      npcs = { 16118 }, model = 16118,
      hint = "In the vault of the cold scholar, light the right brazier, and somebody comes up to complain.",
      note = "He brought his servants, large and small. I had brought sandwiches, for a smaller party.",
    },
    {
      id = "scholomance-darkmaster-gandling", title = "Darkmaster Gandling",
      encounter = 2801,
      npcs = { 1853 }, model = 1853,
      hint = "When the six rooms are quiet, go and see the headmaster.",
      note = "He pointed at me, and I was in another room, with the door shut and company.",
      tale = "Gandling fell, and no bell rang. The pupils sat where they were. Nobody had told them.",
    },
  },
})

Pages.Add({
  title = "Stratholme", continent = "Dungeons", instanceID = 329,
  pages = {
    {
      id = "stratholme-the-unforgiven", title = "The Unforgiven", glows = true,
      encounter = 472,
      npcs = { 10516 }, model = 10516,
      hint = "In the first square of the burning city, the crowd is cold to the touch, and one of them is colder.",
      note = "Everyone there wanted something said to them. I did not know what it was.",
    },
    {
      id = "stratholme-timmy-the-cruel", title = "Timmy the Cruel",
      encounter = 474,
      npcs = { 10808 }, model = 10808,
      hint = "Clear the crusaders' square in the burning city, and a child comes out to see who won.",
      note = "Somebody once knitted him that shirt. I try not to think about it.",
    },
    {
      id = "stratholme-malor-the-zealous", title = "Malor the Zealous",
      encounter = 476,
      npcs = { 11032 }, model = 11032,
      hint = "In the red bastion, somebody is so sure that he is right that he has locked the proof in a box.",
      note = "He called me a monster, at the top of his voice, with the dead at the door behind him.",
    },
    {
      id = "stratholme-postmaster-malown", title = "Postmaster Malown", glows = true,
      encounter = 2798,
      npcs = { 11143 }, model = 11143,
      hint = "There are three letterboxes in the burning city. Open them all, and somebody will want to see a stamp.",
      note = "He has never missed a delivery. I was handed a parcel, and then several more, from above.",
    },
    {
      id = "stratholme-cannon-master-willey", title = "Cannon Master Willey",
      encounter = 475,
      npcs = { 10997 }, model = 10997,
      hint = "On the market street, before the red bastion, a man with a great many shells is waiting for a reason.",
      note = "I asked what was loaded. He said that he was.",
    },
    {
      id = "stratholme-archivist-galford", title = "Archivist Galford",
      encounter = 477,
      npcs = { 10811 }, model = 10811,
      hint = "In the red bastion, the history of the last good people is being written by somebody with a match.",
      note = "He had written down everything but the truth. I left the door open, for the sparks.",
    },
    {
      id = "stratholme-balnazzar", title = "Balnazzar",
      encounter = 478,
      npcs = { 10813 }, model = 10813,
      hint = "At the end of the red bastion, the grand crusader prays. Wait until he has finished.",
      note = "He had a kind old face. It came off.",
      tale = "They fought the dead for years, in his name. Balnazzar, I think, never laughed so much.",
    },
    {
      id = "stratholme-baroness-anastari", title = "Baroness Anastari", glows = true,
      encounter = 479,
      npcs = { 10436 }, model = 10436,
      hint = "Of the three dark towers on the dead side of the city, one has somebody in it who screams.",
      note = "For a while I was not myself. I was her. I am told that I hit quite hard.",
    },
    {
      id = "stratholme-nerubenkan", title = "Nerub'enkan",
      encounter = 480,
      npcs = { 10437 }, model = 10437,
      hint = "Of the three dark towers on the dead side of the city, one has something in it with too many legs.",
      note = "The floor opened, and small ones came out. I had only just made peace with the large one.",
    },
    {
      id = "stratholme-maleki-the-pallid", title = "Maleki the Pallid",
      encounter = 481,
      npcs = { 10438 }, model = 10438,
      hint = "Of the three dark towers on the dead side of the city, one has frost on the inside.",
      note = "He looked as ill as I felt. Then he took what was left of my color.",
    },
    {
      id = "stratholme-magistrate-barthilas", title = "Magistrate Barthilas",
      encounter = 482,
      npcs = { 10435 }, model = 10435,
      hint = "On the dead side of the city, somebody sees you, and runs. He is not running away.",
      note = "I have chased many officials. This was the first one who turned around.",
    },
    {
      id = "stratholme-ramstein-the-gorger", title = "Ramstein the Gorger",
      encounter = 483,
      npcs = { 10439 }, model = 10439,
      hint = "When the three dark towers fall silent, the gate of the slaughter yard opens for the cook's helper.",
      note = "He had a hook, and good aim. I have seen that yard from very close.",
    },
    {
      id = "stratholme-baron-rivendare", title = "Baron Rivendare",
      encounter = 484,
      npcs = { 10440 }, model = 10440,
      hint = "In the last house on the dead side of the city, somebody waits with his horse saddled.",
      note = "We had forty-five minutes. I spent two of them looking at the horse.",
      tale = "Rivendare fell, and the bells of the dead side stopped. His horse was still saddled.",
    },
    {
      -- He walks the streets only now and then.
      id = "stratholme-hearthsinger-forresten", title = "Hearthsinger Forresten", rare = true, glows = true,
      encounter = 473,
      npcs = { 10558 }, model = 10558,
      hint = "On the festival street of the burning city, now and then, somebody is still playing.",
      note = "It was a fine tune. I knew how it ended, and so, I think, did he.",
    },
  },
})

Pages.Add({
  title = "Shaper's Terrace", continent = "Dungeons", instanceID = 3001,
  pages = {
    {
      id = "shapersterrace-titanosaur", title = "Titanosaur",
      encounter = 3498,
      npcs = { 253201 }, model = 253201,
      hint = "On the paved road of the old makers' garden, the tallest of the trees is out for a walk.",
      note = "I hid in its footprint. There was room for all of us.",
    },
    {
      id = "shapersterrace-izharel-and-torrel", title = "Izha'Rel and Tor'Rel", glows = true,
      encounter = 3499,
      npcs = { 253218, 261811 }, model = 253218,
      hint = "On the dirt path of the makers' garden, one hunter leaves scorch marks, and the other leaves frost.",
      note = "I was too hot on the left and too cold on the right. In the middle, I was lunch.",
    },
    {
      id = "shapersterrace-thunderhoof", title = "Thunderhoof",
      encounter = 3500,
      npcs = { 261812 }, model = 261812,
      hint = "Along the southern rim of the makers' garden, there is a storm with four legs.",
      note = "I sheltered under a tree. I should like to say a word about trees.",
    },
    {
      id = "shapersterrace-venomridge", title = "Venomridge",
      encounter = 3501,
      npcs = { 261813 }, model = 261813,
      hint = "Among the tar in the makers' garden, south of the crystal with no color, the mud has a bite.",
      note = "All of us felt ill at the same time. We had not even eaten the same thing.",
    },
    {
      id = "shapersterrace-direhorn-matriarch", title = "Direhorn Matriarch",
      encounter = 3507,
      npcs = { 262127 }, model = 262127,
      hint = "On the eastern edge of the makers' garden, somebody's grandmother is grazing. Do not stand behind her.",
      note = "I went around the back, to be polite. That is not where politeness goes.",
    },
    {
      id = "shapersterrace-cinder", title = "Cinder", glows = true,
      encounter = 3503,
      npcs = { 261974 }, model = 261974,
      hint = "In the makers' garden, feed the red crystals to the red panel on the mountain.",
      note = "The panel said thank you. The mountain said something else.",
    },
    {
      id = "shapersterrace-bolt", title = "Bolt", glows = true,
      encounter = 3505,
      npcs = { 262081 }, model = 262081,
      hint = "Beside the tar, south of the crystal with no color, the air smells of rain, and something quick is in it.",
      note = "It went through me and on to my friends, like gossip.",
    },
    {
      id = "shapersterrace-snowtalon", title = "Snowtalon", glows = true,
      encounter = 3597,
      npcs = { 262297 }, model = 262297,
      hint = "Behind the waterfall in the makers' garden, a blue panel wants feeding, and then a hot drink would be nice.",
      note = "My feet froze to the floor. I had a moment to look at the cave. It is a pretty cave.",
    },
    {
      id = "shapersterrace-vitrix", title = "Vitrix",
      encounter = 3600,
      npcs = { 272561 }, model = 272561,
      hint = "In the northern cave of the makers' garden, a green panel wants feeding. Something else does, afterwards.",
      note = "I held my breath for as long as I could. It turned out that the air was only half of it.",
    },
    {
      id = "shapersterrace-nanaya", title = "Nanaya", glows = true,
      encounter = 3502,
      npcs = { 261809 }, model = 261809,
      hint = "At the great pillar in the makers' garden, the panels have to agree to wake her.",
      note = "Each time that I knew what she was, a crystal lit, and she was something else.",
      tale = "When Nanaya fell, every crystal dimmed. The garden wrote it down. It is still writing.",
    },
    {
      -- Nothing is known about where it is found.
      id = "shapersterrace-king-op", title = "King Op", rare = true,
      encounter = 3504,
      npcs = { 261993 }, model = 261993,
      hint = "Now and then the makers' garden has a ruler. Nobody has said where it holds court, so keep looking.",
      note = "I bowed, and it beat its chest. I beat mine. Only one of us had the chest for it.",
    },
  },
})
