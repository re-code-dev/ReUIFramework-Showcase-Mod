require "ReUI/core/ReUI"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/managers/ReUIToastManager"

ReUIShowcaseNotifications = ReUIShowcaseNotifications or {}

local ACTIONS = {
    { label = "Success toast", variant = "success", fn = function() ReUIToastManager.success("Your changes were saved.") end },
    { label = "Warning toast", variant = "warning", fn = function() ReUIToastManager.warning("Generator fuel below 20%.") end },
    { label = "Error toast", variant = "danger", fn = function() ReUIToastManager.danger("Failed to load the selected save.") end },
    { label = "Info toast", variant = "ghost", fn = function() ReUIToastManager.info("A new note was added to your journal.") end },
    { label = "Loading toast", variant = "secondary", fn = function()
        ReUIToastManager.loading("Scanning nearby buildings...")
    end },
    { label = "Stack 3 toasts", variant = "primary", fn = function()
        ReUIToastManager.info("First event")
        ReUIToastManager.warning("Second event")
        ReUIToastManager.success("Third event")
    end }
}

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

function ReUIShowcaseNotifications.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Notifications", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 560, 22,
        "Stacking toasts in the top-right corner, auto-close or manual",
        { font = UIFont.Small, colorRole = "textMuted" })

    page.buttons = {}
    for i, action in ipairs(ACTIONS) do
        local button = ReUIButton:new(0, 0, 220, 38, action.label, nil, action.fn)
        button:setVariant(action.variant)
        button:initialise(); button:instantiate(); parent:addChild(button)
        table.insert(page.buttons, button)
    end

    page.hint = mkLabel(parent, 26, 0, 500, 22,
        "Click a toast's × to dismiss it manually before its timer runs out.",
        { font = UIFont.Small, colorRole = "textMuted" })

    local topLevel = { page.heading, page.subheading, page.hint }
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
        local cols, colWidth, gap = 2, 230, 14
        for i, button in ipairs(page.buttons) do
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            button:setX(26 + col * (colWidth + gap))
            button:setY(100 + row * 50)
            button:setWidth(220)
        end
        local rows = math.ceil(#page.buttons / cols)
        page.hint:setX(26); page.hint:setY(100 + rows * 50 + 10)
    end

    return page
end
