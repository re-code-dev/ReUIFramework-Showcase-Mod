require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUINumberBox"
require "ReUI/components/ReUIButton"

-- Phase 4: replaces the vanilla 3-digit padlock/thumpable code entry.
-- Verified against media/lua/client/ISUI/ISDigitalCode.lua and its two
-- real call sites in ISUI/ISWorldObjectContextMenu.lua (~lines 1551, 1576:
-- onCheckDigitalCode / onSetDigitalCode), in a Build 42.20 Steam install.
--
-- Contract to match: :new(x,y,w,h,target,onclick,player,padlock,thumpable,
-- new), then :initialise()/:addToUIManager(). On OK, onclick(target,
-- button, character, padlock, thumpable) is called - the real callers use
-- button.parent:getCode(), same "pass the real button, not a stand-in"
-- requirement as ISBombTimerDialog.
ISDigitalCode = ReUIWindow:derive("ISDigitalCode")

function ISDigitalCode:new(x, y, width, height, target, onclick, player, padlock, thumpable, new)
    local playerObj = player and getSpecificPlayer(player) or nil
    local title = new and getText("IGUI_SetCode") or getText("IGUI_EnterCode")
    local o = ReUIWindow.new(self, x, y, width or 230, 150, title, { showMinimizeButton = false })
    setmetatable(o, self)
    self.__index = self

    o.character = playerObj
    o.target = target
    o.onclick = onclick
    o.player = player
    o.playerX = playerObj and playerObj:getX()
    o.playerY = playerObj and playerObj:getY()
    o.padlock = padlock
    o.thumpable = thumpable
    o.new = new

    if x == 0 and y == 0 then
        o:centerOnScreen()
    end
    return o
end

function ISDigitalCode:createChildren()
    ReUIWindow.createChildren(self)

    local digitWidth = 56
    local gap = 8
    local totalWidth = digitWidth * 3 + gap * 2
    local startX = (self.width - totalWidth) / 2

    self.digitBoxes = {}
    for i = 1, 3 do
        local box = ReUINumberBox:new(startX + (i - 1) * (digitWidth + gap), 56, digitWidth,
            ReUITheme.metrics.controlHeight, { value = 0, min = 0, max = 9, step = 1 })
        box:initialise(); box:instantiate(); self:addChild(box)
        table.insert(self.digitBoxes, box)
    end

    local buttonWidth = (self.width - 32 - 8) / 2
    self.okButton = ReUIButton:new(16, 100, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Ok"), self, ISDigitalCode.onOk)
    self.okButton:setVariant("primary")
    self.okButton.internal = "OK" -- callers (e.g. onSetDigitalCode) check button.internal == "OK"
    self.okButton:initialise(); self.okButton:instantiate(); self:addChild(self.okButton)

    self.cancelButton = ReUIButton:new(16 + buttonWidth + 8, 100, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Cancel"), self, ISDigitalCode.onCancel)
    self.cancelButton:setVariant("secondary")
    self.cancelButton:initialise(); self.cancelButton:instantiate(); self:addChild(self.cancelButton)

    self:setHeight(self.okButton:getY() + self.okButton:getHeight() + 16)
end

function ISDigitalCode:getCode()
    return self.digitBoxes[1]:getNumber() * 100 + self.digitBoxes[2]:getNumber() * 10 + self.digitBoxes[3]:getNumber()
end

function ISDigitalCode:destroy()
    UIManager.setShowPausedMessage(true)
    self:setVisible(false)
    self:removeFromUIManager()
    if UIManager.getSpeedControls() then
        UIManager.getSpeedControls():SetCurrentGameSpeed(1)
    end
end

function ISDigitalCode:onOk(button)
    self:destroy()
    if self.onclick then
        self.onclick(self.target, button, self.character, self.padlock, self.thumpable)
    end
end

function ISDigitalCode:onCancel()
    self:destroy()
end

function ISDigitalCode:update()
    if self.character and (self.character:getX() ~= self.playerX or self.character:getY() ~= self.playerY) then
        self:destroy()
    end
end
