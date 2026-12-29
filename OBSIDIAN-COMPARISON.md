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
| Dependent controls | Hidden when their source is disabled or does not match; nested boxes inherit parent visibility and can be destroyed independently | Nested boxes combine their own and ancestor conditions, expose visibility and update search after an explicit dependency refresh | Matcha checks cover parent and child toggles, external value changes, validation, search invalidation, dropdown cleanup, nested destruction and preservation of sibling controls. Visual interaction remains unverified. |
| Keybinds and cleanup | Keybinds work across tabs; destroying a groupbox, tab or tabbox destroys its controls | Main subtabs are included in hotkey processing; destroyed sections, tabs and tabboxes release controls and popups | Matcha checks cover nested keybinds, simulated disabled-parent input, popup cleanup and active-tab replacement. Physical key input remains unverified. |
| Named structure registries | `Library.Tabs`, `Tab.Groupboxes`, and `Tab.Tabboxes` expose named structures | Equivalent registries track named tabs, groups and tabboxes, including `Parent/Child` subtab keys | Matcha checks cover creation, destruction, duplicate-name replacement and unnamed tabboxes. |
| SaveManager JSON | Uses an `objects` array with typed entries | Saves a map of option IDs to values; imports supported upstream entries | Controls, named groupbox/tabbox layouts, keybind-menu visibility, position and hidden entries passed Matcha checks with simulated files. Collapsed keybind menus and settings-panel state are rejected before applying entries. Onyx exports are not upstream-format exports. |
| ThemeManager API and files | `SaveJSON()` exports the current theme; `SetDefaultTheme` configures theme data; `ApplyThemeData` applies a scheme | `SaveJSON()` exports the current theme, `SaveJSON(name)` exports a named theme, and both scheme methods are supported | Theme export, direct scheme application, saved-theme loading and corner-radius round trips are tested in Matcha. Invalid colors are rejected before application instead of ignored as in the original. A default in the original format is read from the configured theme folder when no Onyx default exists; reset writes an Onyx default without changing the original file. Font handling remains different. Simulated-file tests cover failures and malformed downloads. |
| Theme JSON colors, font and background | Exports five hexadecimal colors and optional `FontFace`/`BackgroundImage` | Imports the five colors and background image; rejects invalid color values before applying or saving. `FontFace` remains unsupported. | Original color strings, image initialization, import/export, numeric IDs, clearing, stale asynchronous loads, and submission to the content layer were tested in Matcha. A real Drawing Image loaded a PNG off-screen. Visual layering still needs physical verification; images require `EnableImages`. Font switching needs a separate Drawing text pool because Matcha bakes fonts at creation. |
| Custom theme files | Reads named `.json` files from the configured themes folder; theme data need not include a `name` | Reads Onyx `.txt` files and original `.json` files in its configured themes folder, preserving the existing extension when saving | Matcha simulated-file tests cover listing, applying, saving and deleting original files, including Unicode names. Identically named `.txt` and `.json` files are rejected as ambiguous. Onyx does not automatically discover the original library's separate settings folder. |
| Theme contrast | Calculates WCAG contrast against the background and main colors, shows a warning and asks for confirmation before saving low-contrast themes | Calculates the same ratio, shows a live readout and one notification per transition to low contrast, and confirms low-contrast saves | Tested with known 21:1 and 1:1 values, transition notifications, real color controls, cancel/confirm, overwrite and normal saves in Matcha. The original's red warning text remains a visual difference. |

## Search differences requiring further review

- The public `Library:UpdateSearch(text)` entry point now updates the Onyx window and public search state; Matcha checks cover matching tabs, clearing, key tabs and synchronization from the window. Physical typing remains unverified.
- `GlobalSearch` can be set at window creation or on the library. Matcha checks cover key-tab behavior and filtering of popped-out sections, including inactive tabs, nested tabboxes, no matches and cleanup of hidden dropdowns. Physical interaction and visual layout remain unverified.
- Upstream `Library:UpdateSearch` searches tabs, scores matches and may show the best matching tab. Onyx now scores visible results, selects a stronger matching tab when needed, and keeps the active tab on a tie. Matcha checks cover focus, nested tabs, dynamic changes and the key tab. The score function was compared with upstream in 2,000 generated cases plus Unicode examples using local Luau.
- Upstream search can select the best matching tabbox subtab. Onyx scores matching subtabs and filters their contents, retaining the active one on a tie. Luau and Matcha checks cover selection, filtering and row heights with simulated drawing calls; visual interaction remains unverified.
- Search changes need physical interaction tests, including search clear, user-selected tabs, hidden controls, dependencies, popouts and scrollbar positioning. Source inspection and isolated checks do not establish visual equivalence.
- Both implementations search tooltip text and dropdown values as well as control labels, group and tab names/descriptions, tabbox names and pair children. Onyx checks at most 200 dropdown options per control, matching the upstream scan limit. Matcha and isolated tests cover these search inputs and case-insensitive fuzzy matching in Latin, Greek and Cyrillic text.

## Keybind behavior

- Key pickers in the original check whether their parent is disabled on keyboard input, but do not check whether a dependency box is visible. Onyx likewise does not disable hotkeys merely because a dependency hides their controls; physical key input still needs verification.

## Public API inventory requiring review

- A source-level inventory found original `Window:AddCustomTab`, `SetAnimations`, `SetAlwaysOnTop` and `RefreshTitleSize` without methods of the same names in Onyx. The original custom tab returns Roblox GUI objects, and the original animation implementation uses TweenService; neither implementation can be copied directly into Matcha. Equivalent behavior and compatibility contracts need separate review.
- Original library methods without matching Onyx names include context menus, draggable image buttons, loading screens, cursor customization, icon-module registration and GUI registry helpers. Name comparison alone does not establish that every feature is missing; inspect each contract and its Matcha equivalent before implementing it.

## Runtime and verification

- Matcha `loadstring` executes modules but discards their returned values; Onyx modules register exports under `_G.Onyx` for the loader.
- Matcha does not support Roblox GUI instances, `TweenService`, `task.defer` or `task.delay`. GUI-dependent upstream features cannot simply be copied without an equivalent Drawing implementation and verified runtime support.
- `python tests/run-matcha-regressions.py` runs the regression suite against the local Matcha MCP. It creates and unloads a hidden test window and refuses to run if Onyx is active. If the initial capture closes early, it polls logs for uniquely marked completion instead of restarting the suite.
- `python tests/run-luau-regressions.py <path-to-luau>` runs isolated handle and constructor checks with simulated dependencies. It is not a Matcha or visual test.
- The latest regression run passed in Matcha. Actual pointer interactions, visual clipping, automatic special-dropdown refresh and full search behavior remain outstanding.
