require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUIButton"
require "ReUI/managers/ReUIWindowManager"

-- A small single-button alert/confirmation dialog, themed by role
-- ("success"/"warning"/"danger"/"primary"). Reference for Phase 6's
-- Alert/Error/Warning/Success window variants.
local AlertWindow = ReUIWindow:derive("ReUIShowcaseAlertWindow")
ReUIShowcaseAlertWindow = AlertWindow

function AlertWindow:new(title, message, role)
    local o = ReUIWindow.new(self, 0, 0, 380, 180, title, { showMinimizeButton = false })
    o.message = message
    o.role = role or "primary"
    return o
end

function AlertWindow:createChildren()
    ReUIWindow.createChildren(self)

    self.okButton = ReUIButton:new(24, 128, 332, 34, "OK", self, AlertWindow.onOk)
    self.okButton:setVariant(self.role == "danger" and "danger" or self.role == "warning" and "warning" or self.role == "success" and "success" or "primary")
    self.okButton:initialise()
    self.okButton:instantiate()
    self:addChild(self.okButton)
end

function AlertWindow:render()
    ReUIWindow.render(self)
    local color = ReUITheme.color(self.role)
    self:drawText(self.message, 24, 70, color.r, color.g, color.b, color.a, UIFont.Small)
end

function AlertWindow:onOk()
    ReUIWindowManager:closeModal()
end

function ReUIShowcaseAlertWindow.open(title, message, role)
    local window = AlertWindow:new(title, message, role)
    window:initialise() -- :initialise() already calls :createChildren() internally
    window:addToUIManager()
    window:centerOnScreen()
    ReUIWindowManager:register(window)
    ReUIWindowManager.modalWindow = window
    return window
end
