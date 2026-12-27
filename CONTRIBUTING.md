# Contributing to Voluntary Exile

Voluntary Exile is an independent development fork of Exile, originally created by Dokimi and developed by the Exile Team.

These contribution guidelines are adapted from the original Exile contribution guidelines, retaining its established development practices and coding conventions wherever practical.

## Project Repositories

- Voluntary Exile: https://github.com/Voxel-World-Development/voluntary-exile
- Upstream Exile: https://codeberg.org/Mantar/Exile

## Initial Setup

Fork the Voluntary Exile repository on GitHub.

Clone your fork locally, including its Git submodules:

```sh
git clone --recurse-submodules https://github.com/YOUR_USERNAME/voluntary-exile.git
```

Enter the repository directory:

```sh
cd voluntary-exile
```

Add the main Voluntary Exile repository as a remote:

```sh
git remote add upstream https://github.com/Voxel-World-Development/voluntary-exile.git
```

## Updating Your Local Copy

Switch to the master branch:

```sh
git checkout master
```

Retrieve changes from the main Voluntary Exile repository:

```sh
git pull --ff-only upstream master
```

Update the bundled dependencies:

```sh
git submodule update --init --recursive
```

## Making Changes

Create a separate branch for each feature or bug fix:

```sh
git checkout -b BRANCH_NAME
```

Make and test your changes, then commit them with meaningful descriptions.

Push your branch to your fork:

```sh
git push -u origin BRANCH_NAME
```

Submit a pull request to the master branch of Voluntary Exile on GitHub.

## Contribution Guidelines

Discuss substantial or potentially controversial changes before undertaking extensive development.

Keep pull requests focused on individual features or bug fixes.

Keep commits manageably small and atomic wherever practical. Each commit should represent a coherent change without unnecessarily leaving the project in a broken state.

Use meaningful commit descriptions that identify the purpose of each change.

Stable changes may be merged into master. Experimental or potentially unstable changes should remain in feature branches until adequately tested.

## Testing

Test functional changes before submitting or merging them.

Use separate development worlds rather than personal or established gameplay worlds when testing potentially disruptive changes.

Seed 0 is the standard reference seed for general development testing, unless a particular test requires another seed.

Personal player data, world data and user-specific configurations should not be committed to the repository.

Intentionally created test fixtures may be included when they serve a documented development purpose and contain no private data.

## Preservation and Licensing

Preserve inherited source history, copyright notices, license files and attribution records.

Clearly identify new contributions and their relationship to existing work.

Review licensing compatibility before incorporating external software, documentation or media assets.

Maintain references to upstream projects and original authors wherever applicable.

Do not remove or replace existing licensing declarations without an established legal basis.

## Upstream Exile

Voluntary Exile maintains its own development direction while acknowledging its foundations in upstream Exile.

Changes incorporated from upstream Exile should retain their original authorship and applicable licensing.

Improvements that may benefit upstream Exile can also be proposed to the original project through its own contribution process.

## Rebasing Stale Branches

Rebasing may be used to maintain a coherent development history.

Avoid rewriting published shared history without coordination.

## Hiding Reformatting Commits in Git Blame

The inherited repository includes a file identifying formatting-only commits.

To use it:

```sh
git blame --ignore-revs-file .git-blame-ignore-revs FILE
```

To configure it for this repository:

```sh
git config --local blame.ignoreRevsFile .git-blame-ignore-revs
```

## Style Guidelines

The following conventions are retained from upstream Exile.

- Use four spaces for indentation.
- Keep lines below 80 columns when practical, and below 120 columns at the absolute widest.
- Luacheck produces warnings for lines wider than 130 columns.
- When dealing with large "and/or" blocks, prefer breaking before an "or", keeping related "and" clauses together when possible.
- Where necessary, use blank lines or parentheses and indentation to distinguish complex conditions from the code below.
- Prefer double quotes, using single quotes for quotes inside other quotes.
- Use #TODO for things that need doing later.
