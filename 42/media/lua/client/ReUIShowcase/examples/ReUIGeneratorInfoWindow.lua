require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIProgressBar"
require "ReUI/components/ReUIImage"
require "ReUI/components/ReUIDivider"
require "ISUI/ISLayoutManager"

-- Phase 4: Project Zomboid Integration - reference example replacing a real
-- vanilla screen with a ReUI-built one, end to end.
--
-- This redefines the global ISGeneratorInfoWindow class. Project Zomboid
-- loads vanilla game Lua before mod Lua, so as long as this mod requires
-- after the vanilla file (guaranteed here - it's not require'd by any
-- vanilla file, so it only loads via this mod's own Bootstrap chain,
-- which necessarily runs after game boot), this class table simply
-- replaces the vanilla one everywhere it's referenced - including inside
-- TimedActions/ISGeneratorInfoAction.lua, which is NOT modified. That file
-- only ever touches the class through the global `ISGeneratorInfoWindow`
-- name and the exact API used below (:new(x,y,character,object),
-- :setObject, :setVisible, :addToUIManager, the static .windows table),
-- so API parity with the vanilla class is the actual contract to honor -
-- not visual parity.
--
-- Verified against media/lua/client/ISUI/ISGeneratorInfoWindow.lua and
-- media/lua/client/TimedActions/ISGeneratorInfoAction.lua in a Build 42.20
-- Steam install.
--
-- IMPORTANT: .getRichText(object, displayStats) below is NOT just an
-- internal helper - Java's native world-hover-tooltip code calls
-- ISGeneratorInfoWindow.getRichText(object, false) directly by name via
-- reflection (confirmed in-game: "no such function
-- ISGeneratorInfoWindow.getRichText" from LuaManager.getFunctionObject
-- every frame near a generator when this was missing). It's a second,
-- separate call path from this window entirely, so it has to keep
-- existing on the class with the exact same signature even though this
-- replacement's own :setObject() doesn't use it.
ISGeneratorInfoWindow = ReUIWindow:derive("ISGeneratorInfoWindow")
ISGeneratorInfoWindow.windows = {}

function ISGeneratorInfoWindow.getRichText(object, displayStats)
    local square = object:getSquare()
    if not displayStats then
        local text = " <INDENT:10> "
        if square and not square:isOutside() and square:getBuilding() then
            text = text .. " <RED> " .. getText("IGUI_Generator_IsToxic")
        end
        return text
    end
    local fuel = math.ceil(object:getFuelPercentage())
    local condition = object:getCondition()
    local text = getText("IGUI_Generator_FuelAmount", fuel) .. " <LINE> " .. getText("IGUI_Generator_Condition", condition) .. " <LINE> "
    if object:isActivated() then
        text = text ..  " <LINE> " .. getText("IGUI_PowerConsumption") .. ": <LINE> "
        text = text .. " <INDENT:10> "
        local items = object:getItemsPowered()
        for i = 0, items:size() - 1 do
            text = text .. "   " .. items:get(i) .. " <LINE> "
        end
        text = text .. getText("IGUI_Generator_TypeGas") .. " (" .. object:getBasePowerConsumptionString() .. ") <LINE> "
        text = text .. getText("IGUI_Total") .. ": " .. object:getTotalPowerUsingString() .. " <LINE> "
    end
    if square and not square:isOutside() and square:getBuilding() then
        text = text .. " <LINE> <RED> " .. getText("IGUI_Generator_IsToxic")
    end
    return text
end

function ISGeneratorInfoWindow:new(x, y, character, object)
    local o = ReUIWindow.new(self, x, y, 320, 260, getText("IGUI_Generator_TypeGas"), {
        showMinimizeButton = false
    })
    setmetatable(o, self)
    self.__index = self
    o.character = character
    o.playerNum = character:getPlayerNum()
    o.object = object
    return o
end

function ISGeneratorInfoWindow:createChildren()
    ReUIWindow.createChildren(self)

    self.icon = ReUIImage:new(16, 52, 48, 48, {
        texturePath = self.object and self.object:getTextureName(), scaleMode = "contain"
    })
    self.icon:initialise(); self.icon:instantiate(); self:addChild(self.icon)

    self.fuelLabel = ReUILabel:new(76, 52, 220, 20, "", { colorRole = "textMuted", font = UIFont.Small })
    self.fuelLabel:initialise(); self.fuelLabel:instantiate(); self:addChild(self.fuelLabel)
    self.fuelBar = ReUIProgressBar:new(76, 74, 220, 20, { value = 0, fillRole = "primary" })
    self.fuelBar:initialise(); self.fuelBar:instantiate(); self:addChild(self.fuelBar)

    self.conditionLabel = ReUILabel:new(76, 100, 220, 20, "", { colorRole = "textMuted", font = UIFont.Small })
    self.conditionLabel:initialise(); self.conditionLabel:instantiate(); self:addChild(self.conditionLabel)
    self.conditionBar = ReUIProgressBar:new(76, 122, 220, 20, { value = 0, fillRole = "success" })
    self.conditionBar:initialise(); self.conditionBar:instantiate(); self:addChild(self.conditionBar)

    self.powerDivider = ReUIDivider:new(16, 152, 288, 20, { label = getText("IGUI_PowerConsumption") })
    self.powerDivider:initialise(); self.powerDivider:instantiate(); self:addChild(self.powerDivider)

    self.powerLabels = {}
    self.toxicLabel = ReUILabel:new(16, 0, 288, 40, getText("IGUI_Generator_IsToxic"), {
        colorRole = "danger", font = UIFont.Small
    })
    self.toxicLabel:initialise(); self.toxicLabel:instantiate(); self:addChild(self.toxicLabel)

    self:setObject(self.object)
end

function ISGeneratorInfoWindow:clearPowerLabels()
    for _, label in ipairs(self.powerLabels) do
        self:removeChild(label)
    end
    self.powerLabels = {}
end

function ISGeneratorInfoWindow:setObject(object)
    self.object = object
    if not object then return end

    self.fuel = object:getFuel()
    self.condition = object:getCondition()

    local fuelPercent = math.ceil(object:getFuelPercentage())
    self.fuelLabel:setText(getText("IGUI_Generator_FuelAmount", fuelPercent))
    self.fuelBar:setValue(fuelPercent)

    self.conditionLabel:setText(getText("IGUI_Generator_Condition", self.condition))
    self.conditionBar:setValue(self.condition)

    self.icon:setTexturePath(object:getTextureName())

    self:clearPowerLabels()
    local isActivated = object:isActivated()
    self.powerDivider:setReUIVisible(isActivated)

    local y = 176
    if isActivated then
        local items = object:getItemsPowered()
        for i = 0, items:size() - 1 do
            local label = ReUILabel:new(24, y, 264, 20, "  " .. items:get(i), { colorRole = "text", font = UIFont.Small })
            label:initialise(); label:instantiate(); self:addChild(label)
            table.insert(self.powerLabels, label)
            y = y + 20
        end

        local totalLabel = ReUILabel:new(24, y, 264, 20,
            getText("IGUI_Generator_TypeGas") .. " (" .. object:getBasePowerConsumptionString() .. ")",
            { colorRole = "textMuted", font = UIFont.Small })
        totalLabel:initialise(); totalLabel:instantiate(); self:addChild(totalLabel)
        table.insert(self.powerLabels, totalLabel)
        y = y + 20

        local summaryLabel = ReUILabel:new(24, y, 264, 20,
            getText("IGUI_Total") .. ": " .. object:getTotalPowerUsingString(),
            { colorRole = "text", font = UIFont.Small })
        summaryLabel:initialise(); summaryLabel:instantiate(); self:addChild(summaryLabel)
        table.insert(self.powerLabels, summaryLabel)
        y = y + 24
    end

    local square = object:getSquare()
    local isToxic = square and not square:isOutside() and square:getBuilding()
    self.toxicLabel:setReUIVisible(isToxic and true or false)
    if isToxic then
        self.toxicLabel:setY(y)
    end

    self:setHeight(math.max(160, y + (isToxic and 44 or 16)))
end

function ISGeneratorInfoWindow:update()
    if self:getIsVisible() and (not self.object or self.object:getObjectIndex() == -1) then
        self:removeFromUIManager()
        return
    end

    if self.object and (self.fuel ~= self.object:getFuel() or self.condition ~= self.object:getCondition()) then
        self:setObject(self.object)
    end
end

function ISGeneratorInfoWindow:close()
    self:removeFromUIManager()
end
