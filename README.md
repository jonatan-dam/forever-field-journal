# Forever Field Journal

A field journal of the beasts and creatures of World of Warcraft: Forever (client 1.60.x).

## What it does

Each beast or creature has a page in the journal. A page starts as a dark silhouette, with a cryptic hint about where the creature lives and a short note from the journal's author. Target the creature, alive, and the page fills in: its 3D model, its name, when you logged it, and the zone where you found it. Creatures of the same kind, such as a Small Crag Boar and an Elder Crag Boar, share one page. It says how many of its kinds you have met, and once there are two, the arrows beside the name turn to the others: the look of each, and when and where you met it first.

Click the book on the minimap's edge, or type `/fj`, to open the journal. Drag a creature to turn it and scroll over it to zoom, silhouettes too. *Previous* and *Next* turn the pages.

Each zone is a chapter. Click the zone's name, or *Contents*, to see every chapter and how much of it you have filled in, and click a zone to go there. The journal opens at the zone or dungeon you are in, if it has a chapter, or at a page you filled in while it was closed.

Click *Search* to look for a zone or dungeon, or for a creature in the journal that is open. A creature you have not met yet is not found, because its name is still a secret.

Drag the journal by its edge to move it: it stays where you put it. It also remembers whether you last looked at *This character* or *Account*.

Drag the minimap button to move it. `/fj minimap` hides it. `/fj options` opens the journal's page in the game's options, under AddOns, where you can also change the journal's size.

When a page fills in while the journal is closed, a slip of paper at the top of the screen says so for a few seconds. The tooltip of a creature that has a page says whether it, and its kind, is in your journal yet, except in dungeons. Another kind on a page you have filled in gives only a line in chat.

- **Chapters:** 75, with 1440 pages in all: 44 zones (the open world of the Eastern Kingdoms and Kalimdor, and the zones that are new in Forever), 28 dungeons and 3 raids.
- **Dungeons and raids** have a page for each boss fight. Win the fight to fill in its page. The other creatures there have no pages, because in a dungeon the game hides from addons who a creature is. For the same reason the *Ring of Law* page in Blackrock Depths shows the arena's judge, not the champion you fought. Fights you won before this version are not filled in. Some bosses, and most rare ones, have no page, because it is not known how the game reports their fights. Some can only be fought by one faction, such as the Lost Dwarves of Uldaman.
- **Great bosses:** every raid boss, and the final boss of each dungeon, has a few more words on its page. They show once you have beaten it. The notice for such a page is grander, stays longer and makes a sound.
- **Long chapters:** scroll the list, or click *More* below it.
- **Critters, and many of the named elites and bosses** of the open world, stand among the other creatures of their zone.
- **Rare creatures** have pages of their own, under a *Rare* heading at the end of their zone.
- **Creatures found in several zones** have one page, in the chapter where you usually meet them first. Meeting one anywhere fills it in.
- **Two journals:** *This character*, which opens first until you choose the other, has only the pages this character has filled in, with its own times and places. *Account* has every page any of your characters has filled in.
- **Not every target has a page.** Townspeople and guards have none, nor have people who belong to no gang or cult. A gang has one page for all its members. Also without a page are some elites, among them those whose kind is not known yet, and the creatures of dungeons and raids, apart from the bosses.
- **Corpses do not count.** You have to meet a creature alive.
- **Creatures you met before installing the addon** are not filled in. Target one again. The same goes for the other kinds on a page that was filled in before version 1.1.0.
- **Creatures that glow,** such as ghosts, fire and other elementals, would shine through a silhouette. Until you meet one, its page has a dark icon with a "?" instead.
- If a creature's model cannot be shown, its page has an icon instead.
- The game can hide who a target is from addons. The journal then logs nothing. This has not been seen in the open world, where normal creatures, some elites and a rare have been tested. In dungeons every creature is hidden.

## Commands

`/fj` and `/fieldjournal` do the same thing.

| Command | What it does |
|---|---|
| `/fj` | Opens or closes the journal. |
| `/fj options` | Opens the journal's page in the game's options. It does not open in combat. |
| `/fj size [60 to 130]` | Sets the journal's size in percent. Without a number, it gets its normal size and goes back to the middle of the screen. |
| `/fj minimap` | Hides the minimap button, or shows it again. |
| `/fj notice` | Turns the notice for a new page off, or on again. The line in chat stays. |
| `/fj tooltip` | Turns the journal's line on creature tooltips off, or on again. |
| `/fj fights` | Shows the boss fights you won whose number the journal does not know, in a box to copy them from with Ctrl+C. Please report them on the addon's CurseForge page, so they can get a page or so the page they have fills in for everyone. The game does not report every fight: if the list is empty and a boss filled in no page, report its name. |
| `/fj help` | Lists the commands. `/fj help testing` lists the ones for testing. |
| `/fj probe` | For testing. Records what the game reports about your target: its ID, name, creature type and family, classification and level, plus your zone, whether you are in combat or in an instance, and the time. Prints one line; values the game hides show as *hidden*. Players and their pets are skipped; when the game hides whether the target is a player's, the entry is kept without its name. |
| `/fj probe auto` | Turns automatic probing on or off (`/fj probe auto on`, `/fj probe auto off`): each new target is recorded. |
| `/fj probe clear` | Deletes the recorded entries. The last 1000 are kept otherwise. |
| `/fj model [NPC ID]` | For testing. Opens the silhouette test for that creature, or for the last creature you probed. Drag a model to turn them all. Which model methods the game offers is saved too. |
| `/fj check [zone]` | For testing. Checks that the game has a 3D model for every creature of a zone's chapter, and whether the creatures that share a page have the same shape. Without a zone it takes the one you are in; `/fj check all` takes every chapter, and `/fj check dungeons` or `/fj check raids` all of a group. A small window shows how far it is. Chat only gives the counts; which creatures they are is saved on `/reload`. Checking a zone again replaces its results, but every model a creature has come with is kept, because the game may give one creature a different look each time. |
| `/fj check stop` | Ends the check. What it found so far is kept. |
| `/fj check clear` | Deletes the results. |

## License and credits

GPL-3.0-or-later. See `LICENSE`.

The creature IDs in the `Pages*.lua` files, and which of them are the same creature, were checked against, and partly taken from, the database of [Questie](https://github.com/Questie/Questie), which is licensed under GPL-3.0. The directions in the hints were checked against it too. Thanks to its authors. The hints and notes are written for this addon, and so is the book's artwork.
