# DESIGN-RELEASE.md

Decided with the user on 2026-12-14, through `/design`; the numbering restart to 0.1.0 was ruled by the user the same day, at the takeover.
Versionary (`jolars/versionary`, read and run at 1.11.1) computes the version, writes `CHANGELOG.md`, creates the `vX.Y.Z` tag and the GitHub Release; the hand release and its curated changelog rules end at the takeover commit.
The tool's reading, costs and revisit trigger are in `~/dotfiles/_meta/notes/dev/versionary-reco.md`; this note holds what is specific to this repository.

## The release is the user's squash merge of a versionary PR

- `review-mode: "pr"`, the tool's default: a job runs `versionary run` on each push to `main`, opens or updates the `versionary/release` PR when a `feat`, `fix` or breaking commit is pending, and publishes the tag and the GitHub Release on the push that merges it.
- The job is `release` in `render.yml`, `needs: render`, on `push` to `main` only (the « CI and release » recipe of versionary's `docs/guide/workflows.md`): no tag leaves a red `main`, and `quarto add …@<tag>` distributes every tag.
- Token: the built-in `GITHUB_TOKEN`, with the repository setting « Allow GitHub Actions to create and approve pull requests » turned on by the user (`can_approve_pull_request_reviews` read `false` on 2026-12-14).
  Nothing downstream needs the tag push to trigger a workflow (`pages.yml` runs on push to `main`), so no PAT; the release PR, opened by that token, runs no job (« The first release »), and the merge push runs `render.yml`.
- `jolars/versionary` is pinned by SHA with `versionary-version` set, and moves with the workflows' actions block (`AGENTS.md` « Release and git »).
  `209354fb7814cf8f735f5b4d6ef20fb3ed212837` is the commit of tag `v1.11.1` (`gh api repos/jolars/versionary/git/ref/tags/v1.11.1`, 2026-12-14); the version comment usual beside a SHA pin is refused by the comment hook, so the correspondence lives here.
- `release.yml` went: its `awk` extracted `## <version> (`, and the generated heading opens on `## [`.
- The PR is merged by squash, never by merge commit.
  `isReleaseCommitMessage` (`src/release/commit.ts`) recognises the squashed subject `chore(release): vX.Y.Z (#N)` and the `Versionary-Release: true` trailer the squash body keeps (`squash_merge_commit_message` is `COMMIT_MESSAGES`); a merge commit's subject matches neither and would rest on `hasReleaseStateChangeAtHead`, not read.
  GitHub enforces it since 2026-12-14: the repository allows squash merges only (`allow_merge_commit` and `allow_rebase_merge` false).
- Ruleset `main` (id 29515752, 2026-12-14) on the default branch: deletion and force push blocked, no bypass actor.
  Required PRs and required status checks were left out: both would refuse the user's direct pushes to `main`, the checks running after the push.
  Tags `v*` stay unprotected, a deletion rule having to be lifted for each tag clean-up like the 1.x one.
- Agents never merge the release PR, as they never tagged.

## The numbering restarts at 0.1.0

- The user's ruling of 2026-12-14: the extension is in active development and used by its author alone, so the 1.x numbering bought nothing; versioning and changelog restart at 0.1.0.
- Under 0.x, versionary's default (`allow-stable-major: false`, `docs/guide/versioning.md`) bumps the minor for a breaking commit or a `feat`, the patch for a `fix`.
  1.0.0 is the user's call, through a `Release-As: 1.0.0` footer.
- `Release-As` wins over a computed bump only when its commit changes a file: `git log <range> -- <pathspec>` (`src/git/commits.ts`) drops an empty commit, footer included, without a warning (both measured, below).
  It is refused when not greater than `version.txt` (`resolveReleaseAsOverride`, read).
- The tags `v0.9.0` to `v1.14.0` (25) and their 23 GitHub Releases were deleted by the user on 2026-12-14 (`git ls-remote --tags origin` and `gh release list` empty).
  Kept, `v0.9.0`, `v0.11.0` and `v0.12.0` would be reached by the new numbering, and publishing reuses an existing tag of the same name (« Idempotency, retries, and recovery » of `docs/guide/workflows.md`), so a release would point at a 2026 spring commit.
- The curated history of 1.x leaves `CHANGELOG.md`; `git show dea4b11:CHANGELOG.md` holds it.

## The commit type writes the changelog

- `feat` and `fix` only for what a consumer of the extension sees; a test fix is `test`, a CI fix `ci`, a fix to the demo page `docs(example)`, a dependency update `chore(deps)` unless it breaks.
- A fix to a feature not yet released is removed from the window with `versionary exclude <sha>` while the release PR is open; a mistyped commit is retyped with `versionary correct <sha> --message …`.
  Both write `commit-overrides` into `versionary.jsonc`, committed as `chore`.
- A breaking commit names what breaks in its description, the only text the generated entry prints.
- `AGENTS.md` « Release and git » carries these rules, and its « SCSS » public-API bullet calls a rename a breaking commit (`!`).

## The takeover commit

- Version source: a root `version.txt` at `0.0.0` (`simple` reads the whole file), with a `regex` extra-file rule `^version: (\d+\.\d+\.\d+)$` on `_extensions/hebstr-doc/_extension.yml`, whose `version:` is set to `0.0.0` in the same commit.
- `bootstrap-sha` is `dea4b11`, the last commit before the takeover: the commits since `v1.14.0` stay out of the window, so no `commit-overrides` are needed.
  This dropped the six overrides of the approved design (`correct 659abea`, `exclude` of `b75dee5`, `e9eebc0`, `089cf24`, `0853511`, `3b3a899`), the owed choice on `089cf24`, and the `exclude` of `85ffbb2` (`fix(ci)`, committed after the trial window).
  After the first run, `.versionary-manifest.json` holds the baseline and `bootstrap-sha` is no longer read (`readBaselineSha` comes first in `createReleasePlan`).
- The takeover commit changes files and carries the footer `Release-As: 0.1.0`, so the first release PR is 0.1.0 whatever its window holds.
- `CHANGELOG.md` is `# Changelog` and a `## Unreleased` block of one prose line, which versionary folds above the generated sections as highlights (`extractUnreleasedNotes`); the 0.1.0 section holds that line alone.
- Accepted: what changed against 1.14.0 (the DOCX title sizes, the phone layout fixes, code-window 1.11.0 and the Quarto 1.10.19 floor) gets no entry.
- Accepted: the 0.1.0 heading links `compare/v0.0.0...v0.1.0`, a dead link, the heading being built from `version.txt`'s current version (`renderReleaseNotesSection`, `src/release/changelog.ts`); later headings link two real tags.

## Measured on a scratch clone, 2026-12-14

First pair of trials at `b75dee5`, push URL disabled, no GitHub token in the environment, `npx --yes versionary@1.11.1`.

- `verify` passes; `plan` gives 1.15.0 from the 30 commits; after `correct 659abea` to a breaking type, 2.0.0.
- A `Release-As: 1.15.0` footer on an empty commit: plan unchanged at 2.0.0, the window still 30 commits.
  The same footer on a commit adding `version.txt` and `versionary.jsonc`: 1.15.0, 31 commits.
- A `direct` run committed `chore(release): v2.0.0` with the trailer, changed only the `version:` line of `_extension.yml`, wrote `.versionary-manifest.json` and `version.txt`, then failed its push and created no tag.

Third trial at `dea4b11`, the takeover files uncommitted (the git write guard refuses a commit outside the `commit` skill, scratch clones included), no `bootstrap-sha`:

- `version.txt` at `0.0.0` and the window since `v1.14.0`: `plan` gives 0.1.0 (`minor`, from `d7434ad`).
- The rendered section opens on `## [0.1.0](…/compare/v0.0.0...v0.1.0) (2026-12-14)`, the `## Unreleased` prose line comes next, then « Features » and « Bug Fixes », the latter listing `85ffbb2`, `b75dee5`, `e9eebc0` and the three code-window fixes: the noise `bootstrap-sha` keeps out.

In the working tree with the takeover files, before the commit: `verify` passes and `plan` reads baseline `dea4b11`, 0 commits, no release.

## The first release, 2026-12-14

- At `829185f`, `plan` gave 0.1.0 from a window of one commit, the section holding the prose line alone: the `Release-As: 0.1.0` footer is read.
- Run 49367454997 at `5c2f8e7` opened PR #11 `chore(release): v0.1.0` with `GITHUB_TOKEN`, changing only `version.txt`, the `version:` line, the `CHANGELOG.md` heading and a new `.versionary-manifest.json`.
- The PR's `pull_request` run 49369050330, triggered by `github-actions[bot]`, created 0 jobs, stayed open until the merge and closed as `failure` one second after it, so it ran no test; seen once, its cause unread (a job-less run has no log).
- The squash merge `855228d` (`chore(release): v0.1.0 (#11)`, trailer kept) ran `render.yml` 49371590358, three jobs green, and `release` published tag `v0.1.0` on `855228d` and the GitHub Release `v0.1.0`, Latest, its body the prose line.

## Rejected

- `review-mode: "direct"` on `workflow_dispatch`: off the tool's documented trigger (a push after CI), the Action's stale-run guard covers `push` only (`src/action/index.ts`), and the generated section becomes public with no review before the tag.
- The CLI run locally by the user: Node and a release token on the machine at each release, and the tag within an agent's reach.
- Breaking commits bumping the major from 1.14.0 to 2.0.0, the approved design: superseded by the restart.
- The window since `v1.14.0` listed under 0.1.0 with six `exclude`: the user chose a section of prose alone.
- `Release-As` footers keeping breaking changes in minors: a hand step in every breaking window, silently void on an empty commit.
- Keeping the curated `## Unreleased` sub-sections and relying on release highlights: the trial shows duplicated sections.

## Open

- A release whose output needs hand repair after the merge is the revisit trigger of `versionary-reco.md`.
- `hasReleaseStateChangeAtHead`, the merge-commit path, is not read; the squash rule makes it moot.
- The `commit` skill, outside this repository, types commits from its own rules; whether it reads `AGENTS.md` « Release and git » before typing a `fix` is unchecked.
