# Obsidian comparison

This is a working audit, not a claim of complete compatibility. The upstream reference is [deividcomsono/Obsidian at `94394938c3130a10dd5932dcf0e261224efc6cd6`](https://github.com/deividcomsono/Obsidian/tree/94394938c3130a10dd5932dcf0e261224efc6cd6). The Onyx audit started at `a20d7d9` and includes subsequent changes; recheck observations when either implementation changes.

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
| Keybinds and cleanup | Keybinds work across tabs; destroying a groupbox, tab or tabbox destroys its controls | Main subtabs are included in hotkey processing; destroyed sections, tabs and tabboxes release controls and popups | Matcha checks cover nested keybinds, simulated disabled-parent input, popup cleanup and active-tab replacement. Physical key input remains unverified. |
| Named structure registries | `Library.Tabs`, `Tab.Groupboxes`, and `Tab.Tabboxes` expose named structures | Equivalent registries track named tabs, groups and tabboxes, including `Parent/Child` subtab keys | Matcha checks cover creation, destruction, duplicate-name replacement and unnamed tabboxes. |
| SaveManager JSON | Uses an `objects` array with typed entries | Saves a map of option IDs to values; imports supported upstream entries | Controls, named groupbox/tabbox layouts, keybind-menu visibility, position and hidden entries passed Matcha checks with simulated files. Collapsed keybind menus and settings-panel state are rejected before applying entries. Onyx exports are not upstream-format exports. |
| ThemeManager API and files | `SaveJSON()` exports the current theme; `SetDefaultTheme` configures theme data; the default file stores a theme name | `SaveJSON()` exports the current theme, and `SaveJSON(name)` exports a named theme; `SetDefaultTheme` stores a default reference as JSON | Theme JSON export and the Onyx corner-radius round trip are tested in Matcha. Default-theme contracts remain incompatible and upstream theme defaults cannot be assumed to import directly. `ApplyThemeData` and contrast-report methods also require review. Simulated-file tests cover failed writes, deletion and malformed community downloads. |
| Theme JSON colors, font and background | Exports five hexadecimal colors and optional `FontFace`/`BackgroundImage` | Imports the five colors and background image; rejects invalid color values before applying or saving. `FontFace` remains unsupported. | Original color strings, image initialization, import/export, numeric IDs, clearing, stale asynchronous loads, and submission to the content layer were tested in Matcha. A real Drawing Image loaded a PNG off-screen. Visual layering still needs physical verification; images require `EnableImages`. Font switching needs a separate Drawing text pool because Matcha bakes fonts at creation. |
| Theme contrast | Calculates WCAG contrast against the background and main colors, shows a warning and asks for confirmation before saving low-contrast themes | Calculates the same ratio, shows a live readout and one notification per transition to low contrast, and confirms low-contrast saves | Tested with known 21:1 and 1:1 values, transition notifications, real color controls, cancel/confirm, overwrite and normal saves in Matcha. The original's red warning text remains a visual difference. |

## Search differences requiring further review

- Upstream `Library:UpdateSearch` searches tabs, scores matches and may show the best matching tab. Onyx now scores visible results, selects a stronger matching tab when needed, and keeps the active tab on a tie. Matcha checks cover focus, nested tabs, dynamic changes and the key tab. The score function was compared with upstream in 2,000 generated cases plus Unicode examples using local Luau.
- Upstream search can select the best matching tabbox subtab. Onyx scores matching subtabs and filters their contents, retaining the active one on a tie. Luau and Matcha checks cover selection, filtering and row heights with simulated drawing calls; visual interaction remains unverified.
- Search changes need interaction tests, including search clear, user-selected tabs, hidden controls, dependencies, popouts and scrollbar positioning. Source inspection and isolated checks do not establish visual equivalence.
- Both implementations search tooltip text and dropdown values as well as control labels, group and tab names/descriptions, tabbox names and pair children. Onyx checks at most 200 dropdown options per control, matching the upstream scan limit. Matcha and isolated tests cover these search inputs and case-insensitive fuzzy matching in Latin, Greek and Cyrillic text.

## Runtime and verification

- Matcha `loadstring` executes modules but discards their returned values; Onyx modules register exports under `_G.Onyx` for the loader.
- Matcha does not support Roblox GUI instances, `TweenService`, `task.defer` or `task.delay`. GUI-dependent upstream features cannot simply be copied without an equivalent Drawing implementation and verified runtime support.
- `python tests/run-matcha-regressions.py` runs the regression suite against the local Matcha MCP. It creates and unloads a hidden test window and refuses to run if Onyx is active. If the initial capture closes early, it polls logs for uniquely marked completion instead of restarting the suite.
- `python tests/run-luau-regressions.py <path-to-luau>` runs isolated handle and constructor checks with simulated dependencies. It is not a Matcha or visual test.
- The latest regression run passed in Matcha. Actual pointer interactions, visual clipping, automatic special-dropdown refresh and full search behavior remain outstanding.
