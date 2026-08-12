require "ReUI/core/ReUI"
require "ReUI/core/ReUIAnimation"
require "ReUI/components/ReUIPanel"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"

ReUIShowcaseAnimations = ReUIShowcaseAnimations or {}

-- A small themed box with a numeric "alpha" field the fade demo tweens
-- (0..1), drawn manually since ReUIPanel's own drawRect doesn't expose a
-- per-instance opacity multiplier.
local FadeBox = ReUIPanel:derive("ReUIShowcaseFadeBox")
function FadeBox:new(x, y, w, h)
    local o = ReUIPanel.new(self, x, y, w, h, { backgroundRole = "primary", drawBackground = false })
    o.alpha = 1
    return o
end
function FadeBox:prerender()
    local color = ReUITheme.color("primary")
    self:drawRect(0, 0, self.width, self.height, color.a * self.alpha, color.r, color.g, color.b)
end

-- A box whose height ReUIAnimation.to tweens directly ("collapse"/"expand").
local CollapseBox = ReUIPanel:derive("ReUIShowcaseCollapseBox")
function CollapseBox:new(x, y, w, h)
    return ReUIPanel.new(self, x, y, w, h, { backgroundRole = "success" })
end

local function mkLabel(parent, x, y, w, h, text, options)
    local label = ReUILabel:new(x, y, w, h, text, options)
    label:initialise(); label:instantiate()
    parent:addChild(label)
    return label
end

local function mkDemo(parent, x, y, title)
    return mkLabel(parent, x, y, 200, 22, title, { font = UIFont.Small, colorRole = "textMuted" })
end

function ReUIShowcaseAnimations.build(parent)
    local page = {}

    page.heading = mkLabel(parent, 26, 22, 400, 30, "Animations", { font = UIFont.Large, colorRole = "text" })
    page.subheading = mkLabel(parent, 26, 56, 560, 22,
        "Click a button to trigger a tween via ReUIAnimation.to()",
        { font = UIFont.Small, colorRole = "textMuted" })

    -- Fade
    page.fadeLabel = mkDemo(parent, 26, 100, "Fade")
    page.fadeBox = FadeBox:new(26, 126, 160, 80)
    page.fadeBox:initialise(); page.fadeBox:instantiate(); parent:addChild(page.fadeBox)
    page.fadeButton = ReUIButton:new(26, 214, 160, 32, "Fade out/in", nil, function()
        local target = page.fadeBox.alpha > 0.5 and 0 or 1
        ReUIAnimation.to(page.fadeBox, "alpha", target, 400, "outQuad")
    end)
    page.fadeButton:setVariant("ghost")
    page.fadeButton:initialise(); page.fadeButton:instantiate(); parent:addChild(page.fadeButton)

    -- Slide
    page.slideLabel = mkDemo(parent, 220, 100, "Slide")
    page.slideTrack = ReUIPanel:new(220, 126, 300, 40, { backgroundRole = "surfaceAlt", borderRole = "border" })
    page.slideTrack:initialise(); page.slideTrack:instantiate(); parent:addChild(page.slideTrack)
    page.slideBox = ReUIPanel:new(0, 4, 60, 32, { backgroundRole = "primary", drawBorder = false })
    page.slideBox:initialise(); page.slideBox:instantiate(); page.slideTrack:addChild(page.slideBox)
    page.slideButton = ReUIButton:new(220, 214, 160, 32, "Slide across", nil, function()
        local target = page.slideBox.x > 100 and 4 or 236
        ReUIAnimation.to(page.slideBox, "x", target, 500, "inOutQuad")
    end)
    page.slideButton:setVariant("ghost")
    page.slideButton:initialise(); page.slideButton:instantiate(); parent:addChild(page.slideButton)

    -- Scale (width/height tween)
    page.scaleLabel = mkDemo(parent, 540, 100, "Scale")
    page.scaleBox = ReUIPanel:new(540, 126, 60, 60, { backgroundRole = "warning", drawBorder = false })
    page.scaleBox:initialise(); page.scaleBox:instantiate(); parent:addChild(page.scaleBox)
    page.scaleButton = ReUIButton:new(540, 214, 160, 32, "Scale up/down", nil, function()
        local target = page.scaleBox.width > 100 and 60 or 160
        ReUIAnimation.to(page.scaleBox, "width", target, 400, "outQuad")
        ReUIAnimation.to(page.scaleBox, "height", target, 400, "outQuad")
    end)
    page.scaleButton:setVariant("ghost")
    page.scaleButton:initialise(); page.scaleButton:instantiate(); parent:addChild(page.scaleButton)

    -- Expand / Collapse
    page.collapseLabel = mkDemo(parent, 26, 280, "Expand / Collapse")
    page.collapseBox = CollapseBox:new(26, 306, 300, 100)
    page.collapseBox:initialise(); page.collapseBox:instantiate(); parent:addChild(page.collapseBox)
    page.collapseText = mkLabel(page.collapseBox, 12, 10, 260, 80,
        "This panel's height is tweened directly - the container clips overflow naturally.",
        { font = UIFont.Small, colorRole = "text" })
    page.collapseButton = ReUIButton:new(26, 414, 160, 32, "Expand/Collapse", nil, function()
        local target = page.collapseBox.height > 20 and 8 or 100
        ReUIAnimation.to(page.collapseBox, "height", target, 350, "inOutQuad")
    end)
    page.collapseButton:setVariant("ghost")
    page.collapseButton:initialise(); page.collapseButton:instantiate(); parent:addChild(page.collapseButton)

    local topLevel = {
        page.heading, page.subheading,
        page.fadeLabel, page.fadeBox, page.fadeButton,
        page.slideLabel, page.slideTrack, page.slideButton,
        page.scaleLabel, page.scaleBox, page.scaleButton,
        page.collapseLabel, page.collapseBox, page.collapseButton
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
    end

    return page
end
