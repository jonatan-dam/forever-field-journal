-- The journal's chapters of the raids. They work as those of the dungeons do: see
-- PagesDungeons.lua. Every boss of a raid has a tale.
--
-- The encounter and instance IDs come from the boss mod BigWigs (its module for
-- Forever), the NPC IDs from there and from ForeverDungeonJournal. None of them
-- has been seen in game here yet. Where the two name different creatures for one
-- boss, the page has both, and shows the one ForeverDungeonJournal has a picture of.
local _, ns = ...
local Pages = ns.Pages

Pages.Add({
  title = "Barrow Deeps", continent = "Raids", instanceID = 3052,
  pages = {
    {
      id = "barrowdeeps-chillhowl", title = "Chillhowl",
      encounter = 3491,
      npcs = { 259867 }, model = 259867,
      hint = "Coming down from Winterspring, the first cave has deep snow in it, and some of it is fur.",
      note = "It roared, and all of us slid towards it. I have never been so eager to fall over.",
      tale = "Chillhowl had not seen the sun in an age. We left the door open, and let some in.",
    },
    {
      id = "barrowdeeps-khalith-the-dreadspinner", title = "Khalith the Dreadspinner",
      encounter = 3489,
      npcs = { 259902, 271308 }, model = 259902,
      hint = "Two weavers share one hall under the hill, and neither likes to be left alone.",
      note = "One of them never looked at whoever hit her. She had picked me out when I came in.",
      tale = "Khalith and Arrax fell within a breath of each other. It is the only way that it works.",
    },
    {
      id = "barrowdeeps-elder-tangleclaw", title = "Elder Tangleclaw",
      encounter = 3486,
      npcs = { 259904 }, model = 259904,
      hint = "Under the hill, an old priest has planted four poles: fire, wind, water and earth.",
      note = "I was in a bubble, then on fire, then both. He seemed to think that it was a blessing.",
      tale = "Tangleclaw asked all four powers for help at the end. They came, and it was not enough.",
    },
    {
      id = "barrowdeeps-amethrax", title = "Amethrax", glows = true,
      encounter = 3484,
      npcs = { 259907 }, model = 259907,
      hint = "Where the floor under the hill turns purple, count the crystals. One is counting you.",
      note = "I put my back against the wall. It put the wall against my back.",
      tale = "Amethrax broke along one clean line. The smaller stones still lean towards where it stood.",
    },
    {
      id = "barrowdeeps-well-of-sorrow", title = "Well of Sorrow", glows = true,
      encounter = 3483,
      npcs = { 259866 }, model = 259866,
      hint = "Under the hill there is a pool that glows. All that was ever wept there is still in it.",
      note = "I looked in, and it looked sad. Then it stood up, and I was the one who was sad.",
      tale = "The pool is only water now. I drank from it. It tasted of salt, and I felt lighter.",
    },
    {
      id = "barrowdeeps-ravus-and-darlissa", title = "Ravus and Darlissa",
      encounter = 3485,
      npcs = { 259905, 259906 }, model = 259905,
      hint = "Behind the wardens' door, on the right, two prisoners have only each other.",
      note = "One of them smiled, and I walked over. I do not remember deciding to.",
      tale = "Ravus and Darlissa had one life between them. It ended for both in the same moment.",
    },
    {
      id = "barrowdeeps-dellynar-songwood", title = "Del'lynar Songwood",
      encounter = 3487,
      npcs = { 259911 }, model = 259911,
      hint = "Behind the wardens' door, on the left, somebody is filling the room with magic.",
      note = "Time stopped. I know that, because I was in the middle of saying so.",
      tale = "Songwood had counted each day in there. The scratches on the wall go up and out of sight.",
    },
    {
      id = "barrowdeeps-sonya-darkhallow", title = "Sonya Darkhallow",
      encounter = 3490,
      npcs = { 259912, 278397 }, model = 278397,
      hint = "Up the last stairs under the hill is a round room, where stone owls watch the visitors.",
      note = "Knives came from every side, and there was only her. I hid behind an owl. It told on me.",
      tale = "Darkhallow fell among her owls. Their eyes stayed lit for an hour, and then they closed.",
    },
    {
      id = "barrowdeeps-umbrinoth", title = "Umbrinoth",
      encounter = 3488,
      npcs = { 259913 }, model = 259913,
      hint = "The last room under the hill is not the last. Undo a death there, and you may go on.",
      note = "I had thought that we were finished. Something behind the wall had thought so too.",
      tale = "Nobody wrote down why Umbrinoth was kept there, only how deep. It was not deep enough.",
    },
  },
})

Pages.Add({
  title = "Hyjal Summit", continent = "Raids", instanceID = 2981,
  pages = {
    {
      id = "hyjalsummit-bandalar", title = "Bandalar",
      encounter = 3337,
      npcs = { 249790 }, model = 249790,
      hint = "Below the crown of the great tree, somebody on four legs holds the only way in.",
      note = "He called the forest, and it came. He called the sky, and I moved away from my friends.",
      tale = "Bandalar kept that gate against everyone. I have wondered, since, what he was keeping in.",
    },
    {
      id = "hyjalsummit-ancient-of-decay", title = "Ancient of Decay",
      encounter = 3344,
      npcs = { 250076 }, model = 250076,
      hint = "East of the gate, in the green maze, one of the oldest trees has begun to come apart.",
      note = "Mushrooms grew where I had been standing. I had been standing there for a moment only.",
      tale = "By evening there were seedlings on it. The forest does not waste anything, nor anyone.",
    },
    {
      -- Three fight in turn: Vaelorian, Basaltus and Astraea. The page shows the first.
      id = "hyjalsummit-time-lost-battalion", title = "Time-Lost Battalion",
      encounter = 3339,
      npcs = { 250081, 250080, 261790 }, model = 250081,
      hint = "In the green maze, three captains are still fighting a war that ended ages ago.",
      note = "I told them that they had won. They asked which year it was, and did not like the answer.",
      tale = "We stood there for a while. Then one of us said it aloud: the war is over. Dismissed.",
    },
    {
      -- She rides the hippogryph Stormwraith (250071) in the fight. The page shows her.
      id = "hyjalsummit-sylvestris-dusksong", title = "Sylvestris Dusksong",
      encounter = 3340,
      npcs = { 257638 }, model = 257638,
      hint = "At the end of the green maze, an archer and something with feathers share one life.",
      note = "I watched the sky for the one, and the bushes for the other. They swapped.",
      tale = "Dusksong and her mount had sworn to live and die as one. They kept both halves of it.",
    },
    {
      id = "hyjalsummit-old-gloomlurker", title = "Old Gloomlurker", glows = true,
      encounter = 3338,
      npcs = { 250070 }, model = 250070,
      hint = "North of the gate is a lake with a mist on it. Stay in the water. You will not want to.",
      note = "I could not see it. After a while I could not see my friends, or my hands.",
      tale = "The mist lifted from the lake, and there was a far shore. Nobody had known of it.",
    },
    {
      id = "hyjalsummit-gharalis-the-abyssal", title = "Gharalis the Abyssal",
      encounter = 3345,
      npcs = { 250075 }, model = 250075,
      hint = "Bring up the pearls from the floor of the northern lake, and what swims there will come.",
      note = "It had a sail on its back, and nobody on board.",
      tale = "Something had been wearing Gharalis like a coat. He sank slowly, and looked grateful.",
    },
    {
      id = "hyjalsummit-kathris-the-haunted", title = "Kathris the Haunted", glows = true,
      encounter = 3346,
      npcs = { 250077 }, model = 250077,
      hint = "When the great swimmer of the northern lake dies, look at what climbs out of it.",
      note = "All the voices spoke at once, and one of them was asking for help.",
      tale = "The voices left Kathris one at a time. The last one to go was her own.",
    },
    {
      id = "hyjalsummit-anara-chillwind", title = "Anara Chillwind",
      encounter = 3341,
      npcs = { 249787 }, model = 249787,
      hint = "On the snowy peaks to the south, a priestess serves the moon, and what hides it.",
      note = "First she was light, then she was dark. Then there was a hole in the air, and I ran.",
      tale = "That night the moon came up over the peaks. It had a bite out of it, and then it did not.",
    },
    {
      -- To win, the bear Ala'ro (250073) is healed. The page shows the elder.
      id = "hyjalsummit-elder-minderel", title = "Elder Minderel",
      encounter = 3342,
      npcs = { 253861 }, model = 253861,
      hint = "On the southern peaks a great bear is in pain. Heal it, and whoever hurt it can be hurt.",
      note = "Nothing that I threw at him landed. So I put down my axe, and held the bear's paw.",
      tale = "The bear Ala'ro got up, shook off the thorns, and went home. He stepped over the elder.",
    },
    {
      id = "hyjalsummit-tracker-stillwind", title = "Tracker Stillwind",
      encounter = 3343,
      npcs = { 250074 }, model = 250074,
      hint = "Where the southern peaks end in a cliff, somebody has been reading your footprints.",
      note = "The air itself pushed me to the edge. I dug in my heels, and left some very fine prints.",
      tale = "Stillwind's last arrow went out over the edge. I listened for it. I am still listening.",
    },
    {
      id = "hyjalsummit-council-of-thorns", title = "Council of Thorns",
      encounter = 3347,
      npcs = { 250082, 250083, 250084, 250085 }, model = 250082,
      hint = "When ten have fallen, the roots open. Four druids there share whatever you give them.",
      note = "One healed, one clawed, one sang, and one was polite to me. I was most afraid of that one.",
      tale = "They swore to share every wound for the tree. Nobody had asked the tree.",
    },
    {
      id = "hyjalsummit-nythus-the-dreambound", title = "Nythus the Dreambound",
      encounter = 3348,
      npcs = { 250078 }, model = 250078,
      hint = "Among the roots of the great tree, where the floor fell in, something winged is asleep.",
      note = "I pinched myself. It did not help. It was not my sleep.",
      tale = "Nythus opened his eyes only at the end. He seemed surprised to see us, and not unhappy.",
    },
    {
      -- BigWigs has the first ID in this fight (Valdrus Blackthorne), ForeverDungeonJournal
      -- shows the second.
      id = "hyjalsummit-the-wild-king", title = "The Wild King",
      encounter = 3349,
      npcs = { 250079, 256409 }, model = 256409,
      hint = "At the very end of the great tree's roots, somebody has been given a crown.",
      note = "Everything in the forest bowed when he stood up. I am sorry to say that I did as well.",
      tale = "The crown of the Wild King took root where it fell. Please, leave it where it is.",
    },
  },
})

Pages.Add({
  title = "Onyxia's Lair", continent = "Raids", instanceID = 249,
  pages = {
    {
      id = "onyxiaslair-onyxia", title = "Onyxia",
      encounter = 1084,
      npcs = { 10184 }, model = 10184,
      hint = "In the marsh, past the bones, a cave breathes in and out. She once had a better address.",
      note = "She took a deep breath. Somebody shouted a word, and all of us ran for the walls.",
      tale = "Onyxia had whole kingdoms at her table. They never saw the scales. Bring them the head.",
    },
  },
})
