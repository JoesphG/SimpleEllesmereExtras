-------------------------------------------------------------------------------
--  Gate.lua
--
--  The feature switches, and what the options panel reads about them. Kept
--  here rather than in the panel, so the panel stays a view over state it does
--  not own.
-------------------------------------------------------------------------------
local _, ns = ...

-- Shipped with no switch at first, so it defaults on.
function ns.BaganatorSkinEnabled()
    return ns.DB().baganator ~= false
end

function ns.BaganatorLoaded()
    return (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("Baganator")) or false
end

function ns.StatusText()
    if not ns.S then
        return "EllesmereUI is not loaded, so nothing is skinned."
    end
    if not ns.BaganatorLoaded() then
        return "Baganator is not loaded."
    end
    return ns.BaganatorSkinEnabled() and "Baganator skin on." or "Baganator skin off."
end

-- The diagnostics are slash commands, and the panel offers them as buttons
-- rather than growing a second copy of each.
function ns.RunSlash(name)
    local handler = _G.SlashCmdList and _G.SlashCmdList[name:upper()]
    if handler then
        handler("")
    end
end
