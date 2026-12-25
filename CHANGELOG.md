# Changelog

## 1.2.0

- 97 new pages, 1440 in all, most of them for creatures you could target without getting a page:
  - Mount Hyjal has 21 of them. The tainted animals no longer share a page with the healthy ones, and the Hyjal Bear, the Mountain Squallclimber, the Noxious Slime, the Elfin Rabbit and others have pages at last.
  - The other 76 are spread over 26 zones, such as the Ridgeshade spiders of Durotar, the Maddened Rotclaw and the old elementals of the Wetlands, the Lost Knights of Duskwood, the Honey Wasp of Azshara, the bears and bats of Shen'dralas, and Ghostmaw of Riverglades.
  - The gangs and cults of the open world have one page each, in the zone where you usually meet them first: the Defias, the Venture Co., the Scarlet Crusade, the Syndicate, the Bloodsail, the Burning Blade and eleven more. Any member fills in the page of the gang.
- More creatures fill in the page of their kind, such as the Felguard Sentinel, the Blackmaw furbolgs of Azshara and the Twilight's Hammer of Silithus.
- Pages you have filled in stay filled in; target one of these creatures again to fill in its new page.

## 1.1.0

- Kinds met: when several kinds of creature share a page, such as the five crag boars of Dun Morogh, the page says how many of them you have met, and the arrows beside the name turn to each one: its look, and when and where you met it first. The tooltip says when a creature's kind is still missing. Until now the journal kept only the first one, so target the others again to add them.
- Search: the word *Search* on the left page finds zones and dungeons, and creatures that are in your journal. A creature you have not met yet is never found.
- The journal remembers where you put it, and whether you last looked at this character's pages or the account's.
- The size of the journal can be changed, with `/fj size` or on the options page.
- An options page in the game's options, under AddOns. `/fj options` opens it.
- `/fj fights` shows the boss fights to report in a box that you can copy from, with the journal's version and the game's language.

## 1.0.0

The first full release: 1343 pages, for 44 open-world zones, 28 dungeons and 3 raids. Since 0.2.0-beta3:

- 185 new pages in the open world, for creatures you could target without getting a page:
  - Critters, such as deer, squirrels, sheep, toads and rats. Each kind has one page, in the zone where you usually meet it first.
  - Monsters and beasts that were missing, such as the Flesh Golem and the Carrion Vulture of the Western Plaguelands.
  - Many of the named elites and bosses of the open world, such as Hogger, Araj the Summoner, King Mukla and Lord Kazzak.
- More creatures fill in the page of their kind, such as the Decaying Horror on the Rotting Behemoth page.
- Pages no longer mix creatures of different shapes. The Blazing and Inferno Elementals of Searing Gorge, the four exiles of Arathi, the whelps of Swamp of Sorrows, Dustwallow Marsh and Winterspring, the Hederine demons, the four Cauldron Lords, the Servants of Razelikh and others have pages of their own; some creatures moved to the page of their kind. Pages you filled in stay filled in; target the creature again to fill in its new page.
- The hint on the Battleboar page in Mulgore points the right way.
- If you have targeted any of these creatures before, target one again to fill in its page.
- Chapters for 28 dungeons and the 3 raids (Barrow Deeps, Hyjal Summit and Onyxia's Lair), with 251 pages, one for each boss fight that the game is known to report, which makes 1343 pages in all. Win the fight to fill in its page. In dungeons the game hides from addons who a creature is, so the other creatures there have no pages.
- Great bosses: every raid boss, and the final boss of each dungeon, has a few more words on its page, which show once you have beaten it. The notice for such a page is grander, stays longer and makes a sound.
- `/fj fights` lists the boss fights you won whose number the journal does not know. Please report them, so their pages can fill in for everyone.
- `/fj help` is shorter: `/fj help testing` lists the commands for testing.
- The Highland Horror has a page in its dungeon, the Excavation Site, instead of standing on a page in the Wetlands.
- For testing: `/fj check dungeons` and `/fj check raids` check all the chapters of a group.
- For testing: `/fj check` keeps every model a creature has come with, so checking again shows which creatures take a different look each time.
- For testing: `/fj probe` keeps the last 1000 entries instead of 200, so a whole dungeon fits.

## 0.2.0-beta3

- Four new pages, 907 in all, for creatures that stood on the page of another kind: the Living Decay (and the Rotting Sludge), the Deviate Coiler (and the Deviate Stinglash), the Deviate Lurker and the Bristleback Snortsnout. Pages you have filled in stay filled in; meet one of these creatures again to fill in its new page.
- The Harvest Sentry of Riverglades fills in the Harvest Golem page, in the Westfall chapter.

## 0.2.0-beta2

- A slip of paper at the top of the screen shows when a page fills in while the journal is closed. `/fj notice` turns it off.
- The tooltip of a creature that has a page says whether it is in your journal yet. `/fj tooltip` turns it off.
- Five creatures moved to the page of their own kind: the Highland Horror, the Swamp Talker, the Plains Prowler, the Arkkoran Muckdweller and the Arkkoran Oracle. Pages you have filled in stay filled in; meet a moved creature again to fill in its new page.
- For testing: `/fj check` finds creatures in the journal that the game has no 3D model for, and pages whose creatures have different shapes.

## 0.2.0-beta1

- The journal is here: an open book. Type `/fj` to open it.
- 44 chapters with 903 pages, rare creatures included: the zones of the Eastern Kingdoms and Kalimdor, and those new in Forever. Each page starts as a black silhouette with a hint and a note; target the creature, alive, to fill it in.
- Creatures that glow, such as ghosts and elementals, show a dark icon with a "?" instead of a silhouette until you meet them.
- A contents page lists the zones. The journal opens at the zone you are in.
- Two journals: one for the whole account, and one for each character.
- Drag a creature to turn it, and scroll over it to zoom in and out.
- A minimap button opens the journal. Drag it to move it; `/fj minimap` hides it.

## 0.1.0

- First test version. There is no journal yet: this version checks what the game lets addons read about your target, and whether a creature's 3D model can be drawn as a silhouette.
