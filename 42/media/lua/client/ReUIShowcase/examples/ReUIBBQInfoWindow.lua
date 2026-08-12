require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIImage"

-- Phase 4: replaces the vanilla BBQ info popup (opened when checking a BBQ
-- grill's fuel/burning state). Verified against
-- media/lua/client/ISUI/ISBBQInfoWindow.lua and
-- media/lua/client/TimedActions/ISBBQInfoAction.lua in a Build 42.20 Steam
-- install - structurally identical to ISGeneratorInfoWindow (same
-- ISCollapsableWindow + ISToolTip pattern, same .windows registry, same
-- TimedAction shape), so this follows that replacement's structure.
--
-- Contract to match: :new(x, y, character, bbq), the static .windows
-- table, :setObject(bbq). `bbq` exposes :getFuelAmount()/:getTextureName()/
-- :isLit()/:isSmouldering()/:isPropaneBBQ()/:hasPropaneTank()/:getTileName().
-- ISCampingMenu.timeString(seconds) (a real, unrelated vanilla helper) is
-- reused as-is for formatting - not reimplemented. Not verified in-game.
ISBBQInfoWindow = ReUIWindow:derive("ISBBQInfoWindow")
ISBBQInfoWindow.windows = {}

function ISBBQInfoWindow:new(x, y, character, bbq)
    local o = ReUIWindow.new(self, x, y, 320, 180, "", { showMinimizeButton = false })
    setmetatable(o, self)
    self.__index = self
    o.character = character
    o.playerNum = character:getPlayerNum()
    o.object = bbq
    return o
end

function ISBBQInfoWindow:createChildren()
    ReUIWindow.createChildren(self)

    self.icon = ReUIImage:new(16, 52, 48, 48, { scaleMode = "contain" })
    self.icon:initialise(); self.icon:instantiate(); self:addChild(self.icon)

    self.fuelLabel = ReUILabel:new(76, 52, 220, 20, "", { colorRole = "text", font = UIFont.Small })
    self.fuelLabel:initialise(); self.fuelLabel:instantiate(); self:addChild(self.fuelLabel)

    self.stateLabel = ReUILabel:new(76, 76, 220, 20, "", { colorRole = "success", font = UIFont.Small })
    self.stateLabel:initialise(); self.stateLabel:instantiate(); self:addChild(self.stateLabel)

    self.propaneWarning = ReUILabel:new(16, 108, 288, 40, getText("IGUI_BBQ_NeedsPropaneTank"), {
        colorRole = "danger", font = UIFont.Small
    })
    self.propaneWarning:initialise(); self.propaneWarning:instantiate(); self:addChild(self.propaneWarning)

    self:setObject(self.object)
end

function ISBBQInfoWindow:setObject(bbq)
    self.object = bbq
    if not bbq then return end

    self.fuelAmount = bbq:getFuelAmount()
    self.spriteName = bbq:getTextureName()
    self.isLit = bbq:isLit()

    self.title = bbq:getTileName()
    self.icon:setTexturePath(self.spriteName)
    self.fuelLabel:setText(getText("IGUI_BBQ_FuelAmount", ISCampingMenu.timeString(self.fuelAmount)))

    local fireState, stateRole
    if bbq:isLit() then
        fireState, stateRole = getText("IGUI_Fireplace_Burning"), "success"
    elseif bbq:isSmouldering() then
        fireState, stateRole = getText("IGUI_Fireplace_Smouldering"), "warning"
    else
        fireState, stateRole = getText("IGUI_Fireplace_Unlit"), "textMuted"
    end
    self.stateLabel:setText(fireState)
    self.stateLabel:setColorRole(stateRole)

    local needsPropane = bbq:isPropaneBBQ() and not bbq:hasPropaneTank()
    self.propaneWarning:setReUIVisible(needsPropane)

    self:setHeight(needsPropane and 160 or 112)
end

function ISBBQInfoWindow:update()
    if self:getIsVisible() and (not self.object or self.object:getObjectIndex() == -1) then
        self:removeFromUIManager()
        return
    end

    if self.object and (self.fuelAmount ~= self.object:getFuelAmount()
        or self.spriteName ~= self.object:getTextureName()
        or self.isLit ~= self.object:isLit()) then
        self:setObject(self.object)
    end
end

function ISBBQInfoWindow:close()
    self:removeFromUIManager()
end
