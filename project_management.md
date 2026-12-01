# Project Management Guide: Git, GitHub, and the Team

This guide describes a practical workflow for managing the `l_f_app` Flutter
project with Git and GitHub. It is written for the project manager and
contributors. Treat the settings below as recommendations; agree on them as a
team before making them mandatory.

## 1. Git and GitHub: What They Do

- **Git** tracks changes to the project's files and lets contributors work on
  separate branches.
- **GitHub** hosts the Git repository and provides Issues, Projects, pull
  requests, reviews, automation, and release tracking.
- **The project manager** keeps goals, priorities, owners, risks, and delivery
  visible. The PM does not need to approve every line of code; use agreed review
  rules and let the team own implementation details.

## 2. Recommended GitHub Setup

Before the team starts a work cycle:

1. Create or confirm the GitHub repository and invite team members with the
   minimum permissions they need.
2. Set `main` as the default branch. Keep it deployable and do not use it for
   day-to-day feature work.
3. Protect `main` in **Settings → Branches** or **Rulesets**:
   - Require pull requests before merging.
   - Require at least one approval (more for high-risk changes if appropriate).
   - Require passing checks, such as analysis and tests, once those checks are
     configured.
   - Dismiss stale approvals when new commits are pushed, if appropriate.
   - Restrict direct pushes and force pushes.
4. Create a GitHub **Project** with these statuses:
   `Backlog → Ready → In Progress → In Review → Done`.
   Add `Blocked` if the team needs a visible blocked state.
5. Add useful fields such as **Priority**, **Assignee**, **Size**, **Iteration**,
   and **Target release**. Keep the fields small enough that the team will
   maintain them.
6. Create labels such as:
   - Type: `feature`, `bug`, `task`, `documentation`
   - Priority: `priority:high`, `priority:medium`, `priority:low`
   - Area: `area:auth`, `area:navigation`, `area:ui`, `area:api`
   - State: `needs-info`, `blocked`
7. Create a milestone for each release or delivery goal. Use milestones for
   meaningful outcomes, not as a substitute for individual tasks.

## 3. Turn Project Goals into Work

Start with the outcome, then create Issues for work that can be owned, reviewed,
and completed independently.

### Write a good Issue

Each feature or bug Issue should include:

- **Title:** a concise action or problem, such as `Keep bottom navigation on
  the home route`.
- **Why:** the user or business problem and expected outcome.
- **Scope:** what is included and, when useful, what is explicitly excluded.
- **Acceptance criteria:** observable statements that define when the work is
  done.
- **Priority and size:** use the team's agreed scale; avoid pretending estimates
  are exact.
- **Owner and target:** an assignee and milestone/iteration when known.
- **Dependencies and risks:** link prerequisite Issues and call out external
  decisions or blockers.
- **Design or technical references:** link mockups, relevant files, or decisions
  where available.

Example acceptance criteria for a navigation Issue:

- Selecting Search, Chat, or Profile changes the displayed tab.
- Switching tabs does not change the app's current route.
- The Home route still opens the main navigation screen.
- Relevant widget tests pass.

### Split large work

If an Issue cannot be delivered and reviewed in a reasonable work period, split
it into smaller Issues. Keep one parent/feature Issue to communicate the outcome
and link child Issues to it. Make each child independently understandable, with
its own owner and acceptance criteria.

Do not assign every task before the team has discussed it. Keep a prioritized
Backlog, then agree as a team which Ready items fit the next iteration.

## 4. A Simple Branch and Pull Request Workflow

Use one short-lived branch per Issue. Do not have multiple people push to the
same feature branch unless the team has explicitly agreed to pair on it.

### Start work

```powershell
git clone <repository-url>
cd <repository-folder>
git switch main
git pull --ff-only origin main
git switch -c feature/123-short-description
```

Replace `123` with the GitHub Issue number. Suggested branch prefixes:

- `feature/123-short-description`
- `fix/124-short-description`
- `docs/125-short-description`

If the branch already exists locally, update it safely before continuing:

```powershell
git switch main
git pull --ff-only origin main
git switch feature/123-short-description
git merge main
```

Resolve conflicts carefully and run the project's checks again. Follow the
team's agreed policy if it prefers rebasing instead of merging `main`.

### Commit and publish

Make focused commits with clear messages. For example:

```powershell
git status
git add lib/features/main_navigation
git commit -m "Keep tab selection on home route"
git push -u origin feature/123-short-description
```

Avoid committing generated build output, local machine settings, credentials,
tokens, or private user data. Check `git status` and review staged changes before
committing. If a secret is committed, removing it in a later commit is not
enough—notify the repository owner immediately so the credential can be
revoked and the repository handled appropriately.

### Open a pull request

Open a PR from the feature branch into `main`. The PR should:

- Link the Issue, for example `Closes #123`.
- Explain the change and any important implementation decisions.
- List test commands and their results.
- Include screenshots or a short recording for visible UI changes.
- Call out risks, configuration changes, or follow-up work.
- Be small enough for reviewers to understand.

Ask for review from the appropriate teammate. Reviewers should check correctness,
readability, tests, and whether the acceptance criteria are met—not just style.
The author should respond to comments, make requested changes, and ensure the
required checks pass before merging.

Prefer the repository's agreed merge method (squash merge is often suitable for
short feature branches). Delete the branch after merging if it is no longer
needed. Confirm the linked Issue and Project status are updated.

## 5. Flutter Project Checks

From the repository root, contributors should normally run:

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
```

Use focused tests while developing, then run the full relevant checks before
requesting review. Run `flutter run` when a change needs manual verification in
the app. For UI work, include the device/platform used and any manual test steps
in the PR.

The PM should make these checks part of the team's Definition of Done and
configure GitHub Actions to run the appropriate checks on pull requests when
the team is ready. Do not mark checks as required until the workflow exists and
is stable.

## 6. Keep the GitHub Project Current

Update the Project board as work changes:

- **Backlog:** identified but not yet prioritized or ready.
- **Ready:** prioritized, understood, and available to pick up.
- **In Progress:** actively being worked on; assign one accountable owner.
- **In Review:** a pull request is open and awaiting review or checks.
- **Blocked:** work cannot progress; record the reason, owner for unblocking,
  and next update date.
- **Done:** acceptance criteria are satisfied and the change is merged.

Use the Issue and PR as the record of decisions. If scope or acceptance criteria
change, update the Issue and tell affected teammates rather than relying on
meeting notes or private messages.

### Suggested team cadence

- **Planning:** review priorities, dependencies, capacity, and acceptance
  criteria; select a realistic set of Ready Issues.
- **Short async check-in (or stand-up):** each person shares progress, next step,
  and blockers. Keep discussion of solutions in the relevant Issue or PR.
- **Backlog refinement:** clarify upcoming work, split oversized Issues, and
  resolve questions before work begins.
- **Review/demo:** show completed user-facing work and confirm it meets the
  acceptance criteria.
- **Retrospective:** choose one or two improvements to the team's process and
  track follow-up actions as Issues.

Keep meetings focused on decisions and coordination. Use the board for status
and GitHub notifications for review requests instead of asking the team to
duplicate updates in multiple systems.

## 7. Definition of Ready and Definition of Done

An Issue is **Ready** when:

- The outcome and acceptance criteria are understood.
- Scope is small enough to deliver and review.
- Important dependencies are linked or resolved.
- Priority and an owner or team are clear.

An Issue is **Done** when:

- Acceptance criteria are met.
- Relevant tests and analysis pass.
- The change has been reviewed and merged into `main`.
- User-facing documentation, screenshots, or release notes are updated when
  relevant.
- The Issue and Project status reflect the actual result.

## 8. Release and Risk Management

For each release, use a milestone or release Issue to list included work,
exclusions, owners, risks, and release checks. Before release:

1. Confirm all included Issues are merged and acceptance criteria are met.
2. Run the required tests and build for the target platform.
3. Review known defects, migration/configuration needs, and rollback options.
4. Prepare concise release notes describing user-visible changes and known
   limitations.
5. Tag the release in Git after the team has agreed on the versioning scheme.

Track risks in an Issue or a clearly linked project record. Every material risk
should have an impact, likelihood, owner, mitigation, and next review date.
Escalate blockers early; do not silently move a blocked Issue to Done.

## 9. GitHub Project Manager Checklist

### Each work cycle

- [ ] Priorities match the current project goal.
- [ ] Ready Issues have acceptance criteria and dependencies.
- [ ] Work has clear owners and realistic capacity.
- [ ] Blocked work has an action owner and next update date.
- [ ] Pull requests are reviewed promptly and checks are visible.
- [ ] Completed work is demoed or otherwise verified with stakeholders.
- [ ] The team records one useful process improvement.

### Each release

- [ ] Scope and exclusions are communicated.
- [ ] Release milestone items are accounted for.
- [ ] Required tests/builds have passed.
- [ ] Known risks and limitations are documented.
- [ ] Release notes and Git tag are created according to team policy.

## 10. Helpful Git Commands

```powershell
git status                         # See changed and staged files
git branch                         # List local branches
git switch main                    # Switch to main
git pull --ff-only origin main     # Update local main safely
git switch -c feature/123-example  # Create and switch to a branch
git diff                           # Review unstaged changes
git diff --staged                  # Review staged changes
git log --oneline -10              # View recent commits
```

When uncertain about a merge conflict, an unexpected Git state, or whether a
command could discard work, stop and ask a teammate before using destructive
commands.