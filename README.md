# Fluid Memory Storage (Continued)

A **continuation fork** of [fluid-memory-storage](https://github.com/notnotmelon/fluid-memory-storage) by
**notnotmelon** (Zachary Picco), MIT licensed. All of the design, the code and the artwork are his.

This branch is what is published on the mod portal as `fluid-memory-storage-continued`. The `main` branch of
this repository is a mirror of upstream, and the pull requests below are offered against it.

## Scope, as a promise

- Factorio 2.1 support
- Bug fixes
- **No new features. No balance changes. No redesign.**

**This fork retires the day notnotmelon publishes a 2.1 release.** It will be marked deprecated on the
portal and point back at the original. Because the prototype names are unchanged, switching in either
direction is just swapping the mod - existing units keep their contents.

## The fixes are offered upstream first

[fluid-memory-storage#18](https://github.com/notnotmelon/fluid-memory-storage/pull/18) is open with every bug fix in this branch.
If it merges, this fork has done its job and goes away. The fork exists because 2.1 players have no
working version today, not because the PR is expected to fail.

## What changed from upstream

See `changelog.txt` - notnotmelon's history is intact, with our entry on top. In short: the item/fluid
duplication bug that ghost-mediated builds could trigger, several crash paths, a GUI inventory leak, and
Factorio 2.1 support.

Verified in game on 2.1.9 before release: the duplication bug was reproduced on the unpatched build and
confirmed gone on this one, with no loss of stored contents.

## Rename mechanics, for anyone diffing this against upstream

A fork needs a new internal name, and a Factorio mod's name appears in every asset path as
`__mod-name__/...`. Those paths are rewritten here. Deliberately **not** changed: prototype names, so
saves carry over; and the `memory-unit-power-usage` setting name, so a player's power setting survives
the swap.

## License

MIT, unchanged, with the original copyright notice intact. See `LICENSE`.
