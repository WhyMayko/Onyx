# Onyx audit coverage

## Reference and limits

- Upstream Obsidian is pinned to `94394938c3130a10dd5932dcf0e261224efc6cd6` (`Library.lua`, `addons/SaveManager.lua`, and `addons/ThemeManager.lua`).
- The Onyx repository baseline at the start of this pass was `5acf7b2`. The validated audit edits are in commit `9a0b7f2`.
- This ledger tracks source ranges and verification evidence so later passes can skip reviewed material. A regression test or a symbol inventory alone does not count as a line-by-line review.
- Onyx uses the Matcha Drawing runtime. Upstream GUI/TweenService behavior is compared by contract where an equivalent implementation exists. Unsupported GUI behavior is listed as a runtime difference instead of copied.

## Previously targeted source ranges

These ranges were explicitly inspected in earlier audit turns. Their line numbers refer to the source revisions at those times and may have shifted since.

- `Library.lua`: 1,555–1,675, 1,585–1,635, 1,940–1,965, 2,050–2,100, 2,295–2,320, 2,655–2,800, 3,565–3,620, 7,000–7,175, 7,320–7,375, 8,185–8,265, 9,365–9,470.
- These inspections focused on input state, constructors, rendering, lifecycle, add-ons and public API fixes. They do not establish that every line outside the listed areas was read.

## Current pass

- Confirmed the Onyx commit history through `5acf7b2` and pinned upstream commit. The current upstream `Library.lua` is 16,780 lines. Onyx `Library.lua` is 10,393 lines in this worktree.
- Compared the complete declared-function inventories and current API differences. Behavioral comparisons are recorded in `OBSIDIAN-COMPARISON.md`; the API inventory was corrected for Onyx's draggable image buttons, loading overlay, cursor controls, input aliases, settings helper and tooltip properties.
- Reviewed the full local diff against `5acf7b2`, including image cache/retry state, profile and dropdown image invalidation, helper-table references, color picker construction and the `5acf7b2` SaveManager/ThemeManager UI removals.
- Verified every `windowHelpers` reference has a matching initialized entry. This caught and fixed a missing `isLightTheme` entry before validation.
- Fixed image-request callback cleanup so a failing subscriber cannot leave a URL permanently marked in flight or prevent other subscribers from receiving the completed request. Added an isolated fan-out and cache regression.
- Added boundary validation for ColorPicker transparency. A non-number, NaN, or value outside `0..1` now fails at construction rather than reaching drawing arithmetic.
- Added isolated Luau tests that execute the actual ColorPicker constructors, `_drawIcon`, and image request implementation with simulated Matcha values. They cover invalid color/transparency input, helper bindings, callback fan-out and cleanup after callback failure.
- Compared the relevant public config contract with the pinned upstream color-picker template and checked the changed paths against Matcha's documented runtime limits.

## Verification

- `python tests/run-luau-regressions.py <luau.exe>` passed all isolated suites, including ColorPicker constructor, transparency, icon helper and image callback checks.
- All 12 Lua/Luau source and test files compiled through Luau `loadstring` in local parse-only wrappers.
- `python tests/check-compliance.py` reports zero errors. It warns that `CreateWindow` captures 58 upvalues, within Matcha's documented hard limit of 60, and that the chunk has 92 simultaneous locals, within the documented hard limit of 200.
- `git diff --check` passed.
- The first `python tests/run-matcha-regressions.py` attempt safely refused to replace an active Onyx window. A later run completed after the VM became available and reported `ONYX_REGRESSIONS failures=0`, including the new Matcha-specific `_drawIcon` and constructor assertions.
- `Library/Obsidian-Matcha - V2` remains clean at `6891d6d`.

## Remaining coverage

- Manual visual checks for overlap, DPI, clipping, popup priority, async images and focus/capture release.
- A literal exhaustive line-by-line reading of all 10k+ current Onyx lines and all 16,780 upstream lines has not been claimed. The current pass combines historical targeted inspection, source inventories, focused logic review and tests. Future passes should add exact reviewed ranges here rather than infer coverage from passing tests.
