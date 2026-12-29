# Onyx

Matcha Drawing-API UI library modeled on Obsidian.

## Quick Start

```lua
local repo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/"
loadstring(game:HttpGet(repo .. "Loader.lua"))()
local Library, ThemeManager, SaveManager, EssentialsManager = _G.Onyx()

local Window = Library:CreateWindow({
    Title = "Onyx",
    Footer = "v1.0.0",
    ToggleKeybind = "F1",
})
```

## Example

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/WhyMayko/Onyx/main/Example.lua"))()
```

## Regression checks

With Matcha MCP running locally and no Onyx window active, run `python tests/run-matcha-regressions.py`. The checks create and unload a hidden test window and report failures in the terminal.

For isolated dropdown, slider, search and keybind tests without Matcha, run `python tests/run-luau-regressions.py <path-to-luau>`. These tests use the Luau CLI and simulated dependencies; they do not replace Matcha runtime tests.

`SaveManager:LoadJSON(json)` applies Onyx JSON without writing a file. `SaveManager:LoadJSON(name, json)` also saves it under that name. Imports accept compatible Obsidian controls, named groupbox/tabbox layouts, and keybind-menu visibility, position and hidden entries. Unsupported entries, missing targets, collapsed keybind menus or settings-panel state are rejected before applying changes. Onyx exports use its own config format.

## Groupbox and tabbox height

Pass `MaxHeight` when creating a groupbox or tabbox, or call `SetMaxHeight(height)` on it. A subtab can override the tabbox limit through `Tabbox:AddTab(name, icon, height)` or `Subtab:SetMaxHeight(height)`; pass `nil` to clear a limit. Overflow in these sections and in popped-out sections uses a draggable scrollbar. Mouse-wheel reading is not documented by Matcha.

Dropdown option arrays can include `Library:DropdownDivider("Group")` to show an unselectable group heading; omit the title for a plain separator.

## Color Pickers

Both attached and standalone color pickers use the same `18px` row height (+ `8px` section gap = `26px` pitch at 100% scale) and `18x18px` swatch:

```lua
-- Attached to a label or toggle (Obsidian-compatible)
Groupbox:AddLabel("Box Color"):AddColorPicker("BoxColor", {
    Default = Color3.fromRGB(255, 255, 255),
    Title = "Box Color",
    Transparency = 0,
})

-- Standalone picker (Onyx extension)
Groupbox:AddColorPicker("CommonCol", {
    Text = "Common",
    Title = "Common",
    Default = Color3.fromRGB(255, 246, 232),
})

-- Side-by-side pair (Onyx extension)
Groupbox:AddColorPickerPair(
    "AllyCol", { Text = "Ally", Default = Color3.fromRGB(70, 220, 120) },
    "EnemyCol", { Text = "Enemy", Default = Color3.fromRGB(255, 70, 70) }
)
```

## Differences from Original Obsidian & Matcha Limits

Original Obsidian renders through Roblox `ScreenGui` / `Instance.new` / `TweenService`. Onyx renders purely through Matcha's `Drawing` API:

See [OBSIDIAN-COMPARISON.md](OBSIDIAN-COMPARISON.md) for the working compatibility audit and outstanding verification.

- **Swatch size (`18x18px` vs `21x21px`):** Onyx uses `18x18px` swatches so standalone, label-attached, and toggle-attached rows stay flush inside `18px` rows without overlapping the `8px` section gap or clipping at 125%/150%/200% DPI scaling.
- **Color picker popup:** The SV map reserves `200px` and the hue/alpha bars reserve `16px` externally, with a `2px` inner frame padding for border contrast. Left-clicking the HEX or RGB fields enables inline keyboard editing (validating on `Enter` or blur, canceling on `Escape`); right-clicking copies the value to clipboard. Popup resizing is not implemented to keep Drawing pool usage low.
- **Standalone `Section:AddColorPicker` / `AddColorPickerPair`:** Onyx extensions in addition to Obsidian's `Label:AddColorPicker` / `Toggle:AddColorPicker`. Row text resolves `Text` -> `Label` -> `Title` -> `id`.
- **Pair visibility & lifecycle (`AddColorPickerPair`, `AddButtonPair`):** Each child handle supports `SetVisible`, `SetDisabled`, and `Destroy` independently without altering the sibling's ID or `Options`. When only one child is visible, it expands to the full section width; when both are hidden or destroyed, the pair collapses to `0px` (and is removed from the section when both are destroyed). Hiding, disabling, or destroying a color picker immediately closes its popup and releases interaction focus.
- **`Section:AddDropdown` without `Text`:** Onyx falls back to the widget ID and keeps the `39px` row height (title + `21px` box), whereas Obsidian omits the title row when `Text` is omitted.
- **Section headers:** Onyx uses a fixed `34px` header height and fits long titles to available width; Obsidian sizes headers dynamically to content.
- **Fonts & input:** Matcha exposes a fixed set of `Drawing.Fonts` (`SystemBold` default) and VK numeric keycodes via `Library:KeyCode(...)` rather than Roblox `Enum.KeyCode` or `TextBox` focus events.
