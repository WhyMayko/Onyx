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
| Dropdown values | Rejects invalid single values and removes obsolete values on `SetValues` | Validates defaults, selection and option updates | Local Luau coverage exists. The latest constructor and refresh changes still need a live Matcha run. |
| Dependent controls | Hidden when their source is disabled or does not match | Same intended behavior | Disabled-source behavior was tested in Matcha before the latest dropdown changes. |

## Search differences requiring further review

- Upstream `Library:UpdateSearch` searches tabs, scores matches and may show the best matching tab. Onyx evaluates its search while rendering the active tab and does not implement that global tab selection.
- Upstream search can select the best matching tabbox subtab. Onyx includes all tabbox subtabs in its matching text, but `_renderSectionTabs` displays the active subtab. A match in another subtab therefore does not itself make that subtab visible.
- These are observed source-level differences, not verified visual equivalence or a decision to remove either behavior. A change needs interaction tests, including search clear, user-selected tabs, hidden controls, dependencies, popouts and scrollbar positioning.

## Runtime and verification

- Matcha `loadstring` executes modules but discards their returned values; Onyx modules register exports under `_G.Onyx` for the loader.
- Matcha does not support Roblox GUI instances, `TweenService`, `task.defer` or `task.delay`. GUI-dependent upstream features cannot simply be copied without an equivalent Drawing implementation and verified runtime support.
- `python tests/run-matcha-regressions.py` runs the regression suite against the local Matcha MCP. It creates and unloads a hidden test window and refuses to run if Onyx is active.
- `python tests/run-luau-regressions.py <path-to-luau>` runs isolated handle and constructor checks with simulated dependencies. It is not a Matcha or visual test.
- At the latest review, Matcha MCP was offline. Full live validation of the newest changes, actual pointer interactions, visual clipping and the search behavior remains outstanding.
