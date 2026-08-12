require "ReUI/core/ReUI"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUICheckbox"
require "ReUI/components/ReUISwitch"
require "ReUI/components/ReUISlider"
require "ReUI/components/ReUIProgressBar"
require "ReUI/components/ReUIDropdown"
require "ReUI/components/ReUITextBox"
require "ReUI/components/ReUINumberBox"
require "ReUI/components/ReUIDivider"
require "ReUI/components/ReUITabs"
require "ReUI/components/ReUIListView"
require "ReUI/components/ReUITreeView"
require "ReUI/components/ReUIContextMenu"
require "ReUI/components/ReUIBreadcrumbs"
require "ReUI/components/ReUIPagination"
require "ReUI/components/ReUIAvatar"
require "ReUI/components/ReUISkeletonLoader"
require "ReUI/components/ReUILoadingSpinner"
require "ReUI/components/ReUIMultiSelect"
require "ReUI/components/ReUIDatePicker"
require "ReUI/components/ReUITimePicker"
require "ReUI/components/ReUICommandPalette"
require "ReUI/components/ReUITable"
require "ReUI/layout/ReUISplitPanel"
require "ReUI/components/ReUISearchBox"
require "ReUI/components/ReUIProgressRing"
require "ReUI/components/ReUITimeline"
require "ReUI/components/ReUIBarChart"
require "ReUI/components/ReUIAssetBrowser"
require "ReUI/managers/ReUIToastManager"

ReUIShowcaseComponents = ReUIShowcaseComponents or {}

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

-- Buttons tab: every variant plus a disabled example, so hover/press/disabled
-- states are all reachable from one screen.
local function buildButtonsTab(page)
    mkLabel(page, 16, 12, 400, 24, "Variants", { font = UIFont.Medium, colorRole = "text" })
    local variants = { "primary", "secondary", "success", "warning", "danger", "ghost" }
    local buttons = {}
    for i, variant in ipairs(variants) do
        local button = ReUIButton:new(16 + ((i - 1) % 3) * 170, 48 + math.floor((i - 1) / 3) * 44,
            150, 34, variant, nil, function() ReUIToastManager.info(variant .. " button clicked", 1500) end)
        button:setVariant(variant)
        button:initialise(); button:instantiate(); page:addChild(button)
        table.insert(buttons, button)
    end

    mkLabel(page, 16, 148, 200, 24, "Disabled state", { font = UIFont.Medium, colorRole = "text" })
    local disabled = ReUIButton:new(16, 180, 150, 34, "Disabled", nil, nil)
    disabled:setVariant("primary")
    disabled.enable = false
    disabled:initialise(); disabled:instantiate(); page:addChild(disabled)
end

-- Inputs tab: text box, number box, dropdown, slider, checkbox, switch — the
-- controls a settings/form screen would actually be built from.
local function buildInputsTab(page)
    mkLabel(page, 16, 12, 300, 22, "Text", { colorRole = "textMuted", font = UIFont.Small })
    local textBox = ReUITextBox:new(16, 34, 260, ReUITheme.metrics.controlHeight,
        { placeholder = "Enter a value..." })
    textBox:initialise(); textBox:instantiate(); page:addChild(textBox)

    mkLabel(page, 16, 76, 300, 22, "Number", { colorRole = "textMuted", font = UIFont.Small })
    local numberBox = ReUINumberBox:new(16, 98, 150, ReUITheme.metrics.controlHeight,
        { value = 5, min = 0, max = 20, step = 1 })
    numberBox:initialise(); numberBox:instantiate(); page:addChild(numberBox)

    mkLabel(page, 16, 140, 300, 22, "Dropdown", { colorRole = "textMuted", font = UIFont.Small })
    local dropdown = ReUIDropdown:new(16, 162, 200, ReUITheme.metrics.controlHeight,
        { options = { "Low", "Medium", "High" }, placeholder = "Choose one" })
    dropdown:on("change", function(control, value) ReUIToastManager.info("Dropdown set to " .. tostring(value), 1500) end)
    dropdown:initialise(); dropdown:instantiate(); page:addChild(dropdown)

    mkLabel(page, 300, 12, 300, 22, "Slider", { colorRole = "textMuted", font = UIFont.Small })
    local slider = ReUISlider:new(300, 34, 240, 26, 0, 100, 60, nil,
        function(control, value) ReUIToastManager.info("Slider set to " .. tostring(value), 1500) end)
    slider:initialise(); slider:instantiate(); page:addChild(slider)

    local checkbox = ReUICheckbox:new(300, 76, 260, 32, "Enable feature", { value = true })
    checkbox:on("change", function(control, value) ReUIToastManager.info("Feature " .. (value and "enabled" or "disabled"), 1500) end)
    checkbox:initialise(); checkbox:instantiate(); page:addChild(checkbox)

    local switch = ReUISwitch:new(300, 116, 260, 32, "Toggle option", { value = false })
    switch:on("change", function(control, value) ReUIToastManager.info("Toggle option " .. (value and "on" or "off"), 1500) end)
    switch:initialise(); switch:instantiate(); page:addChild(switch)
end

-- Display tab: progress bar plus a divider — read-only/status controls.
local function buildDisplayTab(page)
    mkLabel(page, 16, 12, 300, 22, "Progress", { colorRole = "textMuted", font = UIFont.Small })
    local progress = ReUIProgressBar:new(16, 34, 300, 24, { value = 64, fillRole = "primary" })
    progress:initialise(); progress:instantiate(); page:addChild(progress)

    local divider = ReUIDivider:new(16, 78, 300, 20, { label = "SECTION" })
    divider:initialise(); divider:instantiate(); page:addChild(divider)

    mkLabel(page, 16, 112, 300, 22, "Typography", { colorRole = "textMuted", font = UIFont.Small })
    mkLabel(page, 16, 138, 300, 30, "Large heading", { font = UIFont.Large, colorRole = "text" })
    mkLabel(page, 16, 170, 300, 24, "Muted supporting text", { font = UIFont.Small, colorRole = "textMuted" })
end

-- Structures tab: a ListView and a TreeView side by side.
local function buildStructuresTab(page)
    mkLabel(page, 16, 12, 200, 22, "List", { colorRole = "textMuted", font = UIFont.Small })
    local list = ReUIListView:new(16, 34, 220, 200, {})
    list:initialise(); list:instantiate(); page:addChild(list)
    for i = 1, 8 do list:addItem("Item " .. i, i) end

    mkLabel(page, 256, 12, 200, 22, "Tree", { colorRole = "textMuted", font = UIFont.Small })
    local tree = ReUITreeView:new(256, 34, 220, 200, {})
    tree:initialise(); tree:instantiate(); page:addChild(tree)
    local root = tree:addNode(nil, "Root")
    local a = tree:addNode(root, "Branch A")
    tree:addNode(a, "Leaf A1")
    tree:addNode(a, "Leaf A2")
    tree:addNode(root, "Branch B")
end

-- Navigation tab: breadcrumbs and a pagination control.
local function buildNavigationTab(page)
    mkLabel(page, 16, 12, 300, 22, "Breadcrumbs", { colorRole = "textMuted", font = UIFont.Small })
    local fullPath = { "Home", "Inventory", "Weapons" }
    local crumbs = ReUIBreadcrumbs:new(16, 36, 400, 24, { crumbs = fullPath })
    crumbs:on("select", function(control, crumb, index)
        local truncated = {}
        for i = 1, index do truncated[i] = fullPath[i] end
        crumbs:setCrumbs(truncated)
    end)
    crumbs:initialise(); crumbs:instantiate(); page:addChild(crumbs)

    mkLabel(page, 16, 76, 300, 22, "Pagination", { colorRole = "textMuted", font = UIFont.Small })
    local pagination = ReUIPagination:new(16, 100, 400, 28, { pageCount = 9, currentPage = 4 })
    pagination:initialise(); pagination:instantiate(); page:addChild(pagination)

    mkLabel(page, 16, 148, 300, 22, "Context Menu", { colorRole = "textMuted", font = UIFont.Small })
    local menuButton = ReUIButton:new(16, 172, 200, 32, "Right-click me", nil, nil)
    menuButton.onRightMouseDown = function(self, x, y)
        ReUIContextMenu.open(self:getAbsoluteX() + x, self:getAbsoluteY() + y, {
            { label = "Inspect", onSelect = function() end },
            { label = "Rename", onSelect = function() end },
            { divider = true },
            { label = "Delete", onSelect = function() end },
            { label = "Locked action", enabled = false }
        })
    end
    menuButton:initialise(); menuButton:instantiate(); page:addChild(menuButton)
end

-- Feedback tab: avatars, skeleton loaders, loading spinner.
local function buildFeedbackTab(page)
    mkLabel(page, 16, 12, 300, 22, "Avatars", { colorRole = "textMuted", font = UIFont.Small })
    local avatarDefs = {
        { initials = "AM", status = "online" },
        { initials = "JD", status = "away", colorRole = "success" },
        { initials = "??", status = "offline", colorRole = "textMuted" }
    }
    for i, def in ipairs(avatarDefs) do
        local avatar = ReUIAvatar:new(16 + (i - 1) * 56, 36, 44, def)
        avatar:initialise(); avatar:instantiate(); page:addChild(avatar)
    end

    mkLabel(page, 16, 96, 300, 22, "Skeleton loader", { colorRole = "textMuted", font = UIFont.Small })
    local skeletonBlock = ReUISkeletonLoader:new(16, 120, 44, 44, { variant = "block" })
    skeletonBlock:initialise(); skeletonBlock:instantiate(); page:addChild(skeletonBlock)
    local skeletonLine1 = ReUISkeletonLoader:new(70, 124, 220, 14, {})
    skeletonLine1:initialise(); skeletonLine1:instantiate(); page:addChild(skeletonLine1)
    local skeletonLine2 = ReUISkeletonLoader:new(70, 146, 160, 14, {})
    skeletonLine2:initialise(); skeletonLine2:instantiate(); page:addChild(skeletonLine2)

    mkLabel(page, 16, 190, 300, 22, "Loading spinner", { colorRole = "textMuted", font = UIFont.Small })
    local spinner = ReUILoadingSpinner:new(16, 214, 32, {})
    spinner:initialise(); spinner:instantiate(); page:addChild(spinner)
end

-- Pickers tab: multi-select, date picker, time picker.
local function buildPickersTab(page)
    mkLabel(page, 16, 12, 300, 22, "Multi-select", { colorRole = "textMuted", font = UIFont.Small })
    local multiSelect = ReUIMultiSelect:new(16, 36, 220, ReUITheme.metrics.controlHeight, {
        options = { "Crowbar", "Axe", "Kitchen Knife", "Baseball Bat", "Pistol" },
        placeholder = "Choose weapons"
    })
    multiSelect:initialise(); multiSelect:instantiate(); page:addChild(multiSelect)

    mkLabel(page, 16, 88, 300, 22, "Date picker", { colorRole = "textMuted", font = UIFont.Small })
    local datePicker = ReUIDatePicker:new(16, 112, 160, ReUITheme.metrics.controlHeight, { year = 1993, month = 7, day = 9 })
    datePicker:initialise(); datePicker:instantiate(); page:addChild(datePicker)

    mkLabel(page, 16, 164, 300, 22, "Time picker", { colorRole = "textMuted", font = UIFont.Small })
    local timePicker = ReUITimePicker:new(16, 188, 190, ReUITheme.metrics.controlHeight, { hour = 8, minute = 30 })
    timePicker:initialise(); timePicker:instantiate(); page:addChild(timePicker)

    mkLabel(page, 260, 12, 300, 22, "Command palette", { colorRole = "textMuted", font = UIFont.Small })
    local paletteButton = ReUIButton:new(260, 36, 200, 32, "Open command palette", nil, function()
        ReUICommandPalette.open({
            { label = "Open Inventory", hint = "I", onRun = function() end },
            { label = "Open Crafting", hint = "C", onRun = function() end },
            { label = "Toggle Map", hint = "M", onRun = function() end },
            { label = "Save Journal", onRun = function() end },
            { label = "Open Settings", onRun = function() end }
        })
    end)
    paletteButton:setVariant("secondary")
    paletteButton:initialise(); paletteButton:instantiate(); page:addChild(paletteButton)
end

-- Table & Split tab: sortable table, split panel.
local function buildTableTab(page)
    mkLabel(page, 16, 12, 300, 22, "Table (click a header to sort)", { colorRole = "textMuted", font = UIFont.Small })
    local table1 = ReUITable:new(16, 36, 340, 160, {
        columns = { { key = "name", label = "Name", width = 160 }, { key = "qty", label = "Qty", width = 90 }, { key = "weight", label = "Weight", width = 90 } },
        rows = {
            { name = "Canned Beans", qty = 4, weight = 1.6 },
            { name = "Water Bottle", qty = 2, weight = 1.0 },
            { name = "Bandage", qty = 6, weight = 0.3 },
            { name = "Nails", qty = 20, weight = 0.5 }
        }
    })
    table1:initialise(); table1:instantiate(); page:addChild(table1)

    mkLabel(page, 16, 208, 300, 22, "Split panel (drag the divider)", { colorRole = "textMuted", font = UIFont.Small })
    local split = ReUISplitPanel:new(16, 232, 340, 120, { orientation = "horizontal" })
    split:initialise(); split:instantiate(); page:addChild(split)
    local leftLabel = mkLabel(split:getFirstPane(), 8, 8, 140, 22, "Pane A", { colorRole = "textMuted", font = UIFont.Small })
    local rightLabel = mkLabel(split:getSecondPane(), 8, 8, 140, 22, "Pane B", { colorRole = "textMuted", font = UIFont.Small })
end

-- More tab: search box, progress ring, timeline.
local function buildMoreTab(page)
    mkLabel(page, 16, 12, 300, 22, "Search box", { colorRole = "textMuted", font = UIFont.Small })
    local search = ReUISearchBox:new(16, 36, 240, ReUITheme.metrics.controlHeight, {})
    search:initialise(); search:instantiate(); page:addChild(search)

    mkLabel(page, 16, 88, 300, 22, "Progress ring", { colorRole = "textMuted", font = UIFont.Small })
    local ring1 = ReUIProgressRing:new(16, 112, 64, { value = 72, fillRole = "success" })
    ring1:initialise(); ring1:instantiate(); page:addChild(ring1)
    local ring2 = ReUIProgressRing:new(90, 112, 64, { value = 35, fillRole = "warning" })
    ring2:initialise(); ring2:instantiate(); page:addChild(ring2)

    mkLabel(page, 260, 12, 300, 22, "Timeline", { colorRole = "textMuted", font = UIFont.Small })
    local timeline = ReUITimeline:new(260, 36, 280, 200, {})
    timeline:initialise(); timeline:instantiate(); page:addChild(timeline)
    timeline:addEntry({ title = "Woke up", timestamp = "Day 3, 07:12", colorRole = "primary" })
    timeline:addEntry({ title = "Cleared nearby house", timestamp = "Day 3, 09:40",
        description = "Found canned food and a crowbar.", colorRole = "success" })
    timeline:addEntry({ title = "Zombie encounter", timestamp = "Day 3, 14:05",
        description = "Took minor damage, retreated safely.", colorRole = "danger" })
    timeline:addEntry({ title = "Returned to base", timestamp = "Day 3, 18:30", colorRole = "primary" })
end

-- Data Viz tab: bar chart, asset browser.
local function buildDataVizTab(page)
    mkLabel(page, 16, 12, 300, 22, "Bar chart", { colorRole = "textMuted", font = UIFont.Small })
    local chart = ReUIBarChart:new(16, 36, 260, 160, {
        data = {
            { label = "Mon", value = 12, colorRole = "primary" },
            { label = "Tue", value = 18, colorRole = "primary" },
            { label = "Wed", value = 9, colorRole = "warning" },
            { label = "Thu", value = 22, colorRole = "primary" },
            { label = "Fri", value = 15, colorRole = "primary" }
        }
    })
    chart:initialise(); chart:instantiate(); page:addChild(chart)

    mkLabel(page, 300, 12, 260, 22, "Asset browser", { colorRole = "textMuted", font = UIFont.Small })
    local assetBrowser = ReUIAssetBrowser:new(300, 36, 260, 200, {})
    assetBrowser:initialise(); assetBrowser:instantiate(); page:addChild(assetBrowser)
    assetBrowser:setAssets({
        { name = "Search", texturePath = "media/ui/Search_Icon_On.png" },
        { name = "Search Off", texturePath = "media/ui/Search_Icon_Off.png" }
    })
end

function ReUIShowcaseComponents.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Components", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 500, 22, "Every control, one tab per category",
        { font = UIFont.Small, colorRole = "textMuted" })

    page.tabs = ReUITabs:new(26, 96, 600, 400, {})
    page.tabs:initialise(); page.tabs:instantiate(); parent:addChild(page.tabs)

    buildButtonsTab(page.tabs:addTab("Buttons"))
    buildInputsTab(page.tabs:addTab("Inputs"))
    buildDisplayTab(page.tabs:addTab("Display"))
    buildStructuresTab(page.tabs:addTab("Structures"))
    buildNavigationTab(page.tabs:addTab("Navigation"))
    buildFeedbackTab(page.tabs:addTab("Feedback"))
    buildPickersTab(page.tabs:addTab("Pickers"))
    buildTableTab(page.tabs:addTab("Table"))
    buildMoreTab(page.tabs:addTab("More"))
    buildDataVizTab(page.tabs:addTab("Data Viz"))

    local topLevel = { page.heading, page.subheading, page.tabs }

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
        page.tabs:setX(26); page.tabs:setY(96)
        page.tabs:setSize(math.max(500, width - 52), math.max(200, height - 96 - 26))
    end

    return page
end
