print("[Re:UI Showcase] Bootstrap.lua: file started executing")

require "ReUI/core/ReUI"
print("[Re:UI Showcase] Bootstrap.lua: require ReUI/core/ReUI OK")

require "ReUIShowcase/app/ReUIShowcaseWindow"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIShowcaseWindow OK")
require "ReUIShowcase/examples/ReUIGeneratorInfoWindow"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIGeneratorInfoWindow OK")
require "ReUIShowcase/examples/ReUIAlarmClockDialog"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIAlarmClockDialog OK")
require "ReUIShowcase/examples/ReUIBombTimerDialog"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIBombTimerDialog OK")
require "ReUIShowcase/examples/ReUIDigitalCode"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIDigitalCode OK")
require "ReUIShowcase/examples/ReUIConfirmMonitorSettingsDialog"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIConfirmMonitorSettingsDialog OK")
require "ReUIShowcase/examples/ReUIBBQInfoWindow"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIBBQInfoWindow OK")
require "ReUIShowcase/examples/ReUIFitnessUI"
print("[Re:UI Showcase] Bootstrap.lua: require ReUIFitnessUI OK")

local function onKeyPressed(key)
    if key == Keyboard.KEY_F7 then
        ReUIShowcase.toggle()
    elseif key == Keyboard.KEY_INSERT then
        ReUICommandPalette.toggle({
            { label = "Open Showcase", hint = "F7", onRun = function() ReUIShowcase.show() end },
            { label = "Open Dashboard", onRun = function() ReUIShowcase.show(); ReUIShowcase.instance:setSection("Dashboard") end },
            { label = "Open Components", onRun = function() ReUIShowcase.show(); ReUIShowcase.instance:setSection("Components") end },
            { label = "Open Settings", onRun = function() ReUIShowcase.show(); ReUIShowcase.instance:setSection("Settings") end },
            { label = "Open Theme Editor", onRun = function() ReUIShowcase.show(); ReUIShowcase.instance:setSection("Theme Editor") end }
        })
    end
end

Events.OnKeyPressed.Add(onKeyPressed)

Events.OnGameStart.Add(function()
    print("[Re:UI Showcase] v0.1.0 loaded. F7 to open the showcase application, Insert for the command palette.")
end)
