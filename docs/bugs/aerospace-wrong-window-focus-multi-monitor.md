# AeroSpace: wrong window gets focus with multiple windows of the same app across monitors

**Status**: upstream bug, not fixed as of AeroSpace 0.20.3-Beta. Not caused by
anything in this dotfiles config.

## Symptom

With the same app (e.g. Chrome) open as separate windows on different
workspaces/monitors (for us: one on workspace 2, one on 7, one on A),
switching workspaces sometimes focuses the *wrong* window of that app —
the one that was most recently active on another monitor — instead of the
one that actually lives on the workspace you just switched to.

Happens intermittently, not on every switch. Doesn't require opening a new
window; it happens with windows that have been open for a while. Pressing
the same workspace-switch key a second time fixes it for that instance.

## Root cause

Confirmed via upstream issue/PR, not guessed:

- AeroSpace uses macOS's `NSRunningApplication.activate()` to bring a
  window to the front. That API operates at the **app** level, not the
  window level — macOS decides on its own which window of that app to
  restore (its own "most recently key" window), ignoring which specific
  window AeroSpace asked for.
- This specifically manifests when macOS's **"Displays have separate
  Spaces"** setting (System Settings → Desktop & Dock) is on with multiple
  monitors — our setup.

## Upstream references

- [Issue #101](https://github.com/nikitabobko/AeroSpace/issues/101) — open,
  original report, same "press the key again and it focuses correctly"
  workaround confirmed there.
- [Issue #229](https://github.com/nikitabobko/AeroSpace/issues/229) —
  closed as duplicate of #101.
- [PR #2179](https://github.com/nikitabobko/AeroSpace/pull/2179) — the fix:
  replaces the app-level `activate()` call with the private SkyLight
  WindowServer API (`_SLPSSetFrontProcessWithOptions` /
  `SLPSPostEventRecordTo`) to target the exact window ID, same approach
  yabai/Amethyst use. **Still in draft, not merged** as of this writing.
  Worth checking back on this PR when upgrading AeroSpace — if/when it
  lands, this whole doc becomes obsolete.

## Workarounds

1. **Press the workspace-switch key twice.** Confirmed by multiple
   reporters upstream, matches what we saw ourselves.
2. Disabling "Displays have separate Spaces" in macOS System Settings
   would likely avoid it, but changes broader multi-monitor/fullscreen
   behavior — not applied, wasn't worth the trade-off for us.
3. Not applied yet, but possible: make the workspace-switch keybindings
   (`alt-1`...`alt-0`, `alt-a`, etc.) fire the `workspace` command twice in
   a row in `aerospace.toml`, to automate workaround #1 instead of having
   to remember to press twice by hand.
