# Forever Field Journal

A field journal of the beasts and creatures of World of Warcraft: Forever (client 1.60.x).

## What it will be

Each beast or creature gets a page in the journal. A page starts as a dark silhouette, with a cryptic hint about where the creature lives and a short note from the journal's author. Target the creature and the page fills in: its 3D model, when you logged it, and the zone where you found it. Creatures that look alike, such as a Young Wolf and a Timber Wolf, share one page.

## What this version does

This is a **test version**. It has no journal yet. It answers two questions about what the game lets addons do in Forever:

1. **Can an addon read who your target is?** Forever's engine can hide some values from addons. `/fj probe` records what the game reports about your target and whether any of it is hidden.
2. **Can a creature's 3D model be drawn as a black silhouette?** `/fj model` shows the same creature in five panels: normal light, two ways of turning the light off, black fog, and a fallback "?" over a dark icon. Tell the developer which panels come out black.

Your results are saved in the addon's saved variables when you `/reload` or log out.

## Commands

`/fj` and `/fieldjournal` do the same thing.

| Command | What it does |
|---|---|
| `/fj help` | Lists the commands. |
| `/fj probe` | Records what the game reports about your target: its ID, name, creature type and family, classification and level, plus your zone, whether you are in combat or in an instance, and the time. Prints one line; values the game hides show as *hidden*. Players and their pets are skipped; when the game hides whether the target is a player's, the entry is kept without its name. |
| `/fj probe auto` | Turns automatic probing on or off (`/fj probe auto on`, `/fj probe auto off`): each new target is recorded. |
| `/fj probe clear` | Deletes the recorded entries. The last 200 are kept otherwise. |
| `/fj model [NPC ID]` | Opens the silhouette test for that creature, or for the last creature you probed. Drag a model to turn them all. Which model methods the game offers is saved too. |

## License

GPL-3.0-or-later. See `LICENSE`.
