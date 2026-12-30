local Loader = {}

Loader.Repo = "https://raw.githubusercontent.com/WhyMayko/Onyx/main/"

_G.Onyx = _G.Onyx or {}

local function loadModule(path)
    local okGet, source = pcall(game.HttpGet, game, Loader.Repo .. path)
    assert(okGet and type(source) == "string" and source ~= "", "Loader.lua failed to download " .. path .. "!")

    local chunk, compileErr = loadstring(source)
    assert(type(chunk) == "function", "Loader.lua failed to compile " .. path .. ": " .. tostring(compileErr) .. "!")
    local module = chunk()

    if type(module) ~= "table" then
        module = _G.Onyx[path]
    end
    assert(type(module) == "table", "Loader.lua received no module from " .. path .. "!")
    _G.Onyx[path] = module
    return module
end

function Loader:Load()
    if _G.OnyxActiveWindow and type(_G.OnyxActiveWindow.Destroy) == "function" then
        _G.OnyxActiveWindow:Destroy()
        _G.OnyxActiveWindow = nil
    end

    local library = loadModule("Library.lua")
    local thememanager = loadModule("addons/ThemeManager.lua")
    local savemanager = loadModule("addons/SaveManager.lua")
    local essentialsmanager = loadModule("addons/EssentialsManager.lua")

    library.ThemeManager = thememanager
    library.SaveManager = savemanager
    library.EssentialsManager = essentialsmanager

    _G.Onyx["Library.lua"] = library
    _G.Onyx["addons/ThemeManager.lua"] = thememanager
    _G.Onyx["addons/SaveManager.lua"] = savemanager
    _G.Onyx["addons/EssentialsManager.lua"] = essentialsmanager

    _G.Onyx.Library = library
    _G.Onyx.ThemeManager = thememanager
    _G.Onyx.SaveManager = savemanager
    _G.Onyx.EssentialsManager = essentialsmanager
    _G.Onyx.Options = library.Options
    _G.Onyx.Toggles = library.Toggles

    return library, thememanager, savemanager, essentialsmanager
end

_G.Onyx["Loader.lua"] = Loader
_G.Onyx.Get = function()
    return _G.Onyx.Library, _G.Onyx.ThemeManager, _G.Onyx.SaveManager, _G.Onyx.EssentialsManager
end

setmetatable(_G.Onyx, {
    __call = function()
        return _G.Onyx.Library, _G.Onyx.ThemeManager, _G.Onyx.SaveManager, _G.Onyx.EssentialsManager
    end,
})

Loader:Load()

return _G.Onyx
