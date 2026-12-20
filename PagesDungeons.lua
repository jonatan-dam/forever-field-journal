-- The journal's chapters of the dungeons. Pages.lua says what each field is, and
-- credits Questie's database (GPL-3.0) for the NPC IDs.
--
-- In a dungeon the game hides who every creature is, so targeting one cannot
-- fill in its page. It does say which boss fight was won. So these chapters
-- have the bosses only, one page for each fight (`encounter`), and winning the
-- fight fills the page in. The encounter IDs are those the game's boss events
-- give; which fights a dungeon has was checked against ForeverDungeonJournal.
local _, ns = ...
local Pages = ns.Pages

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
      id = "blackrockdepths-emperor-dagran-thaurissan", title = "Emperor Dagran Thaurissan", encounter = 245,
      npcs = { 9019 }, model = 9019,
      hint = "At the very bottom of the mountain stands a throne, and it is taken.",
      note = "I bowed as low as I could, and was still looked down on.",
    },
  },
})
