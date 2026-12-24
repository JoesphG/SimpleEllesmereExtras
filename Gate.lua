-------------------------------------------------------------------------------
--  Gate.lua
--
--  One switch for the window packs: `/euilocal off`, then `/reload`.
--
--  WHY IT NEEDS A RELOAD, AND WHY IT IS A GATE RATHER THAN AN UNDO
--
--  The packs are not features that can be turned off; they are skins. Applying
--  one strips Blizzard's textures, parents a new backdrop, re-fonts strings and
--  hooks ScrollBox updates, and none of that has an inverse -- the original
--  texture atlas and font object are gone by then. So the switch is read at
--  FILE SCOPE by Packs.lua, which returns immediately when it is off. Nothing
--  registers, nothing hooks, nothing is touched.
--
--  This file is deliberately NOT gated: it has to keep working while the packs
--  are off, or there would be no way to switch them back on.
--
--  WHY IT SURVIVED THE MOVE OUT OF ELLESMEREUI
--
--  Disabling the whole addon would now do the same job, but it would take the
--  chat and Baganator features with it. This switch covers the packs alone,
--  which is what makes it useful: it is the first thing to try when deciding
--  whether a window bug is EllesmereUI's or ours.
--
--  The setting moved to our own saved variables with the rest of the addon.
--  An existing `off` in EllesmereUIDB is honoured once and copied across, so
--  nobody's switch silently flips back on.
-------------------------------------------------------------------------------
local _, ns = ...

local function Say(...)
    print("|cff0cd29fEUI local|r:", ...)
end

function ns.PacksEnabled()
    local db = ns.DB()
    if db.packs == nil and EllesmereUIDB and EllesmereUIDB.localPatches == false then
        db.packs = false
    end
    return db.packs ~= false
end

-- Each registered pack maps to its own switch, so the font walk can go without
-- taking the rails and the chat bubbles with it. The registry keys the packs
-- already; two of them carry the owning addon after a colon.
ns.PACKS = {
    {
        key = "localfonts",
        db = "packFonts",
        label = "Fonts across windows",
        desc = "Carry your EllesmereUI font into the text of 31 stock windows. Button labels keep Blizzard's font.",
    },
    {
        key = "localstock",
        db = "packStock",
        label = "Stock Blizzard windows",
        desc = "Skin the small windows EllesmereUI has no skin for. Each has its own switch below.",
    },
    {
        key = "localgroupfinder",
        db = "packGroupFinder",
        label = "Group Finder rail",
        desc = "Flatten the Dungeon Finder, Raid Finder and Premade Groups tiles to a plate with a square icon.",
    },
    {
        key = "localpvp",
        db = "packPvp",
        label = "PVP rail",
        desc = "The same flattening for Quick Match, Rated, Premade Groups and Training Grounds.",
    },
    {
        key = "localdialogs",
        db = "packDialogs",
        label = "Popup dialogs",
        desc = "Skin the role poll, the PVP ready check and Choose your Roles.",
    },
    {
        key = "localchatbubbles",
        db = "packBubbles",
        label = "Chat bubbles",
        desc = "Replace the parchment bubble with a translucent themed panel. Polled, and idle when nobody talks.",
    },
}

local byKey = {}
for _, pack in ipairs(ns.PACKS) do
    byKey[pack.key] = pack.db
end

-- Defaults to on, like every switch here: a key nobody has touched is nil.
function ns.PackEnabled(key)
    if not ns.PacksEnabled() then
        return false
    end
    if not key then
        return true
    end
    local field = byKey[key:match("^[^:]+")]
    return not field or ns.DB()[field] ~= false
end

-- The windows the stock pack skins, each on its own switch so one can be handed
-- to an EllesmereUI skin for it without the rest. Load-on-demand addon names
-- from Blizzard's UI source; no addon means the frame exists at login.
ns.STOCK_WINDOWS = {
    { frame = "BarberShopFrame", addon = "Blizzard_BarbershopUI", label = "Barbershop" },
    { frame = "StableFrame", addon = "Blizzard_StableUI", label = "Stable" },
    { frame = "GuildControlUI", addon = "Blizzard_GuildControlUI", label = "Guild control" },
    { frame = "TimeManagerFrame", addon = "Blizzard_TimeManager", label = "Clock" },
    { frame = "BattlefieldMapFrame", addon = "Blizzard_BattlefieldMap", label = "Zone map" },
    { frame = "TabardFrame", label = "Tabard designer" },
    { frame = "PetitionFrame", label = "Guild charter" },
    { frame = "GuildRegistrarFrame", label = "Guild registrar" },
    { frame = "HelpFrame", label = "Help" },
}

-- Defaults to on: stockOff holds only the windows switched off.
function ns.StockWindowEnabled(frame)
    local off = ns.DB().stockOff
    return not (off and off[frame])
end

function ns.SetStockWindowEnabled(frame, on)
    local db = ns.DB()
    db.stockOff = db.stockOff or {}
    db.stockOff[frame] = (not on) or nil
end

-- The two features that shipped with no switch at all. Both default on.
function ns.GearAlertEnabled()
    return ns.DB().gearAlert ~= false
end

function ns.BaganatorSkinEnabled()
    return ns.DB().baganator ~= false
end

--------------------------------------------------------------------------------
-- What the options panel reads. Kept here with the switches rather than in the
-- panel, so the panel stays a view over state it does not own.
--------------------------------------------------------------------------------

function ns.BaganatorLoaded()
    return (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("Baganator")) or false
end

-- The size emoji fall back to when nothing is pinned. Mirrors Emoji.lua, which
-- reads the live chat font so a texture cannot outgrow the line box.
function ns.ChatFontSize()
    local frame = DEFAULT_CHAT_FRAME
    if frame and frame.GetFont then
        local _, points = frame:GetFont()
        if type(points) == "number" and points >= 8 and points <= 32 then
            return math.floor(points)
        end
    end
    return 14
end

function ns.StatusText()
    if not ns.S then
        return "EllesmereUI is not loaded. The chat features still work; nothing that skins does."
    end

    local on = 0
    for _, pack in ipairs(ns.PACKS) do
        if ns.PackEnabled(pack.key) then
            on = on + 1
        end
    end
    if not ns.PacksEnabled() then
        return "Window packs are off. The chat features and the gear alert are unaffected."
    end
    return ("Window packs on, %d of %d applied."):format(on, #ns.PACKS)
end

function ns.Reload()
    if ReloadUI then
        ReloadUI()
    end
end

-- The diagnostics are slash commands, and the panel offers them as buttons
-- rather than growing a second copy of each.
function ns.RunSlash(name)
    local handler = _G.SlashCmdList and _G.SlashCmdList[name:upper()]
    if handler then
        handler("")
    end
end

-- Read once the saved variables exist, so `status` can tell a pending change
-- from a live one. NOT at file scope: our own table is replaced when the game
-- loads it, so a read before ADDON_LOADED always answers with the default.
local loadedState
local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:SetScript("OnEvent", function(_, _, name)
    if name == "SimpleEllesmereExtras" then
        loadedState = ns.PacksEnabled()
        boot:UnregisterEvent("ADDON_LOADED")
    end
end)

-- Own addons rather than packs: separate addons, each with its own switch, so
-- this gate does not reach into them.
local SEPARATE = {
    { "RaidMarkerBarLite", "/rmb" },
    { "EasyAutoAcceptRes", "/aar" },
    { "BonusRollGate", "/brg" },
}

_G.SLASH_EUILOCAL1 = "/euilocal"
_G.SlashCmdList.EUILOCAL = function(input)
    local arg = (input or ""):lower():match("^%s*(%S*)")

    if arg == "status" then
        local on = ns.PacksEnabled()
        Say(("window packs are %s"):format(on and "|cff00ff00on|r" or "|cffff5555off|r"))
        if loadedState ~= nil and on ~= loadedState then
            Say("  |cffffff00/reload to apply|r")
        end
        Say("  Packs.lua -- window skins, rails, popups, chat bubbles, font walk")
        Say("Not covered by this switch, and on their own switches:")
        Say("  this addon's chat and Baganator features (/euihover, /euiemoji)")
        for _, a in ipairs(SEPARATE) do
            local loaded = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(a[1])
            Say(("  %s (%s) %s"):format(a[1], a[2], loaded and "loaded" or "not loaded"))
        end
        return
    end

    local want
    if arg == "on" then
        want = true
    elseif arg == "off" then
        want = false
    elseif arg == "" then
        want = not ns.PacksEnabled()
    else
        Say("/euilocal on | off | status. Toggles with no argument.")
        return
    end

    ns.DB().packs = want or false
    Say(("window packs %s. |cffffff00/reload to apply.|r"):format(want and "on" or "off"))
end
