# Obsidian comparison

This is a working audit, not a claim of complete compatibility. The upstream reference is [deividcomsono/Obsidian at `94394938c3130a10dd5932dcf0e261224efc6cd6`](https://github.com/deividcomsono/Obsidian/tree/94394938c3130a10dd5932dcf0e261224efc6cd6). The Onyx observations below were reviewed against `a20d7d9` and should be rechecked when either implementation changes.

## Rendering and controls

| Area | Original Obsidian | Onyx | Audit status |
| --- | --- | --- | --- |
| Rendering | Roblox GUI instances and services | Matcha Drawing API | Architectural difference required by Matcha. |
| Color swatches | 21 px | 18 px | Deliberate Onyx layout, documented in the README. |
| Standalone color picker and side-by-side picker pair | Not the same API | Onyx extensions | Preserve Onyx extensions. |
| Color popup fields | Supports editing in the GUI | HEX and RGB fields copy values | Documented Onyx limitation; live visual interaction needs verification. |
| Wrapped labels | Measured against available width | Breaks long words and calculates height against available width; capped at eight lines | Long-word cases have regression coverage. The eight-line limit remains a compatibility difference and needs a pool/performance assessment. |
| Slider precision | Original rounding contract | Also supports Onyx `Round = false` and `Precision` options | Initial value, changes and bounds have regression coverage; Matcha input tests passed before the latest dropdown changes. |
| Dropdown values | Rejects invalid single values and removes obsolete values on `SetValues` | Validates defaults, selection and option updates | Constructor, refresh, selection and reset checks passed in Matcha; automatic player/team refresh still needs live lifecycle coverage. |
| Dependent controls | Hidden when their source is disabled or does not match | Same intended behavior | Disabled-source behavior was tested in Matcha before the latest dropdown changes. |

## Search differences requiring further review

- Upstream `Library:UpdateSearch` searches tabs, scores matches and may show the best matching tab. Onyx keeps an active tab with a matching visible control or selects the first matching tab, including nested tabs, while keeping search focus. Matcha regression checks cover this behavior, dynamic text updates and the key tab. Both support in-order fuzzy matching; Onyx does not yet rank matching tabs by score.
- Upstream search can select the best matching tabbox subtab. Onyx keeps a matching active subtab or selects the first matching subtab and filters its contents. Luau and Matcha checks cover selection, filtering and row heights with simulated drawing calls; visual interaction remains unverified. Onyx does not yet rank matching subtabs by score.
- Search changes need interaction tests, including search clear, user-selected tabs, hidden controls, dependencies, popouts and scrollbar positioning. Source inspection and isolated checks do not establish visual equivalence.
- Both implementations search tooltip text and dropdown values as well as control labels, group and tab names/descriptions, tabbox names and pair children. Onyx checks at most 200 dropdown options per control, matching the upstream scan limit. Matcha and isolated tests cover these search inputs and case-insensitive fuzzy matching in Latin, Greek and Cyrillic text.

## Runtime and verification

- Matcha `loadstring` executes modules but discards their returned values; Onyx modules register exports under `_G.Onyx` for the loader.
- Matcha does not support Roblox GUI instances, `TweenService`, `task.defer` or `task.delay`. GUI-dependent upstream features cannot simply be copied without an equivalent Drawing implementation and verified runtime support.
- `python tests/run-matcha-regressions.py` runs the regression suite against the local Matcha MCP. It creates and unloads a hidden test window and refuses to run if Onyx is active.
- `python tests/run-luau-regressions.py <path-to-luau>` runs isolated handle and constructor checks with simulated dependencies. It is not a Matcha or visual test.
- The latest regression run passed in Matcha. Actual pointer interactions, visual clipping, automatic special-dropdown refresh and full search behavior remain outstanding.
