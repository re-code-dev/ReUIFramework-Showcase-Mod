require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUINumberBox"
require "ReUI/components/ReUICheckbox"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUILabel"

-- Phase 4: replaces the vanilla alarm-clock-item dialog. Verified against
-- media/lua/client/ISUI/ISAlarmClockDialog.lua and the one real call site,
-- ISInventoryPaneContextMenu.onSetAlarm (ISUI/ISInventoryPaneContextMenu.lua
-- ~line 2625), in a Build 42.20 Steam install. Not verified in-game.
--
-- Contract to match: :new(x, y, width, height, player, alarm) - the caller
-- always passes x=0, y=0 (vanilla centers itself when x/y are 0; ReUIWindow
-- does that via :centerOnScreen() instead, called below), then
-- :initialise() and :addToUIManager(). `alarm` is an AlarmClock item with
-- :getHour()/:getMinute()/:isAlarmSet()/:setHour()/:setMinute()/
-- :setAlarmSet()/:syncAlarmClock().
--
-- Not implemented: joypad/gamepad focus handling (vanilla's
-- onGainJoypadFocus/onJoypadDown/setJoypadFocused wiring). ReUI has no
-- gamepad-focus story yet (see ReUIFocusManager's limitations in
-- docs/API-Reference.md) - mouse/keyboard only, same gap as the rest of
-- the framework today.
ISAlarmClockDialog = ReUIWindow:derive("ISAlarmClockDialog")

function ISAlarmClockDialog:new(x, y, width, height, player, alarm)
    local o = ReUIWindow.new(self, x, y, width or 230, 190, getText("IGUI_SetAlarm"), {
        showMinimizeButton = false
    })
    setmetatable(o, self)
    self.__index = self

    local playerObj = player and getSpecificPlayer(player) or nil
    o.character = playerObj
    o.player = player
    o.playerX = playerObj and playerObj:getX()
    o.playerY = playerObj and playerObj:getY()
    o.alarm = alarm

    -- Vanilla centers on the calling player's screen region when x/y are 0
    -- (split-screen aware). ReUIWindow:centerOnScreen() only knows the
    -- whole screen - a pre-existing framework limitation, not new here.
    if x == 0 and y == 0 then
        o:centerOnScreen()
    end
    return o
end

function ISAlarmClockDialog:createChildren()
    ReUIWindow.createChildren(self)

    self.hourLabel = ReUILabel:new(24, 60, 80, 22, getText("UI_Alarm") .. " -", { colorRole = "textMuted", font = UIFont.Small })
    self.hourLabel:initialise(); self.hourLabel:instantiate(); self:addChild(self.hourLabel)

    self.hourBox = ReUINumberBox:new(24, 84, 80, ReUITheme.metrics.controlHeight, {
        value = self.alarm:getHour(), min = 0, max = 23, step = 1
    })
    self.hourBox:initialise(); self.hourBox:instantiate(); self:addChild(self.hourBox)

    self.minuteBox = ReUINumberBox:new(126, 84, 80, ReUITheme.metrics.controlHeight, {
        value = self.alarm:getMinute(), min = 0, max = 50, step = 10
    })
    self.minuteBox:initialise(); self.minuteBox:instantiate(); self:addChild(self.minuteBox)

    self.setAlarmCheckbox = ReUICheckbox:new(24, 128, 180, 32, getText("UI_Alarm"), {
        value = self.alarm:isAlarmSet()
    })
    self.setAlarmCheckbox:initialise(); self.setAlarmCheckbox:instantiate(); self:addChild(self.setAlarmCheckbox)

    self.okButton = ReUIButton:new((self.width - 100) / 2, 168, 100, ReUITheme.metrics.controlHeight, getText("UI_Ok"), self, ISAlarmClockDialog.onOk)
    self.okButton:setVariant("primary")
    self.okButton:initialise(); self.okButton:instantiate(); self:addChild(self.okButton)

    self:setHeight(self.okButton:getY() + self.okButton:getHeight() + 16)
end

function ISAlarmClockDialog:onOk()
    self.alarm:setAlarmSet(self.setAlarmCheckbox:getValue())
    self.alarm:setHour(self.hourBox:getNumber())
    self.alarm:setMinute(self.minuteBox:getNumber())
    self.alarm:syncAlarmClock()
    self:destroy()
end

function ISAlarmClockDialog:destroy()
    UIManager.setShowPausedMessage(true)
    self:setVisible(false)
    self:removeFromUIManager()
    if UIManager.getSpeedControls() then
        UIManager.getSpeedControls():SetCurrentGameSpeed(1)
    end
end

function ISAlarmClockDialog:update()
    if self.character and (math.abs(self.character:getX() - self.playerX) > 0.1
        or math.abs(self.character:getY() - self.playerY) > 0.1) then
        self:destroy()
    end
end
