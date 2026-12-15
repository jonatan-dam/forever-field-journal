# Forever Field Journal

A field journal of the beasts and creatures of World of Warcraft: Forever (client 1.60.x).

## What it will be

Each beast or creature gets a page in the journal. A page starts as a dark silhouette, with a cryptic hint about where the creature lives and a short note from the journal's author. Target the creature and the page fills in: its 3D model, when you logged it, and the zone where you found it. Creatures that look alike, such as a Young Wolf and a Timber Wolf, share one page.

## What this version does

This is a **test version**. It has no journal yet. It answers two questions about what the game lets addons do in Forever:

1. **Can an addon read who your target is?** Forever's engine can hide some values from addons. `/fj probe` records what the game reports about your target and whether any of it is hidden.

Your results are saved in the addon's saved variables when you `/reload` or log out.

## Commands

`/fj` and `/fieldjournal` do the same thing.

| Command | What it does |
|---|---|
| `/fj help` | Lists the commands. |

## License

GPL-3.0-or-later. See `LICENSE`.
