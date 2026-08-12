require "ReUI/core/ReUI"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/demo/ReUIWindowManagerDemo"
require "ReUIShowcase/windows/ReUIShowcaseAlertWindow"

ReUIShowcaseWindows = ReUIShowcaseWindows or {}

local ACTIONS = {
    { label = "Open managed window", variant = "primary", fn = function() ReUI.WindowDemo.openTool() end },
    { label = "Open modal dialog", variant = "secondary", fn = function() ReUI.WindowDemo.openModal() end },
    { label = "Success alert", variant = "success", fn = function() ReUIShowcaseAlertWindow.open("Success", "Your changes were saved.", "success") end },
    { label = "Warning alert", variant = "warning", fn = function() ReUIShowcaseAlertWindow.open("Warning", "Generator fuel is running low.", "warning") end },
    { label = "Error alert", variant = "danger", fn = function() ReUIShowcaseAlertWindow.open("Error", "Failed to load the selected save.", "danger") end }
}

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

function ReUIShowcaseWindows.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Windows", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 500, 22, "Managed windows, modal dialogs and alerts",
        { font = UIFont.Small, colorRole = "textMuted" })

    page.buttons = {}
    for i, action in ipairs(ACTIONS) do
        local button = ReUIButton:new(0, 0, 260, 38, action.label, nil, action.fn)
        button:setVariant(action.variant)
        button:initialise(); button:instantiate(); parent:addChild(button)
        table.insert(page.buttons, button)
    end

    local topLevel = { page.heading, page.subheading }
    for _, b in ipairs(page.buttons) do table.insert(topLevel, b) end

    for _, element in ipairs(topLevel) do
        if element.setReUIVisible then element:setReUIVisible(false) else element:setVisible(false) end
    end

    function page.setVisible(visible)
        for _, element in ipairs(topLevel) do
            if element.setReUIVisible then element:setReUIVisible(visible) else element:setVisible(visible) end
        end
    end

    function page.layout(width, height)
        page.heading:setX(26); page.heading:setY(22)
        page.subheading:setX(26); page.subheading:setY(56)
        local y = 100
        for _, button in ipairs(page.buttons) do
            button:setX(26); button:setY(y)
            y = y + 50
        end
    end

    return page
end
