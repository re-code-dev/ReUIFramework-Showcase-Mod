require "ReUI/core/ReUI"
require "ReUI/components/ReUICard"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUIProgressBar"
require "ReUI/components/ReUIDivider"
require "ReUI/layout/ReUIScrollContainer"
require "ReUI/managers/ReUIToastManager"

ReUIShowcaseDashboard = ReUIShowcaseDashboard or {}

local STAT_CARDS = {
    { title = "Survivors", value = "1",   subtitle = "Currently active",     accentRole = "primary" },
    { title = "Uptime",    value = "3h 42m", subtitle = "This session",      accentRole = "success" },
    { title = "Frame Rate", value = "60 FPS", subtitle = "Stable",           accentRole = "success" },
    { title = "Warnings",  value = "0",   subtitle = "No pending issues",    accentRole = "warning" }
}

local PROGRESS_ROWS = {
    { label = "Health",  value = 86, fillRole = "success" },
    { label = "Hunger",  value = 42, fillRole = "warning" },
    { label = "Thirst",  value = 68, fillRole = "primary" },
    { label = "Fatigue", value = 20, fillRole = "danger" }
}

local NOTIFICATIONS = {
    { text = "Base perimeter secured",         colorRole = "success" },
    { text = "Generator fuel below 20%",       colorRole = "warning" },
    { text = "New note added to journal",      colorRole = "primary" },
    { text = "Zombie horde spotted nearby",    colorRole = "danger" }
}

local ACTIVITY_ROWS = {}
for i = 1, 16 do
    ACTIVITY_ROWS[i] = "Log entry #" .. i .. " — routine status update"
end

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

function ReUIShowcaseDashboard.build(parent)
    local page = { children = {} }

    -- Header
    page.heading = mkLabel(parent, 26, 22, 400, 30, "Dashboard", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 500, 22, "Overview of your Re:UI powered application",
        { font = UIFont.Small, colorRole = "textMuted" })
    page.headerDivider = ReUIDivider:new(26, 88, 300, 20, {})
    page.headerDivider:initialise(); page.headerDivider:instantiate(); parent:addChild(page.headerDivider)

    -- Stat cards
    page.statCards = {}
    for i, def in ipairs(STAT_CARDS) do
        local card = ReUICard:new(0, 0, 250, 110, {
            title = def.title, subtitle = def.subtitle, accentRole = def.accentRole
        })
        card:initialise(); card:instantiate(); parent:addChild(card)

        local bounds = card:getContentBounds()
        local value = mkLabel(card, bounds.x, bounds.y, bounds.width, 34, def.value,
            { font = UIFont.Large, colorRole = "text" })

        table.insert(page.statCards, { card = card, value = value })
    end

    -- Progress section card
    page.progressCard = ReUICard:new(0, 0, 400, 240, { title = "Survivor Status", subtitle = "Live vitals", accentRole = "primary" })
    page.progressCard:initialise(); page.progressCard:instantiate(); parent:addChild(page.progressCard)
    page.progressBars = {}
    for _, row in ipairs(PROGRESS_ROWS) do
        local rowLabel = mkLabel(page.progressCard, 0, 0, 140, 22, row.label, { colorRole = "textMuted", font = UIFont.Small })
        local bar = ReUIProgressBar:new(0, 0, 200, 22, { value = row.value, fillRole = row.fillRole })
        bar:initialise(); bar:instantiate(); page.progressCard:addChild(bar)
        table.insert(page.progressBars, { label = rowLabel, bar = bar })
    end

    -- Notifications card
    page.notifyCard = ReUICard:new(0, 0, 320, 240, { title = "Recent Events", subtitle = "Latest activity", accentRole = "warning" })
    page.notifyCard:initialise(); page.notifyCard:instantiate(); parent:addChild(page.notifyCard)
    page.notifyRows = {}
    for _, item in ipairs(NOTIFICATIONS) do
        local row = mkLabel(page.notifyCard, 0, 0, 280, 24, "•  " .. item.text, { colorRole = item.colorRole, font = UIFont.Small })
        table.insert(page.notifyRows, row)
    end

    -- Actions card
    page.actionsCard = ReUICard:new(0, 0, 300, 240, { title = "Quick Actions", subtitle = "Common tasks", accentRole = "success" })
    page.actionsCard:initialise(); page.actionsCard:instantiate(); parent:addChild(page.actionsCard)
    page.actionButtons = {}
    local actionDefs = {
        { "Open Inventory", "primary", function() ReUIToastManager.info("Inventory opened.", 2000) end },
        { "Craft Item", "secondary", function() ReUIToastManager.success("Crafting a new item...", 2000) end },
        { "Save Journal", "ghost", function() ReUIToastManager.success("Journal saved.", 2000) end }
    }
    for _, def in ipairs(actionDefs) do
        local button = ReUIButton:new(0, 0, 200, 32, def[1], nil, def[3])
        button:setVariant(def[2])
        button:initialise(); button:instantiate(); page.actionsCard:addChild(button)
        table.insert(page.actionButtons, button)
    end

    -- Scrollable activity log
    page.activityLabel = mkLabel(parent, 26, 0, 300, 24, "Activity Log", { font = UIFont.Medium, colorRole = "text" })
    page.activityScroll = ReUIScrollContainer:new(0, 0, 300, 200, { backgroundRole = "surface", borderRole = "border" })
    page.activityScroll:initialise(); page.activityScroll:instantiate(); parent:addChild(page.activityScroll)
    local scrollContent = page.activityScroll:getContent()
    local rowHeight = 26
    for i, text in ipairs(ACTIVITY_ROWS) do
        local row = ReUILabel:new(8, (i - 1) * rowHeight, 400, rowHeight, text,
            { colorRole = (i % 2 == 0) and "textMuted" or "text", font = UIFont.Small })
        row:initialise(); row:instantiate()
        scrollContent:addChild(row)
    end
    page.activityScroll:setContentHeight(#ACTIVITY_ROWS * rowHeight)

    local allElements = {
        page.heading, page.subheading, page.headerDivider,
        page.progressCard, page.notifyCard, page.actionsCard,
        page.activityLabel, page.activityScroll
    }
    for _, entry in ipairs(page.statCards) do
        table.insert(allElements, entry.card)
        table.insert(allElements, entry.value)
    end
    for _, entry in ipairs(page.progressBars) do
        table.insert(allElements, entry.label)
        table.insert(allElements, entry.bar)
    end
    for _, row in ipairs(page.notifyRows) do table.insert(allElements, row) end
    for _, button in ipairs(page.actionButtons) do table.insert(allElements, button) end

    for _, element in ipairs(allElements) do
        if element.setReUIVisible then element:setReUIVisible(false) else element:setVisible(false) end
    end

    function page.setVisible(visible)
        for _, element in ipairs(allElements) do
            if element.setReUIVisible then element:setReUIVisible(visible) else element:setVisible(visible) end
        end
    end

    function page.layout(width, height)
        local inset, gap = 26, 16
        local cardWidth = math.max(180, (width - inset * 2 - gap * 3) / 4)

        for i, entry in ipairs(page.statCards) do
            local x = inset + (i - 1) * (cardWidth + gap)
            entry.card:setX(x); entry.card:setY(120)
            entry.card:setWidth(cardWidth); entry.card:setHeight(110)
            local bounds = entry.card:getContentBounds()
            entry.value:setX(bounds.x); entry.value:setY(bounds.y)
            entry.value:setWidth(bounds.width)
        end

        local rowY = 250
        local lowerWidth = math.max(600, width - inset * 2)
        local colWidth = math.floor((lowerWidth - gap * 2) / 3)

        -- 4 label+bar rows at 52px each need header(58) + padding(16+16) + 4*52 = 298px;
        -- taller than notify/actions cards on purpose so its content doesn't overflow the card.
        local progressCardHeight = 300
        page.progressCard:setX(inset); page.progressCard:setY(rowY)
        page.progressCard:setWidth(colWidth); page.progressCard:setHeight(progressCardHeight)
        local pb = page.progressCard:getContentBounds()
        local py = pb.y
        for _, entry in ipairs(page.progressBars) do
            entry.label:setX(pb.x); entry.label:setY(py); entry.label:setWidth(pb.width)
            entry.bar:setX(pb.x); entry.bar:setY(py + 22); entry.bar:setWidth(pb.width)
            py = py + 52
        end

        page.notifyCard:setX(inset + colWidth + gap); page.notifyCard:setY(rowY)
        page.notifyCard:setWidth(colWidth); page.notifyCard:setHeight(240)
        local nb = page.notifyCard:getContentBounds()
        local ny = nb.y
        for _, row in ipairs(page.notifyRows) do
            row:setX(nb.x); row:setY(ny); row:setWidth(nb.width)
            ny = ny + 28
        end

        page.actionsCard:setX(inset + (colWidth + gap) * 2); page.actionsCard:setY(rowY)
        page.actionsCard:setWidth(colWidth); page.actionsCard:setHeight(240)
        local ab = page.actionsCard:getContentBounds()
        local ay = ab.y
        for _, button in ipairs(page.actionButtons) do
            button:setX(ab.x); button:setY(ay); button:setWidth(ab.width)
            ay = ay + 42
        end

        local activityY = rowY + progressCardHeight + 20
        page.activityLabel:setX(inset); page.activityLabel:setY(activityY)
        page.activityScroll:setX(inset); page.activityScroll:setY(activityY + 30)
        page.activityScroll:setWidth(lowerWidth)
        page.activityScroll:setHeight(math.max(120, height - activityY - 30 - 20))
    end

    return page
end
