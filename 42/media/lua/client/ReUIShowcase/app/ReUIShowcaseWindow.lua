require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUIPanel"
require "ReUI/components/ReUILabel"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUIDivider"
require "ReUI/layout/ReUIVBox"
require "ReUI/layout/ReUIHBox"
require "ReUI/managers/ReUIWindowManager"
require "ReUIShowcase/dashboard/ReUIShowcaseDashboard"
require "ReUIShowcase/components/ReUIShowcaseComponents"
require "ReUIShowcase/settings/ReUIShowcaseSettings"
require "ReUIShowcase/windows/ReUIShowcaseWindows"
require "ReUIShowcase/notifications/ReUIShowcaseNotifications"
require "ReUIShowcase/themes/ReUIShowcaseThemeEditor"
require "ReUIShowcase/animations/ReUIShowcaseAnimations"

ReUIShowcase = ReUIShowcase or {}
ReUIShowcase.instance = nil

-- Sections shown in the sidebar. Only "Dashboard" has real content today;
-- the rest are placeholders wired up ahead of their milestone so nav,
-- layout and page-switching never need to change shape later.
local SECTIONS = {
    "Dashboard", "Components", "Settings", "Theme Editor",
    "Windows", "Notifications", "Animations"
}

local ShowcaseWindow = ReUIWindow:derive("ReUIShowcaseWindow")

function ShowcaseWindow:new()
    local o = ReUIWindow.new(self, 0, 0, 1180, 860, "Re:UI Showcase")
    o.subtitle = "The official Re:UI reference application"
    o.activeSection = "Dashboard"
    o.navButtons = {}
    o.pages = {}
    o.lastWidth = 0
    o.lastHeight = 0
    return o
end

function ShowcaseWindow:initialise()
    ReUIWindow.initialise(self)
end

function ShowcaseWindow:createChildren()
    ReUIWindow.createChildren(self)

    self.shell = ReUIHBox:new(0, 0, 100, 100, {
        spacing = 0, align = "stretch", drawBackground = false, drawBorder = false
    })
    self.shell:initialise()
    self.shell:instantiate()
    self:addChild(self.shell)

    self.sidebar = ReUIVBox:new(0, 0, ReUITheme.metrics.sidebarWidth, 100, {
        padding = "sm", spacing = ReUITheme.metrics.navItemGap, align = "stretch",
        backgroundRole = "surface", borderRole = "border"
    })
    self.content = ReUIPanel:new(0, 0, 800, 100, { backgroundRole = "background", borderRole = "border" })

    self.shell:add(self.sidebar, { width = ReUITheme.metrics.sidebarWidth })
    self.shell:add(self.content, { grow = 1 })

    self:createNavigation()
    self:createPages()
    self:setSection("Dashboard")
    self:updateResponsiveLayout(true)

    ReUIWindowManager:register(self)
end

function ShowcaseWindow:createNavigation()
    self.sidebarHeader = ReUIPanel:new(0, 0, 100, ReUITheme.metrics.sidebarHeaderHeight, {
        drawBackground = false, drawBorder = false
    })
    self.sidebar:add(self.sidebarHeader, { height = ReUITheme.metrics.sidebarHeaderHeight })

    for _, section in ipairs(SECTIONS) do
        local button = ReUIButton:new(0, 0, 100, ReUITheme.metrics.navItemHeight, section, self, ShowcaseWindow.onNavigate)
        button.sectionName = section
        button:setVariant("ghost")
        button:setTextAlignment("left")
        button.textPadding = 12
        self.sidebar:add(button, { height = ReUITheme.metrics.navItemHeight })
        table.insert(self.navButtons, button)
    end
end

function ShowcaseWindow:createPages()
    self.pages.Dashboard = ReUIShowcaseDashboard.build(self.content)
    self.pages.Components = ReUIShowcaseComponents.build(self.content)
    self.pages.Settings = ReUIShowcaseSettings.build(self.content)
    self.pages.Windows = ReUIShowcaseWindows.build(self.content)
    self.pages.Notifications = ReUIShowcaseNotifications.build(self.content)
    self.pages["Theme Editor"] = ReUIShowcaseThemeEditor.build(self.content)
    self.pages.Animations = ReUIShowcaseAnimations.build(self.content)

    for _, section in ipairs(SECTIONS) do
        if not self.pages[section] then
            self.pages[section] = self:createPlaceholderPage(section)
        end
    end
end

function ShowcaseWindow:createPlaceholderPage(section)
    local label = ReUILabel:new(0, 0, 400, 30, section .. " — coming soon", {
        font = UIFont.Medium, colorRole = "textMuted"
    })
    label:setVisible(false)
    label:initialise()
    label:instantiate()
    self.content:addChild(label)
    return { root = label }
end

function ShowcaseWindow:onNavigate(button)
    self:setSection(button.sectionName)
end

function ShowcaseWindow:setSection(section)
    self.activeSection = section
    for _, button in ipairs(self.navButtons) do
        button:setSelected(button.sectionName == section)
    end
    for name, page in pairs(self.pages) do
        if page.setVisible then
            page.setVisible(name == section)
        elseif page.root then
            page.root:setReUIVisible(name == section)
        end
    end
    self:layoutActivePage()
end

function ShowcaseWindow:layoutActivePage()
    local page = self.pages[self.activeSection]
    if page and page.layout then
        page.layout(self.content.width, self.content.height)
    elseif page and page.root then
        page.root:setX(26)
        page.root:setY(26)
    end
end

function ShowcaseWindow:updateResponsiveLayout(force)
    if not force and self.lastWidth == self.width and self.lastHeight == self.height then return end
    self.lastWidth, self.lastHeight = self.width, self.height

    local inset = ReUITheme.metrics.contentInset
    local top = ReUITheme.metrics.titleBarHeight + inset
    local height = math.max(320, self.height - top - inset)
    self.shell:setX(inset); self.shell:setY(top)
    self.shell:setWidth(math.max(640, self.width - inset * 2)); self.shell:setHeight(height)

    local sidebarWidth = ReUITheme.metrics.sidebarWidth
    if self.shell.width < 760 then sidebarWidth = 170 end
    self.sidebar.layout.width = sidebarWidth
    self.shell:invalidateLayout(); self.shell:layoutNow()

    self:layoutActivePage()
end

function ShowcaseWindow:prerender()
    ReUIWindow.prerender(self)
    self:updateResponsiveLayout(false)
end

function ShowcaseWindow:renderSidebarHeader()
    local muted = ReUITheme.color("textMuted")
    ReUITheme.drawTextCenteredY(self.sidebar, "NAVIGATION", 12, 8,
        ReUITheme.metrics.sidebarHeaderHeight, UIFont.Small, muted)
end

function ShowcaseWindow:render()
    ReUIWindow.render(self)
    self:renderSidebarHeader()
end

function ReUIShowcase.show()
    if ReUIShowcase.instance then
        ReUIShowcase.instance:setVisible(true)
        ReUIShowcase.instance:bringToTop()
        return
    end
    local window = ShowcaseWindow:new()
    window:initialise()
    window:addToUIManager()
    window:centerOnScreen()
    ReUIWindowManager:register(window)
    ReUIShowcase.instance = window
end

function ReUIShowcase.hide()
    if ReUIShowcase.instance then ReUIShowcase.instance:setVisible(false) end
end

function ReUIShowcase.toggle()
    if ReUIShowcase.instance and ReUIShowcase.instance:getIsVisible() then
        ReUIShowcase.hide()
    else
        ReUIShowcase.show()
    end
end

ReUIShowcase.Window = ShowcaseWindow
