require "ReUI/core/ReUI"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUICard"
require "ReUI/components/ReUIProgressBar"
require "ReUI/components/ReUIColorPicker"
require "ReUI/managers/ReUIToastManager"

ReUIShowcaseThemeEditor = ReUIShowcaseThemeEditor or {}

-- The accent color is read live via ReUITheme.color("primary") by every
-- control in the app (buttons, focus rings, dividers, ...), so mutating
-- ReUITheme.current.colors.primary in place updates the whole showcase
-- immediately - no relayout/rebuild needed. This is the one theme knob
-- that's actually wired end-to-end; radius/spacing/blur/shadow sliders are
-- deliberately not offered here yet because nothing in the framework reads
-- those metrics for rendering (honest limitation, not an oversight - see
-- Known framework-wide limitations in docs/API-Reference.md).
local DEFAULT_PRIMARY = { r = 0.28, g = 0.70, b = 1.00, a = 1.00 }

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

function ReUIShowcaseThemeEditor.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Theme Editor", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 560, 22,
        "Change the accent color live - every control updates instantly",
        { font = UIFont.Small, colorRole = "textMuted" })

    page.pickerLabel = mkLabel(parent, 26, 0, 200, 22, "Accent color", { font = UIFont.Small, colorRole = "textMuted" })
    -- ReUIColorPicker needs ~150px for 3 sliders + hex row internally
    -- (see its :createChildren()); 130 was too short and let the hex
    -- box poke out past the picker's own bottom edge.
    page.picker = ReUIColorPicker:new(0, 0, 240, 160, {
        r = ReUITheme.current.colors.primary.r,
        g = ReUITheme.current.colors.primary.g,
        b = ReUITheme.current.colors.primary.b
    })
    page.picker:on("change", function(control, r, g, b)
        local primary = ReUITheme.current.colors.primary
        primary.r, primary.g, primary.b = r, g, b
        local muted = ReUITheme.current.colors.primaryMuted
        muted.r, muted.g, muted.b = r, g, b
    end)
    page.picker:initialise(); page.picker:instantiate(); parent:addChild(page.picker)

    page.resetButton = ReUIButton:new(0, 0, 160, 32, "Reset to default", nil, function()
        local primary = ReUITheme.current.colors.primary
        primary.r, primary.g, primary.b, primary.a = DEFAULT_PRIMARY.r, DEFAULT_PRIMARY.g, DEFAULT_PRIMARY.b, DEFAULT_PRIMARY.a
        local muted = ReUITheme.current.colors.primaryMuted
        muted.r, muted.g, muted.b = DEFAULT_PRIMARY.r, DEFAULT_PRIMARY.g, DEFAULT_PRIMARY.b
        page.picker:setColor(DEFAULT_PRIMARY.r, DEFAULT_PRIMARY.g, DEFAULT_PRIMARY.b, false)
    end)
    page.resetButton:setVariant("ghost")
    page.resetButton:initialise(); page.resetButton:instantiate(); parent:addChild(page.resetButton)

    page.previewLabel = mkLabel(parent, 0, 0, 200, 22, "Live preview", { font = UIFont.Small, colorRole = "textMuted" })
    page.previewCard = ReUICard:new(0, 0, 340, 200, {
        title = "Sample Card", subtitle = "Reacts to your accent color", accentRole = "primary"
    })
    page.previewCard:initialise(); page.previewCard:instantiate(); parent:addChild(page.previewCard)

    local bounds = page.previewCard:getContentBounds()
    page.previewButton = ReUIButton:new(bounds.x, bounds.y, bounds.width, 34, "Primary button", nil,
        function() ReUIToastManager.info("Sample button clicked", 1500) end)
    page.previewButton:setVariant("primary")
    page.previewButton:initialise(); page.previewButton:instantiate(); page.previewCard:addChild(page.previewButton)

    page.previewProgress = ReUIProgressBar:new(bounds.x, bounds.y + 50, bounds.width, 22, { value = 70, fillRole = "primary" })
    page.previewProgress:initialise(); page.previewProgress:instantiate(); page.previewCard:addChild(page.previewProgress)

    page.previewText = mkLabel(page.previewCard, bounds.x, bounds.y + 90, bounds.width, 22,
        "Accent-colored text sample", { colorRole = "primary", font = UIFont.Small })

    local topLevel = {
        page.heading, page.subheading, page.pickerLabel, page.picker, page.resetButton,
        page.previewLabel, page.previewCard, page.previewButton, page.previewProgress, page.previewText
    }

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

        page.pickerLabel:setX(26); page.pickerLabel:setY(100)
        page.picker:setX(26); page.picker:setY(126)
        page.resetButton:setX(26); page.resetButton:setY(298)

        page.previewLabel:setX(300); page.previewLabel:setY(100)
        page.previewCard:setX(300); page.previewCard:setY(126)
    end

    return page
end
