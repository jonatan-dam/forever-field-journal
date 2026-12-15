# Releasing Forever Field Journal

Releases are built by GitHub Actions (`.github/workflows/release.yml`) with the [BigWigs packager](https://github.com/BigWigsMods/packager). Pushing a version tag runs the tests. If they pass, it packages the addon and uploads the zip to CurseForge and to a GitHub release. The packager reads `## Interface: 16001` and files the upload under WoW Forever (game version 1.60.x).

## One-time setup

These need your accounts, so only you can do them. Steps 1 and 4 are done: the repository is on GitHub, and the project ID is in the TOC.

1. **Create the GitHub repository and push** (done). Create an empty repository on GitHub (no README, license or `.gitignore`: they are already here), private or public. Then, in this folder:
   ```
   git remote add origin https://github.com/<you>/forever-field-journal.git
   git push -u origin main
   ```
   The *Tests* workflow runs on that push. Check that it passes in the repository's Actions tab.
2. **Keep workflows read-only by default.** Under Settings > Actions > General > Workflow permissions, choose *Read repository contents and packages permissions*. The release job asks for the one write permission it needs (creating the GitHub release) itself, so it still works.
3. **Create the CurseForge project** in the CurseForge author console (authors.curseforge.com):
   - game: World of Warcraft;
   - name: *Forever Field Journal*;
   - license: GPL-3.0 (the addon is GPL-3.0-or-later; see `LICENSE`);
   - summary: the TOC's `## Notes` line works;
   - description: the README's *What it will be* and *What this version does* work;
   - logo: upload `art/logo.png` (1024×1024, drawn for this addon; `art/logo.svg` is the source). If you replace it, use a PNG of at least 400×400 px and **your own artwork**. No game icons, no Blizzard art, and nothing that looks like another franchise's creature catalogue;
   - a category that fits, such as Map & Minimap or Miscellaneous.
4. **Put the project ID in the TOC** (done). The project page shows it under *About Project*. It is this line in `ForeverFieldJournal.toc`, next to `## Version`:
   ```
   ## X-Curse-Project-ID: 1877703
   ```
5. **Create a CurseForge API token** in your CurseForge account settings, under *API Tokens*.
6. **Store the token on GitHub, in an environment named `release`.** The release job runs in that environment (`environment: release` in `release.yml`), so only version tags can read the token:
   1. In the repository, open Settings > Environments > New environment and name it `release`.
   2. Under *Deployment branches and tags*, choose *Selected branches and tags* and add a *Tag* rule `v*`.
   3. Add an environment secret named `CF_API_KEY` and paste the token.
   4. If there is also a repository secret named `CF_API_KEY`, delete it: workflows on any branch could read that one.

   Only the packager step of the release workflow is given the token, and pull requests from forks never see it. Environments need a public repository or a paid GitHub plan.

**Going further:**

- **If anyone else gets write access:** under Settings > Rules > Rulesets, add a tag ruleset for `v*` that only you can bypass. Then only you can start a release.

## Each release

1. Make sure `main` has everything you want in it, `npm test` passes, and you have checked it in game.
2. Add a heading for the new version at the top of `CHANGELOG.md`, with what changed for players. The whole file becomes the release notes on CurseForge.
3. Commit, then tag and push:
   ```
   git tag v0.1.0
   git push origin main v0.1.0
   ```
4. Watch the run in the repository's Actions tab. When it finishes, the zip is on the GitHub release and on CurseForge. CurseForge reviews a new project's first file before it is public.

The tag sets the version: the packager writes it into the TOC's `## Version: @project-version@`. A tag with `alpha` or `beta` in its name (`v0.2.0-beta1`) uploads as that release type; any other tag uploads as a release. While the addon is only the test version, consider tagging it as a beta (`v0.1.0-beta1`).

Without the `CF_API_KEY` secret or the project ID, the workflow still builds the zip and the GitHub release, and skips CurseForge. So you can try the workflow before the CurseForge project exists.

## Security

How the workflows are protected:

- **Read-only by default:** the workflows' token can only read, except in the release job, which may create the GitHub release.
- **Tokens:** the CurseForge token is given only to the packager step, never to the test job or to `npm`. The GitHub token is also given to the packager step, for the release. Checkout uses it only to read the repository, and does not keep it.
- **Forks:** pull requests from forks run the tests without any secrets, and the workflows never use `pull_request_target`.
- **Pinned actions:** each action is pinned to a full commit hash, so a moved or hijacked tag on GitHub cannot change what runs.
- **Credentials:** checkout leaves no credentials in the working copy.
- **Install scripts:** `npm ci --ignore-scripts` runs no install scripts from packages.
- **`.env` is gitignored:** the packager runs a `.env` file as shell code to read local tokens.

**To update a pinned action**, look up the commit of its new version:

```
git ls-remote --tags https://github.com/BigWigsMods/packager
```

For an annotated tag, use the line ending in `^{}`: that is the commit, not the tag object. Replace the hash in the workflow, and update the version in the comment next to it.

## What the zip holds

`ForeverFieldJournal/` with the TOC, its Lua files, `README.md`, `CHANGELOG.md` and `LICENSE`. `.pkgmeta` leaves out the development files (`art/`, `tests/`, `tools/`, `CLAUDE.md`, this file, the npm files), and the packager always leaves out files starting with a period (`.github/`, `.claude/`, `.gitignore`).

## License and borrowed data

The addon is GPL-3.0-or-later. Later versions may use creature spawn data derived from Questie's database, which is GPL-3.0: keep the attribution that comes with it (see `CLAUDE.md`), and keep the addon under a GPL-compatible license.
