local frame = CreateFrame("Frame")
frame:RegisterEvent("CHAT_MSG_COMBAT_FACTION_CHANGE")

-- Dynamically generate a Lua pattern matching the client's locale
-- Example EN: "Reputation with %s increased by %d." -> "Reputation with (.+) increased by %d."
local repPattern = FACTION_STANDING_INCREASED:gsub("%%s", "(.+)"):gsub("%%d", "%%d+")

local function FindAndWatchFaction(targetFaction)
    local numFactions = GetNumFactions()
    local i = 1
    
    while i <= numFactions do
        local name, _, _, _, _, _, _, _, isHeader, isCollapsed = GetFactionInfo(i)
        
        -- If faction header is collapsed, expand it so child factions are accessible
        if isHeader and isCollapsed then
            ExpandFactionHeader(i)
            numFactions = GetNumFactions() -- Update total index count
        end
        
        if name == targetFaction then
            SetWatchedFactionIndex(i)
            return true
        end
        i = i + 1
    end
    return false
end

frame:SetScript("OnEvent", function(self, event, msg)
    if event == "CHAT_MSG_COMBAT_FACTION_CHANGE" and msg then
        local factionName = string.match(msg, repPattern)
        if factionName then
            FindAndWatchFaction(factionName)
        end
    end
end)