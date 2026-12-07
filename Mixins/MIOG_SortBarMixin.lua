local addonName, miog = ...

MIOG_SortBarMixin = {}

function MIOG_SortBarMixin:PrecalculatePositions(numElements, element_width, mode)
    local parentWidth = self:GetRight() - self:GetLeft()
    
    local leftMargin = 10
    local rightMargin = 10
    local usableWidth = parentWidth - (leftMargin + rightMargin)
    local elements = {}

    for i = 1, numElements do
        local fraction = (2 * i - 1) / (2 * numElements)
        local xPos = 10 + (fraction * usableWidth) - (parentWidth / 2)

        tinsert(elements, xPos)
    end

    return elements
end

function MIOG_SortBarMixin:OnLoad()
    self.framePool = CreateFramePool("Button", self, "MIOG_SortBarButtonTemplate", function() end)

end

function MIOG_SortBarMixin:SetConfigKey(key)
    self.configKey = key

end

function MIOG_SortBarMixin:SetCallback(func)
    self.callback = func

end

function MIOG_SortBarMixin:GetActiveSort()
    if(self.configKey) then
        local tbl = miog.Config:GetConfig("sort." .. self.configKey)

        local returnTable = {}

        if(tbl) then
            for k, v in pairs(tbl) do
                if(type(v) == "table") then
                    tinsert(returnTable, v)

                end
            end

            table.sort(returnTable, function(k1, k2)
                return k1.order < k2.order

            end)

            return returnTable
        end
    end
end

function MIOG_SortBarMixin:GetSetting(name)
    local configTable = miog.Config:GetConfig("sort." .. self.configKey)

    if(configTable) then
        local settingTable = configTable[name]

        return settingTable
    end
end

function MIOG_SortBarMixin:ChangeSetting(name, forcedStep)
    if(self.configKey) then
        local configTable = miog.Config:GetConfig("sort." .. self.configKey)

        if not configTable then
            configTable = {
                numActive = 0
            }
        end

        local settingTable = configTable[name]

        if not settingTable then
            settingTable = {
                id = name,
                step = 0,
                order = 0,
            }
            configTable[name] = settingTable
        end

        -- Determine the new step (support custom forced steps or default cycling: 0 -> 1 -> 2 -> 0)
        local currentStep = settingTable.step
        local newStep

        if forcedStep then
            newStep = forcedStep
        else
            if currentStep == 0 then
                newStep = 1
            elseif currentStep == 1 then
                newStep = 2
            else
                newStep = 0
            end
        end

        settingTable.step = newStep

        -- Handle state transitions
        if settingTable.step == 0 then
            -- If it was active, capture its order before removing it to fix sequence gaps
            if currentStep ~= 0 and settingTable.order > 0 then
                local oldOrder = settingTable.order
                configTable.numActive = math.max(0, configTable.numActive - 1)
                configTable[name] = nil

                -- Only decrement orders for columns that had a higher priority index than the deleted one
                for k, v in pairs(configTable) do
                    if type(v) == "table" and v.order and v.order > oldOrder then
                        v.order = v.order - 1
                    end
                end
            else
                configTable[name] = nil
            end
        elseif settingTable.step == 1 then
            -- If newly activated from step 0, assign the next available order index
            if currentStep == 0 then
                configTable.numActive = configTable.numActive + 1
                settingTable.order = configTable.numActive
            end
            -- If transitioning from step 2 to step 1, we preserve its existing order index

        end

        miog.Config:SetConfig("sort." .. self.configKey, configTable)

        return newStep
    end
end

local function setFrameStep(frame, name, step)
    if(step == 1) then
        frame.Text:SetText(name .. " [D]")

    elseif(step == 2) then
        frame.Text:SetText(name .. " [A]")

    else
        frame.Text:SetText(name)

    end
end

function MIOG_SortBarMixin:AddElement(elementData)
    local frame = self.framePool:Acquire()
    frame.Text:SetText(elementData.name)
    frame:SetScript("OnClick", function(selfFrame)
        local step = self:ChangeSetting(elementData.id)

        setFrameStep(selfFrame, elementData.name, step)
        
        if(self.callback) then
            self.callback()

        end
    end)
    frame:SetScript("OnShow", function(selfFrame)
        local settingTable = self:GetSetting(elementData.id)

        if(settingTable) then
            setFrameStep(selfFrame, elementData.name, settingTable.step)

        end
    end)

    return frame
end

function MIOG_SortBarMixin:FlushElements()
    self.framePool:ReleaseAll()

end

function MIOG_SortBarMixin:OnShow()
    local numOfElements = self.framePool:GetNumActive()

    local elementDataTable = self:PrecalculatePositions(numOfElements, 120)

    for frame in self.framePool:EnumerateActive() do
        frame:SetPoint("CENTER", self, "CENTER", elementDataTable[frame.index], 0)

    end
end

function MIOG_SortBarMixin:AddElements(...)
    local elements = {...}

    local numOfElements = #elements

    for i = 1, numOfElements, 1 do
        local frame = self:AddElement(elements[i])
        frame.index = i
    end

end