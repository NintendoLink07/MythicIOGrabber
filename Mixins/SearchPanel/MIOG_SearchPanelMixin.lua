local addonName, miog = ...

MIOG_SearchPanelMixin = {}

local _, playerClassID = UnitClassBase("player")

local queueSort = false

local treeDataProvider = CreateTreeDataProvider()

local function GetSelectedCategoryFilters()
    return LFGListFrame.SearchPanel.filters
    
end

local function GetSelectedCategoryID()
    return LFGListFrame.SearchPanel.categoryID

end

local roleRemainingKeyLookup = {
	["TANK"] = "TANK_REMAINING",
	["HEALER"] = "HEALER_REMAINING",
	["DAMAGER"] = "DAMAGER_REMAINING",
}

local function HasRemainingSlotsForBattleResurrection(resultID)
	local roles = C_LFGList.GetSearchResultMemberCounts(resultID)

	--check if br is already in group
	if(roles) then
		for fileName, v in pairs(roles) do
			if((fileName == "PALADIN" or fileName == "DEATHKNIGHT" or fileName == "WARLOCK" or fileName == "DRUID") and v > 0) then
				return true

			end
		end
	end

    --check if own group has one
	local numOfMembers = GetNumGroupMembers()

    if(numOfMembers > 0) then
		for groupIndex = 1, numOfMembers, 1 do
			local _, _, _, _, _, fileName = GetRaidRosterInfo(groupIndex) --ONLY WORKS WHEN IN GROUP

			if(fileName == "PALADIN" or fileName == "DEATHKNIGHT" or fileName == "WARLOCK" or fileName == "DRUID") then
				return true

			end
		end
    elseif(playerClassID == 2 or playerClassID == 6 or playerClassID == 9 or playerClassID == 11) then
		return true

	end

	return false
end

local function HasRemainingSlotsForLocalPlayerRole(resultID) -- LFGList.lua local function HasRemainingSlotsForLocalPlayerRole(lfgresultID)
	local roles = C_LFGList.GetSearchResultMemberCounts(resultID)

	local roleCount = {
		["TANK"] = 0,
		["HEALER"] = 0,
		["DAMAGER"] = 0,
	}

	if roles then
		local numOfMembers = GetNumGroupMembers()
		if(numOfMembers > 0) then
			for groupIndex = 1, numOfMembers, 1 do
				local _, _, _, _, _, _, _, _, _, _, _, combatRole = GetRaidRosterInfo(groupIndex) --ONLY WORKS WHEN IN GROUP

				if combatRole then
					local remainingRoleKey = roleRemainingKeyLookup[combatRole]
					if remainingRoleKey then
						if roles[remainingRoleKey] == roleCount[combatRole] then
							return false

						else
							roleCount[combatRole] = roleCount[combatRole] + 1

						end
					end
				end
			end

			return true
		else
			local playerRole = GetSpecializationRole(GetSpecialization())
			if playerRole then
				local remainingRoleKey = roleRemainingKeyLookup[playerRole]
				if remainingRoleKey then
					return (roles[remainingRoleKey] or 0) > 0

				end
			end
		end
	end

	return false
end



local function HasRemainingSlotsForBloodlust(resultID, playerSpaceLeft)
	local roles = C_LFGList.GetSearchResultMemberCounts(resultID)

	if(roles) then
		for fileName, v in pairs(roles) do
			if((fileName == "HUNTER" or fileName == "SHAMAN" or fileName == "MAGE" or fileName == "EVOKER") and v > 0) then
				return true

			end
		end
	end

	local numOfMembers = GetNumGroupMembers()

	if(numOfMembers > 0) then
		for groupIndex = 1, numOfMembers, 1 do
			local _, _, _, _, _, fileName = GetRaidRosterInfo(groupIndex) --ONLY WORKS WHEN IN GROUP

			if(fileName == "HUNTER" or fileName == "SHAMAN" or fileName == "MAGE" or fileName == "EVOKER") then
				return true

			end
		end
    elseif(playerClassID == 2 or playerClassID == 6 or playerClassID == 9 or playerClassID == 11) then
		return true

	end

	return false
end

local function checkRange(count, minVal, maxVal)
    -- If no count or invalid data, treat as not passing unless specified
    if not count then return false end
    
    local passesMin = true
    local passesMax = true
    
    if minVal ~= nil and minVal ~= "" then
        passesMin = (count >= tonumber(minVal))
    end
    
    if maxVal ~= nil and maxVal ~= "" then
        passesMax = (count <= tonumber(maxVal))
    end
    
    return passesMin and passesMax
end

local function validateRoleFilters(data, roleCountTable)
    -- data structure example:
    -- {
    --     tanks = { count = 2, min = 2, max = nil, enabled = true, connected = true },
    --     healers = { count = 1, min = 1, max = 2, enabled = true, connected = true },
    --     damagers = { count = 3, min = 2, max = 5, enabled = true, connected = false }
    -- }

    local connectedPasses = {}
    local connectedAny = false
    
    -- Evaluate each role
    for roleName, role in pairs(data) do
        if role.enabled then
            local isOk = checkRange(roleCountTable[roleName], role.min, role.max)
            
            if role.connected then
                connectedAny = true
                if isOk then
                    table.insert(connectedPasses, true)
                end
            else
                -- If it's enabled but NOT connected, it must pass on its own independently
                if not isOk then
                    return false -- Independent check failed
                end
            end
        end
    end
    
    -- If there are connected filters, AT LEAST ONE of them must pass
    if connectedAny then
        if #connectedPasses == 0 then
            return false -- None of the connected filters passed
        end
    end
    
    return true
end

local function IsHardDeclined(partyGUID)
    return LFGListFrame.declines and LFGListFrame.declines[partyGUID]

end

local function checkResultIDForFilters(resultID)
    local specificFilters = miog.FilterPanel:GetSpecificMIOGFilters("SearchPanel")
    local categoryID = GetSelectedCategoryID()
    local categoryFilters = specificFilters and specificFilters[categoryID][LFGListFrame.SearchPanel.filters]

    if(categoryFilters) then
        local searchResultInfo = miog.GetSecureSearchResultInfo(resultID)
        
        if(searchResultInfo) then
            local _, appStatus = C_LFGList.GetApplicationInfo(resultID)
            
            if(appStatus == "applied" or appStatus == "invited") then
                return true

            end

            local roles = {
                ["TANK"] = 0,
                ["HEALER"] = 0,
                ["DAMAGER"] = 0,
            }

            for memberIndex = 1, searchResultInfo.numMembers, 1 do
                local memberInfo = miog.GetSecureSearchResultPlayerInfo(resultID, memberIndex)
                local classID = miog.GetClassIDFromFilename(memberInfo.classFilename)

                if(classID) then
                    if(memberInfo.assignedRole) then
                        roles[memberInfo.assignedRole] = roles[memberInfo.assignedRole] + 1

                    end

                    if(categoryFilters.classes and categoryFilters.classes[classID] == false) then
                        return false

                    end

                    local specID = memberInfo.specName and miog.GetSpecIDForLocalizedSpecNameAndClassFileName(memberInfo.specName, memberInfo.classFilename)

                    if(categoryFilters.specs and specID and categoryFilters.specs[specID] == false) then
                        return false

                    end
                end
            end

            if(categoryFilters.groupFit and not HasRemainingSlotsForLocalPlayerRole(resultID)
            or categoryFilters.ressFit and not HasRemainingSlotsForBattleResurrection(resultID)
            or categoryFilters.lustFit and not HasRemainingSlotsForBloodlust(resultID)
            or categoryFilters.hideHardDeclines and IsHardDeclined(searchResultInfo.partyGUID)) then
                return false

            end

            if(not validateRoleFilters({
                ["TANK"] = categoryFilters.tank,
                ["HEALER"] = categoryFilters.healer,
                ["DAMAGER"] = categoryFilters.damager,}, roles)) then
                return false

            end

            if(categoryFilters.rating and categoryFilters.rating.enabled) then
                local score = (searchResultInfo.leaderOverallDungeonScore or 0)

                if(categoryFilters.rating.min and categoryFilters.rating.min > score) then
                    return false

                end
                
                if(categoryFilters.rating.max and categoryFilters.rating.max < score) then
                    return false

                end
            end

            if(categoryFilters.progress and categoryFilters.progress.enabled) then
                local progress = miog.GetRaidProgress(searchResultInfo.leaderName)

                if(progress) then
                    local seasonID = C_MythicPlus.GetCurrentSeason()
                    local kills = progress.ordered and progress.ordered[1].kills or 0

                    if(categoryFilters.progress.min and categoryFilters.progress.min > kills) then
                        return false

                    end
                    
                    if(categoryFilters.progress.max and categoryFilters.progress.max < kills) then
                        return false

                    end
                else
                    return false

                end
            end

            if(categoryFilters.groups and categoryFilters.groups.enabled) then
                if(categoryID ~= 4) then
                    local activityInfo = miog.GetActivityInfo(searchResultInfo.activityIDs[1])
                    local groupsInfo = categoryFilters.groups[activityInfo.groupFinderActivityGroupID]
                    
                    if(activityInfo and groupsInfo) then
                        if(groupsInfo.enabled == false) then
                            return false

                        end

                        if(categoryID == 3 and groupsInfo.bosses) then
                            local encounterData = C_LFGList.GetSearchResultEncounterInfo(resultID)

                            local keyTable = {}

                            if(encounterData) then
                                for _, v in pairs(encounterData) do
                                    keyTable[v] = true

                                end
                            end

                            for _, bossInfo in pairs(groupsInfo.bosses) do
                                if(bossInfo.state == 2 and (not encounterData or (not keyTable[bossInfo.name] and not keyTable[bossInfo.altName]))) then
                                    return false

                                elseif(bossInfo.state == 1 and encounterData and (keyTable[bossInfo.name] or keyTable[bossInfo.altName])) then
                                    return false
                                end
                            end
                        end
                    end
                else
                    if(categoryFilters.groups[searchResultInfo.activityIDs[1]].enabled == false) then
                        return false

                    end
                end
            end
        end
    end

    return true
end

local function getElementDataForResultID(resultID)
    local searchResultInfo = miog.GetSecureSearchResultInfo(resultID)

    if(searchResultInfo) then
        local _, appStatus = C_LFGList.GetApplicationInfo(resultID)
        local isApplied = appStatus == "applied"

        local activityInfo = miog.GetActivityInfo(searchResultInfo.activityIDs[1])
        local categoryID = activityInfo.categoryID
        local isDungeon = categoryID == 2
        local isRaid = categoryID == 3
        local isPvp = categoryID == 4 or categoryID == 9
            
        local template, rating1, rating2, ratingData

        if isDungeon then
            template = "MIOG_SearchPanelSearchResultDungeonsFrameTemplate"
            rating1 = searchResultInfo.leaderOverallDungeonScore or 0
            rating2 = searchResultInfo.leaderDungeonScoreInfo and searchResultInfo.leaderDungeonScoreInfo[1] and searchResultInfo.leaderDungeonScoreInfo[1].bestRunLevel or 0

        elseif isRaid then
            template = "MIOG_SearchPanelSearchResultRaidsFrameTemplate"

            rating1, rating2 = 0, 0
            raidingData = miog.GetRaidProgress(searchResultInfo.leaderName)

            if(raidingData) then
                local seasonID = C_MythicPlus.GetCurrentSeason()
                local entries = raidingData.ordered

                if entries then
                    if entries[1] then
                        rating1 = entries[1].weight
                        if entries[2] then
                            rating2 = entries[2].weight
                        end
                    elseif entries[2] then
                        rating1 = entries[2].weight
                    end
                end
            end

        elseif categoryID == 121 then
            template = "MIOG_SearchPanelSearchResultDelvesFrameTemplate"

        elseif categoryID == 4 then
            template = activityInfo.maxNumPlayers == 2 and "MIOG_SearchPanelSearchResult2ManFrameTemplate" or "MIOG_SearchPanelSearchResult3ManFrameTemplate"

        elseif categoryID == 9 then
            template = "MIOG_SearchPanelSearchResult10ManFrameTemplate"

        else
            --template = (activityInfo.maxNumPlayers > 5 or activityInfo.maxNumPlayers == 0) and "MIOG_SearchPanelSearchResultLargeGroupFrameTemplate" or "MIOG_SearchPanelSearchResultSmallGroupFrameTemplate"
            template = "MIOG_SearchPanelSearchResultClassListFrameTemplate"

        end

        return {
            template = template or "MIOG_SearchPanelSearchResultFrameTemplate",
            resultID = resultID,
            leaderName = searchResultInfo.leaderName,
            activityName = activityInfo.abbreviatedName or activityInfo.fullName,
            rating1 = rating1,
            rating2 = rating2,
            raidingData = raidingData,
            applied = isApplied,
        }
    end

end

local alreadyRefreshOnce = false
local timer

function MIOG_SearchPanelMixin:RegisterAllEvents()
    self:RegisterEvent("LFG_LIST_SEARCH_RESULTS_RECEIVED")
    self:RegisterEvent("LFG_LIST_SEARCH_RESULT_UPDATED")
    self:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")
    self:RegisterEvent("LFG_LIST_SEARCH_FAILED")
    
end

function MIOG_SearchPanelMixin:RefreshSortComparator()
    local configTable = self.SortBar:GetActiveSort()
    
    if(configTable) then
        local activeRules = {}
        for k, v in pairs(configTable) do
            if type(v) == "table" and v.order and v.order > 0 then
                table.insert(activeRules, v)
            end
        end

        -- Sort the rules by their priority index (1, 2, 3...) ONCE
        table.sort(activeRules, function(a, b) return a.order < b.order end)

        treeDataProvider:SetSortComparator(function(nodeA, nodeB)
            local dataA = nodeA:GetData()
            local dataB = nodeB:GetData()

            if(dataA.applied ~= dataB.applied) then
                return dataA.applied
            end


            -- Loop through the pre-cached rules (fast & lightweight)
            for _, rule in ipairs(activeRules) do
                local colName = rule.id -- e.g., "rating", "name"

                local valA = dataA[colName]
                local valB = dataB[colName]

                if valA ~= valB then
                    if valA == nil then return false end
                    if valB == nil then return true end

                    if rule.step == 1 then
                        return valA > valB

                    elseif rule.step == 2 then
                        return valA < valB

                    end
                end
            end

            return dataA.resultID < dataB.resultID
        end, true)
    end
end

function MIOG_SearchPanelMixin:SearchCallback(simulateMouseclick)
    if(simulateMouseclick) then
        local panel = LFGListFrame.SearchPanel
        C_LFGList.Search(panel.categoryID, panel.baseFilters, panel.filters, nil, true, panel.categoryID == 2 and C_LFGList.GetAdvancedFilter() or nil) --activityIDTable

    else
        self:Refresh()

    end
end

function MIOG_SearchPanelMixin:HasNewInfo(resultID)
    local existingElementData = treeDataProvider:FindElementDataByPredicate(function(node)
        local data = node:GetData()
        return data.resultID == resultID

    end, true)

    if(not existingElementData) then
        return false

    end

    local searchResultInfo = miog.GetSecureSearchResultInfo(resultID)

    if(searchResultInfo) then
        return existingElementData:GetData().rating1 ~= (searchResultInfo.leaderOverallDungeonScore or 0)

    end
end

function MIOG_SearchPanelMixin:Refresh()
    local numOfResults, resultList = C_LFGList.GetFilteredSearchResults()
    treeDataProvider = CreateTreeDataProvider()

    local resultTable = {}

    for i = 1, #resultList do
        local resultID = resultList[i]

        if(checkResultIDForFilters(resultID)) then
            tinsert(resultTable, getElementDataForResultID(resultID))

        end
    end

    local numOfFinishedResults = #resultTable
    local hasResults = numOfFinishedResults > 0

    if(hasResults) then
        for index = 1, numOfFinishedResults do
            local data = resultTable[index]

            local baseFrame = treeDataProvider:Insert(data)
            baseFrame:SetCollapsed(true)
            
        end
    end

    self.NoGroupsFound:SetShown(not hasResults)

    if(self.NoGroupsFound:IsShown()) then
        self.NoGroupsFound:SetText(LFG_LIST_NO_RESULTS_FOUND)

    end

    self:RefreshSortComparator()
    self.ScrollBox:SetDataProvider(treeDataProvider, ScrollBoxConstants.RetainScrollPosition)

    self.RefreshButtonGlow:Hide()
end

function MIOG_SearchPanelMixin:FindFrameByResultID(resultID)
    local frame = self.ScrollBox:FindFrameByPredicate(function(button, node)
        local data = node:GetData()
        return data.resultID == resultID

    end)

    return frame
end

function MIOG_SearchPanelMixin:OnEvent(event, ...)
    if(event == "LFG_LIST_SEARCH_RESULTS_RECEIVED") then
        if(alreadyRefreshOnce) then
            if(timer) then
                timer:Cancel()

            end

            self:Refresh()

            alreadyRefreshOnce = false
            
        else
            timer = C_Timer.NewTimer(0.5, function()
                self:Refresh()
                
            end)

            alreadyRefreshOnce = true

        end
    elseif(event == "LFG_LIST_SEARCH_RESULT_UPDATED") then
        local resultID = ...

        local frame = self:FindFrameByResultID(resultID)

        if(frame) then
            frame:Refresh()
            
        end

        if(self:HasNewInfo(resultID)) then
            self.RefreshButtonGlow:Show()

        end

    elseif(event == "LFG_LIST_APPLICATION_STATUS_UPDATED") then
        local resultID, newStatus, oldStatus = ...

        if(newStatus == "applied") then
            --self:Refresh()

        end

    elseif(event == "LFG_LIST_SEARCH_FAILED") then
        treeDataProvider:Flush()
        alreadyRefreshOnce = false

        self.NoGroupsFound:Show()
        self.NoGroupsFound:SetText(LFG_LIST_SEARCH_FAILED)

    end
end

function MIOG_SearchPanelMixin:HookSearchPanelElements()
    self.SearchingSpinner = LFGListFrame.SearchPanel.SearchingSpinner
    self.ScrollBox.NoResultsFound = LFGListFrame.SearchPanel.ScrollBox.NoResultsFound
    self.ScrollBox.StartGroupButton = LFGListFrame.SearchPanel.ScrollBox.StartGroupButton
    self.SignUpButton = LFGListFrame.SearchPanel.SignUpButton
    self.LeaverBadge = LFGListFrame.SearchPanel.LeaverBadge
    self.BackButton = LFGListFrame.SearchPanel.BackButton
    self.BackToGroupButton = LFGListFrame.SearchPanel.BackToGroupButton
    self.AutoCompleteFrame = LFGListFrame.SearchPanel.AutoCompleteFrame
    self.SearchBox = LFGListFrame.SearchPanel.SearchBox

    hooksecurefunc("LFGListSearchPanel_SetCategory", function(_, categoryID, filters, preferredFilters)
        self.categoryID = categoryID
        self.filters = filters
        self.preferredFilters = preferredFilters or 0
    
    end)
end

function MIOG_SearchPanelMixin:OnLoad()
    miog.SearchPanel = self

    miog.initAndAddGrayBorder(self, 1)
    miog.initAndAddGrayBorder(self.BorderFrame, 1)

	local view = CreateScrollBoxListTreeListView(2, 2, 1, 2, 3, 4)
    local function Initializer(frame, data)
        frame:Refresh()

	end

    view:SetElementFactory(function(factory, node)
        local data = node:GetData()
		factory(data.template, Initializer)

    end)

    self.ScrollBox:Init(view)

    self:HookSearchPanelElements()
    self:RegisterAllEvents()

    self.SortBar:SetCallback(function()
        self:SearchCallback(false)
    end)
    self.SortBar:SetConfigKey("searchPanel")
    self.SortBar:AddElements(
        {name = "Activity", id = "activityName"},
        {name = "Rating", id = "rating1"},
        {name = "Keylevel", id = "rating2"}
    )

    EventRegistry:RegisterCallback("Miog.SearchPanel.SelectResult", function(_, resultID)
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        
        local oldFrame = self:FindFrameByResultID(self.selectedResult)
        
        if(oldFrame) then
            self.selectedResult = nil
            oldFrame:UpdateVisuals()
            
        end 

        self.selectedResult = resultID

        local newFrame = self:FindFrameByResultID(self.selectedResult)
        
        if(newFrame) then
            newFrame:UpdateVisuals()
            
        end

        if(LFGListSearchPanelUtil_CanSelectResult(self.selectedResult)) then
            LFGListApplicationDialog_Show(LFGListApplicationDialog, self.selectedResult)
        end

    end, self)
end

function MIOG_SearchPanelMixin:OnShow()
	local searchBox = self.SearchBox
    searchBox:SetHeight(29)
	searchBox:ClearAllPoints()
    searchBox:SetParent(self)
	searchBox:SetPoint("TOPLEFT", 2, -2)
	searchBox:SetPoint("TOPRIGHT", -2, -2)
    searchBox:SetFrameStrata("HIGH")
    searchBox.Left:Hide()
    searchBox.Middle:Hide()
    searchBox.Right:Hide()

    local name, height, flags = searchBox.Instructions:GetFont()
    searchBox.Instructions:SetFont(name, 12, flags)
    searchBox.Instructions:ClearAllPoints()
    searchBox.Instructions:SetPoint("LEFT", 7, 0)
    searchBox.Instructions:SetPoint("RIGHT", -7, 0)
    searchBox:SetTextInsets(8, 0, 0, 0)
    searchBox:SetFont(name, 12, flags)

    local refreshButton = self.RefreshButton
    refreshButton:ClearAllPoints()
    refreshButton:SetPoint("TOPRIGHT", searchBox, "BOTTOMRIGHT", 0, -2)

    local sortBar = self.SortBar
    sortBar:ClearAllPoints()
    sortBar:SetPoint("TOPLEFT", searchBox, "BOTTOMLEFT", 0, -2)
    sortBar:SetPoint("TOPRIGHT", refreshButton, "TOPLEFT", 0, -2)
end








local function LFGListAdvancedFiltersActivitiesNoneChecked(enabled)
	return #enabled.activities == 0
end

local function LFGListAdvancedFiltersActivitiesAllChecked(enabled)
	local seasonGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.CurrentSeason, Enum.LFGListFilter.PvE))
	local expansionGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.CurrentExpansion, Enum.LFGListFilter.NotCurrentSeason, Enum.LFGListFilter.PvE))
	local timerunningGroups = {}
	if PlayerIsTimerunning() then
		timerunningGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.Timerunning, Enum.LFGListFilter.PvE))
	end
	
	return #enabled.activities == (#seasonGroups + #expansionGroups + #timerunningGroups)
end

local function LFGListAdvancedFiltersDifficultyNoneChecked(enabled)
	return not (enabled.difficultyNormal or enabled.difficultyHeroic or enabled.difficultyMythic or enabled.difficultyMythicPlus)
end

local function LFGListAdvancedFiltersDifficultyAllChecked(enabled)
	return enabled.difficultyNormal and enabled.difficultyHeroic and enabled.difficultyMythic and enabled.difficultyMythicPlus
end

local function LFGListAdvancedFiltersGeneralPlaystyleNoneChecked(enabled)
	return not (enabled.generalPlaystyle1 or enabled.generalPlaystyle2 or enabled.generalPlaystyle3 or enabled.generalPlaystyle4)
end

local function LFGListAdvancedFiltersGeneralPlaystyleAllChecked(enabled)
	return enabled.generalPlaystyle1 and enabled.generalPlaystyle2 and enabled.generalPlaystyle3 and enabled.generalPlaystyle4
end

--for activities, difficulties and general playstyle, none checked and all checked are equivalent. Although visually we want to show all checked as the default.
local function LFGListAdvancedFiltersIsDefault(enabled)
	return (LFGListAdvancedFiltersActivitiesNoneChecked(enabled) or LFGListAdvancedFiltersActivitiesAllChecked(enabled))
		and (LFGListAdvancedFiltersDifficultyNoneChecked(enabled) or LFGListAdvancedFiltersDifficultyAllChecked(enabled))
		and (LFGListAdvancedFiltersGeneralPlaystyleNoneChecked(enabled) or LFGListAdvancedFiltersGeneralPlaystyleAllChecked(enabled))
		and not (enabled.needsTank or enabled.needsHealer or enabled.needsDamage or enabled.needsMyClass or enabled.hasTank or enabled.hasHealer 
				or (enabled.minimumRating ~= 0))
end

local function LFGListAdvancedFiltersCheckAllDifficulties(enabled)
	enabled.difficultyNormal = true
	enabled.difficultyHeroic = true
	enabled.difficultyMythic = true
	enabled.difficultyMythicPlus = true
end

local function LFGListAdvancedFiltersCheckAllGeneralPlaystyles(enabled)
	enabled.generalPlaystyle1 = true
	enabled.generalPlaystyle2 = true
	enabled.generalPlaystyle3 = true
	enabled.generalPlaystyle4 = true
end

local function LFGListAdvancedFiltersCheckAllDungeons(enabled)
	local seasonGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.CurrentSeason, Enum.LFGListFilter.PvE))
	local expansionGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.CurrentExpansion, Enum.LFGListFilter.NotCurrentSeason, Enum.LFGListFilter.PvE))
	
	local allDungeons = {}

	tAppendAll(allDungeons, seasonGroups)
	tAppendAll(allDungeons, expansionGroups)

	if PlayerIsTimerunning() then
		local timerunningGroups = C_LFGList.GetAvailableActivityGroups(GROUP_FINDER_CATEGORY_ID_DUNGEONS, bit.bor(Enum.LFGListFilter.Timerunning, Enum.LFGListFilter.PvE))
		tAppendAll(allDungeons, timerunningGroups)
	end

	enabled.activities = allDungeons
end

local function EntryStillSatisfiesFilters(enabled, displayData, searchResultInfo)
	local _, classFilename = UnitClass("player")
	local infoTable = C_LFGList.GetActivityInfoTable(searchResultInfo.activityIDs[1])

	if enabled.needsTank and displayData["TANK"] ~= 0 then
		return false
	elseif enabled.needsHealer and displayData["HEALER"] ~= 0 then
		return false
	elseif enabled.needsDamage and displayData["DAMAGER"] >= 3 then
		return false
	elseif enabled.needsMyClass and displayData[classFilename] > 0 then
		return false
	elseif enabled.hasTank and displayData["TANK"] == 0 then
		return false
	elseif enabled.hasHealer and displayData["HEALER"] == 0 then
		return false
	elseif enabled.minimumRating > (searchResultInfo.leaderOverallDungeonScore or 0) then
		return false
	elseif #enabled.activities > 0 then
		local foundActivity = false
		for _, activityID in ipairs(enabled.activities) do
			if activityID == infoTable.groupFinderActivityGroupID then
				foundActivity = true
				break
			end
		end
		if not foundActivity then
			return false
		end
	end
	if not LFGListAdvancedFiltersDifficultyNoneChecked(enabled) then
		if (infoTable.isNormalActivity and not enabled.difficultyNormal)
			or (infoTable.isHeroicActivity and not enabled.difficultyHeroic) 
			or (infoTable.isMythicActivity and not enabled.difficultyMythic)
			or (infoTable.isMythicPlusActivity and not enabled.difficultyMythicPlus) then
			return false
		end
	end
	if not LFGListAdvancedFiltersGeneralPlaystyleNoneChecked(enabled) then
		if ((searchResultInfo.generalPlaystyle == Enum.LFGEntryGeneralPlaystyle.Learning) and not enabled.generalPlaystyle1)
			or ((searchResultInfo.generalPlaystyle == Enum.LFGEntryGeneralPlaystyle.FunRelaxed) and not enabled.generalPlaystyle2)
			or ((searchResultInfo.generalPlaystyle == Enum.LFGEntryGeneralPlaystyle.FunSerious) and not enabled.generalPlaystyle3)
			or ((searchResultInfo.generalPlaystyle == Enum.LFGEntryGeneralPlaystyle.Expert) and not enabled.generalPlaystyle4) then
			return false
		end
	end

	return true
end

MIOG_SearchPanelSearchResultFrameMixin = {}

function MIOG_SearchPanelSearchResultFrameMixin:UpdateVisuals()
    local data = self:GetData()

    if(data) then
        local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

        if(searchResultInfo) then
            local _, appStatus, pendingStatus = C_LFGList.GetApplicationInfo(searchResultInfo.searchResultID)
            self:UpdateStatusFrame(searchResultInfo, appStatus, pendingStatus)
            self:UpdateBackgroundShader(searchResultInfo, appStatus, pendingStatus)
        end
    end
end

function MIOG_SearchPanelSearchResultFrameMixin:OnLoad()
    miog.initAndAddGrayBorder(self, 1)

end

function MIOG_SearchPanelSearchResultFrameMixin:OnEnter()
    local data = self:GetData()

    if(data) then
        local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

        if(searchResultInfo) then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            LFGListUtil_SetSearchEntryTooltip(GameTooltip, data.resultID)

        end
    end
end

function MIOG_SearchPanelSearchResultFrameMixin:UpdateStatusFrame(searchResultInfo, appStatus, pendingStatus)
    self.Cancel:SetShown(appStatus == "applied")

    if searchResultInfo.isDelisted then
        self.StatusFrame.Text:SetText("DELISTED")

    elseif appStatus == "invited" then
        self.StatusFrame.Text:SetText("INVITED")

    elseif appStatus == "declined_full" then
        self.StatusFrame.Text:SetText("FULL")

    elseif appStatus == "declined" then
        self.StatusFrame.Text:SetText("APP DECLINED")

    elseif appStatus == "invitedeclined" then
        self.StatusFrame.Text:SetText("INVITE DECLINED")

    elseif appStatus == "cancelled" then
        self.StatusFrame.Text:SetText("CANCELLED")

    elseif appStatus == "timedout" then
        self.StatusFrame.Text:SetText("TIMEOUT")

    else
        self.StatusFrame:Hide()
        return false

    end

    self.StatusFrame:Show()

    return true
end

function MIOG_SearchPanelSearchResultFrameMixin:CheckForEligibility()
    --implement filter manager side
    return true

end

function MIOG_SearchPanelSearchResultFrameMixin:OnLeave()
    LFGListSearchEntry_OnLeave(self)
    

end


function MIOG_SearchPanelSearchResultFrameMixin:OnClick(button)
    local data = self:GetData()

    if(data) then
        local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

        if(searchResultInfo) then
            if(button == "RightButton") then
		        LFGListSearchEntry_CreateContextMenu(self)

            else
                EventRegistry:TriggerEvent("Miog.SearchPanel.SelectResult", data.resultID)

            end
        end
    end
end

function MIOG_SearchPanelSearchResultFrameMixin:ResetBackgroundShader()
    self.Attention:Hide()
    self.Background:SetVertexColor(1, 1, 1, 1)

end

function MIOG_SearchPanelSearchResultFrameMixin:SetBackgroundShader(color)
    self.Attention:SetVertexColor(color:GetRGBA())
    self.Background:SetVertexColor(color:GetRGBA())
    self.Attention:Show()

end

function MIOG_SearchPanelSearchResultFrameMixin:UpdateBackgroundShader(searchResultInfo, appStatus, pendingStatus)
	if searchResultInfo.isDelisted then
		self:ResetBackgroundShader()
		return
	end

	local resultID = searchResultInfo.searchResultID

	-- 1. Check if the entry is filtered out by advanced filters (Dungeons only)
	if LFGListFrame.CategorySelection.selectedCategory == GROUP_FINDER_CATEGORY_ID_DUNGEONS then
		if not EntryStillSatisfiesFilters(C_LFGList.GetAdvancedFilter(), C_LFGList.GetSearchResultMemberCounts(resultID), sKWearchResultInfo) then
			self:SetBackgroundShader(ORANGE_FONT_COLOR)
			return
		end
	end

	-- 2. Check if there's an active application (Green)
	local isAppFinished = LFGListUtil_IsStatusInactive(appStatus) or LFGListUtil_IsStatusInactive(pendingStatus)
	if (appStatus ~= "none" or pendingStatus) and not isAppFinished then
		self:SetBackgroundShader(GREEN_FONT_COLOR)
		return
	end

	-- 3. Check if the result is selected (Yellow)
	if miog.SearchPanel.selectedResult == resultID then
		self:SetBackgroundShader(YELLOW_FONT_COLOR)
		return
	end

	-- Default: No special background
	self:ResetBackgroundShader()
end

function MIOG_SearchPanelSearchResultFrameMixin:Refresh()
    local data = self:GetData()

    if(data) then
        local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

        if(searchResultInfo) then
            self.resultID = data.resultID

            local activityInfo = miog.GetActivityInfo(searchResultInfo.activityIDs[1])

            local declineData = LFGListFrame.declines and LFGListFrame.declines[searchResultInfo.partyGUID]
            local questTagInfo = searchResultInfo.questID and C_QuestLog.GetQuestTagInfo(searchResultInfo.questID)
            local questDesc = questTagInfo and questTagInfo.tagName
            local difficultyID = activityInfo.difficultyID ~= 0 and activityInfo.difficultyID
            local difficultyName = difficultyID and miog.ConvertDifficultyIDToShortName(difficultyID)

            local difficultyZoneText = difficultyName or questDesc

            local isDungeonCategory = activityInfo.categoryID == 2
            local isRaidCategory = activityInfo.categoryID == 3
            local isDelveCategory = activityInfo.categoryID == 121
            local isPVPCategory = activityInfo.categoryID == 4 or activityInfo.categoryID == 9

            local strings = {}

            if(searchResultInfo.isWarMode) then
                tinsert(strings, "|A:pvptalents-warmode-swords:12:12|a")

            end

            if(searchResultInfo.numBNetFriends > 0) then
                tinsert(strings, "|TInterface\\Addons\\MythicIOGrabber\\res\\infoIcons\\battlenetfriend.png:14|t")

            end

            if(searchResultInfo.numCharFriends > 0) then
                tinsert(strings, "|TInterface\\Addons\\MythicIOGrabber\\res\\infoIcons\\friend.png:14|t")

            end

            if(searchResultInfo.numGuildMates > 0) then
                tinsert(strings, "|TInterface\\Addons\\MythicIOGrabber\\res\\infoIcons\\guildmate.png:14|t")

            end

            tinsert(strings, searchResultInfo.name)

            self.Title:SetText(table.concat(strings))
            self.Activity:SetText((difficultyZoneText and difficultyZoneText .. " - " or "") .. (LFGListFrame.SearchPanel.filters ~= 2 and activityInfo.abbreviatedName or activityInfo.fullName))
            miog.SetTextColorsWithSearchResultAndActivity(self.Activity, searchResultInfo, activityInfo)
            
            if(activityInfo.buttonImage2) then
                self.Background:SetTexture(activityInfo.buttonImage2, "MIRROR", "MIRROR")

                if(self.Background:GetTexture() == nil) then
                    if(activityInfo.categoryID == 3 or activityInfo.categoryID == 121) then
                        self.Background:SetTexture("interface/lfgframe/ui-lfg-background-randomdungeon.blp", "MIRROR", "MIRROR")

                    end
                end
            elseif(activityInfo.categoryID == 4 or activityInfo.categoryID == 9) then
                self.Background:SetTexture(activityInfo.categoryID == 4 and ("interface/lfgframe/ui-lfg-background-randomscenario.blp") or "interface/lfgframe/ui-lfg-background-heroicscenario.blp", "MIRROR", "MIRROR")
                
            else
                self.Background:SetColorTexture(QUEST_ACTIVE_TRIVIAL_GRAY:GetRGBA())
                
            end

            self:UpdateCategoryData()
            self:UpdateVisuals()
        end
    end
end

local RED_R, RED_G, RED_B, RED_A = RED_FONT_COLOR:GetRGBA()
local GREEN_R, GREEN_G, GREEN_B, GREEN_A = GREEN_FONT_COLOR:GetRGBA()

local defeatedEncounters = {}

local MAX_RAID_BOSS_FRAMES = 15
local SetPortraitTextureFromCreatureDisplayID = SetPortraitTextureFromCreatureDisplayID
local wipe = wipe or table.wipe

local rank = {
    ["TANK"] = 1,
    ["HEALER"] = 2,
    ["DAMAGER"] = 3,
}

local function sortByRoleAndSpec(k1, k2)
    local rank1, rank2 = rank[k1.assignedRole], rank[k2.assignedRole]

    if(rank1 == rank2) then
        return k1.specID > k2.specID

    end

    return rank1 < rank2
end

local function applyRatingColor(fontString, entry)
    if not entry then
        fontString:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
        return
    end

    local difficultyID = miog.GetBlizzardDifficultyFromRaiderIODifficulty(entry.difficulty)
    local color = miog.GetDifficultyColor(difficultyID)

    if color then
        local r, g, b, a = color:GetRGBA()
        fontString:SetTextColor(r, g, b, entry.current and a or 0.5)
    else
        fontString:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
    end
end

function MIOG_SearchPanelSearchResultFrameMixin:UpdateCategoryData()
    local data = self:GetData()

    if not data then
        return
    end

    local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)
    if not searchResultInfo then
        return
    end

    local activityIDs = searchResultInfo.activityIDs
    if not activityIDs then
        return
    end

    local activityInfo = miog.GetActivityInfo(activityIDs[1])
    if not activityInfo then
        return
    end
    
    self:Reset(activityInfo)
    self:RefreshMemberInfo(searchResultInfo)

    if(data.template == "MIOG_SearchPanelSearchResultRaidsFrameTemplate") then
        local bossFrames = self.BossPanel.bossFrames
        local bosses = activityInfo.bosses

        -- Pre-populate defeated encounters using a reusable table and wipe()
        local encounterInfo = C_LFGList.GetSearchResultEncounterInfo(data.resultID)
        wipe(defeatedEncounters)
        if encounterInfo then
            for j = 1, #encounterInfo do
                defeatedEncounters[encounterInfo[j]] = true
            end
        end

        if(bosses) then
            local bossStartIndex = #bosses + 1

            for i = 1, MAX_RAID_BOSS_FRAMES do
                local frame = bossFrames[i]
                local bossData = bosses[bossStartIndex - i]

                if bossData then
                    local creatureDisplayInfoID = bossData.creatureDisplayInfoID

                    if frame._miogCachedCreatureDisplayID ~= creatureDisplayInfoID then
                        SetPortraitTextureFromCreatureDisplayID(frame.Icon, creatureDisplayInfoID)

                        --frame.Icon:SetTexture(bossData.icon)
                        frame._miogCachedCreatureDisplayID = creatureDisplayInfoID
                    end

                    local bossIsDefeated = defeatedEncounters[bossData.name] or defeatedEncounters[bossData.altName] or false
                    frame.Icon:SetDesaturated(bossIsDefeated)

                    -- Use pre-cached color values instead of calling :GetRGBA() on every iteration
                    if bossIsDefeated then
                        frame.Border:SetColorTexture(RED_R, RED_G, RED_B, RED_A)
                    else
                        frame.Border:SetColorTexture(GREEN_R, GREEN_G, GREEN_B, GREEN_A)
                    end

                    frame:Show()
                end
            end
        else
            for i = 1, MAX_RAID_BOSS_FRAMES do
                bossFrames[i]:Hide()

            end
        end

        if(data.raidingData) then
            local orderedData = data.raidingData.ordered
            local entry1, entry2 = orderedData[1], orderedData[2]

            self:SetDualRatings(
                entry1 and entry1.parsed or "0/0",
                entry2 and entry2.parsed or "0/0"
            )

            applyRatingColor(self.Rating1, entry1)
            applyRatingColor(self.Rating2, entry2)

        else
            self:SetDualRatings("0/0", "0/0")

            applyRatingColor(self.Rating1)
            applyRatingColor(self.Rating2)
            
        end
        
    elseif(data.template == "MIOG_SearchPanelSearchResultDungeonsFrameTemplate") then
        local rating1 = searchResultInfo.leaderOverallDungeonScore
        local rating2 = searchResultInfo.leaderDungeonScoreInfo and searchResultInfo.leaderDungeonScoreInfo[1] and searchResultInfo.leaderDungeonScoreInfo[1].bestRunLevel or 0

        self:SetDualRatings(rating1, rating2)

        if(rating1 and rating1 > 0) then
            self.Rating1:SetTextColor(miog.CreateCustomColorForRating(rating1):GetRGBA())

        else
            self.Rating1:SetTextColor(GRAY_FONT_COLOR:GetRGBA())

        end

        if(rating2 > 0) then
            if(searchResultInfo.leaderDungeonScoreInfo[1].finishedSuccess) then
                self.Rating2:SetTextColor(GREEN_FONT_COLOR:GetRGBA())

            else
                self.Rating2:SetTextColor(RED_FONT_COLOR:GetRGBA())

            end
        else
            self.Rating2:SetTextColor(GRAY_FONT_COLOR:GetRGBA())
        
        end

    elseif(activityInfo.categoryID == 4) then
        local ratingInfo = searchResultInfo.leaderPvpRatingInfo
        local rating1, rating2

        if(ratingInfo and ratingInfo[1]) then
            rating1 = ratingInfo[1].rating
            rating2 = ratingInfo[1].tier

        end

        self:SetDualRatings(rating1 or 0, rating2 or 0)

    end
end

function MIOG_SearchPanelSearchResultFrameMixin:SetDualRatings(rating1, rating2)
    self.Rating1:SetText(rating1)
    self.Rating2:SetText(rating2)

end

function MIOG_SearchPanelSearchResultFrameMixin:RefreshMemberInfo(searchResultInfo)
    local roles = {
        ["TANK"] = 0,
        ["HEALER"] = 0,
        ["DAMAGER"] = 0,
    }

    local classes= {
        ["WARRIOR"] = 0,
        ["PALADIN"] = 0,
        ["HUNTER"] = 0,
        ["ROGUE"] = 0,
        ["PRIEST"] = 0,
        ["DEATHKNIGHT"] = 0,
        ["SHAMAN"] = 0,
        ["MAGE"] = 0,
        ["WARLOCK"] = 0,
        ["MONK"] = 0,
        ["DRUID"] = 0,
        ["DEMONHUNTER"] = 0,
        ["EVOKER"] = 0,
    }

    local groupHasLeaver = false

    for i = 1, searchResultInfo.numMembers, 1 do
        local memberInfo = miog.GetSecureSearchResultPlayerInfo(searchResultInfo.searchResultID, i)

        if(memberInfo and memberInfo.assignedRole and memberInfo.specName) then
            local className = memberInfo.classFilename

            if(not groupHasLeaver and memberInfo.isLeaver) then
                groupHasLeaver = memberInfo.isLeaver

            end

            local role = memberInfo.assignedRole

            if(role) then
                if(self.MemberPanel) then
                    local listingMemberIndex = rank[role] + roles[role]

                    local frame = self.MemberPanel["Member" .. listingMemberIndex] or self.MemberPanel["Member" .. (listingMemberIndex - 1)] or self.MemberPanel["Member" .. (listingMemberIndex - 2)]
                    local specID = className and memberInfo.specName and miog.GetSpecIDForLocalizedSpecNameAndClassFileName(memberInfo.specName, className)
                    
                    if(specID) then
                        local id, name, description, icon, role, recommended, allowedForBoost, masterySpell1, masterySpell2 = GetSpecializationInfoForSpecID(specID)
                        --print(memberInfo.specID, icon)

                        -- cdm-empty
                        -- character-emptysocket
                        -- bag-border-empty
                        --

                        frame.Icon:SetTexture(icon)
                        --frame.Icon:SetTexture(memberInfo.icon or miog.SPECIALIZATIONS[memberInfo.specID] and miog.SPECIALIZATIONS[memberInfo.specID].squaredIcon or miog.CLASSFILE_TO_INFO[className].icon)

                    else
                        frame.Icon:SetAtlas("questlog-waypoint-finaldestination-questionmark")

                    end
                    
                    frame.LeaverIcon:SetShown(memberInfo.isLeaver)

                    if(className) then
                        frame.Border:SetColorTexture(C_ClassColor.GetClassColor(className):GetRGBA())

                    else
                        frame.Border:SetColorTexture(0, 0, 0, 0)

                    end

                    if(memberInfo.isLeader) then
                        self.LeaderCrown:ClearAllPoints()
                        self.LeaderCrown:SetParent(frame)
                        self.LeaderCrown:SetPoint("CENTER", frame, "TOP", 0, 2)
                        self.LeaderCrown:Show()

                    end
                end

                roles[role] = roles[role] + 1
            end

            if(classes[className]) then
                classes[className] = classes[className] + 1

            end
        end
    end

    if(groupHasLeaver) then
        self.Title:SetText("|A:groupfinder-icon-leaver:12:12|a" .. self.Title:GetText())

    end

    if(self.ClassPanel) then
        for k, v in pairs(classes) do
            local frame = self.ClassPanel[k]
            local hasNoMembers = v == 0

            frame.Icon:SetDesaturated(hasNoMembers)
            frame.Border:SetShown(not hasNoMembers)

            if(hasNoMembers) then
                frame.Number:SetText("")

            else
                frame.Number:SetText(v)

            end
        end
    end

    self.Composition:SetText(string.concat(roles["TANK"], "||", roles["HEALER"], "||", roles["DAMAGER"]))
end

function MIOG_SearchPanelSearchResultFrameMixin:Reset(activityInfo)
    self.Cancel:Hide()
    self.LeaderCrown:Hide()
    
    if(self.MemberPanel) then
        for i = 1, activityInfo.maxNumPlayers, 1 do
            local frame = self.MemberPanel["Member" .. i]
            frame.Icon:SetAtlas("groupfinder-icon-emptyslot", false)
            frame.Border:SetColorTexture(0, 0, 0, 0)
            frame.LeaverIcon:Hide()

        end
    elseif(self.BossPanel) then
        for i = 1, MAX_RAID_BOSS_FRAMES, 1 do
            self.BossPanel.bossFrames[i]:Hide()

        end
    end            
end




MIOG_SearchPanelSearchResultClassFrameMixin = {}

function MIOG_SearchPanelSearchResultClassFrameMixin:OnLoad()
    local fileName = self:GetParentKey()
	local r, g, b = GetClassColor(fileName)

    self.Icon:SetAtlas(GetClassAtlas(fileName))
    self.Border:SetColorTexture(r, g, b, a)
    
    self.Icon:SetAlpha(0.5)
    self.Border:SetAlpha(0.5)
end





MIOG_SearchPanelSearchResultClassListFrameMixin = {}

function MIOG_SearchPanelSearchResultClassListFrameMixin:OnLoad()
    MIOG_SearchPanelSearchResultFrameMixin.OnLoad(self)

    self.Activity:SetPoint("BOTTOMRIGHT", self.ClassPanel, "BOTTOMLEFT")

end





MIOG_SearchPanelSearchResultRaidsFrameMixin = {}

function MIOG_SearchPanelSearchResultRaidsFrameMixin:OnLoad()
    MIOG_SearchPanelSearchResultFrameMixin.OnLoad(self)
    
    self.Activity:SetPoint("BOTTOMRIGHT", self.BossPanel, "BOTTOMLEFT")

end