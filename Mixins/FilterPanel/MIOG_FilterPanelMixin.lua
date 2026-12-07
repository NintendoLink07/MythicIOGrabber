local addonName, miog = ...

MIOG_FilterPanelMixin = {}

local rank = {
    ["TANK"] = 1,
    ["HEALER"] = 2,
    ["DAMAGER"] = 3,
}

local playerClassname, playerClassFilename, playerClassID = UnitClass("player")

local function sortByRoleAndSpec(k1, k2)
    local rank1, rank2 = rank[k1.role], rank[k2.role]

    if(rank1 == rank2) then
        return k1.specID > k2.specID

    end

    return rank1 < rank2
end

function MIOG_FilterPanelMixin:GetMIOGFilters()
    return miog.Config:GetConfig("filters")

end

function MIOG_FilterPanelMixin:GetSpecificMIOGFilters(forcePanel)
    local panel = forcePanel or self:IsSearchPanelActive() and "SearchPanel" or self:IsApplicationViewerActive() and "ApplicationViewer"

    if(panel) then
        return miog.Config:GetConfig("filters." .. panel)

    end
end

function MIOG_FilterPanelMixin:IsApplicationViewerActive()
    local panel = self:GetParent().ApplicationViewer
    return panel and panel:IsShown()

end

function MIOG_FilterPanelMixin:IsSearchPanelActive()
    local panel = self:GetParent().SearchPanel
    return panel and panel:IsShown()

end

function MIOG_FilterPanelMixin:GetActiveFilterManager()
    return self:IsSearchPanelActive() and "SearchPanel" or self:IsApplicationViewerActive() and "ApplicationViewer" or "None"

end

function MIOG_FilterPanelMixin:GetActiveSearchPanelCategoryID()
    return self:IsSearchPanelActive() and LFGListFrame.SearchPanel.categoryID or 0

end

function MIOG_FilterPanelMixin:GetActiveApplicationViewerCategoryID()
    return self:IsApplicationViewerActive() and LFGListFrame.EntryCreation.selectedCategoryID or 0

end

function MIOG_FilterPanelMixin:GetActiveCategoryID()
    return self:GetActiveSearchPanelCategoryID() or self:GetActiveApplicationViewerCategoryID() or 0

end

function MIOG_FilterPanelMixin:CanSaveToAdvancedFilter()
    return self:GetActiveSearchPanelCategoryID() == 2

end

function MIOG_FilterPanelMixin:SaveToAdvancedFilter()
    if(self:CanSaveToAdvancedFilter()) then
		local filter = C_LFGList.GetAdvancedFilter()

        --filter.needsMyClass = miog.Config:GetConfig("filters." .. self:GetActiveFilterManager() .. "." .. self:GetActiveCategoryID() .. ".classes." .. playerClassID) ~= false

		C_LFGList.SaveAdvancedFilter(filter)
    end
end

function MIOG_FilterPanelMixin:CallActiveManagerCallback()
    if(self:IsSearchPanelActive()) then
        miog.SearchPanel:SearchCallback()

    elseif(self:IsApplicationViewerActive()) then
        C_LFGList.RefreshApplicants()

    end
end

function MIOG_FilterPanelMixin:GetActiveFilterInfo()
    local activeFilterManager = self:GetActiveFilterManager()
    local activeCategoryID = self:GetActiveCategoryID()
    local primaryFilterString = "filters." .. activeFilterManager .. "." .. activeCategoryID .. "." .. LFGListFrame.SearchPanel.filters
        
    return primaryFilterString, activeCategoryID, activeFilterManager
end

function MIOG_FilterPanelMixin:SetStandardFilter(frame, settingString, shown)
    frame:SetShown(shown)

    local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
    local setting = miog.Config:GetConfig(primaryFilterString .. "." .. settingString)
    frame.CheckButton:SetChecked(setting)

end

function MIOG_FilterPanelMixin:SetRoleFilter(frame, settingString, shown)
    frame:SetShown(shown)

    local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
    local setting = miog.Config:GetConfig(primaryFilterString ..  "." .. settingString)

    if(setting) then
        frame.CheckboxFilter.CheckButton:SetChecked(setting.enabled)
        frame:SetDualValues(setting.min, setting.max)
        frame.ConnectorBox:SetChecked(setting.connected)

    else
        frame:SetDualValues(0, 0)

    end
end

function MIOG_FilterPanelMixin:SetInputFilter(frame, settingString, shown)
    frame:SetShown(shown)

    if(shown) then
        local primaryFilterString = self:GetActiveFilterInfo()
        local setting = miog.Config:GetConfig(primaryFilterString ..  "." .. settingString)

        if(setting) then
            frame.CheckboxFilter.CheckButton:SetChecked(setting.enabled)
            frame:SetDualValues(setting.min, setting.max)

        else
            frame:SetDualValues(0, 0)

        end
    end
end

local function sortDungeonGroups(groups)
    table.sort(groups, function(k1, k2)
        local info1 = miog.GetGroupInfo(k1)
        local info2 = miog.GetGroupInfo(k2)
    
        if(info1.abbreviatedName and info2.abbreviatedName) then
            return info1.abbreviatedName < info2.abbreviatedName

        end

        return info1.orderIndex < info2.orderIndex
    end)
end

local function sortRaidGroups(groups)
    table.sort(groups, function(k1, k2)
        local info1 = miog.GetGroupInfo(k1)
        local info2 = miog.GetGroupInfo(k2)

        if(info1.orderIndex ~= info2.orderIndex) then
            return info1.orderIndex < info2.orderIndex
    
        elseif(info1.abbreviatedName and info2.abbreviatedName) then
            return info1.abbreviatedName < info2.abbreviatedName

        end

        return info1.fullName < info2.fullName
    end)
end

local function sortArenaGroups(groups)
    table.sort(groups, function(k1, k2)
        local info1 = miog.GetGroupInfo(k1)
        local info2 = miog.GetGroupInfo(k2)

        return info1.fullName < info2.fullName

    end)
end

function MIOG_FilterPanelMixin:LoadActiveManagerFilterSettings()
    local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
    local isSearchPanel = activeFilterManager == "SearchPanel"

    local isDungeon = activeCategoryID == 2
    local isRaid = activeCategoryID == 3
    local isQuest = activeCategoryID == 1
    local isCustom = activeCategoryID == 6
    local isArena = activeCategoryID == 4

    for classID = 1, GetNumClasses(), 1 do
        local classContainer = self["Class" .. classID]

        if(classContainer) then
            local classFrame = classContainer.Class
            local isClassChecked = miog.Config:GetConfig(primaryFilterString .. ".classes." .. classFrame.classID)
            classFrame.CheckButton:SetChecked(isClassChecked ~= false and true or false)

            for specIndex = 1, C_SpecializationInfo.GetNumSpecializationsForClassID(classID), 1 do
                local specFrame = classContainer["Spec" .. specIndex]
                local isSpecChecked = miog.Config:GetConfig(primaryFilterString .. ".specs." .. specFrame.specID)
                specFrame.CheckButton:SetChecked(isSpecChecked ~= false and true or false)
            end
        end
    end

    self:SetStandardFilter(self.GroupFit, "groupFit", isSearchPanel)
    self:SetStandardFilter(self.RessFit, "ressFit", isSearchPanel)
    self:SetStandardFilter(self.LustFit, "lustFit", isSearchPanel)
    self:SetStandardFilter(self.HideHardDeclines, "hideHardDeclines", isSearchPanel)
    self:SetStandardFilter(self.GroupsCheck, "groups.enabled", isSearchPanel)

    self:SetRoleFilter(self.Tank, "tank", isSearchPanel)
    self:SetRoleFilter(self.Healer, "healer", isSearchPanel)
    self:SetRoleFilter(self.Damager, "damager", isSearchPanel)

    self:SetInputFilter(self.Rating, "rating", isDungeon)

    self.Progress:SetShown(isRaid)

    self.GroupsGrid:SetShown(isSearchPanel and not isRaid)
    self.BossGrid:SetShown(isSearchPanel and isRaid)

    if(isSearchPanel) then
        local sortedTable = {}
        local done = {}
        local isAtMaxLevel = miog.IsPlayerAtMaxLevel()
        
        if(isDungeon) then
            local seasonalGroups = C_LFGList.GetAvailableActivityGroups(activeCategoryID, isAtMaxLevel and Enum.LFGListFilter.CurrentSeason or Enum.LFGListFilter.CurrentExpansion)

            sortDungeonGroups(seasonalGroups)

            for i = 1, #seasonalGroups, 1 do
                local groupID = seasonalGroups[i]
                tinsert(sortedTable, groupID)
                done[groupID] = true

            end

            if(isAtMaxLevel) then
                local otherGroups = C_LFGList.GetAvailableActivityGroups(activeCategoryID, Enum.LFGListFilter.Recommended)

                sortDungeonGroups(otherGroups)

                for i = 1, #otherGroups, 1 do
                    local groupID = otherGroups[i]

                    if(not done[groupID]) then
                        tinsert(sortedTable, groupID)
                        done[groupID] = true

                    end                    
                end
            end
        elseif(isRaid) then
            local groups = C_LFGList.GetAvailableActivityGroups(activeCategoryID, isAtMaxLevel and Enum.LFGListFilter.Recommended or Enum.LFGListFilter.CurrentExpansion)

            sortRaidGroups(groups)

            for i = 1, #groups, 1 do
                local groupID = groups[i]
                tinsert(sortedTable, groupID)
                done[groupID] = true

            end
        end

        local activeGrid = isRaid and self.BossGrid or self.GroupsGrid

        for k, groupID in ipairs(sortedTable) do
            local activities = C_LFGList.GetAvailableActivities(activeCategoryID, groupID, LFGListFrame.SearchPanel.filters or LFGListFrame.SearchPanel.preferredFilters or 0)
            local numOfActivities = #activities
            local activityID = activities[numOfActivities]

            if(numOfActivities > 0) then
                local activityInfo = miog.GetActivityInfo(activityID)

                if(activityInfo) then
                    local activityFilter = isRaid and activeGrid["BossGroupFilter" .. k].GroupsFilter or activeGrid["ActivityFilter" .. k]

                    local groupID = activityInfo.groupFinderActivityGroupID

                    if(activityFilter) then
                        activityFilter.groupID = groupID

                        activityFilter.Background:SetTexture(activityInfo.buttonImage2)
                        activityFilter.Text:SetText(activityInfo.abbreviatedName or WrapTextInColorCode(groupID, RED_FONT_COLOR:GenerateHexColor()))
                        
                        local activitySetting = miog.Config:GetConfig(primaryFilterString .. ".groups." .. groupID .. ".enabled")

                        if(activitySetting ~= nil) then
                            activityFilter:SetStatus(activitySetting)

                        end

                        activityFilter:Show()

                    end

                    if(isRaid) then
                        local bossFilterList = activeGrid["BossGroupFilter" .. k]

                        if(bossFilterList) then
                            bossFilterList.groupID = groupID

                            for k, v in ipairs(activityInfo.bosses) do
                                local frame = bossFilterList["BossFilter" .. k]

                                if(frame) then
                                    SetPortraitTextureFromCreatureDisplayID(frame.Icon, v.creatureDisplayInfoID)
                                    frame.name = v.name
                                    frame.altName = v.altName

                                    local parentSetting = miog.Config:GetConfig(primaryFilterString .. ".groups." .. groupID .. ".bosses")
                                    
                                    if(parentSetting ~= nil) then
                                        for childIndex, childInfo in pairs(parentSetting) do
                                            if(v.name == childInfo.name) then
                                                frame:SetStatus(v.state)

                                            end
                                        end
                                    end

                                    frame:Show()

                                end
                            end

                            for i = #activityInfo.bosses + 1, 16, 1 do
                                local frame = bossFilterList["BossFilter" .. i]

                                if(frame) then
                                    frame:Hide()

                                end
                            end
                        end
                    end
                end
            end
        end

        local offset = 0

        -- WORLD BOSSES
        if(isRaid) then
            local startIndex = #sortedTable + 1
            local activities = C_LFGList.GetAvailableActivities(activeCategoryID, 0, 133)

            local activityInfo = miog.GetActivityInfo(activities[1])

            if(activityInfo) then
                local activityFilter = activeGrid["BossGroupFilter" .. startIndex].GroupsFilter

                local groupID = activityInfo.groupFinderActivityGroupID

                if(activityFilter) then
                    activityFilter.groupID = groupID
                    local groupInfo = miog.GetGroupInfo(groupID)

                    activityFilter.Background:SetTexture(activityInfo.buttonImage2)
                    activityFilter.Text:SetText(groupInfo and groupInfo.abbreviatedName or WrapTextInColorCode(groupID, RED_FONT_COLOR:GenerateHexColor()))
                    
                    local activitySetting = miog.Config:GetConfig(primaryFilterString .. ".groups." .. groupID .. ".enabled")

                    if(activitySetting ~= nil) then
                        activityFilter:SetStatus(activitySetting)

                    end

                    activityFilter:Show()

                end

                local bossFilterList = activeGrid["BossGroupFilter" .. startIndex]

                if(bossFilterList) then
                    bossFilterList.groupID = groupID

                    local numOfBosses

                    if(activityInfo.bosses) then
                        for k, v in ipairs(activityInfo.bosses) do
                            local frame = bossFilterList["BossFilter" .. startIndex]

                            if(frame) then
                                SetPortraitTextureFromCreatureDisplayID(frame.Icon, v.creatureDisplayInfoID)
                                frame.name = v.name
                                frame.altName = v.altName

                                local parentSetting = miog.Config:GetConfig(primaryFilterString .. ".groups." .. groupID .. ".bosses")
                                
                                if(parentSetting ~= nil) then
                                    for childIndex, childInfo in pairs(parentSetting) do
                                        if(v.name == childInfo.name) then
                                            frame:SetStatus(v.state)

                                        end
                                    end
                                end

                                frame:Show()

                            end
                        end

                        numOfBosses = #activityInfo.bosses

                    else
                        numOfBosses = 0

                    end

                    for i = numOfBosses + 1, 16, 1 do
                        local frame = bossFilterList["BossFilter" .. i]

                        if(frame) then
                            frame:Hide()

                        end
                    end
                end
            end

            offset = offset + 1

        elseif(isArena) then
            local activities = C_LFGList.GetAvailableActivities(activeCategoryID, groupID, LFGListFrame.SearchPanel.filters or LFGListFrame.SearchPanel.preferredFilters or 0)

            for k, activityID in ipairs(activities) do
                local activityInfo = miog.GetActivityInfo(activityID)

                if(activityInfo) then
                    local customActivityInfo = miog.GetCustomActivityInfo(activityID)

                    local activityFilter = activeGrid["ActivityFilter" .. k]

                    if(activityFilter) then
                        activityFilter.groupID = activityID
                        activityFilter.Background:SetTexture(activityInfo.buttonImage2)
                        activityFilter.Text:SetText(customActivityInfo and customActivityInfo.abbreviatedName or WrapTextInColorCode(activityID, RED_FONT_COLOR:GenerateHexColor()))
                        
                        local activitySetting = miog.Config:GetConfig(primaryFilterString .. ".groups." .. activityID .. ".enabled")

                        if(activitySetting ~= nil) then
                            activityFilter:SetStatus(activitySetting)

                        end

                        activityFilter:Show()
                    end

                    offset = offset + 1
                end
            end
        end

        local numOfActivities = #sortedTable + offset

        for i = numOfActivities + 1, 12, 1 do
            local activityFilter = activeGrid["ActivityFilter" .. i]

            if(activityFilter) then
                activityFilter:Hide()

            end

            local bossFilterList = activeGrid["BossGroupFilter" .. i]

            if(bossFilterList) then
                bossFilterList:Hide()

            end
        end

        activeGrid:SetHeight(ceil(numOfActivities / 4) * 32)
    end

    self:MarkDirty()
end

function MIOG_FilterPanelMixin:SetupSpinnerFilter(baseFrame, baseString, min, max)
    baseFrame.CheckboxFilter.CheckButton:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. "." .. baseString .. ".enabled", checked)

        self:CallActiveManagerCallback()
    end)

    baseFrame:SetDualMinMaxValues(min or 0, max or 40)

    baseFrame:SetSettingCallback(
        function(value)
            local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
            miog.Config:SetConfig(primaryFilterString .. "." .. baseString .. ".min", value, true)
            self:CallActiveManagerCallback()

        end,
        function(value)
            local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
            miog.Config:SetConfig(primaryFilterString .. "." .. baseString .. ".max", value, true)
            self:CallActiveManagerCallback()
    
        end
    )
end

function MIOG_FilterPanelMixin:SetupRoleFilter(baseFrame, baseString, min, max)
    self:SetupSpinnerFilter(baseFrame, baseString, min, max)

    baseFrame.ConnectorBox:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. "." .. baseString .. ".connected", checked, true)

        self:CallActiveManagerCallback()
    end)
end

function MIOG_FilterPanelMixin:OnLoad()
    miog.FilterPanel = self

    MIOG_TabulatorParentMixin.OnLoad(self)

    self:AddTabulatorChildren(
        self.Tank.MinimumSpinner.NumericInputBox, self.Tank.MaximumSpinner.NumericInputBox,
        self.Healer.MinimumSpinner.NumericInputBox, self.Healer.MaximumSpinner.NumericInputBox,
        self.Damager.MinimumSpinner.NumericInputBox, self.Damager.MaximumSpinner.NumericInputBox,
        self.Rating.MinimumSpinner.NumericInputBox, self.Rating.MaximumSpinner.NumericInputBox,
        self.Progress.MinimumSpinner.NumericInputBox, self.Progress.MaximumSpinner.NumericInputBox
    )

    miog.initAndAddGrayBorder(self, 1)

    local orderedSpecList = {}
    
    for classID = 1, GetNumClasses(), 1 do
        orderedSpecList[classID] = {}

        for specIndex = 1, C_SpecializationInfo.GetNumSpecializationsForClassID(classID), 1 do
            local id, name, description, icon, role, recommended, allowedForBoost, masterySpell1, masterySpell2 = GetSpecializationInfoForClassID(classID, specIndex)

            tinsert(orderedSpecList[classID], {specID = id, role = role, icon = icon})
        end

        table.sort(orderedSpecList[classID], sortByRoleAndSpec)
    end
    
    for classID = 1, GetNumClasses(), 1 do
        local classContainer = self["Class" .. classID]

        if(classContainer) then
            local numOfSpecs = C_SpecializationInfo.GetNumSpecializationsForClassID(classID)
            local classInfo = C_CreatureInfo.GetClassInfo(classID)
			local r, g, b = GetClassColor(classInfo.classFile)

            local classFrame = classContainer.Class
            classFrame.classID = classID
            classFrame.Icon:SetAtlas(GetClassAtlas(classInfo.classFile))
            classFrame.CheckButton:SetScript("OnClick", function(selfButton)
                local checked = selfButton:GetChecked()

			    selfButton:GetParent():GetParent().Background:SetColorTexture(r, g, b, (checked and 0.5 or 0.05))

                for i = 1, numOfSpecs, 1 do
                    local specFrame = classContainer["Spec" .. i]
                    specFrame.CheckButton:SetEnabled(checked)

                end

                local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
                miog.Config:SetConfig(primaryFilterString .. ".classes." .. classID, checked)

                if(self:CanSaveToAdvancedFilter()) then
                    self:SaveToAdvancedFilter()

                end
                
                self:CallActiveManagerCallback()
            end)
            classFrame.CheckButton:SetChecked(true)

		    classContainer.Border:SetColorTexture(r, g, b, 0.25)
			classContainer.Background:SetColorTexture(r, g, b, 0.5)

            for specIndex, data in ipairs(orderedSpecList[classID]) do
                local specFrame = classContainer["Spec" .. specIndex]
                specFrame.specID = data.specID
                specFrame.CheckButton:SetScript("OnClick", function(selfButton)
                    local checked = selfButton:GetChecked()
                    local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
                    miog.Config:SetConfig(primaryFilterString .. ".specs." .. data.specID, checked)

                    self:CallActiveManagerCallback()
                end)
                specFrame.Icon:SetTexture(data.icon)
                specFrame.CheckButton:SetChecked(true)
                specFrame:Show()
            end
        end
    end

    self.GroupFit.CheckButton:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. ".groupFit", checked)

        self:CallActiveManagerCallback()

    end)

    self.RessFit.CheckButton:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. ".ressFit", checked)

        self:CallActiveManagerCallback()
    end)

    self.HideHardDeclines.CheckButton:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. ".hideHardDeclines", checked)

        self:CallActiveManagerCallback()
    end)

    self:SetupRoleFilter(self.Tank, "tank")
    self:SetupRoleFilter(self.Healer, "healer")
    self:SetupRoleFilter(self.Damager, "damager")
    self:SetupSpinnerFilter(self.Rating, "rating", nil, 9999)
    self:SetupSpinnerFilter(self.Progress, "progress", nil, 20)

    self.GroupsCheck.CheckButton:SetScript("OnClick", function(selfButton)
        local checked = selfButton:GetChecked()
        local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
        miog.Config:SetConfig(primaryFilterString .. ".groups.enabled", checked)

        self:CallActiveManagerCallback()
    end)
   
    for i = 1, 12, 1 do
        local frame = self.GroupsGrid["ActivityFilter" .. i]

        frame:SetScript("PostClick", function(selfButton)
            local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
            miog.Config:SetConfig(primaryFilterString .. ".groups." .. selfButton.groupID .. ".enabled", selfButton.isEnabled)

            self:CallActiveManagerCallback()

        end)
    end
   
    for i = 1, 12, 1 do
        local bossGroup = self.BossGrid["BossGroupFilter" .. i]

        bossGroup.GroupsFilter:SetScript("PostClick", function(selfButton)
            local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
            miog.Config:SetConfig(primaryFilterString .. ".groups." .. bossGroup.groupID .. ".enabled", selfButton.isEnabled)
            self:CallActiveManagerCallback()

        end)

        for k = 1, 16, 1 do
            bossGroup["BossFilter" .. k]:SetScript("PostClick", function(selfButton)
                local primaryFilterString, activeCategoryID, activeFilterManager = self:GetActiveFilterInfo()
                miog.Config:SetConfig(primaryFilterString .. ".groups." .. bossGroup.groupID .. ".bosses." .. k .. ".state", selfButton.state)
                miog.Config:SetConfig(primaryFilterString .. ".groups." .. bossGroup.groupID .. ".bosses." .. k .. ".name", selfButton.name)
                miog.Config:SetConfig(primaryFilterString .. ".groups." .. bossGroup.groupID .. ".bosses." .. k .. ".altName", selfButton.altName)
                self:CallActiveManagerCallback()

            end)

        end
    end
end

function MIOG_FilterPanelMixin:OnShow()
	self.BossGrid:MarkDirty()
	self.GroupsGrid:MarkDirty()
    self:MarkDirty()

end

function MIOG_FilterPanelMixin:OnEvent()
    
end





MIOG_FilterPanelCheckboxFilterMixin = {}

function MIOG_FilterPanelCheckboxFilterMixin:OnLoad()
    if(self.textValue) then
        self.Text:SetText(self.textValue)

    end
end





MIOG_FilterPanelDualSpinnerFilterMixin = {}

function MIOG_FilterPanelDualSpinnerFilterMixin:OnLoad()
    if(self.textValue) then
        self.CheckboxFilter.Text:SetText(self.textValue)

    end

    if(self.textValue2) then
        self.CheckboxFilter.Text:SetText(self.CheckboxFilter.Text:GetText() .. " " .. self.textValue2)

    end

    self.MinimumSpinner:SetCallback(function()
        local minimumSpinnerValue = self.MinimumSpinner:GetValue()

        if(self.MaximumSpinner:GetValue() and self.MaximumSpinner:GetValue() < minimumSpinnerValue) then
            self.MaximumSpinner:SetValue(minimumSpinnerValue)

        end
    end)

    self.MaximumSpinner:SetCallback(function()
        local maximumSpinnerValue = self.MaximumSpinner:GetValue()

        if(self.MinimumSpinner:GetValue() and self.MinimumSpinner:GetValue() > maximumSpinnerValue) then
            self.MinimumSpinner:SetValue(maximumSpinnerValue)

        end
    end)

end

function MIOG_FilterPanelDualSpinnerFilterMixin:SetDualValues(valueA, valueB)
    self.MinimumSpinner:SetValue(valueA)
    self.MaximumSpinner:SetValue(valueB)

end

function MIOG_FilterPanelDualSpinnerFilterMixin:SetDualMinMaxValues(min, max)
    self.MinimumSpinner:SetMinMaxValues(min, max)
    self.MaximumSpinner:SetMinMaxValues(min, max)

end

function MIOG_FilterPanelDualSpinnerFilterMixin:SetSettingCallback(funcA, funcB)
    self.MinimumSpinner:SetSettingCallback(funcA)
    self.MaximumSpinner:SetSettingCallback(funcB)

end


MIOG_FilterPanelNumericSpinnerMixin = {}

function MIOG_FilterPanelNumericSpinnerMixin:SetFontSize(fontSize)
    local name, height, flags = self.NumericInputBox:GetFont()

    self.NumericInputBox:SetFont(name, fontSize, flags)

end

function MIOG_FilterPanelNumericSpinnerMixin:DecreaseFontSize(decrementValue)
    local name, height, flags = self.NumericInputBox:GetFont()

    self.NumericInputBox:SetFont(name, height - decrementValue, flags)

end

function MIOG_FilterPanelNumericSpinnerMixin:IncreaseFontSize(incrementValue)
    local name, height, flags = self.NumericInputBox:GetFont()

    self.NumericInputBox:SetFont(name, height + incrementValue, flags)

end

function MIOG_FilterPanelNumericSpinnerMixin:SetSettingCallback(settingCallback)
    self.settingCallback = settingCallback

end

function MIOG_FilterPanelNumericSpinnerMixin:OnLoad()
    self.value = 0
    self.isEnabled = true

    local height = self:GetHeight()
    self.NumericInputBox.Left:SetHeight(height)
    self.NumericInputBox.Middle:SetHeight(height)
    self.NumericInputBox.Right:SetHeight(height)
    self.NumericInputBox:SetJustifyH("CENTER")
    self.NumericInputBox:SetTextInsets(0, 5, 0, 0)
    self:SetFontSize(height - 4)

    self.NumericInputBox:SetScript("OnTextChanged", function(box, perInput)
        if(perInput) then
	        box:GetParent():SetValue(tonumber(box:GetText()))

        end
    end)

    self.DecrementButton:SetScript("OnClick", function(button)
	    button:GetParent():Decrement()

    end)

    self.IncrementButton:SetScript("OnClick", function(button)
	    button:GetParent():Increment()
        
    end)

end

function MIOG_FilterPanelNumericSpinnerMixin:SetMinMaxValues(min, max)
	if self.min ~= min or self.max ~= max then
		self.min = min
		self.max = max

        local width = math.max(24, strlen(tostring(self.max)) * 10)

        self.NumericInputBox:SetWidth(width)
        self:SetWidth(36 + width)

	end
end

function MIOG_FilterPanelNumericSpinnerMixin:SetEnabled(enable)
	self.IncrementButton:SetEnabled(enable)
	self.DecrementButton:SetEnabled(enable)

    self.isEnabled = enable
end

function MIOG_FilterPanelNumericSpinnerMixin:IsEnabled()
    return self.isEnabled

end

function MIOG_FilterPanelNumericSpinnerMixin:Enable()
	self:SetEnabled(true)

end

function MIOG_FilterPanelNumericSpinnerMixin:Disable()
	self:SetEnabled(false)

end

function MIOG_FilterPanelNumericSpinnerMixin:ClearFocus()
    self.EditBox:ClearFocus()

end

function MIOG_FilterPanelNumericSpinnerMixin:SetValue(value)
    local newValue

    if(value) then
        newValue = Clamp(value, self.min or -math.huge, self.max or math.huge)
        self.NumericInputBox:SetNumber(newValue)

    else
        newValue = value
        
    end

    self.value = newValue

    if(self.settingCallback) then
        self.settingCallback(newValue)

    end
end

function MIOG_FilterPanelNumericSpinnerMixin:GetValue(value)
	return self.value

end

function MIOG_FilterPanelNumericSpinnerMixin:SetCallback(func)
    self.callback = func

end

function MIOG_FilterPanelNumericSpinnerMixin:TriggerCallback()
    if(self.callback) then
        self.callback()

    end
end

function MIOG_FilterPanelNumericSpinnerMixin:Increment(specificValue)
    if(self:GetValue()) then
        self:SetValue(self:GetValue() + (specificValue or 1))

    else
        self:SetValue(1)

    end

    self:TriggerCallback()
end

function MIOG_FilterPanelNumericSpinnerMixin:Decrement(specificValue)
    if(self:GetValue()) then
        self:SetValue(self:GetValue() - (specificValue or 1))

    else
        self:SetValue(0)

    end

    self:TriggerCallback()

end




MIOG_FilterPanelRoleFilterMixin = {}

function MIOG_FilterPanelRoleFilterMixin:OnLoad()
    MIOG_FilterPanelDualSpinnerFilterMixin.OnLoad(self)

    self.ConnectorBox:ClearAllPoints()
    self.ConnectorBox:SetPoint("LEFT", self.CheckboxFilter.CheckButton, "RIGHT", 3, 0)

    self.CheckboxFilter.Text:ClearAllPoints()
    self.CheckboxFilter.Text:SetPoint("LEFT", self.ConnectorBox, "RIGHT", 4, 0)

end






MIOG_FilterPanelGroupsGridMixin = {}

function MIOG_FilterPanelGroupsGridMixin:OnLoad()

end




MIOG_FilterPanelGroupsGridFilterMixin = {}

function MIOG_FilterPanelGroupsGridFilterMixin:OnLoad()
    local visualTable = {
        edgeFile="Interface\\ChatFrame\\ChatFrameBackground",
        edgeSize =  1,
    }

    self.isEnabled = true
    
	self:SetBackdrop(visualTable)
    self:RefreshStatus()
    
end

function MIOG_FilterPanelGroupsGridFilterMixin:RefreshStatus()
    local isDisabled = self.isEnabled == false

    if(self.Background:GetTexture()) then
        self.Background:SetDesaturated(isDisabled)

    end

    if(isDisabled) then
        self:SetBackdropBorderColor(RED_FONT_COLOR:GetRGBA())

    else
        self:SetBackdropBorderColor(GREEN_FONT_COLOR:GetRGBA())

    end
end

function MIOG_FilterPanelGroupsGridFilterMixin:ToggleStatus()
    self.isEnabled = not self.isEnabled

    self:RefreshStatus()
end


function MIOG_FilterPanelGroupsGridFilterMixin:SetStatus(bool)
    self.isEnabled = bool

    self:RefreshStatus()
end





MIOG_FilterPanelBossGridBossFilterMixin = {}

function MIOG_FilterPanelBossGridBossFilterMixin:OnLoad()
    self.isEnabled = false
    self.state = 0
    
    self:RefreshStatus()

end

function MIOG_FilterPanelBossGridBossFilterMixin:RefreshStatus()
    if(self.Icon:GetTexture()) then
        self.Icon:SetDesaturated(not self.isEnabled)

    end

    if(self.state == 2) then
        self.Border:SetColorTexture(RED_FONT_COLOR:GetRGBA())

    elseif(self.state == 1) then
        self.Border:SetColorTexture(GREEN_FONT_COLOR:GetRGBA())

    else
        self.Border:SetColorTexture(GRAY_FONT_COLOR:GetRGBA())

    end
end

function MIOG_FilterPanelBossGridBossFilterMixin:ResetStatus()
    self:SetStatus(0)

end

function MIOG_FilterPanelBossGridBossFilterMixin:OnClick(button)
    if(button == "LeftButton") then
        local newState = self.state == 1 and 2 or self.state == 2 and 0 or 1

        self:SetStatus(newState)

    else
        self:ResetStatus()

    end
end

function MIOG_FilterPanelBossGridBossFilterMixin:SetStatus(state)
    self.state = state or 0
    self.isEnabled = self.state ~= 0

    self:RefreshStatus()
end

function MIOG_FilterPanelBossGridBossFilterMixin:OnEnter()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.name)
    GameTooltip:AddLine(self.altName)
    GameTooltip:Show()
end