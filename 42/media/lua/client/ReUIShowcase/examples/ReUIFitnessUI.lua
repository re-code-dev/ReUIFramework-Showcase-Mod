require "ReUI/core/ReUI"
require "ReUI/components/ReUIWindow"
require "ReUI/components/ReUIButton"
require "ReUI/components/ReUINumberBox"
require "ReUI/components/ReUIProgressBar"
require "ReUI/components/ReUILabel"
require "ReUI/layout/ReUIScrollContainer"

-- Phase 4: replaces the vanilla Fitness ("Exercise") window. Verified
-- against media/lua/client/ISUI/ISFitnessUI.lua and its one real caller,
-- XpSystem/ISUI/ISHealthPanel.lua, in a Build 42.20 Steam install. Not
-- verified in-game.
--
-- Contract to match: :new(x, y, width, height, player, clickedSquare),
-- static ISFitnessUI.instance[playerNum+1] registry (read by other vanilla
-- code, e.g. to close the window on certain player-state changes), and the
-- exact same game-state read/write surface as vanilla: FitnessExercises.
-- exercisesType (an unrelated vanilla global data table, consumed as-is,
-- not reimplemented), player:getFitness(), :getMoodles(), :getInventory(),
-- ISFitnessAction, ISTimedActionQueue.addGetUpAndThen, equipItems() logic
-- copied verbatim from vanilla's onClick("OK") handler since it's real
-- gameplay logic, not UI.
ISFitnessUI = ReUIWindow:derive("ISFitnessUI")
ISFitnessUI.instance = {}
ISFitnessUI.enduranceLevelThreshold = 2

function ISFitnessUI:new(x, y, width, height, player, clickedSquare)
    local o = ReUIWindow.new(self, x, y, math.max(420, width or 420), math.max(320, height or 320),
        getText("ContextMenu_Fitness"), { showMinimizeButton = false })
    setmetatable(o, self)
    self.__index = self

    o.player = player
    o.clickedSquare = clickedSquare
    o.regularityProgressBarWidth = 150
    o.selectedExe = "squats"
    o.exeTimeMinutes = 10

    ISFitnessUI.instance[player:getPlayerNum() + 1] = o

    player:getFitness():init()
    if x == 0 and y == 0 then o:centerOnScreen() end
    return o
end

function ISFitnessUI:createChildren()
    ReUIWindow.createChildren(self)

    self.exerciseList = ReUIScrollContainer:new(16, 52, 180, 150, { backgroundRole = "surface", borderRole = "border" })
    self.exerciseList:initialise(); self.exerciseList:instantiate(); self:addChild(self.exerciseList)
    self:rebuildExerciseList()

    self.tooltipLabel = ReUILabel:new(206, 52, self.width - 222, 150, "", {
        colorRole = "textMuted", font = UIFont.Small
    })
    self.tooltipLabel:initialise(); self.tooltipLabel:instantiate(); self:addChild(self.tooltipLabel)

    self.regularityBar = ReUIProgressBar:new(16, 210, self.width - 32, 22, { value = 0, fillRole = "success" })
    self.regularityBar:initialise(); self.regularityBar:instantiate(); self:addChild(self.regularityBar)

    self.timeLabel = ReUILabel:new(16, 244, 120, 22, getText("IGUI_FitnessTime"), { colorRole = "textMuted", font = UIFont.Small })
    self.timeLabel:initialise(); self.timeLabel:instantiate(); self:addChild(self.timeLabel)

    self.timeBox = ReUINumberBox:new(16, 268, 120, ReUITheme.metrics.controlHeight, {
        value = self.exeTimeMinutes, min = 10, max = 60, step = 10
    })
    self.timeBox:on("change", function(control) self.exeTimeMinutes = control:getNumber() end)
    self.timeBox:initialise(); self.timeBox:instantiate(); self:addChild(self.timeBox)

    local buttonWidth = (self.width - 32 - 16) / 3
    self.okButton = ReUIButton:new(16, self.height - 50, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Ok"), self, ISFitnessUI.onOk)
    self.okButton:setVariant("primary")
    self.okButton:initialise(); self.okButton:instantiate(); self:addChild(self.okButton)

    self.cancelButton = ReUIButton:new(16 + buttonWidth + 8, self.height - 50, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Cancel"), self, ISFitnessUI.onCancel)
    self.cancelButton:setVariant("secondary")
    self.cancelButton:initialise(); self.cancelButton:instantiate(); self:addChild(self.cancelButton)

    self.closeButton = ReUIButton:new(16 + (buttonWidth + 8) * 2, self.height - 50, buttonWidth, ReUITheme.metrics.controlHeight, getText("UI_Close"), self, ISFitnessUI.onClose)
    self.closeButton:setVariant("ghost")
    self.closeButton:initialise(); self.closeButton:instantiate(); self:addChild(self.closeButton)

    self:selectExercise(self.selectedExe)
end

function ISFitnessUI:rebuildExerciseList()
    self.exerciseButtons = {}
    local content = self.exerciseList:getContent()
    local rowHeight = 28
    local index = 0
    for type, data in pairs(FitnessExercises.exercisesType) do
        local enabled = not data.item or self.player:getInventory():contains(data.item, true)
        local label = data.name .. (enabled and "" or " " .. getText("IGUI_FitnessNeedItem", getItemDisplayName(data.item)))

        local button = ReUIButton:new(0, index * rowHeight, self.exerciseList:getViewportWidth(), rowHeight,
            label, self, ISFitnessUI.onExerciseClicked)
        button:setVariant("ghost")
        button:setTextAlignment("left")
        button.exerciseType = type
        button.enable = enabled
        button:initialise(); button:instantiate(); content:addChild(button)

        table.insert(self.exerciseButtons, button)
        index = index + 1
    end
    self.exerciseList:setContentHeight(index * rowHeight)
end

function ISFitnessUI:onExerciseClicked(button)
    self:selectExercise(button.exerciseType)
end

function ISFitnessUI:selectExercise(type)
    self.selectedExe = type
    for _, button in ipairs(self.exerciseButtons) do
        button:setSelected(button.exerciseType == type)
    end

    self.exeData = FitnessExercises.exercisesType[type]
    local text = self.exeData.tooltip or ""
    if self.exeData.stiffness then
        local stiffnessTable = luautils.split(self.exeData.stiffness, ",")
        for _, part in ipairs(stiffnessTable) do
            if part == "legs" then text = text .. "\n" .. getText("IGUI_Fitness_LegsStiffness")
            elseif part == "arms" then text = text .. "\n" .. getText("IGUI_Fitness_ArmsStiffness")
            elseif part == "abs" then text = text .. "\n" .. getText("IGUI_Fitness_AbsStiffness") end
        end
    end
    self.tooltipLabel:setText(text)
end

function ISFitnessUI:getCurrentRegularity()
    return self.player:getFitness():getRegularity(self.selectedExe) / self.regularityProgressBarWidth
end

function ISFitnessUI:prerender()
    ReUIWindow.prerender(self)
    self:updateButtons()
    local regularity = math.min(1, self:getCurrentRegularity() * 1.5)
    self.regularityBar:setValue(regularity * 100)
end

function ISFitnessUI:updateButtons()
    local actionQueue = ISTimedActionQueue.getTimedActionQueue(self.player)
    local currentAction = actionQueue.queue[1]

    self.cancelButton.enable = currentAction and (currentAction.Type == "ISFitnessAction") and currentAction.action and true or false
    self.okButton.enable = true

    if self.player:getMoodles():getMoodleLevel(MoodleType.ENDURANCE) > ISFitnessUI.enduranceLevelThreshold then
        self.okButton.enable = false
        self.okButton:setTooltip(getText("Tooltip_TooExhaustedFitness"))
    elseif self.player:getMoodles():getMoodleLevel(MoodleType.HEAVY_LOAD) > 2 then
        self.okButton.enable = false
        self.okButton:setTooltip(getText("Tooltip_TooHeavyFitness"))
    elseif self.player:getVariableBoolean("sitonground") or self.player:isSittingOnFurniture() then
        self.okButton.enable = false
        self.okButton:setTooltip(getText("Tooltip_StandStillFitness"))
    elseif self.player:getMoodles():getMoodleLevel(MoodleType.PAIN) > 3 then
        self.okButton.enable = false
        self.okButton:setTooltip(getText("Tooltip_TooMuchPainFitness"))
    elseif self.player:isClimbing() then
        self.okButton.enable = false
    else
        self.okButton:setTooltip(nil)
    end

    if self.player:getVehicle() then
        self.okButton.enable = false
        self.okButton:setTooltip(getText("Tooltip_CantDriveAndFitness"))
        self:removeFromUIManager()
        ISFitnessUI.instance[self.player:getPlayerNum() + 1] = nil
    end
end

-- Copied verbatim from vanilla's onClick("OK") - real gameplay logic
-- (equip/unequip for the exercise), not UI.
function ISFitnessUI:equipItems()
    if self.exeData.item and not self.player:getInventory():contains(self.exeData.item, true) then
        return false
    end
    if not self.exeData.prop then
        ISInventoryPaneContextMenu.unequipItem(self.player:getPrimaryHandItem(), self.player:getPlayerNum())
        if not self.player:isItemInBothHands(self.player:getPrimaryHandItem()) then
            ISInventoryPaneContextMenu.unequipItem(self.player:getSecondaryHandItem(), self.player:getPlayerNum())
        end
    end
    if self.exeData.prop == "twohands" then
        ISWorldObjectContextMenu.equip(self.player, self.player:getPrimaryHandItem(), self.exeData.item, true, true)
    end
    if self.exeData.prop == "primary" then
        ISWorldObjectContextMenu.equip(self.player, self.player:getPrimaryHandItem(), self.exeData.item, true, false)
        self.player:setSecondaryHandItem(nil)
    end
    if self.exeData.prop == "switch" then
        ISWorldObjectContextMenu.equip(self.player, self.player:getPrimaryHandItem(), self.exeData.item, true, false)
        self.player:setSecondaryHandItem(nil)
    end

    for i = 0, self.player:getWornItems():size() - 1 do
        local item = self.player:getWornItems():get(i):getItem()
        if item and instanceof(item, "InventoryContainer") then
            ISTimedActionQueue.add(ISUnequipAction:new(self.player, item, 50))
        end
    end

    return true
end

function ISFitnessUI:onOk()
    if not self.okButton.enable then return end
    local haveItem = self:equipItems()
    if not haveItem then return end
    local action = ISFitnessAction:new(self.player, self.selectedExe, self.exeTimeMinutes, self.exeData, self.exeData.type)
    action.fitnessUI = self
    ISTimedActionQueue.addGetUpAndThen(self.player, action)
end

function ISFitnessUI:onCancel()
    self.player:setVariable("ExerciseStarted", false)
    local actionQueue = ISTimedActionQueue.getTimedActionQueue(self.player)
    local currentAction = actionQueue.queue[1]
    if currentAction and (currentAction.Type == "ISFitnessAction") and currentAction.action then
        currentAction.action:forceStop()
    end
end

function ISFitnessUI:onClose()
    self:setVisible(false)
    self:removeFromUIManager()
end
