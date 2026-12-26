-- The options panel described as data: pages, sections, rows.
--
-- No frames are created here, so this file runs under plain Lua and the test
-- suite asserts against it directly. Panel.lua turns it into widgets and knows
-- nothing about what the addon does. Same split as BonusRollGate's panel, for
-- the same reason: the interesting half stays testable without a client.
--
-- Rebuilt each time the window opens, because the rows read live state --
-- whether EllesmereUI is actually there, and whether a switch is waiting on a
-- reload.

local _, ns = ...

local Model = {}
ns.Model = Model

--------------------------------------------------------------------------------
-- Row constructors
--------------------------------------------------------------------------------

local function Check(label, desc, get, set, disabled)
    return { kind = "check", label = label, desc = desc, get = get, set = set, disabled = disabled }
end

local function Text(get, color)
    return { kind = "text", get = get, color = color }
end

local function Buttons(specs)
    return { kind = "buttons", buttons = specs }
end

local function Command(name, desc)
    return { kind = "command", label = name, desc = desc }
end

--------------------------------------------------------------------------------
-- Shared state the rows read
--------------------------------------------------------------------------------

-- Without EllesmereUI there is no facade, so every skinning feature is inert
-- however its switch is set. Saying so is kinder than showing live controls
-- that do nothing.
function ns.SkinsAvailable()
    return ns.S ~= nil
end

local function SkinNote()
    if ns.SkinsAvailable() then
        return nil
    end
    return "EllesmereUI is not loaded, so nothing here is applied."
end

--------------------------------------------------------------------------------
-- Pages
--------------------------------------------------------------------------------

local function GeneralPage()
    local db = ns.DB

    return {
        key = "general",
        title = "General",
        sections = {
            {
                title = "At a glance",
                rows = {
                    Text(function()
                        return ns.StatusText()
                    end),
                },
            },
            {
                title = "Skins",
                rows = {
                    Check("Baganator skin", "Give the bags, bank and guild bank the EllesmereUI look.", function()
                        return db().baganator ~= false
                    end, function(value)
                        db().baganator = value
                    end, function()
                        if not ns.SkinsAvailable() then
                            return SkinNote()
                        end
                        if not ns.BaganatorLoaded() then
                            return "Baganator is not loaded."
                        end
                    end),
                },
            },
        },
    }
end

local function DiagnosticsPage()
    return {
        key = "diagnostics",
        title = "Diagnostics",
        sections = {
            {
                title = "For a bug report",
                rows = {
                    Text(function()
                        return "It prints into chat. Paste the output into the report."
                    end, "dim"),
                    Buttons({
                        {
                            label = "Scan for clipped text",
                            desc = "Lists text that is truncated or spilling out of its frame. /seediag",
                            act = function()
                                ns.RunSlash("seediag")
                            end,
                        },
                    }),
                },
            },
            {
                title = "Commands",
                rows = {
                    Command("/see", "Open this window."),
                    Command("/seediag <Frame>", "Print only the text that is truncated or spilling out of its frame."),
                    Command("/seediag frames", "Count top-level frames by the file and line that created them."),
                },
            },
        },
    }
end

--- Every page, rebuilt from live state.
function Model.Pages()
    return { GeneralPage(), DiagnosticsPage() }
end
