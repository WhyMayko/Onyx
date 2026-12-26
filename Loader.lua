-- Library/ObsidianBreeze/Loader.lua
-- Fast single-request entry point for ObsidianBreeze Drawing UI Library.

local Loader = {}
Loader.Repo = "https://raw.githubusercontent.com/WhyMayko/ObsidianBreeze/main/"

_G.ObsidianBreeze = _G.ObsidianBreeze or {}
_G.BreezeUI = _G.ObsidianBreeze

function Loader:Load()
    if _G.BreezeUI.Library then
        return _G.BreezeUI.Library, _G.BreezeUI.ThemeManager, _G.BreezeUI.SaveManager
    end

    local url = Loader.Repo .. "Library.lua"
    local source = game:HttpGet(url)
    assert(type(source) == "string" and source ~= "", "Loader.lua failed to download Library.lua from " .. url .. "!")

    local chunk = assert(loadstring(source, "=Library.lua"), "Loader.lua failed to compile Library.lua!")
    chunk()

    local lib = _G.BreezeUI.Library
    assert(type(lib) == "table", "Loader.lua: Library instance not found after executing Library.lua!")
    return lib, _G.BreezeUI.ThemeManager, _G.BreezeUI.SaveManager
end

_G.ObsidianBreeze["Loader.lua"] = Loader
_G.ObsidianBreeze.Loader = Loader
_G.ObsidianBreeze.Get = function()
    if not _G.ObsidianBreeze.Library then
        Loader:Load()
    end
    return _G.ObsidianBreeze.Library, _G.ObsidianBreeze.ThemeManager, _G.ObsidianBreeze.SaveManager
end

setmetatable(_G.ObsidianBreeze, {
    __call = function()
        if not _G.ObsidianBreeze.Library then
            Loader:Load()
        end
        return _G.ObsidianBreeze.Library, _G.ObsidianBreeze.ThemeManager, _G.ObsidianBreeze.SaveManager
    end,
})

if game and game.HttpGet then
    Loader:Load()
end

return _G.ObsidianBreeze
