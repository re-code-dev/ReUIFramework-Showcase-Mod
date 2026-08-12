require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUINumberBox"
require "ReUI/components/ReUIButton"

-- Phase 4: replaces the vanilla bomb-trap timer dialog. Verified against
-- media/lua/client/ISUI/ISBombTimerDialog.lua and its one real call site,
-- ISInventoryPaneContextMenu.lua line 2577 (onSetBombTimerClick), in a
-- Build 42.20 Steam install. Not verified in-game.
--
-- Contract to match: :new(x, y, width, height, prompt, time, player,
-- target, targetFunc, param1..param4), then :initialise()/:addToUIManager().
-- On OK/Cancel, targetFunc(target, button, param1, param2, param3, param4)
-- is called exactly like vanilla - the caller inspects button.internal to
-- tell OK from Cancel, so that field is preserved.
ISBombTimerDialog = ReUIWindow:derive("ISBombTimerDialog")

function ISBombTimerDialog:new(x, y, width, height, prompt, time, player, target, targetFunc, param1, param2, param3, param4)
    local o = ReUIWindow.new(self, x, y, width or 280, 170, prompt, { showMinimizeButton = false })
    setmetatable(o, self)
    self.__index = self

    o.player = player
    o.playerNum = player:getPlayerNum()
    o.playerX = player:getX()
    o.playerY = player:getY()
    o.prompt = prompt
    o.time = time
    o.target = target
    o.targetFunc = targetFunc
    o.param1, o.param2, o.param3, o.param4 = param1, param2, param3, param4

    if x == 0 and y == 0 then
        o:centerOnScreen()
    end
    return o
end

function ISBombTimerDialog:createChildren()
    ReUIWindow.createChildren(self)

    self.timeBox = ReUINumberBox:new(16, 60, self.width - 32, ReUITheme.metrics.controlHeight, {
        value = self.time, min = 1, max = 9999, step = 1
    })
    self.timeBox:initialise(); self.timeBox:instantiate(); self:addChild(self.timeBox)

    local presets = { { "-10", -10 }, { "-5", -5 }, { "-1", -1 }, { "+1", 1 }, { "+5", 5 }, { "+10", 10 } }
    self.presetButtons = {}
    local presetWidth = (self.width - 32 - 5 * 4) / 6
    for i, preset in ipairs(presets) do
        local button = ReUIButton:new(16 + (i - 1) * (presetWidth + 4), 100, presetWidth, ReUITheme.metrics.controlHeight, preset[1], self, ISBombTimerDialog.onPreset)
        button:setVariant("ghost")
        button.delta = preset[2]
        button:initialise(); button:instantiate(); self:addChild(button)
        table.insert(self.presetButtons, button)
    end

    self.okButton = ReUIButton:new(16, 140, (self.width - 32 - 8) / 2, ReUITheme.metrics.controlHeight, getText("UI_Ok"), self, ISBombTimerDialog.onOk)
    self.okButton:setVariant("primary")
    self.okButton:initialise(); self.okButton:instantiate(); self:addChild(self.okButton)

    self.cancelButton = ReUIButton:new(16 + (self.width - 32 - 8) / 2 + 8, 140, (self.width - 32 - 8) / 2, ReUITheme.metrics.controlHeight, getText("UI_Cancel"), self, ISBombTimerDialog.onCancel)
    self.cancelButton:setVariant("secondary")
    self.cancelButton:initialise(); self.cancelButton:instantiate(); self:addChild(self.cancelButton)

    self:setHeight(self.okButton:getY() + self.okButton:getHeight() + 16)
end

function ISBombTimerDialog:onPreset(button)
    local newTime = math.max(1, self.timeBox:getNumber() + button.delta)
    self.timeBox:setNumber(newTime)
end

function ISBombTimerDialog:destroy()
    UIManager.setShowPausedMessage(true)
    self:setVisible(false)
    self:removeFromUIManager()
    if UIManager.getSpeedControls() then
        UIManager.getSpeedControls():SetCurrentGameSpeed(1)
    end
end

function ISBombTimerDialog:getTime()
    return self.timeBox:getNumber()
end

-- `button` is the real ReUIButton (its `.parent` is this dialog, set by
-- :addChild like the native engine does) - callers such as
-- ISInventoryPaneContextMenu.onSetBombTimerClick read both button.internal
-- and button.parent:getTime(), so a fake stand-in table would break them.
function ISBombTimerDialog:runTarget(button)
    self:destroy()
    if self.targetFunc then
        self.targetFunc(self.target, button, self.param1, self.param2, self.param3, self.param4)
    end
end

function ISBombTimerDialog:onOk(button) button.internal = "OK"; self:runTarget(button) end
function ISBombTimerDialog:onCancel(button) button.internal = "CANCEL"; self:runTarget(button) end

function ISBombTimerDialog:update()
    if self.player and (math.abs(self.player:getX() - self.playerX) > 0.1
        or math.abs(self.player:getY() - self.playerY) > 0.1) then
        self:destroy()
    end
end
