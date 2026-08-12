require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUILabel"

-- Phase 4: replaces the vanilla "keep these display settings?" dialog with
-- an auto-revert countdown. Verified against
-- media/lua/client/ISUI/ISConfirmMonitorSettingsDialog.lua (which itself
-- wraps ISModalDialog's Yes/No convention) and its one real call site,
-- OptionScreens/MainOptions.lua ~line 3369 (showConfirmMonitorSettingsDialog
-- / onConfirmMonitorSettingsClick), in a Build 42.20 Steam install.
--
-- Contract to match: :new(x, y, width, height, callback, param1, param2),
-- then :initialise()/:setCapture(true)/:setAlwaysOnTop(true)/
-- :addToUIManager(). On Yes/No (or the 20s countdown expiring, which
-- vanilla treats as an implicit "No"), callback(target, button, param1,
-- param2) is called, where target is param1 from the constructor call
-- (see ISConfirmMonitorSettingsDialog.lua's own param remap) - the real
-- caller reads button.internal == "YES"/"NO" and ignores param2, exactly
-- mirrored below. Not verified in-game.
ISConfirmMonitorSettingsDialog = ReUIWindow:derive("ISConfirmMonitorSettingsDialog")

local REVERT_SECONDS = 20

function ISConfirmMonitorSettingsDialog:new(x, y, width, height, callback, param1, param2)
    local o = ReUIWindow.new(self, x, y, width or 350, height or 140,
        getText("UI_ConfirmMonitorSettings_Prompt"), { showMinimizeButton = false, showCloseButton = false })
    setmetatable(o, self)
    self.__index = self

    o.callback = callback
    o.target = param1
    o.param2 = param2
    o.startTime = getTimestamp()
    return o
end

function ISConfirmMonitorSettingsDialog:createChildren()
    ReUIWindow.createChildren(self)

    self.countdownLabel = ReUILabel:new(16, 60, self.width - 32, 24, "", {
        colorRole = "textMuted", font = UIFont.Small, horizontalAlign = "center"
    })
    self.countdownLabel:initialise(); self.countdownLabel:instantiate(); self:addChild(self.countdownLabel)

    local buttonWidth = (self.width - 32 - 8) / 2
    self.yesButton = ReUIButton:new(16, self.height - 50, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Yes"), self, ISConfirmMonitorSettingsDialog.onYes)
    self.yesButton:setVariant("primary")
    self.yesButton.internal = "YES"
    self.yesButton:initialise(); self.yesButton:instantiate(); self:addChild(self.yesButton)

    self.noButton = ReUIButton:new(16 + buttonWidth + 8, self.height - 50, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_No"), self, ISConfirmMonitorSettingsDialog.onNo)
    self.noButton:setVariant("secondary")
    self.noButton.internal = "NO"
    self.noButton:initialise(); self.noButton:instantiate(); self:addChild(self.noButton)
end

function ISConfirmMonitorSettingsDialog:destroy()
    local inGame = MainScreen.instance and MainScreen.instance.inGame and not MainScreen.instance:getIsVisible()
    UIManager.setShowPausedMessage(inGame)
    self:setVisible(false)
    self:removeFromUIManager()
    if UIManager.getSpeedControls() and inGame then
        UIManager.getSpeedControls():SetCurrentGameSpeed(1)
    end
end

function ISConfirmMonitorSettingsDialog:runCallback(button)
    self:destroy()
    if self.callback then
        self.callback(self.target, button, nil, self.param2)
    end
end

function ISConfirmMonitorSettingsDialog:onYes(button) self:runCallback(button) end
function ISConfirmMonitorSettingsDialog:onNo(button) self:runCallback(button) end

function ISConfirmMonitorSettingsDialog:prerender()
    ReUIWindow.prerender(self)
    local timeRemaining = math.max(0, REVERT_SECONDS - (getTimestamp() - self.startTime))
    self.countdownLabel:setText(getText("UI_ConfirmMonitorSettings_RevertIn", math.ceil(timeRemaining)))
end

function ISConfirmMonitorSettingsDialog:update()
    local timeRemaining = REVERT_SECONDS - (getTimestamp() - self.startTime)
    if timeRemaining <= 0 then
        self:runCallback(self.noButton)
    end
end
