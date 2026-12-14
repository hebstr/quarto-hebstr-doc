# DESIGN-RELEASE.md

Decided with the user on 2026-12-14, through `/design`.
Versionary (`jolars/versionary`, read and run at 1.11.1) computes the version, writes `CHANGELOG.md`, creates the `vX.Y.Z` tag and the GitHub Release; the hand release and its curated changelog rules end at the adoption commit.
The tool's reading, costs and revisit trigger are in `~/dotfiles/_meta/notes/dev/versionary-reco.md`; this note holds what is specific to this repository.

## The release is the user's squash merge of a versionary PR

- `review-mode: "pr"`, the tool's default: a job runs `versionary run` on each push to `main`, opens or updates the `versionary/release` PR when a `feat`, `fix` or breaking commit is pending, and publishes the tag and the GitHub Release on the push that merges it.
- The job lives in `render.yml`, `needs: render`, on `push` only (the « CI and release » recipe of versionary's `docs/guide/workflows.md`): no tag leaves a red `main`, and `quarto add …@<tag>` distributes every tag.
- Token: the built-in `GITHUB_TOKEN`, with the repository setting « Allow GitHub Actions to create and approve pull requests » turned on by the user (`can_approve_pull_request_reviews` read `false` on 2026-12-14).
  Nothing downstream needs the tag push to trigger a workflow, so no PAT; the release PR, opened by that token, runs no check, and the merge push runs `render.yml`.
- `jolars/versionary` is pinned by SHA with `versionary-version` set, and moves with the workflows' actions block (`AGENTS.md` « Release and git »).
- `release.yml` goes: its `awk` extracts `## <version> (`, and the generated heading opens on `## [`.
- The PR is merged by squash, never by merge commit.
  `isReleaseCommitMessage` (`src/release/commit.ts`) recognises the squashed subject `chore(release): vX.Y.Z (#N)` and the `Versionary-Release: true` trailer the squash body keeps (`squash_merge_commit_message` is `COMMIT_MESSAGES`); a merge commit's subject matches neither and would rest on `hasReleaseStateChangeAtHead`, not read.
- Agents never merge the release PR, as they never tagged.

## Breaking commits bump the major

- Past 1.0 a `!` or a `BREAKING CHANGE` footer gives a major, the tool's intent; the first release under versionary is 2.0.0.
- The repository shipped breaking changes in minors by hand (1.2.0, 1.3.0, 1.5.0, 1.6.0, 1.7.0): that practice ends.
  The extension has no consumer but its author, so a major breaks nobody, and a consumer pins a tag anyway.
- `Release-As` stays available but is not the policy.
  It wins over a computed major only when its commit changes a file: `git log <range> -- <pathspec>` (`src/git/commits.ts`) drops an empty commit, footer included, without a warning (both measured, below).

## The commit type writes the changelog

- `feat` and `fix` only for what a consumer of the extension sees; a test fix is `test`, a fix to the demo page is `docs(example)`, a dependency update is `chore(deps)` unless it breaks.
- A fix to a feature not yet released is removed from the window with `versionary exclude <sha>` while the release PR is open; a mistyped commit is retyped with `versionary correct <sha> --message …`.
  Both write `commit-overrides` into `versionary.jsonc`, committed as `chore`.
- A breaking commit names what breaks in its description, the only text the generated entry prints.
- `AGENTS.md` « Release and git » carries these rules, and its « SCSS » public-API bullet calls a rename a breaking commit (`!`).

## The takeover is one commit with fixed content

- Version source: a root `version.txt` (`simple` reads the whole file), with a `regex` extra-file rule `^version: (\d+\.\d+\.\d+)$` on `_extensions/hebstr-doc/_extension.yml`.
- `CHANGELOG.md`: the `## Unreleased` block and the intro paragraph are removed.
  Left in place, the block becomes the release heading with its curated sub-sections above the generated ones (two « Bug Fixes », « Breaking Changes » beside « Breaking changes »), and the intro lands between the new section and `## 1.14.0`.
- `commit-overrides`:
  - `correct 659abea --message "chore(deps)!: require Quarto 1.10.19 with the embedded code-window 1.11.0"`: the update carries the Quarto minimum and was typed `chore`;
  - `exclude` `b75dee5` (demo page), `e9eebc0` (test harness), `089cf24`, `0853511` and `3b3a899` (fixes to the unreleased code-window 1.11.0 adaptations).
- Accepted loss: two curated lines get no entry, the « Code » button of a folded block with a `filename` and the highlighted-lines chip on the dark scheme.
  `089cf24` wrote them, but its code repairs defects `659abea` introduced (the `opens_fold` pattern of `filters/code-fold-window.lua`, the `--code-window-bg` line of `theme-base.scss`, both absent at `v1.14.0`): what changes for a consumer against 1.14.0 comes with the code-window 1.11.0 update itself.

## Measured on a scratch clone, 2026-12-14

Two trials at `b75dee5`, push URL disabled, no GitHub token in the environment, `npx --yes versionary@1.11.1`.

- `verify` passes; `plan` gives 1.15.0 from the 30 commits; after the `correct` above (first wording), 2.0.0.
- A `Release-As: 1.15.0` footer on an empty commit: plan unchanged at 2.0.0, the window still 30 commits.
  The same footer on a commit adding `version.txt` and `versionary.jsonc`: 1.15.0, 31 commits.
- A `direct` run committed `chore(release): v2.0.0` with the trailer, changed only the `version:` line of `_extension.yml`, wrote `.versionary-manifest.json` and `version.txt`, then failed its push and created no tag.

## Rejected

- `review-mode: "direct"` on `workflow_dispatch`: off the tool's documented trigger (a push after CI), the Action's stale-run guard covers `push` only (`src/action/index.ts`), and the generated section becomes public with no review before the tag.
- The CLI run locally by the user: Node and a release token on the machine at each release, and the tag within an agent's reach.
- `Release-As` footers keeping breaking changes in minors: a hand step in every breaking window, silently void on an empty commit.
- Emptying nothing and relying on release highlights: the trial shows duplicated sections.

## Open

- Untested until the first real release: PR creation with `GITHUB_TOKEN` once the setting is on, and publication on the squash merge push.
  Either failing, or a release whose output needs hand repair after the merge, is the revisit trigger of `versionary-reco.md`.
- `hasReleaseStateChangeAtHead`, the merge-commit path, is not read; the squash rule makes it moot.
- Owed to the user before the takeover commit: keep the `exclude` of `089cf24`, or give the two changes above an entry against 1.14.0, through `correct 089cf24` or inside the `correct` message of `659abea` (found after the approval of 2026-12-14, which assumed both came with `659abea` alone).
- The `commit` skill, outside this repository, types commits from its own rules; whether it reads `AGENTS.md` « Release and git » before typing a `fix` is unchecked.
