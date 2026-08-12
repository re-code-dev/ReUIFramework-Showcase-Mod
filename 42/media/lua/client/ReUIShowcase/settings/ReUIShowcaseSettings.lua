require "ReUI/core/ReUI"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIPropertyGrid"
require "ReUI/layout/ReUIVBox"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUIPanel"
require "ReUI/managers/ReUIToastManager"

ReUIShowcaseSettings = ReUIShowcaseSettings or {}

-- Category -> ordered property definitions. Mirrors a real game settings
-- menu (AGENT.md Phase 4): General/Graphics/Audio/Accessibility/Controls/
-- Developer/UI, each just a list of rows for ReUIPropertyGrid.
local CATEGORIES = {
    { name = "General", rows = {
        { key = "language", label = "Language", kind = "dropdown", value = "English", opts = { options = { "English", "German", "French", "Spanish" } } },
        { key = "autosave", label = "Auto-save interval (min)", kind = "number", value = 15, opts = { min = 1, max = 60, step = 1 } },
        { key = "confirmExit", label = "Confirm before exit", kind = "checkbox", value = true }
    } },
    { name = "Graphics", rows = {
        { key = "resolution", label = "Resolution", kind = "dropdown", value = "1920x1080", opts = { options = { "1280x720", "1600x900", "1920x1080", "2560x1440" } } },
        { key = "vsync", label = "V-Sync", kind = "checkbox", value = true },
        { key = "fpsLimit", label = "FPS limit", kind = "number", value = 60, opts = { min = 30, max = 240, step = 10 } },
        { key = "shadowQuality", label = "Shadow quality", kind = "dropdown", value = "High", opts = { options = { "Low", "Medium", "High", "Ultra" } } }
    } },
    { name = "Audio", rows = {
        { key = "masterVolume", label = "Master volume", kind = "number", value = 80, opts = { min = 0, max = 100, step = 5 } },
        { key = "musicVolume", label = "Music volume", kind = "number", value = 60, opts = { min = 0, max = 100, step = 5 } },
        { key = "muteOnFocusLoss", label = "Mute when unfocused", kind = "checkbox", value = false }
    } },
    { name = "Accessibility", rows = {
        { key = "highContrast", label = "High contrast theme", kind = "checkbox", value = false },
        { key = "reducedMotion", label = "Reduced motion", kind = "checkbox", value = false },
        { key = "uiScale", label = "UI scale (%)", kind = "number", value = 100, opts = { min = 75, max = 150, step = 5 } }
    } },
    { name = "Controls", rows = {
        { key = "invertMouse", label = "Invert mouse Y", kind = "checkbox", value = false },
        { key = "mouseSensitivity", label = "Mouse sensitivity", kind = "number", value = 50, opts = { min = 1, max = 100, step = 1 } },
        { key = "gamepadEnabled", label = "Gamepad support", kind = "checkbox", value = false }
    } },
    { name = "Developer", rows = {
        { key = "showFps", label = "Show FPS counter", kind = "checkbox", value = false },
        { key = "debugOverlay", label = "Debug overlay", kind = "checkbox", value = false },
        { key = "logLevel", label = "Log level", kind = "dropdown", value = "Info", opts = { options = { "Error", "Warning", "Info", "Debug" } } }
    } },
    { name = "UI", rows = {
        { key = "theme", label = "Theme", kind = "dropdown", value = "ReUI Dark", opts = { options = { "ReUI Dark", "High Contrast" } } },
        { key = "animations", label = "Animations", kind = "checkbox", value = true },
        { key = "tooltipDelay", label = "Tooltip delay (ms)", kind = "number", value = 400, opts = { min = 0, max = 2000, step = 50 } }
    } }
}

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

function ReUIShowcaseSettings.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Settings", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 500, 22, "Configure General, Graphics, Audio and more",
        { font = UIFont.Small, colorRole = "textMuted" })

    page.categoryNav = ReUIVBox:new(26, 96, 170, 300, {
        padding = "sm", spacing = 4, align = "stretch", backgroundRole = "surface", borderRole = "border"
    })
    page.categoryNav:initialise(); page.categoryNav:instantiate(); parent:addChild(page.categoryNav)

    page.grids = {}
    page.categoryButtons = {}
    page.activeCategory = CATEGORIES[1].name

    for _, category in ipairs(CATEGORIES) do
        local button = ReUIButton:new(0, 0, 100, ReUITheme.metrics.navItemHeight, category.name, page, ReUIShowcaseSettings.onCategoryClicked)
        button.categoryName = category.name
        button:setVariant("ghost")
        button:setTextAlignment("left")
        button.textPadding = 12
        page.categoryNav:add(button, { height = ReUITheme.metrics.navItemHeight })
        table.insert(page.categoryButtons, button)

        local grid = ReUIPropertyGrid:new(0, 0, 500, 300, { labelWidth = 240 })
        grid:initialise(); grid:instantiate(); parent:addChild(grid)

        local rowLabels = {}
        for _, row in ipairs(category.rows) do
            grid:addProperty(row.key, row.label, row.kind, row.value, row.opts)
            rowLabels[row.key] = row.label
        end
        grid:on("change", function(control, key, value)
            ReUIToastManager.info(rowLabels[key] .. " set to " .. tostring(value), 2500)
        end)
        page.grids[category.name] = grid
    end

    local topLevel = { page.heading, page.subheading, page.categoryNav }
    for _, grid in pairs(page.grids) do table.insert(topLevel, grid) end

    for _, element in ipairs(topLevel) do
        if element.setReUIVisible then element:setReUIVisible(false) else element:setVisible(false) end
    end

    function page.setCategory(name)
        page.activeCategory = name
        for _, button in ipairs(page.categoryButtons) do
            button:setSelected(button.categoryName == name)
        end
        for categoryName, grid in pairs(page.grids) do
            grid:setReUIVisible(page.visible and categoryName == name)
        end
    end

    function page.setVisible(visible)
        page.visible = visible
        for _, element in ipairs({ page.heading, page.subheading, page.categoryNav }) do
            if element.setReUIVisible then element:setReUIVisible(visible) else element:setVisible(visible) end
        end
        for categoryName, grid in pairs(page.grids) do
            grid:setReUIVisible(visible and categoryName == page.activeCategory)
        end
    end

    function page.layout(width, height)
        page.heading:setX(26); page.heading:setY(22)
        page.subheading:setX(26); page.subheading:setY(56)

        page.categoryNav:setX(26); page.categoryNav:setY(96)
        page.categoryNav:setWidth(170); page.categoryNav:setHeight(math.max(200, height - 96 - 26))
        page.categoryNav:invalidateLayout(); page.categoryNav:layoutNow()

        local gridX, gridY = 26 + 170 + 16, 96
        local gridWidth = math.max(320, width - gridX - 26)
        local gridHeight = math.max(200, height - 96 - 26)
        for _, grid in pairs(page.grids) do
            grid:setX(gridX); grid:setY(gridY)
            grid:setWidth(gridWidth); grid:setHeight(gridHeight)
        end
    end

    page.setCategory(page.activeCategory)

    return page
end

function ReUIShowcaseSettings.onCategoryClicked(target, button)
    target.setCategory(button.categoryName)
end
