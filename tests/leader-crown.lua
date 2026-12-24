-- LeaderCrown.lua against stubs, plain Lua 5.1.
-- Stubs only the surface the file touches: textures with points and shown
-- state, hooksecurefunc, and EUI's raid frames module namespace.
local FILE = "LeaderCrown.lua"

local Tex = {}
Tex.__index = Tex
local function T(name)
    return setmetatable({ name = name, points = {}, shown = true }, Tex)
end
function Tex:ClearAllPoints()
    self.points = {}
end
function Tex:SetPoint(p, rel, relP, x, y)
    self.points[#self.points + 1] = { p, rel, relP, x, y }
end
function Tex:GetPoint(i)
    local pt = self.points[i]
    if pt then
        return pt[1], pt[2], pt[3], pt[4], pt[5]
    end
end
function Tex:IsShown()
    return self.shown
end

_G.hooksecurefunc = function(t, name, post)
    local orig = t[name]
    t[name] = function(...)
        local a, b, c, d, e = orig(...)
        post(...)
        return a, b, c, d, e
    end
end

local SECRET = setmetatable({}, {
    __tostring = function()
        return "<secret>"
    end,
})
_G.issecretvalue = function(v)
    return v == SECRET
end

-- Core.lua's login frame.
_G.CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function() end }
end

local health = { name = "health" }

-- EUI's update paths, reduced to what they do to these two textures.
local function NewRF()
    local rf = {}
    rf._UpdateLeaderIcon = function() end
    rf._UpdateRoleIcon = function() end
    return rf
end

local function Load(rf)
    _G.EllesmereUI = { _ModuleNS = { EllesmereUIRaidFrames = rf } }
    _G.SimpleEllesmereExtrasDB = nil
    local ns = {}
    assert(loadfile("Core.lua"))("SimpleEllesmereExtras", ns)
    assert(loadfile(FILE))("SimpleEllesmereExtras", ns)
    return ns
end

-- A button's frame data as EUI's Style pass leaves it: crown offset beside the
-- role icon, both bottom-left.
local function NewButton()
    local d = { leaderIcon = T("crown"), roleIcon = T("role") }
    d.roleIcon:SetPoint("BOTTOMLEFT", health, "BOTTOMLEFT", 0, 0)
    d.leaderIcon:SetPoint("BOTTOMLEFT", health, "BOTTOMLEFT", 18, 0)
    return d
end

local function X(tex)
    local _, _, _, x = tex:GetPoint(1)
    return x
end

local out = io.write
local fails = 0
local function check(n, ok, extra)
    if ok then
        out("  ok   " .. n .. "\n")
    else
        fails = fails + 1
        out("  FAIL " .. n .. (extra and (" -- " .. tostring(extra)) or "") .. "\n")
    end
end

out("LeaderCrown test\n")

-- Off by default: nothing moves.
local rf = NewRF()
local ns = Load(rf)
local d = NewButton()
d.roleIcon.shown = false
rf._UpdateRoleIcon(d)
rf._UpdateLeaderIcon(d)
check("off by default", X(d.leaderIcon) == 18, X(d.leaderIcon))

-- On, role hidden: the crown takes the role icon's spot.
SimpleEllesmereExtrasDB.leaderCrown = true
ns.CrownRefresh()
check("switching on moves a crown with no role icon beside it", X(d.leaderIcon) == 0, X(d.leaderIcon))
check("one point only", #d.leaderIcon.points == 1, #d.leaderIcon.points)

-- Role icon comes back: the crown goes back to EUI's spot.
d.roleIcon.shown = true
rf._UpdateRoleIcon(d)
check("a shown role icon sends the crown home", X(d.leaderIcon) == 18, X(d.leaderIcon))

-- EUI re-anchors the crown (a layout pass) while it is moved: that becomes the
-- new home, and the crown is moved straight back since the role is still hidden.
d.roleIcon.shown = false
rf._UpdateLeaderIcon(d)
check("hidden again, moved again", X(d.leaderIcon) == 0, X(d.leaderIcon))
d.leaderIcon:ClearAllPoints()
d.leaderIcon:SetPoint("BOTTOMLEFT", health, "BOTTOMLEFT", 20, 0)
check("an EUI re-anchor is overridden while the role is hidden", X(d.leaderIcon) == 0, X(d.leaderIcon))
d.roleIcon.shown = true
rf._UpdateRoleIcon(d)
check("and is the home it returns to", X(d.leaderIcon) == 20, X(d.leaderIcon))

-- The role icon moving drags a borrowed spot with it.
d.roleIcon.shown = false
rf._UpdateRoleIcon(d)
d.roleIcon:ClearAllPoints()
d.roleIcon:SetPoint("BOTTOMLEFT", health, "BOTTOMLEFT", 4, 2)
check("follows the role icon's new spot", X(d.leaderIcon) == 4, X(d.leaderIcon))

-- A secret role painted on the second texture counts as shown, as EUI counts it.
d.roleIconSecret = T("secret")
d.roleIconSecret.IsShown = function()
    return SECRET
end
rf._UpdateRoleIcon(d)
check("a secret role counts as shown", X(d.leaderIcon) == 20, X(d.leaderIcon))
d.roleIconSecret.IsShown = function()
    return false
end
rf._UpdateRoleIcon(d)
check("a hidden secret texture does not", X(d.leaderIcon) == 4, X(d.leaderIcon))

-- Off again: every moved crown goes home at once.
SimpleEllesmereExtrasDB.leaderCrown = false
ns.CrownRefresh()
check("switching off restores the crown", X(d.leaderIcon) == 20, X(d.leaderIcon))

-- A frame without both icons is left alone.
local bare = { leaderIcon = T("crown") }
bare.leaderIcon:SetPoint("TOP", health, "TOP", 0, 0)
SimpleEllesmereExtrasDB.leaderCrown = true
local ok = pcall(rf._UpdateLeaderIcon, bare)
check("a frame with no role icon is ignored", ok and X(bare.leaderIcon) == 0)

-- No raid frames module, or one missing the hooks: the file does nothing.
local ns2 = Load(nil)
check("no raid frames: nothing installed", ns2.CrownRefresh == nil)
local ns3 = Load({ _UpdateLeaderIcon = function() end })
check("renamed hook: nothing installed", ns3.CrownRefresh == nil)

out(fails == 0 and "\nall checks passed\n" or ("\n" .. fails .. " failed\n"))
os.exit(fails == 0 and 0 or 1)
