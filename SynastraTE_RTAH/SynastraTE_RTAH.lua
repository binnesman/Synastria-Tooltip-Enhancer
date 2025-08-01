-- SynastraTE_RTAH.lua
-- WoW 3.3.5a Addon for tooltip modifications - Roll, Trade, Auction House
-- Simple working version with slower timing

local addonName = "SynastraTE_RTAH"
local frame = CreateFrame("Frame", addonName)

-- Colors
local PINK_COLOR = "|cffff00ff"  -- Pure magenta
local CYAN_COLOR = "|cff00ffff"  -- Bright cyan
local COLOR_END = "|r"
local USE_PINK = true  -- Start with pink

-- Timer for color switching
local colorFrame = nil
local timerHandle = nil

-- Function to strip color codes from text
local function StripColorCodes(text)
    if not text then return "" end
    local stripped = string.gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    stripped = string.gsub(stripped, "|r", "")
    return stripped
end

-- Enhanced function to detect special frame types by owner patterns
local function GetFrameTypeFromOwner(ownerName)
    if not ownerName then return "unknown" end
    
    -- Convert to lowercase for easier matching
    local lowerName = string.lower(ownerName)
    
    -- Loot roll frames (various addons)
    if string.find(lowerName, "grouploot") or 
       string.find(lowerName, "lootframe") or
       string.find(lowerName, "rollframe") or
       string.find(lowerName, "lootroll") or
       string.find(lowerName, "elvui.*loot") then
        return "loot_roll"
    end
    
    -- Trade window frames (broader matching)
    if string.find(lowerName, "trade") and (string.find(lowerName, "item") or string.find(lowerName, "slot")) then
        return "trade"
    end
    
    -- Auction house frames (broader matching)
    if string.find(lowerName, "auction") or 
       string.find(lowerName, "browse") or
       string.find(lowerName, "bid") or
       (string.find(lowerName, "button") and string.find(lowerName, "item")) then
        return "auction_house"
    end
    
    return "standard"
end

-- Function to find and color attuned XP text
local function ColorAttunedText()
    -- Check ALL potential tooltip frames aggressively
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
                            return true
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
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

-- Check if tooltip has attuned XP text
local function HasAttunedText()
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
    
    -- Enhanced GameTooltip owner checking
    if GameTooltip:IsShown() then
        local owner = GameTooltip:GetOwner()
        if owner and owner.GetName then
            local ownerName = owner:GetName()
            local frameType = GetFrameTypeFromOwner(ownerName)
            
            -- Check for special frame types that trigger GameTooltip
            if frameType == "loot_roll" or frameType == "trade" or frameType == "auction_house" then
                -- Check GameTooltip for attuned text when triggered by these frames
                for i = 1, GameTooltip:NumLines() do
                    local leftLine = _G["GameTooltipTextLeft" .. i]
                    local rightLine = _G["GameTooltipTextRight" .. i]
                    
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
    end
    
    return false
end

-- Check if we should activate for current context
local function ShouldActivate()
    -- Check GameTooltip owner for our target frame types
    if GameTooltip:IsShown() then
        local owner = GameTooltip:GetOwner()
        if owner and owner.GetName then
            local ownerName = owner:GetName()
            local frameType = GetFrameTypeFromOwner(ownerName)
            
            -- Only activate for our target frame types
            if frameType == "loot_roll" or frameType == "trade" or frameType == "auction_house" then
                return true
            end
        end
    end
    
    -- Also check other tooltips for shopping tooltips (used by AH/Trade)
    local tooltipNames = {"ShoppingTooltip1", "ShoppingTooltip2", "AuctionTooltip"}
    for _, tooltipName in pairs(tooltipNames) do
        local tooltip = _G[tooltipName]
        if tooltip and tooltip:IsShown() then
            return true
        end
    end
    
    return false
end

-- Start color switching animation - SIMPLE VERSION
local function StartColorSwitching()
    if colorFrame then return end
    
    colorFrame = CreateFrame("Frame")
    
    -- Apply initial color
    ColorAttunedText()
    
    -- Simple repeating function
    local function DoFlash()
        if not colorFrame then return end
        
        USE_PINK = not USE_PINK
        ColorAttunedText()
        
        -- Schedule next flash
        timerHandle = C_Timer.After(0.01, DoFlash)
    end
    
    -- Start first flash
    timerHandle = C_Timer.After(0.001, DoFlash)
end

-- Stop color switching
local function StopColorSwitching()
    if colorFrame then
        colorFrame = nil
    end
    timerHandle = nil
end

-- Check and start color switching for any tooltip
local function CheckTooltip()
    -- Only activate if we're in the right context AND have attuned text
    if ShouldActivate() and HasAttunedText() then
        StartColorSwitching()
    else
        StopColorSwitching()
    end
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
    
    -- Check for attuned text
    CheckTooltip()
end

-- Enhanced event handler for various tooltip events
local function SetupTooltipHooks()
    -- Main GameTooltip hooks (no OnUpdate to avoid conflicts)
    GameTooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem)
    GameTooltip:HookScript("OnShow", CheckTooltip)
    GameTooltip:HookScript("OnHide", StopColorSwitching)
    GameTooltip:HookScript("OnTooltipCleared", StopColorSwitching)
    
    -- Shopping tooltip hooks (these are used for AH and Trade!)
    local shoppingTooltips = {"ShoppingTooltip1", "ShoppingTooltip2"}
    for _, tooltipName in pairs(shoppingTooltips) do
        local tooltip = _G[tooltipName]
        if tooltip then
            tooltip:HookScript("OnShow", CheckTooltip)
            tooltip:HookScript("OnHide", StopColorSwitching)
            -- Hook OnTooltipSetItem for shopping tooltips
            pcall(function() tooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem) end)
        end
    end
    
    -- Additional tooltip frame hooks
    local additionalTooltips = {"ItemRefTooltip", "WorldMapTooltip", "AuctionTooltip"}
    for _, tooltipName in pairs(additionalTooltips) do
        local tooltip = _G[tooltipName]
        if tooltip then
            tooltip:HookScript("OnShow", CheckTooltip)
            tooltip:HookScript("OnHide", StopColorSwitching)
            -- Only hook OnTooltipSetItem if the method exists
            pcall(function() tooltip:HookScript("OnTooltipSetItem", OnTooltipSetItem) end)
        end
    end
end

-- Register events and hooks
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        -- Setup all tooltip hooks
        SetupTooltipHooks()
        
        print("|cff00ff00" .. addonName .. " loaded successfully!|r")
        print("'Attuned XP' flashing for Roll/Trade/Auction House frames only")
    end
end)