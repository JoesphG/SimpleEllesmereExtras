-------------------------------------------------------------------------------
--  LeaderCrown.lua
--
--  EllesmereUI's raid and party frames give the leader crown one fixed spot.
--  Offset to sit beside the role icon, it leaves a gap on a frame whose role
--  icon is hidden. This moves the crown into the role icon's spot while that
--  icon is hidden, and hands it back to EUI's placement when it shows.
--
--  Not a public API: it hooks ns._UpdateLeaderIcon and ns._UpdateRoleIcon in
--  EllesmereUIRaidFrames' module namespace (EllesmereUI._ModuleNS) and reads
--  d.leaderIcon, d.roleIcon and d.roleIconSecret. An EUI refactor that renames
--  any of them turns this off silently rather than erroring.
-------------------------------------------------------------------------------
local _, ns = ...

local rf = EllesmereUI and EllesmereUI._ModuleNS and EllesmereUI._ModuleNS.EllesmereUIRaidFrames
if not (rf and rf._UpdateLeaderIcon and rf._UpdateRoleIcon) then
    return
end

local issecret = ns.issecret

-- Frame data -> { home = { GetPoint(1) as EUI last set it }, moved = bool }.
local tracked = setmetatable({}, { __mode = "k" })
local placing = false

local function Enabled()
    return ns.DB().leaderCrown == true
end

-- A secret role is painted by Blizzard onto a second texture whose shown state
-- can itself be secret; EUI counts that as shown, and so do we.
local function RoleShown(d)
    if d.roleIcon:IsShown() then
        return true
    end
    local sec = d.roleIconSecret
    if not sec then
        return false
    end
    local shown = sec:IsShown()
    return issecret(shown) or shown == true
end

local function Place(icon, p, rel, relP, x, y)
    placing = true
    icon:ClearAllPoints()
    icon:SetPoint(p, rel, relP, x, y)
    placing = false
end

local function Apply(d)
    local t = tracked[d]
    if not (t and t.home) then
        return
    end
    local icon = d.leaderIcon
    if Enabled() and not RoleShown(d) then
        local p, rel, relP, x, y = d.roleIcon:GetPoint(1)
        if p then
            Place(icon, p, rel, relP, x, y)
            t.moved = true
        end
    elseif t.moved then
        Place(icon, unpack(t.home))
        t.moved = false
    end
end

local function Track(d)
    if tracked[d] or not (d and d.leaderIcon and d.roleIcon) then
        return
    end
    local t = { home = { d.leaderIcon:GetPoint(1) }, moved = false }
    tracked[d] = t
    -- Every EUI re-anchor of the crown is the new home; ours are skipped.
    hooksecurefunc(d.leaderIcon, "SetPoint", function(icon)
        if placing then
            return
        end
        t.home = { icon:GetPoint(1) }
        t.moved = false
        Apply(d)
    end)
    -- The role icon moving means the spot the crown borrows moved with it.
    hooksecurefunc(d.roleIcon, "SetPoint", function()
        Apply(d)
    end)
end

local function OnUpdate(d)
    Track(d)
    Apply(d)
end

hooksecurefunc(rf, "_UpdateLeaderIcon", OnUpdate)
hooksecurefunc(rf, "_UpdateRoleIcon", OnUpdate)

-- The switch applies live: crowns go to or come back from the role spot now.
function ns.CrownRefresh()
    for d in pairs(tracked) do
        Apply(d)
    end
end
