# AeroSpace: possible future improvements

Ideas considered but not applied yet, with the reasoning so we don't have to
re-derive it later.

## Enable container-tree normalization

`.config/aerospace/aerospace.toml` currently has:

```toml
enable-normalization-flatten-containers = false
enable-normalization-opposite-orientation-for-nested-containers = false
```

**What it does**: keeps the window container tree "clean" over time.
- `flatten-containers`: collapses a container that ends up with only one
  window left (e.g. after closing siblings) into its parent, instead of
  leaving a redundant single-child container behind.
- `opposite-orientation-for-nested-containers`: prevents/cleans up a
  container directly nested inside another with the *same* orientation
  (e.g. `h_tiles` containing another `h_tiles`), which should just be one
  bigger container.

We've actually seen the kind of tree this leaves behind: workspace 2's two
Chrome windows sit in a `v_tiles` container nested inside the workspace's
root `h_tiles` (alongside Obsidian) — not wrong, but the sort of structure
normalization is meant to keep tidy as it accumulates over months of
opening/closing/moving windows.

**Why it's off**: enabling `enable-normalization-flatten-containers` makes
the `split` command a no-op (AeroSpace refuses to even reload the config
while `split` is bound and this flag is `true`). `alt-b` / `alt-v` are
currently bound to `split horizontal` / `split vertical`, which only
pre-sets the orientation for the *next* window opened in the current
container. Enabling normalization would require rebinding them to
`join-with right` / `join-with down` instead, which acts immediately on the
*currently focused* window (joins it into a container with the neighbor in
that direction) rather than setting a preference for a future window —
a real workflow change, not a drop-in replacement.

**Not related to**: the "moving a window at the workspace edge silently
resizes it to 50%" bug — that turned out to be `aerospace move`'s default
`--boundaries-action create-implicit-container`, fixed independently by
passing `--boundaries-action stop` from `smartMove()` in
`~/.hammerspoon/init.lua`. Normalization was a red herring for that one.

**Possible middle ground**: bind `join-with` on a free key (not `alt-b`/
`alt-v`) as a *supplement*, without touching normalization at all — useful
for reorganizing windows that are already open into a specific split,
which neither `split` nor `move` can do. Doesn't require any of the
above trade-offs.
