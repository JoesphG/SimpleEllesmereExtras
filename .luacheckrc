-- Every WoW global the addon reads is declared here, so real problems stand out.

local wow_api = {
    -- EllesmereUI and Baganator public surfaces
    "Baganator",
    "EllesmereUI",

    -- Frames
    "CharacterFrame",
    "CreateFrame",
    "GameTooltip",
    "GroupFinderFrame",
    "InspectFrame",
    "LFGListFrame",
    "PVPQueueFrame",
    "UIParent",
    "EnumerateFrames",

    -- Chat
    "C_ChatBubbles",
    "CHAT_FRAMES",
    "ChatFrame_AddMessageEventFilter",
    "DEFAULT_CHAT_FRAME",
    "ReloadUI",
    "UISpecialFrames",
    "Settings",
    "SettingsPanel",
    "HideUIPanel",
    "tinsert",
    "GameFontHighlight",
    "FCF_OpenNewWindow",
    "FCF_OpenTemporaryWindow",

    -- Items
    "C_Item",
    "Enum",
    "GetInventoryItemLink",
    "INVSLOT_BACK",
    "INVSLOT_CHEST",
    "INVSLOT_FEET",
    "INVSLOT_FINGER1",
    "INVSLOT_FINGER2",
    "INVSLOT_HEAD",
    "INVSLOT_LEGS",
    "INVSLOT_MAINHAND",
    "INVSLOT_OFFHAND",
    "INVSLOT_SHOULDER",
    "INVSLOT_WRIST",

    -- Units
    "InCombatLockdown",
    "UnitExists",
    "UnitLevel",

    -- Misc
    "C_AddOns",
    "C_Timer",
    "GetTime",
    "geterrorhandler",
    "hooksecurefunc",
    "issecretvalue",
    "strmatch",
}

std = "lua51"
max_line_length = 120
codes = true
exclude_files = { ".release/" }

globals = {
    "SimpleEllesmereExtrasDB", -- SavedVariables
    "SlashCmdList",
    "SLASH_SEEDIAG1",
    "SLASH_SEE1",
    "EllesmereUIDB",
}

read_globals = wow_api

-- Widget methods are written as `function frame:Name()` for the call style,
-- so some do not touch self. Consistency beats saving a keyword.
files["UI/Widgets.lua"] = {
    ignore = { "212/self" },
}


-- The stubs define the client API, so there it is writable.
files["tests/"] = {
    globals = wow_api,
    ignore = {
        "212", -- stub signatures mirror Blizzard's, unused args and all
        "121/print", -- replaced to capture the addon's output
        "411", -- fixtures reuse short names across independent blocks
        "431",
        "631",
    },
}
