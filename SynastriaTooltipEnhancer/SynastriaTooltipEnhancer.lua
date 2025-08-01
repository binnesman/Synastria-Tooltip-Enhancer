-- SynastriaTooltipEnhancer.lua
-- WoW 3.3.5a Addon for tooltip modifications - Synastria Server

local addonName = "SynastriaTooltipEnhancer"
local frame = CreateFrame("Frame", addonName)

-- Colors
local PINK_COLOR = "|cffff00ff"  -- Pure magenta
local CYAN_COLOR = "|cff00ffff"  -- Bright cyan
local COLOR_END = "|r"
local USE_PINK = true  -- Start with pink

-- Timer for color switching
local colorFrame = nil

-- Synastria Tier token database
local TIER_TOKENS = {
    -- Tier 4
    [29753] = {tier = "T4", location = "Shattrath City"},
    [29754] = {tier = "T4", location = "Shattrath City"},
    [29755] = {tier = "T4", location = "Shattrath City"},
    [29756] = {tier = "T4", location = "Shattrath City"},
    [29757] = {tier = "T4", location = "Shattrath City"},
    [29758] = {tier = "T4", location = "Shattrath City"},
    [29759] = {tier = "T4", location = "Shattrath City"},
    [29760] = {tier = "T4", location = "Shattrath City"},
    [29761] = {tier = "T4", location = "Shattrath City"},
    [29762] = {tier = "T4", location = "Shattrath City"},
    [29763] = {tier = "T4", location = "Shattrath City"},
    [29764] = {tier = "T4", location = "Shattrath City"},
    [29765] = {tier = "T4", location = "Shattrath City"},
    [29766] = {tier = "T4", location = "Shattrath City"},
    [29767] = {tier = "T4", location = "Shattrath City"},

    -- Tier 5
    [30236] = {tier = "T5", location = "Shattrath City"},
    [30237] = {tier = "T5", location = "Shattrath City"},
    [30238] = {tier = "T5", location = "Shattrath City"},
    [30239] = {tier = "T5", location = "Shattrath City"},
    [30240] = {tier = "T5", location = "Shattrath City"},
    [30241] = {tier = "T5", location = "Shattrath City"},
    [30242] = {tier = "T5", location = "Shattrath City"},
    [30243] = {tier = "T5", location = "Shattrath City"},
    [30244] = {tier = "T5", location = "Shattrath City"},
    [30245] = {tier = "T5", location = "Shattrath City"},
    [30246] = {tier = "T5", location = "Shattrath City"},
    [30247] = {tier = "T5", location = "Shattrath City"},
    [30248] = {tier = "T5", location = "Shattrath City"},
    [30249] = {tier = "T5", location = "Shattrath City"},
    [30250] = {tier = "T5", location = "Shattrath City"},

    -- Tier 6
    [31089] = {tier = "T6", location = "Hyjal Summit"},
    [31090] = {tier = "T6", location = "Hyjal Summit"},
    [31091] = {tier = "T6", location = "Hyjal Summit"},
    [31092] = {tier = "T6", location = "Hyjal Summit"},
    [31093] = {tier = "T6", location = "Hyjal Summit"},
    [31094] = {tier = "T6", location = "Hyjal Summit"},
    [31095] = {tier = "T6", location = "Hyjal Summit"},
    [31096] = {tier = "T6", location = "Hyjal Summit"},
    [31097] = {tier = "T6", location = "Hyjal Summit"},
    [31098] = {tier = "T6", location = "Hyjal Summit"},
    [31099] = {tier = "T6", location = "Hyjal Summit"},
    [31100] = {tier = "T6", location = "Hyjal Summit"},
    [31101] = {tier = "T6", location = "Hyjal Summit"},
    [31102] = {tier = "T6", location = "Hyjal Summit"},
    [31103] = {tier = "T6", location = "Hyjal Summit"},

    -- Tier 6.5
    [34848] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34851] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34852] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34853] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34854] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34855] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34856] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34857] = {tier = "T6.5", location = "Isle of Quel'Danas"},
    [34858] = {tier = "T6.5", location = "Isle of Quel'Danas"},

    -- Tier 7
    [40610] = {tier = "T7", location = "Dalaran"},
    [40611] = {tier = "T7", location = "Dalaran"},
    [40612] = {tier = "T7", location = "Dalaran"},
    [40613] = {tier = "T7", location = "Dalaran"},
    [40614] = {tier = "T7", location = "Dalaran"},
    [40615] = {tier = "T7", location = "Dalaran"},
    [40616] = {tier = "T7", location = "Dalaran"},
    [40617] = {tier = "T7", location = "Dalaran"},
    [40618] = {tier = "T7", location = "Dalaran"},
    [40619] = {tier = "T7", location = "Dalaran"},
    [40620] = {tier = "T7", location = "Dalaran"},
    [40621] = {tier = "T7", location = "Dalaran"},
    [40622] = {tier = "T7", location = "Dalaran"},
    [40623] = {tier = "T7", location = "Dalaran"},
    [40624] = {tier = "T7", location = "Dalaran"},

    -- Tier 7.5
    [40625] = {tier = "T7.5", location = "Dalaran"},
    [40626] = {tier = "T7.5", location = "Dalaran"},
    [40627] = {tier = "T7.5", location = "Dalaran"},
    [40628] = {tier = "T7.5", location = "Dalaran"},
    [40629] = {tier = "T7.5", location = "Dalaran"},
    [40630] = {tier = "T7.5", location = "Dalaran"},
    [40631] = {tier = "T7.5", location = "Dalaran"},
    [40632] = {tier = "T7.5", location = "Dalaran"},
    [40633] = {tier = "T7.5", location = "Dalaran"},
    [40634] = {tier = "T7.5", location = "Dalaran"},
    [40635] = {tier = "T7.5", location = "Dalaran"},
    [40636] = {tier = "T7.5", location = "Dalaran"},
    [40637] = {tier = "T7.5", location = "Dalaran"},
    [40638] = {tier = "T7.5", location = "Dalaran"},
    [40639] = {tier = "T7.5", location = "Dalaran"},

    -- Tier 8
    [45635] = {tier = "T8", location = "Dalaran"},
    [45636] = {tier = "T8", location = "Dalaran"},
    [45637] = {tier = "T8", location = "Dalaran"},
    [45644] = {tier = "T8", location = "Dalaran"},
    [45645] = {tier = "T8", location = "Dalaran"},
    [45646] = {tier = "T8", location = "Dalaran"},
    [45647] = {tier = "T8", location = "Dalaran"},
    [45648] = {tier = "T8", location = "Dalaran"},
    [45649] = {tier = "T8", location = "Dalaran"},
    [45650] = {tier = "T8", location = "Dalaran"},
    [45651] = {tier = "T8", location = "Dalaran"},
    [45652] = {tier = "T8", location = "Dalaran"},
    [45659] = {tier = "T8", location = "Dalaran"},
    [45660] = {tier = "T8", location = "Dalaran"},
    [45661] = {tier = "T8", location = "Dalaran"},

    -- Tier 8.5
    [45632] = {tier = "T8.5", location = "Dalaran"},
    [45633] = {tier = "T8.5", location = "Dalaran"},
    [45634] = {tier = "T8.5", location = "Dalaran"},
    [45638] = {tier = "T8.5", location = "Dalaran"},
    [45639] = {tier = "T8.5", location = "Dalaran"},
    [45640] = {tier = "T8.5", location = "Dalaran"},
    [45641] = {tier = "T8.5", location = "Dalaran"},
    [45642] = {tier = "T8.5", location = "Dalaran"},
    [45643] = {tier = "T8.5", location = "Dalaran"},
    [45653] = {tier = "T8.5", location = "Dalaran"},
    [45654] = {tier = "T8.5", location = "Dalaran"},
    [45655] = {tier = "T8.5", location = "Dalaran"},
    [45656] = {tier = "T8.5", location = "Dalaran"},
    [45657] = {tier = "T8.5", location = "Dalaran"},
    [45658] = {tier = "T8.5", location = "Dalaran"},

    -- Tier 9.5
    [47557] = {tier = "T9.5", location = "Argent Tournament"},
    [47558] = {tier = "T9.5", location = "Argent Tournament"},
    [47559] = {tier = "T9.5", location = "Argent Tournament"},

    -- Tier 10.25
    [52025] = {tier = "T10.25", location = "Dalaran/ICC"},
    [52026] = {tier = "T10.25", location = "Dalaran/ICC"},
    [52027] = {tier = "T10.25", location = "Dalaran/ICC"},

    -- Tier 10.5
    [52028] = {tier = "T10.5", location = "Dalaran/ICC"},
    [52029] = {tier = "T10.5", location = "Dalaran/ICC"},
    [52030] = {tier = "T10.5", location = "Dalaran/ICC"},
}

-- Function to add tier token information
local function AddTierTokenInfo(tooltip, itemID)
    if not itemID or not TIER_TOKENS[itemID] then return end
    
    local tokenInfo = TIER_TOKENS[itemID]
    
    -- Add tier information at the bottom with matching colors
    tooltip:AddLine(" ")
    tooltip:AddLine("|cffffd200Tier: |r|cffffffff" .. tokenInfo.tier .. "|r", 1, 1, 1, true)
    tooltip:AddLine("|cffffd200Redeem: |r|cffffffff" .. tokenInfo.location .. "|r", 1, 1, 1, true)
end

-- Function to strip color codes from text
local function StripColorCodes(text)
    if not text then return "" end
    local stripped = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    stripped = string.gsub(stripped, "|r", "")
    return stripped
end

-- Function to find and color attuned XP text
local function ColorAttunedText()
    -- Check all potential tooltip frames
    local tooltipNames = {
        "GameTooltip",
        "ShoppingTooltip1", 
        "ShoppingTooltip2",
        "ItemRefTooltip",
        "WorldMapTooltip",
        "AuctionTooltip"
    }
    
    for _, tooltipName in pairs(tooltipNames) do
        local tooltip = _G[tooltipName]
        if tooltip and tooltip:IsShown() and tooltip.NumLines then
            for i = 1, tooltip:NumLines() do
                -- Check both left and right sides
                local leftLine = _G[tooltipName .. "TextLeft" .. i]
                local rightLine = _G[tooltipName .. "TextRight" .. i]
                
                -- Check right side for "Attuned XP"
                if rightLine then
                    local text = rightLine:GetText()
                    if text then
                        local strippedText = StripColorCodes(text)
                        local trimmedText = string.gsub(strippedText, "^%s*(.-)%s*$", "%1")
                        
                        if string.find(trimmedText, "Attuned XP") then
                            local colorCode = USE_PINK and PINK_COLOR or CYAN_COLOR
                            rightLine:SetText(colorCode .. trimmedText .. COLOR_END)
                            return
                        end
                    end
                end
                
                -- Also check left side
                if leftLine then
                    local text = leftLine:GetText()
                    if text then
                        local strippedText = StripColorCodes(text)
                        local trimmedText = string.gsub(strippedText, "^%s*(.-)%s*$", "%1")
                        
                        if string.find(trimmedText, "Attuned XP") then
                            local colorCode = USE_PINK and PINK_COLOR or CYAN_COLOR
                            leftLine:SetText(colorCode .. trimmedText .. COLOR_END)
                            return
                        end
                    end
                end
            end
        end
    end
end

-- Check if tooltip has attuned XP text
local function HasAttunedText()
    local tooltipNames = {
        "GameTooltip",
        "ShoppingTooltip1", 
        "ShoppingTooltip2",
        "ItemRefTooltip",
        "WorldMapTooltip",
        "AuctionTooltip"
    }
    
    for _, tooltipName in pairs(tooltipNames) do
        local tooltip = _G[tooltipName]
        if tooltip and tooltip:IsShown() and tooltip.NumLines then
            for i = 1, tooltip:NumLines() do
                local leftLine = _G[tooltipName .. "TextLeft" .. i]
                local rightLine = _G[tooltipName .. "TextRight" .. i]
                
                if rightLine then
                    local text = rightLine:GetText()
                    if text then
                        local strippedText = StripColorCodes(text)
                        local trimmedText = string.gsub(strippedText, "^%s*(.-)%s*$", "%1")
                        if string.find(trimmedText, "Attuned XP") then
                            return true
                        end
                    end
                end
                
                if leftLine then
                    local text = leftLine:GetText()
                    if text then
                        local strippedText = StripColorCodes(text)
                        local trimmedText = string.gsub(strippedText, "^%s*(.-)%s*$", "%1")
                        if string.find(trimmedText, "Attuned XP") then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Start color switching animation
local function StartColorSwitching()
    if colorFrame then return end
    
    colorFrame = CreateFrame("Frame")
    
    local elapsed = 0
    colorFrame:SetScript("OnUpdate", function(self, delta)
        elapsed = elapsed + delta
        
        -- Determine timing based on tooltip type
        local interval = 0.1 -- Default for chat/mouseover
        
        -- Check if this is a bag tooltip by looking at the GameTooltip owner
        if GameTooltip:IsShown() then
            local owner = GameTooltip:GetOwner()
            if owner and owner:GetName() then
                local ownerName = owner:GetName()
                if string.find(ownerName, "Bag") or string.find(ownerName, "Slot") or string.find(ownerName, "Container") then
                    interval = 0.08 -- Faster for bag tooltips
                end
            end
        end
        
        if elapsed >= interval then
            elapsed = 0
            USE_PINK = not USE_PINK
            ColorAttunedText()
        end
    end)
    
    -- Apply initial color immediately
    ColorAttunedText()
end

-- Stop color switching
local function StopColorSwitching()
    if colorFrame then
        colorFrame:SetScript("OnUpdate", nil)
        colorFrame = nil
    end
end

-- Check and start color switching for any tooltip
local function CheckTooltip()
    C_Timer.After(0.05, function()
        if HasAttunedText() then
            StartColorSwitching()
        else
            StopColorSwitching()
        end
    end)
end

-- Hook into tooltip events
local function OnTooltipSetItem(tooltip)
    local name, link = tooltip:GetItem()
    if not link then 
        StopColorSwitching()
        return 
    end
    
    -- Extract item ID from link
    local itemID = tonumber(link:match("item:(%d+)"))
    if not itemID then 
        StopColorSwitching()
        return 
    end
    
    -- Add tier token information if applicable
    AddTierTokenInfo(tooltip, itemID)
    
    -- Check for attuned text
    CheckTooltip()
end

-- Register events and hooks
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        -- Hook tooltip functions for all tooltip types
        GameTooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem)
        GameTooltip:HookScript("OnShow", CheckTooltip)
        GameTooltip:HookScript("OnUpdate", CheckTooltip)
        GameTooltip:HookScript("OnHide", StopColorSwitching)
        GameTooltip:HookScript("OnTooltipCleared", StopColorSwitching)
        
        print("|cff00ff00" .. addonName .. " loaded successfully!|r")
        print("Unattuned items will have flashing 'Attuned XP' text (magenta/cyan)")
    end
end)