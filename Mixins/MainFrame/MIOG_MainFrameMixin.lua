local addonName, miog = ...
_G.MythicIOGrabber = miog

MIOG_MainFrameMixin = {}

function MIOG_MainFrameMixin:RegisterAllEvents()
    self:RegisterEvent("PLAYER_REGEN_DISABLED")
    self:RegisterEvent("PLAYER_REGEN_ENABLED")
    self:RegisterEvent("MYTHIC_PLUS_CURRENT_AFFIX_UPDATE")
    self:RegisterEvent("ADDON_LOADED")
end

function MIOG_MainFrameMixin:Init()
    self:SetSize(PVEFrame:GetSize())
    
	if(self:GetPoint() == nil) then
		self:SetPoint(PVEFrame:GetPoint())

	end
end

function MIOG_MainFrameMixin:OnEvent(event, ...)
    if(event == "ADDON_LOADED" and ... == addonName) then
        miog.loadConfig()

    elseif(event == "PLAYER_REGEN_DISABLED") then
		if(self:IsShown()) then
			self:Hide()
			self.showAfterCombat = true
			
		end

	elseif(event == "PLAYER_REGEN_ENABLED") then
		if(self.showAfterCombat) then
			self.showAfterCombat = false
			self:Show()
			
		end

    elseif(event == "MYTHIC_PLUS_CURRENT_AFFIX_UPDATE") then

    elseif(event == "Miog.SearchPanel.SwitchTab") then
        local panel = ...

        if(panel == LFGListFrame.SearchPanel) then
            self.Center:Hide()
            self.EntryCreation:Hide()
            self.ApplicationViewer:Hide()

            self.SearchPanel:Show()

        elseif(panel == LFGListFrame.ApplicationViewer) then
            self.Center:Hide()
            self.SearchPanel:Hide()
            self.EntryCreation:Hide()

            self.ApplicationViewer:Show()

        elseif(panel == LFGListFrame.EntryCreation) then
            self.SearchPanel:Hide()
            self.Center:Hide()
            self.ApplicationViewer:Hide()

            self.EntryCreation:Show()

        elseif(panel == LFGListFrame.CategorySelection) then
            self.SearchPanel:Hide()
            self.EntryCreation:Hide()
            self.ApplicationViewer:Hide()

            self.Center:Show()

        end

        miog.FilterPanel:LoadActiveManagerFilterSettings()

    end
end
function MIOG_MainFrameMixin:OnLoad()
	hooksecurefunc("PVEFrame_ToggleFrame", function()
		HideUIPanel(PVEFrame)

        --if(miog.IsNotEncounterLocked()) then
            if(self:IsShown()) then
		        HideUIPanel(self)
            else
                ShowUIPanel(self)

            end
            --self:SetShown(not self:IsShown())

        --end
	end)

    self.Center.RequeueButton:SetScript("OnClick", function()
        miog.RequeueForLastDungeons()
    end)
    
    miog.initAndAddGrayBorder(self.TitleBar, 1)
    miog.initAndAddGrayBorder(self.Center, 1)
    miog.initAndAddGrayBorder(self.ScrollBarArea, 1)
    miog.initAndAddGrayBorder(self.Center.BottomRightPanel, 1)

    self.TitleBar.Background:SetTexture("Interface/Addons/MythicIOGrabber/Resources/mn-bg-1.png")
	self.TitleBar.Background:SetTexCoord(0, 1, 0, 0.05)

    self.Background:SetTexture("Interface/Addons/MythicIOGrabber/Resources/mn-bg-1.png")
	self.Background:SetTexCoord(0, 1, 0.05, 1)

    self:Init()
    self:RegisterAllEvents()

    table.insert(UISpecialFrames, self:GetName())

    if NumyFunctionProfiler then
        NumyFunctionProfiler:WrapModules('MythicIOGrabber', 'miog', miog, 5)
    end

    self.Center:SetScript("OnShow", function(selfFrame)
        selfFrame:GetParent():ExpandQueuePanel()
    end)

    EventRegistry:RegisterCallback("Miog.SearchPanel.SwitchTab", function(selfFrame, ...)  self:OnEvent("Miog.SearchPanel.SwitchTab", ...) end, self)
end

function MIOG_MainFrameMixin:ReduceQueuePanel()
    local queuePanel = self.QueuePanel

    queuePanel:SetWidth(42)
    queuePanel.Title:Hide()

    queuePanel.expanded = false

end

function MIOG_MainFrameMixin:ExpandQueuePanel()
    local queuePanel = self.QueuePanel

    queuePanel:SetWidth(260)
    queuePanel.Title:SetShown(queuePanel.ScrollBox:GetFrameCount() == 0)

    queuePanel.expanded = true

end

function MIOG_MainFrameMixin:OnMouseDown(button)
    if(self.TitleBar:IsMouseOver() and button == "LeftButton") then
        self:StartMoving()

    end
end

function MIOG_MainFrameMixin:OnMouseUp()
    self:StopMovingOrSizing()

end

function MIOG_MainFrameMixin:OnShow()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)

    self.Center.BarList:Refresh()
    self.Center.LastGroupPanel:Refresh()

    miog.GreatVaultDataManager:Refresh()
end

function MIOG_MainFrameMixin:OnHide()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)

end





local function GetSelectedCategoryFilters(panel)
    return panel == LFGListFrame.SearchPanel and LFGListFrame.SearchPanel.filters or LFGListFrame.EntryCreation and LFGListFrame.EntryCreation.filters
    
end

local function GetSelectedCategoryID(panel)
    return panel == LFGListFrame.SearchPanel and LFGListFrame.SearchPanel.filters or LFGListFrame.EntryCreation and LFGListFrame.EntryCreation.categoryID

end

local function createSearchPanelButton(rootDescription, categoryID, stopRecursion)
    local categoryInfo = C_LFGList.GetLfgCategoryInfo(categoryID)
    local baseFilters = (categoryID == 4 or categoryID == 7 or categoryID == 8 or categoryID == 9) and 8 or 4;
    local filters = categoryID == 3 and (stopRecursion and Enum.LFGListFilter.NotRecommended or Enum.LFGListFilter.Recommended) or 0
    local name = LFGListUtil_GetDecoratedCategoryName(categoryInfo.name, filters, false)

    local button = rootDescription:CreateRadio(name,
        function(data)
            return data.categoryID == GetSelectedCategoryID(LFGListFrame.SearchPanel) and data.filters == GetSelectedCategoryFilters(LFGListFrame.SearchPanel)
        end,
        function(data)
            if(not miog.HasActiveRestrictions()) then
                miog.Config:SetConfig("searchPanel.categoryID", data.categoryID)
                miog.Config:SetConfig("searchPanel.filters", data.filters)

                LFGListSearchPanel_SetCategory(LFGListFrame.SearchPanel, data.categoryID, data.filters, data.baseFilters)
                --LFGListFrame_SetActivePanel(LFGListFrame, LFGListFrame.SearchPanel)

                C_LFGList.Search(data.categoryID, data.filters, data.baseFilters, nil, true, data.categoryID == 2 and C_LFGList.GetAdvancedFilter() or nil) --activityIDTable
                EventRegistry:TriggerEvent("Miog.SearchPanel.SwitchTab", LFGListFrame.SearchPanel)
            end
        end,
        {categoryID = categoryID, filters = filters, baseFilters = baseFilters}
    )

    if(categoryInfo.separateRecommended and not stopRecursion) then
        createSearchPanelButton(rootDescription, categoryID, true)

    end
end

local function createEntryCreationButton(rootDescription, categoryID, stopRecursion)
    local categoryInfo = C_LFGList.GetLfgCategoryInfo(categoryID)
    local baseFilters = (categoryID == 4 or categoryID == 7 or categoryID == 8 or categoryID == 9) and 8 or 4;
    local filters = categoryID == 3 and (stopRecursion and Enum.LFGListFilter.NotRecommended or Enum.LFGListFilter.Recommended) or 0
    local name = LFGListUtil_GetDecoratedCategoryName(categoryInfo.name, filters, false)

    local button = rootDescription:CreateRadio(name,
        function(data)
            return data.categoryID == GetSelectedCategoryID(LFGListFrame.EntryCreation) and data.filters == GetSelectedCategoryFilters(LFGListFrame.EntryCreation)
        end,
        function(data)
            if(not miog.HasActiveRestrictions()) then
                miog.Config:SetConfig("entryCreation.categoryID", data.categoryID)
                miog.Config:SetConfig("entryCreation.filters", filters)

                LFGListEntryCreation_Show(LFGListFrame.EntryCreation, baseFilters, data.categoryID, filters)
                EventRegistry:TriggerEvent("Miog.SearchPanel.SwitchTab", LFGListFrame.EntryCreation)
            end
        end,
        {categoryID = categoryID, filters = filters}
    )

    if(categoryInfo.separateRecommended and not stopRecursion) then
        createEntryCreationButton(rootDescription, categoryID, true)

    end
end

MIOG_MainFrameTitleBarMixin = {}

function MIOG_MainFrameTitleBarMixin:OnLoad()
    self.SettingsButton:SetScript("OnClick", function(button)
        local mainFrame = button:GetParent():GetParent()
        mainFrame.Settings:SetShown(not mainFrame.Settings:IsShown())
        
    end)

    self.CloseButton:SetScript("OnClick", function(button)
        button:GetParent():GetParent():Hide()
        
    end)

    local view = CreateScrollBoxListLinearView(1, 0, 1, 0, 4)
    view:SetHorizontal(true)

    local function Initializer(frame, data)
        frame:SetDefaultText(data.text)

        if(data.text == "Main") then
            frame:SetScript("OnClick", function()
                --LFGListFrame_SetActivePanel(LFGListFrame, LFGListFrame.CategorySelection)
                EventRegistry:TriggerEvent("Miog.SearchPanel.SwitchTab", LFGListFrame.CategorySelection)
            
            end)

        else
            frame:SetupMenu(function(dropdown, rootDescription)
                local lfgCategories = miog.GetOrderedLFGCategories()
                local isSearchPanel = data.text == "Find"
                
                if(not isSearchPanel and C_LFGList.HasActiveEntryInfo()) then
                    local button = rootDescription:CreateButton(CLUB_FINDER_APPLICANTS, function()
                        EventRegistry:TriggerEvent("Miog.SearchPanel.SwitchTab", LFGListFrame.ApplicationViewer)
                    end)

                    rootDescription:QueueDivider()
                end

                for k, categoryID in ipairs(lfgCategories) do
                    if(isSearchPanel) then
                        createSearchPanelButton(rootDescription, categoryID)

                    else
                        createEntryCreationButton(rootDescription, categoryID)

                    end
                end
            end)
        end

        frame:SetSelectionText(function()
            return data.text
        end)
	end
	
	view:SetElementInitializer("MIOG_MainFrameNavBarButtonTemplate", Initializer)
    view:SetElementExtentCalculator(function(_, data)
        self.InvisibleText:SetText(data.text)
        return self.InvisibleText:GetUnboundedStringWidth() + 60
        
    end)

    self.ScrollBox:Init(view)

    local dataProvider = CreateDataProvider()

    dataProvider:Insert({
        text = "Main",
    })

    dataProvider:Insert({
        text = "Create",
    })

    dataProvider:Insert({
        text = "Find",
    })

    self.ScrollBox:SetDataProvider(dataProvider)
end







MIOG_MainFrameKeystoneMixin = {}

function MIOG_MainFrameKeystoneMixin:GetCurrentKeystoneItem()
    for i = 0, NUM_BAG_SLOTS, 1 do
        local slots = C_Container.GetContainerNumSlots(i)

        for k = 1, slots, 1 do
            local itemLink = C_Container.GetContainerItemLink(i, k)

            if(itemLink and string.find(itemLink, "Hkeystone:")) then
                return Item:CreateFromBagAndSlot(i, k)

            end
        end
    end
end

function MIOG_MainFrameKeystoneMixin:GetOwnedKeystoneActivityAndGroupAndLevel()
    local activityID, groupID, level = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel()
    
    if(not activityID) then
        activityID, groupID, level = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel(true)

    end

    return activityID, groupID, level
end

function MIOG_MainFrameKeystoneMixin:OnEvent()
    self:Refresh()

end

function MIOG_MainFrameKeystoneMixin:OnLoad()
    self:RegisterEvent("MYTHIC_PLUS_CURRENT_AFFIX_UPDATE")

    self.Button:SetScript("OnEnter", function(selfButton)
        local keystone = self:GetCurrentKeystoneItem()

        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

        if(keystone) then
            GameTooltip:SetHyperlink(keystone:GetItemLink())
            
        else
            GameTooltip:SetText(string.format(CHALLENGE_MODE_KEYSTONE_NAME, ADDON_MISSING))

        end

        GameTooltip:Show()
    end)
end

function MIOG_MainFrameKeystoneMixin:Refresh()
    --[[local activityID, groupID, level = self:GetOwnedKeystoneActivityAndGroupAndLevel()

    if(activityID) then
        local activityInfo = miog.GetActivityInfo(activityID)

        if(activityInfo) then
            self.Background:SetTexture(activityInfo.buttonImage2)
            
        end
    end]]

    local keystone = self:GetCurrentKeystoneItem()

    if(keystone) then
        self.Button:SetNormalTexture(keystone:GetItemIcon())

        local activityID, groupID, level = self:GetOwnedKeystoneActivityAndGroupAndLevel()
        local name = C_LFGList.GetActivityGroupInfo(groupID)
        self.Name:SetText("+" .. level .. " - " .. name)

    else
        self.Name:SetText("No keystone detected")

    end
end





local renownFactions = {
    2696,
    2699,
    2704,
    2710,
    2792,
    2772,
}

local activityIndices = {
    Enum.WeeklyRewardChestThresholdType.Raid,
    Enum.WeeklyRewardChestThresholdType.Activities,
    Enum.WeeklyRewardChestThresholdType.World,
}

local hasMultipleTypesOfBars = false

MIOG_MainFrameBarListMixin = {}

function MIOG_MainFrameBarListMixin:OnLoad()
    local view = CreateScrollBoxListLinearView(0, 0, 0, 0, 3)

    local function Initializer(frame, data)
        if(frame.RefreshData) then
            frame:RefreshData()

        end
	end

    view:SetElementFactory(function(factory, data)
		factory(data.template, Initializer)
    end)

    self.ScrollBox:Init(view)
    EventRegistry:RegisterCallback("Miog.MainFrame.RefreshBars", function() self:Refresh() end, self)

end

function MIOG_MainFrameBarListMixin:Refresh()
    local dataProvider = CreateDataProvider()

    local areFramesUnlocked = miog.Config:GetConfig("mainFrame.areFramesUnlocked")

	for _, id in ipairs(renownFactions) do
		local majorFactionData = C_MajorFactions.GetMajorFactionData(id)

        local pinned = miog.Config:GetConfig("reputationBarsPinned." .. id)

        if(pinned == nil) then
            pinned = true

        end

        if(areFramesUnlocked or pinned) then
            dataProvider:Insert({
                template = "MIOG_MainFrameReputationBarTemplate",
                text = majorFactionData.name,
                id = id,
                checked = pinned,
            })
        end
    end

    local hasAtleastOneRepBar = dataProvider:GetSize() > 0

    local insertSpacer = miog.Config:GetConfig("mainFrame.separateBars")

    if(hasAtleastOneRepBar and insertSpacer) then
        dataProvider:Insert({
            template = "MIOG_SpacerFrameTemplate",

        })
    end

    local hasAtleastOneProgBar = false

	for _, v in ipairs(activityIndices) do
		local activities = C_WeeklyRewards.GetActivities(v)

		if(activities and #activities > 0) then
            local pinned = miog.Config:GetConfig("progressBarsPinned." .. activities[1].type)
           
            if(pinned == nil) then
                pinned = true

            end

            if(areFramesUnlocked or pinned) then
                hasAtleastOneProgBar = true

                dataProvider:Insert({
                    template = "MIOG_MainFrameProgressBarTemplate",
                    text = activities[1].type,
                    type = activities[1].type,
                    checked = pinned,
                })
            end
        end
    end

    hasMultipleTypesOfBars = hasAtleastOneRepBar and hasAtleastOneProgBar

    self.ScrollBox:SetDataProvider(dataProvider)

end





MIOG_MainFrameBarMixin = {}

function MIOG_MainFrameBarMixin:OnLoad()
    local barTexture = self.StatusBar:GetStatusBarTexture()
    barTexture:SetDrawLayer("ARTWORK")

end

function MIOG_MainFrameBarMixin:HasBothBarCategories()
    --[[local hasReputationBar, hasProgressBar = false, false

    local repArray = miog.Config:GetConfig("reputationBarsPinned")

    --check for first time use of rep bars
    if(repArray) then
        for k, v in pairs(repArray) do
            if(v) then
                hasReputationBar = true
                break
            end
        end
    else
        hasReputationBar = true

    end

    local progressArray = miog.Config:GetConfig("progressBarsPinned")

    if(progressArray) then
        for k, v in pairs(progressArray) do
            if(v) then
                hasProgressBar = true
                break
            end
        end
    else
        hasProgressBar = true

    end]]

    return hasMultipleTypesOfBars
end

function MIOG_MainFrameBarMixin:OnMouseDown(button)
    if(button == "RightButton") then
        local unlockMenu = MenuUtil.CreateContextMenu(self, function(ownerRegion, rootDescription)
			rootDescription:CreateTitle(EDIT)
			rootDescription:SetTag("MIOG_UNLOCK_BARS")

            local unLockBars = rootDescription:CreateButton(miog.Config:GetConfig("mainFrame.areFramesUnlocked") and LOCK_FRAME or UNLOCK_FRAME, function()
                miog.Config:SetConfig("mainFrame.areFramesUnlocked", not miog.Config:GetConfig("mainFrame.areFramesUnlocked"))
                EventRegistry:TriggerEvent("Miog.MainFrame.RefreshBars")

            end)

            if(self:HasBothBarCategories()) then
                local separateBars = rootDescription:CreateButton(miog.Config:GetConfig("mainFrame.separateBars") and HUD_EDIT_MODE_SETTING_UNIT_FRAME_GROUPS_COMBINE_GROUPS_VERTICAL or HUD_EDIT_MODE_SETTING_UNIT_FRAME_GROUPS_SEPARATE_GROUPS_VERTICAL, function()
                    miog.Config:SetConfig("mainFrame.separateBars", not miog.Config:GetConfig("mainFrame.separateBars"))
                    EventRegistry:TriggerEvent("Miog.MainFrame.RefreshBars")

                end)
            end
		end)
    end
end




MIOG_MainFrameProgressBarMixin = CreateFromMixins(MIOG_MainFrameBarMixin)

local formatString1 = "%d. "
local incompleteStrings = {
	[1] = {
		GREAT_VAULT_REWARDS_MYTHIC_INCOMPLETE,
		GREAT_VAULT_REWARDS_MYTHIC_COMPLETED_FIRST,
		GREAT_VAULT_REWARDS_MYTHIC_COMPLETED_SECOND,
	},
	[3] = {
		GREAT_VAULT_REWARDS_RAID_INCOMPLETE,
		GREAT_VAULT_REWARDS_RAID_INPROGRESS,
		GREAT_VAULT_REWARDS_RAID_INPROGRESS
	},
	[6] = {
		GREAT_VAULT_REWARDS_WORLD_INCOMPLETE,
		GREAT_VAULT_REWARDS_WORLD_COMPLETED_FIRST,
		GREAT_VAULT_REWARDS_WORLD_COMPLETED_SECOND
	}
}

local raidDifficultyToIndex = {
    [17] = 1,
    [14] = 2,
    [15] = 3,
    [16] = 4,
	[233] = 4,
}

function MIOG_MainFrameProgressBarMixin:OnLoad()
    self.hasLoadedTooltipOnce = false

    self:SetConfigFrames({
        self.Pin
    })

    self:SetPermanentVisibleFrames({
        self.Name,
        self.StatusBar,
        self.BarArt,
    })
end

function MIOG_MainFrameProgressBarMixin:OnShow()
    

end

function MIOG_MainFrameProgressBarMixin:GetAllItemlevels()
    local table = {}

    for i = 1, 3, 1 do
        local item = self.exampleRewards[i].hyperlink

        local ilvl = C_Item.GetDetailedItemLevelInfo(item)

        if(ilvl) then
            tinsert(table, ilvl)

        end
    end
    
    return table
end

function MIOG_MainFrameProgressBarMixin:GetActivityWithFurthestUnlock()
	return self.activities[max(self:GetNumOfUnlocks(), 1)]

end

function MIOG_MainFrameProgressBarMixin:GetActivityWithMaxProgress()
	return self.activityWithMaxProgress

end

function MIOG_MainFrameProgressBarMixin:AddWorldRunsToTooltip()
	local desiredRuns = self.activityWithMaxProgress.threshold
	if desiredRuns <= 0 then
		return
	end

	GameTooltip_AddBlankLineToTooltip(GameTooltip)
	GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_MYTHIC_TOP_RUNS, self.activityWithMaxProgress.threshold))
	
	-- Comes sorted in descending difficulty
	local combineSharedDifficulty = true
	local activityTierProgress = self.worldHistory

	-- For Delves, difficulty is the tier and numPoints is the number of completions.
	-- We loop on number of completions and print a line for each, until we hit the desiredRuns or have no remaining progress.
	for _, tierProgress in ipairs(activityTierProgress) do
		local numRuns = math.min(tierProgress.numPoints, desiredRuns)
		if numRuns <= 0 then
			return
		end
		desiredRuns = desiredRuns - numRuns

		-- Difficulties above 1 are guaranteed to be Delves and get a Delve-specific string, otherwise they get a generic string.
		-- This will need to change if the assumption of World activities capping at difficulty 1 does not hold.
		if tierProgress.difficulty > 1 then
			GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_DELVE_TIER_INFO, tierProgress.difficulty, numRuns))
		else
			GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_DELVE_TIER_AND_WORLD_INFO, tierProgress.difficulty, numRuns))
		end
	end
end

function MIOG_MainFrameProgressBarMixin:CheckForItemLevels(link1, link2)
	local itemLevel, upgradeItemLevel

	if(link1) then
		itemLevel = C_Item.GetDetailedItemLevelInfo(link1)

	end

	if(link2) then
		upgradeItemLevel = C_Item.GetDetailedItemLevelInfo(link2)

	end

	return itemLevel, upgradeItemLevel
end

function MIOG_MainFrameProgressBarMixin:HandlePreviewTooltip()
    for k, v in ipairs(self.activities) do
		local unlocked = v.progress >= v.threshold
        local itemLink, upgradeItemLink = self.exampleRewards[v.index].hyperlink, self.exampleRewards[v.index].upgradeHyperlink

        local itemLevel, upgradeItemLevel = self:CheckForItemLevels(itemLink, upgradeItemLink)
		
		GameTooltip_AddBlankLineToTooltip(GameTooltip)

		local hasData, nextActivityTierID, nextLevel, nextItemLevel = C_WeeklyRewards.GetNextActivitiesIncrease(v.activityTierID, v.level)

		local rewardsItemLevelString = ""

		local isHeroicLevel = self:IsCompletedAtHeroicLevel(v.activityTierID)

		if(v.type == 1) then
			if hasData then
				upgradeItemLevel = nextItemLevel

			else
				nextLevel = WeeklyRewardsUtil.GetNextMythicLevel(v.level)

			end

            if isHeroicLevel then
				rewardsItemLevelString = string.format(WEEKLY_REWARDS_ITEM_LEVEL_HEROIC, itemLevel)

            else
				rewardsItemLevelString = string.format(WEEKLY_REWARDS_ITEM_LEVEL_MYTHIC, itemLevel, v.level)

            end
		elseif(v.type == 3) then
			local currentDifficultyName = DifficultyUtil.GetDifficultyName(v.level)

			if(currentDifficultyName) then
				rewardsItemLevelString = string.format(WEEKLY_REWARDS_ITEM_LEVEL_RAID, itemLevel, currentDifficultyName)

			end

            if(not upgradeItemLevel and DifficultyUtil.GetNextPrimaryRaidDifficultyID(v.level)) then
                upgradeItemLevel = itemLevel + 13

            end

		elseif(v.type == 6) then
			if hasData then
				upgradeItemLevel = nextItemLevel

			else
				nextLevel = v.level + 1

			end

			rewardsItemLevelString = string.format(WEEKLY_REWARDS_ITEM_LEVEL_WORLD, itemLevel, v.level)

		end
        

        if(unlocked) then
		    GameTooltip_AddNormalLine(GameTooltip, string.format(formatString1, v.index) .. rewardsItemLevelString)
            
        else
			GameTooltip_AddColoredLine(GameTooltip, string.format(formatString1, v.index) .. LOCKED, GRAY_FONT_COLOR)

        end

		if(upgradeItemLevel) then
			GameTooltip_AddColoredLine(GameTooltip, string.format(WEEKLY_REWARDS_IMPROVE_ITEM_LEVEL, upgradeItemLevel), GREEN_FONT_COLOR)

			if(v.type == 1) then
                if v.threshold == 1 then
                    if isHeroicLevel then
                        GameTooltip_AddHighlightLine(GameTooltip, WEEKLY_REWARDS_COMPLETE_HEROIC_SHORT)
                    else
                        GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_COMPLETE_MYTHIC_SHORT, nextLevel))
                    end
                else
                    GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_COMPLETE_MYTHIC, nextLevel, v.threshold))
                end
			elseif(v.type == 3) then
				local nextDifficultyID = DifficultyUtil.GetNextPrimaryRaidDifficultyID(v.level)

				if nextDifficultyID then
					local difficultyName = DifficultyUtil.GetDifficultyName(nextDifficultyID)
					GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_COMPLETE_RAID, difficultyName))

				end

			elseif(v.type == 6) then
				GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_COMPLETE_WORLD, nextLevel))

			end

		elseif(itemLevel) then
			GameTooltip_AddColoredLine(GameTooltip, WEEKLY_REWARDS_MAXED_REWARD, GREEN_FONT_COLOR)

		else
			self:AddIncompleteInfo(v.index, v.progress)
			
		end

	end
end

function MIOG_MainFrameProgressBarMixin:AddTopRunsToTooltip()
	GameTooltip_AddBlankLineToTooltip(GameTooltip)
	GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_MYTHIC_TOP_RUNS, self.activityWithMaxProgress.threshold))

	local runHistory = self.runHistory
	if #runHistory > 0 then
		local comparison = function(entry1, entry2)
			if ( entry1.level == entry2.level ) then
				return entry1.mapChallengeModeID < entry2.mapChallengeModeID
			else
				return entry1.level > entry2.level
			end
		end
		table.sort(runHistory, comparison)
		for i = 1, self.activityWithMaxProgress.threshold do
			if runHistory[i] then
				local runInfo = runHistory[i]
				local name = C_ChallengeMode.GetMapUIInfo(runInfo.mapChallengeModeID)
				GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_MYTHIC_RUN_INFO, runInfo.level, name))
			end
		end
	end

	local missingRuns = self.activityWithMaxProgress.threshold - #runHistory
	if missingRuns > 0 then
		local numHeroic, numMythic, numMythicPlus = self.numHeroic, self.numMythic, self.numMythicPlus
        
		while numMythic > 0 and missingRuns > 0 do
			GameTooltip_AddHighlightLine(GameTooltip, WEEKLY_REWARDS_MYTHIC:format(WeeklyRewardsUtil.MythicLevel))
			numMythic = numMythic - 1
			missingRuns = missingRuns - 1
		end
		while numHeroic > 0 and missingRuns > 0 do
			GameTooltip_AddHighlightLine(GameTooltip, WEEKLY_REWARDS_HEROIC)
			numHeroic = numHeroic - 1
			missingRuns = missingRuns - 1
		end
	end
end

function MIOG_MainFrameProgressBarMixin:IsCompletedAtHeroicLevel(activityTierID)
	local difficultyID = C_WeeklyRewards.GetDifficultyIDForActivityTier(activityTierID or self.info.activityTierID)
	return difficultyID == DifficultyUtil.ID.DungeonHeroic
end

function MIOG_MainFrameProgressBarMixin:AddIncompleteInfo(index, progress)
	local description = incompleteStrings[self.type][index]

	GameTooltip_AddHighlightLine(GameTooltip, string.format(description, self.activities[index].threshold - progress))
end

local function EncountersSort(left, right)
	if left.instanceID ~= right.instanceID then
		return left.instanceID < right.instanceID
	end
	local leftCompleted = left.bestDifficulty > 0
	local rightCompleted = right.bestDifficulty > 0
	if leftCompleted ~= rightCompleted then
		return leftCompleted
	end
	return left.uiOrder < right.uiOrder
end

function MIOG_MainFrameProgressBarMixin:AddRaidCompletionInfoToGameTooltip()
    --local maxIndex = max(self:GetNumOfUnlocks(), 1)
    local encounters = self.encounterInfo

	if encounters then
		table.sort(encounters, EncountersSort)
		local lastInstanceID = nil
		for index, encounter in ipairs(encounters) do
			local name, description, encounterID, rootSectionID, link, instanceID = EJ_GetEncounterInfo(encounter.encounterID)
			if instanceID ~= lastInstanceID then
				local instanceName = EJ_GetInstanceInfo(instanceID)
				GameTooltip_AddBlankLineToTooltip(GameTooltip)
				GameTooltip_AddHighlightLine(GameTooltip, string.format(WEEKLY_REWARDS_ENCOUNTER_LIST, instanceName))
				lastInstanceID = instanceID
			end
			if name then
				if encounter.bestDifficulty > 0 then
					local completedDifficultyName = DifficultyUtil.GetDifficultyName(encounter.bestDifficulty)

                    local colorIndex = raidDifficultyToIndex[encounter.bestDifficulty]
                    local difficultyColor = _G["ITEM_QUALITY_COLORS"][colorIndex]

					GameTooltip_AddColoredLine(GameTooltip, string.format(WEEKLY_REWARDS_COMPLETED_ENCOUNTER, name, completedDifficultyName), difficultyColor and difficultyColor.color or GRAY_FONT_COLOR)
				else
					GameTooltip_AddColoredLine(GameTooltip, string.format(DASH_WITH_TEXT, name), DISABLED_FONT_COLOR)
				end
			end
		end
	end
end

function MIOG_MainFrameProgressBarMixin:GetProgress()
    return self.activityWithMaxProgress.progress > self.activityWithMaxProgress.threshold and self.activityWithMaxProgress.threshold or self.activityWithMaxProgress.progress

end

function MIOG_MainFrameProgressBarMixin:GetProgressPercentage()
    return self:GetProgress() / self.activityWithMaxProgress.threshold

end

function MIOG_MainFrameProgressBarMixin:HasProgress()
	return self:GetProgress() > 0
end

function MIOG_MainFrameProgressBarMixin:GetNumOfUnlocks()
	local unlocks = 0

	for k, v in ipairs(self.activities) do
		if(v.progress >= v.threshold) then
			unlocks = unlocks + 1

		end
	end

	return unlocks
end

function MIOG_MainFrameProgressBarMixin:IsFullyUnlocked()
	return self:GetNumOfUnlocks() == 3
	
end

function MIOG_MainFrameProgressBarMixin:IsPartiallyUnlocked()
	return self:GetNumOfUnlocks() > 0

end

function MIOG_MainFrameProgressBarMixin:CanShowPreviewItemTooltip()
	return self:IsPartiallyUnlocked() and not C_WeeklyRewards.CanClaimRewards()
	
end

function MIOG_MainFrameProgressBarMixin:OnEnter(selfFrame, ...)
    local data = self:GetData()
    local greatVaultData = miog.GreatVaultDataManager:GetGreatVaultData()
    local savedVaultData = greatVaultData.activities[data.type]
    local encounterInfo = greatVaultData.encounterInfo

    self.type = data.type
    self.activities = savedVaultData.activityInfo
    self.exampleRewards = savedVaultData.exampleRewards
    self.encounterInfo = encounterInfo
    self.activityWithMaxProgress = self.activities[3]
    self.runHistory = greatVaultData.runHistory
    self.worldHistory = greatVaultData.worldHistory
    self.numHeroic = greatVaultData.numHeroic
    self.numMythic = greatVaultData.numMythic
    self.numMythicPlus = greatVaultData.numMythicPlus

    if(savedVaultData) then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT", -7, -11)

        local itemLink1 = savedVaultData.exampleRewards[1].hyperlink or ""
        local itemLink2 = savedVaultData.exampleRewards[2].hyperlink or ""
        local itemLink3 = savedVaultData.exampleRewards[3].hyperlink or ""

        if(itemLink1 ~= "" and not C_Item.GetDetailedItemLevelInfo(itemLink1) or itemLink2 ~= "" and not C_Item.GetDetailedItemLevelInfo(itemLink2) or itemLink3 ~= "" and not C_Item.GetDetailedItemLevelInfo(itemLink3) or not self.hasLoadedTooltipOnce) then
            WeeklyRewards_LoadUI()
            GameTooltip_AddErrorLine(GameTooltip, RETRIEVING_ITEM_INFO)
            self.UpdateTooltip = self.OnEnter

        elseif(savedVaultData.activityInfo) then
            self.UpdateTooltip = nil
            
            if self:CanShowPreviewItemTooltip() then
                GameTooltip_SetTitle(GameTooltip, WEEKLY_REWARDS_CURRENT_REWARD)

                self:HandlePreviewTooltip()

                if self.type == Enum.WeeklyRewardChestThresholdType.Raid then
                    self:AddRaidCompletionInfoToGameTooltip()

                elseif self.type == Enum.WeeklyRewardChestThresholdType.Activities then
                    self:AddTopRunsToTooltip()

                elseif self.type == Enum.WeeklyRewardChestThresholdType.World then
                    self:AddWorldRunsToTooltip()

                end

            else
                GameTooltip_SetTitle(GameTooltip, WEEKLY_REWARDS_UNLOCK_REWARD)

                self:AddIncompleteInfo(1, self:GetProgress())

                -- only for tracks that don't have their first unlock after doing their first activity
                if self.type == Enum.WeeklyRewardChestThresholdType.Raid then
                    self:AddRaidCompletionInfoToGameTooltip()

                elseif self.type == Enum.WeeklyRewardChestThresholdType.World then
                    self:AddWorldRunsToTooltip()

                end
            end

        end

        self.hasLoadedTooltipOnce = true

        GameTooltip:Show()
    end
end

function MIOG_MainFrameProgressBarMixin:OnMouseDown(button)
    if(button == "RightButton") then
        MIOG_MainFrameBarMixin.OnMouseDown(self, button)

    else
        WeeklyRewards_ShowUI()

    end
end

function MIOG_MainFrameProgressBarMixin:RefreshData()
    local data = self:GetData()

    if(data) then
        self.Pin:SetChecked(data.checked)
        self.Pin:SetScript("OnClick", function(selfButton)
            miog.Config:SetConfig("progressBarsPinned." .. data.type, selfButton:GetChecked())

        end)

        local activityType = data.type
        local activities = C_WeeklyRewards.GetActivities(activityType)
        local maxActivity = activities[3]
        local maxThreshold = maxActivity.threshold
        local maxProgress = maxActivity.progress
        local maxComplete = maxProgress >= maxThreshold

        local maxValue = self:GetWidth()

        self.StatusBar:SetMinMaxValues(0, maxValue)

        local currentValue

        if(maxProgress > 0) then
            local sub = (maxThreshold - maxProgress) * 18.5
            currentValue = maxValue - sub

        else
            currentValue = 0

        end

        self.StatusBar:SetValue(currentValue)

        if(maxComplete) then
            self.ExtraBarArt.BarBackgroundGlow:Show()
            --self.ExtraBarArt.BarFillGlow:Show()
            self.Checkmark:Show()
            
        else
            self.ExtraBarArt.BarBackgroundGlow:Hide()
            --self.ExtraBarArt.BarFillGlow:Hide()
            self.Checkmark:Hide()

        end

        local offset = 8 - maxThreshold

        for frameIndex = 8, 1, -1 do
            local checkpointFrame = self["Checkpoint" .. frameIndex]
            local progressIndex = frameIndex - offset

            if(progressIndex > 0) then
                local isCheckpoint = progressIndex == activities[1].threshold or  progressIndex == activities[2].threshold or  progressIndex == activities[3].threshold
                local isComplete = maxProgress >= progressIndex
                
                checkpointFrame.Ring:SetShown(isCheckpoint)
                checkpointFrame.Ring:SetDesaturated(isCheckpoint and not isComplete)
                checkpointFrame.Checkmark:SetShown(isCheckpoint and isComplete)

                checkpointFrame.Diamond:SetShown(not isCheckpoint)
                checkpointFrame.Diamond:SetDesaturated(not isCheckpoint and not isComplete)

                checkpointFrame.Glow:SetShown(not isCheckpoint and isComplete)

                checkpointFrame:Show()

            else
                checkpointFrame:Hide()

            end
        end

        self.Name:SetText(
            data.type == Enum.WeeklyRewardChestThresholdType.Activities and DUNGEONS or
            data.type == Enum.WeeklyRewardChestThresholdType.Raid and RAIDS or
            data.type == Enum.WeeklyRewardChestThresholdType.World and WORLD
        )

        local areFramesUnlocked = miog.Config:GetConfig("mainFrame.areFramesUnlocked")
        self:SetEditMode(areFramesUnlocked)
    end
end




MIOG_MainFrameReputationBarMixin = CreateFromMixins(MIOG_MainFrameBarMixin)

function MIOG_MainFrameReputationBarMixin:OnLoad()
    self:SetConfigFrames({
        self.Pin
    })

    self:SetPermanentVisibleFrames({
        self.Name,
        self.Background,
        self.BarArt,
        self.BarBorder,
    })
end

function MIOG_MainFrameReputationBarMixin:OnEnter()
    local data = self:GetData()

    if(data.id) then
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        RenownRewardUtil.AddMajorFactionToTooltip(GameTooltip, data.id)
        GameTooltip_AddColoredLine(GameTooltip, MAJOR_FACTION_BUTTON_TOOLTIP_VIEW_RENOWN, GREEN_FONT_COLOR)
        GameTooltip:Show()
    end
end

function MIOG_MainFrameReputationBarMixin:OnMouseDown(button)
    if(button == "RightButton") then
        MIOG_MainFrameBarMixin.OnMouseDown(self, button)

    else
        ReputationDetailViewRenownButtonMixin.OnClick(self, button)

    end
end

function MIOG_MainFrameReputationBarMixin:RefreshData()
    local data = self:GetData()

    if(data) then
        self.Pin:SetChecked(data.checked)
        self.Pin:SetScript("OnClick", function(selfButton)
            miog.Config:SetConfig("reputationBarsPinned." .. data.id, selfButton:GetChecked())

        end)

		local majorFactionData = C_MajorFactions.GetMajorFactionData(data.id)

        self.factionID = data.id
        
        if(majorFactionData.renownLevelThreshold) then
            self.Standing:SetText(majorFactionData.renownReputationEarned .. "/" .. majorFactionData.renownLevelThreshold)

        else
            self.Standing:SetText("")

        end

        self.Name:SetText("(" .. majorFactionData.renownLevel .. ") " .. majorFactionData.name)
        self.StatusBar:SetMinMaxValues(0, majorFactionData.renownLevelThreshold)
        self.StatusBar:SetValue(majorFactionData.renownReputationEarned)

        if(majorFactionData.factionFontColor) then
            local r, g, b = majorFactionData.factionFontColor.color:GetRGB()
            self.StatusBar:SetStatusBarColor(r, g, b, 1)

        else
            self.StatusBar:SetStatusBarColor(1, 1, 1, 1)

        end
    end
    
    local areFramesUnlocked = miog.Config:GetConfig("mainFrame.areFramesUnlocked")
    self:SetEditMode(areFramesUnlocked)
end







local selectedDungeonsList
local headers
local dungeonLists
local selectedDungeonID, selectedSubtypeID

MIOG_MainFrameDropdownMixin = {}

--[[
    LFG_SUBTYPEID_DUNGEON = 1
    LFG_SUBTYPEID_HEROIC = 2
    LFG_SUBTYPEID_RAID = 3
    LFG_SUBTYPEID_SCENARIO = 4
    LFG_SUBTYPEID_FLEXRAID = 5
    LFG_SUBTYPEID_WORLDPVP = 6
    LFG_SUBTYPEID_BATTLEFIELD = 7
    LFG_SUBTYPEID_TRAINING_GROUNDS = 8
]]
local function GetSubtypeHeaderName(id)
    if(id == LFG_SUBTYPEID_DUNGEON) then
        return LFG_TYPE_DUNGEON
        
    elseif(id == LFG_SUBTYPEID_HEROIC) then
        return LFG_TYPE_HEROIC_DUNGEON
        
    elseif(id == LFG_SUBTYPEID_RAID) then
        return RAID_FINDER

    elseif(id == LFG_SUBTYPEID_SCENARIO) then
        return TRACKER_HEADER_SCENARIO
        
    elseif(id == LFG_SUBTYPEID_FLEXRAID) then
        return FLEX_RAID
        
    elseif(id == LFG_SUBTYPEID_WORLDPVP) then
        return CHANNEL_CATEGORY_WORLD

    elseif(id == LFG_SUBTYPEID_BATTLEFIELD) then
        return BATTLEFIELDS
        
    elseif(id == LFG_SUBTYPEID_TRAINING_GROUNDS) then
        return PVP_TAB_TRAINING_GROUNDS

    end
end

local function IsRaidFinderDungeonDisplayable(id)
	local name, typeID, subtypeID, minLevel, maxLevel, _, _, _, expansionLevel = GetLFGDungeonInfo(id)
	local myLevel = UnitLevel("player")
	return myLevel >= minLevel and myLevel <= maxLevel and EXPANSION_LEVEL >= expansionLevel
end

local function AddDungeonToSortList(id, index)
    local name, typeID, subtypeID, minLevel, maxLevel, recLevel, minRecLevel, maxRecLevel, expLevel, groupID, fileID, difficultyID, maxPlayers, desc, isHolidayDungeon, bonusRep, minPlayers, isTimewalkingDungeon, name2, minGearLevel, isScalingDungeon, mapID = GetLFGDungeonInfo(id)
    local isEvent = isHolidayDungeon or isTimewalkingDungeon
    local isFollower = C_LFGInfo.IsLFGFollowerDungeon(id)
    local isRaid = subtypeID == LFG_SUBTYPEID_RAID
    local isRandom = typeID == 6
    local isNormalOrHeroic = not isEvent and not isFollower and not isRandom
    local key = isEvent and EVENTS_LABEL or isFollower and LFG_TYPE_FOLLOWER_DUNGEON or subtypeID

    if(not dungeonLists[key]) then
        dungeonLists[key] = {}
        
    end

    tinsert(dungeonLists[key], {
        id = id,
        index = index,
        name = name,
        mapID = mapID,
        subtypeID = subtypeID,
        difficultyID = difficultyID,
        betterDifficultyID = miog.GetBetterDifficultyOrder(difficultyID) or -1,
        minGearLevel = minGearLevel,
        isRandom = isRandom,
        isRaid = isRaid,
    })

    if(isNormalOrHeroic and not isRaid) then
        if(not dungeonLists[SPECIFIC_DUNGEONS]) then
            dungeonLists[SPECIFIC_DUNGEONS] = {}
            
        end

        tinsert(dungeonLists[SPECIFIC_DUNGEONS], {
            id = id,
            index = index,
            name = name,
            mapID = mapID,
            subtypeID = subtypeID,
            difficultyID = difficultyID,
            betterDifficultyID = miog.GetBetterDifficultyOrder(difficultyID) or -1,
            minGearLevel = minGearLevel,
            isSpecific = true
        })

    end
end

local function SortDungeons(k1, k2)
    if(k1.isSpecial ~= k2.isSpecial) then
        return k1.isSpecial
        
    elseif(k1.betterDifficultyID ~= k2.betterDifficultyID) then
        return k1.betterDifficultyID < k2.betterDifficultyID

    elseif(k1.subtypeID ~= k2.subtypeID) then
        return k1.subtypeID < k2.subtypeID

    elseif(k1.minGearLevel ~= k2.minGearLevel) then
        return k1.minGearLevel < k2.minGearLevel

    elseif(k1.isRandom ~= k2.isRandom) then
        return k1.isRandom

    elseif(k1.index ~= k2.index) then
        return k1.index < k2.index

    end

    return k1.name < k2.name
end

local queuedList = {}

local function GetSelectedDungeon(idTable)
    queuedList = GetLFGQueuedList(idTable.subtypeID == 2 and 1 or idTable.subtypeID, queuedList)

    return queuedList[idTable.dungeonID]
end

local function SetSelectedDungeon(idTable)
    selectedSubtypeID = idTable.subtypeID
    selectedDungeonID = idTable.dungeonID
    selectedDungeonsList = {}

    miog.Config:SetConfig("lastQueues", {subtypeID = selectedSubtypeID, dungeonID = selectedDungeonID})

    --miog.QueueForDungeon(selectedSubtypeID == 2 and 1 or selectedSubtypeID, selectedDungeonID)
    miog.RequeueForLastDungeons()

end

local function CheckIfSpecificDungeonIsSelected(idTable)
    return selectedDungeonsList[idTable.dungeonID] ~= nil

end

local function SelectSpecificDungeon(idTable)
    local dungeonID = idTable.dungeonID
    selectedSubtypeID = "SPECIFIC"
    selectedDungeonID = nil

    selectedDungeonsList[dungeonID] = not selectedDungeonsList[dungeonID] and dungeonID or nil
    LFGEnabledList[dungeonID] = selectedDungeonsList[dungeonID]

    miog.Config:SetConfig("lastQueues", {subtypeID = selectedSubtypeID, dungeonTable = selectedDungeonsList})
end

local customOrder = {
    EVENTS_LABEL,
    1,
    2,
    LFG_TYPE_FOLLOWER_DUNGEON,
    SPECIFIC_DUNGEONS,
    3,

}

local function SetupDropdown(dropdown, rootDescription)
    headers = {}
    dungeonLists = {}

    for index = 1, GetNumRandomDungeons() do
        local id = GetLFGRandomDungeonInfo(index)
        
        local isAvailableForAll, isAvailableForPlayer, hideIfNotJoinable = IsLFGDungeonJoinable(id)

        if(isAvailableForAll and (isAvailableForPlayer or not hideIfNotJoinable)) then
            AddDungeonToSortList(id)
        end
    end
    
    local lfdList = GetLFDChoiceOrder()
    if(lfdList) then
        for index, id in pairs(lfdList) do
            local isAvailableForAll, isAvailableForPlayer, hideIfNotJoinable = IsLFGDungeonJoinable(id)

            if(isAvailableForAll and (isAvailableForPlayer or not hideIfNotJoinable)) then
                AddDungeonToSortList(id)

            end
        end
    end 
    
    for rfIndex = 1, GetNumRFDungeons() do
        local id = GetRFDungeonInfo(rfIndex)

        local isAvailable, isAvailableToPlayer, hideIfNotJoinable = IsLFGDungeonJoinable(id)
        if(not hideIfNotJoinable or isAvailable) then
            if (isAvailable or isAvailableToPlayer or IsRaidFinderDungeonDisplayable(id)) then
                AddDungeonToSortList(id, rfIndex)
            end
        end
    end

    local lastSpecificDifficulty, lastMapID

    for k, v in ipairs(customOrder) do
        if(dungeonLists[v]) then
            local dungeonList = dungeonLists[v]
            table.sort(dungeonList, SortDungeons)

            headers[v] = rootDescription:CreateButton(type(v) == "number" and GetSubtypeHeaderName(v) or v, function() return selectedSubtypeID == v.subtypeID end)

            local header = headers[v]

            for _, dungeonInfo in ipairs(dungeonList) do
                local button

                if(dungeonInfo.isSpecific) then
                    if(not lastSpecificDifficulty) then
                        header:QueueTitle(DifficultyUtil.GetDifficultyName(dungeonInfo.difficultyID))

                    else
                        if(lastSpecificDifficulty ~= dungeonInfo.difficultyID) then
                            header:QueueSpacer()
                            header:QueueTitle(DifficultyUtil.GetDifficultyName(dungeonInfo.difficultyID))

                        end
                    end

                    button = header:CreateCheckbox(dungeonInfo.name, CheckIfSpecificDungeonIsSelected, SelectSpecificDungeon, {dungeonID = dungeonInfo.id, subtypeID = dungeonInfo.subtypeID})

                    lastSpecificDifficulty = dungeonInfo.difficultyID
                elseif(dungeonInfo.isRandom) then
                    button = header:CreateRadio(dungeonInfo.name, GetSelectedDungeon, SetSelectedDungeon, {dungeonID = dungeonInfo.id, subtypeID = dungeonInfo.subtypeID})
                    header:QueueSpacer()

                elseif(dungeonInfo.isRaid) then
                    if(lastMapID ~= dungeonInfo.mapID) then
                        if(lastMapID) then
                            header:QueueSpacer()
                            
                        end

                        header:CreateTitle(dungeonInfo.name)
                        lastMapID = dungeonInfo.mapID

                    end

                    button = header:CreateRadio(dungeonInfo.name, GetSelectedDungeon, SetSelectedDungeon, {dungeonID = dungeonInfo.id, subtypeID = dungeonInfo.subtypeID})

                else
                    button = header:CreateRadio(dungeonInfo.name, GetSelectedDungeon, SetSelectedDungeon, {dungeonID = dungeonInfo.id, subtypeID = dungeonInfo.subtypeID})

                end

                button:AddInitializer(function(selfButton, description, menu)
                    local mapInfo = miog.GetMapInfo(dungeonInfo.mapID)

                    if(mapInfo) then
                        local leftTexture = selfButton:AttachTexture()
                        leftTexture:SetSize(16, 16)
                        leftTexture:SetPoint("LEFT", selfButton, "LEFT", 16, 0)
                        leftTexture:SetTexture(mapInfo.buttonImage2)

                        selfButton.fontString:SetPoint("LEFT", leftTexture, "RIGHT", 5, 0)

                        return selfButton.fontString:GetUnboundedStringWidth() + 18 + 5

                    end
                end)
            end
        end
    end
    
    if(headers[SPECIFIC_DUNGEONS]) then
        local header = headers[SPECIFIC_DUNGEONS]
        local button = header:CreateHighlightButton(">>> " .. FIND_A_GROUP .. " <<<", function() miog.RequeueForLastDungeons() end, {}, function() end)
        button:AddInitializer(function(selfButton, description, _menu)
            selfButton.Text:ClearAllPoints()
            selfButton.Text:SetPoint("CENTER")

        end)

    
    end

    rootDescription:CreateRadio(PET_BATTLE_PVP_QUEUE, function() return C_PetBattles.GetPVPMatchmakingInfo() ~= nil end, function()
        C_PetBattles.StartPVPMatchmaking()

    end)
end

function MIOG_MainFrameDropdownMixin:RegisterAllEvents()
    self:RegisterEvent("LFG_UPDATE_RANDOM_INFO")
    self:RegisterEvent("LFG_UPDATE")
    self:RegisterEvent("LFG_LOCK_INFO_RECEIVED")
    self:RegisterEvent("PVP_BRAWL_INFO_UPDATED")
    self:RegisterEvent("LFG_LIST_AVAILABILITY_UPDATE")

end

function MIOG_MainFrameDropdownMixin:OnEvent(event)

end

function MIOG_MainFrameDropdownMixin:OnLoad()
    WowStyle1DropdownMixin.OnLoad(self)

    self:SetDefaultText("Select an activity")

    selectedDungeonID, selectedSubtypeID = -1, -1
    selectedDungeonsList = {}

    self:SetupMenu(SetupDropdown)

    self:RegisterAllEvents()
end





MIOG_MainFrameCurrencyBarMixin = {}

function MIOG_MainFrameCurrencyBarMixin:RegisterAllEvents()
    self:RegisterEvent("CURRENCY_DISPLAY_UPDATE")

end

function MIOG_MainFrameCurrencyBarMixin:Refresh()
    local currencies = miog.GetSeasonalCurrencies(C_MythicPlus.GetCurrentSeason())

    if(currencies) then
        local dataProvider = CreateDataProvider()

        for k, v in ipairs(currencies) do
            local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(v.id)
            local text

            if(currencyInfo.maxQuantity > 0) then
                if(currencyInfo.totalEarned > 0) then
                    local leftToEarn = currencyInfo.maxQuantity - currencyInfo.totalEarned

                    if(leftToEarn > 0) then
                        text = currencyInfo.quantity .. "(" .. WrapTextInColorCode(leftToEarn, GREEN_FONT_COLOR:GenerateHexColor()) .. ")"

                    else
                        text = currencyInfo.quantity .. "(" .. WrapTextInColorCode(0, RED_FONT_COLOR:GenerateHexColor()) .. ")"

                    end
                else
                    text = currencyInfo.quantity .. "(" .. currencyInfo.maxQuantity .. ")"

                end

            else
                text = currencyInfo.quantity

            end

            dataProvider:Insert({
                id = v.id,
                text = text
            })
        end
        
        self.ScrollBox:SetDataProvider(dataProvider)
    end
end

function MIOG_MainFrameCurrencyBarMixin:OnEvent()
    self:Refresh()
    
end

function MIOG_MainFrameCurrencyBarMixin:OnShow()
    self:Refresh()

end

function MIOG_MainFrameCurrencyBarMixin:OnLoad()
    local view = CreateScrollBoxListLinearView(0, 0, 2, 0, 6)
    view:SetHorizontal(true)

    local function Initializer(frame, data)
        local currencyInfo = C_CurrencyInfo.GetCurrencyInfo(data.id)
        frame.Icon:SetTexture(currencyInfo.iconFileID)
        frame.Text:SetText(data.text)

        frame.id = data.id
	end
	
    view:SetElementExtentCalculator(function(_, data)
        self.InvisibleText:SetText(data.text)
        return self.InvisibleText:GetUnboundedStringWidth() + 18
    end)
	view:SetElementInitializer("MIOG_MainFrameCurrencyBarFrameTemplate", Initializer)

    self.ScrollBox:Init(view)
    self:RegisterAllEvents()
    
    miog.initAndAddGrayBorder(self, 1)
end



MIOG_MainFrameLastGroupPanelMixin = {}

function MIOG_MainFrameLastGroupPanelMixin:Refresh()
    local groupID = miog.Config:GetConfig("lastGroupID")

    if(groupID) then
        local name, groupOrder = C_LFGList.GetActivityGroupInfo(groupID)

        if(name) then
            self.Text:SetText(name)

            local spellIDs = miog.GetTeleportSpellID(groupID)

            if(spellIDs) then
                for k, spellID in ipairs(spellIDs) do
                    local isKnown = C_SpellBook.IsSpellInSpellBook(spellID)

                    if(isKnown) then
                        self.SpellButton:SetSpellID(spellID)

                        break
                    end
                end

                self.SpellButton:Show()
            else
                self.SpellButton:Hide()
                self.SpellButton:ClearSpellID()

            end

            self:Show()
        else
            self:Hide()

        end
    else
        self:Hide()

    end
end

function MIOG_MainFrameLastGroupPanelMixin:OnEvent(event, ...)
    if(event == "LFG_LIST_APPLICATION_STATUS_UPDATED") then
        local resultID, new = ...

        if(new == "inviteaccepted") then
            local searchResultInfo = miog.GetSecureSearchResultInfo(resultID)

            if(searchResultInfo) then
                local activityInfo = C_LFGList.GetActivityInfoTable(searchResultInfo.activityIDs[1])

                if(activityInfo) then
                    miog.Config:SetConfig("lastGroupID", activityInfo.groupFinderActivityGroupID)
                    
                    self:Refresh()
                end
            end

        elseif(new == "applied") then
            self:Refresh()

        end
    end
end

function MIOG_MainFrameLastGroupPanelMixin:OnLoad()
    self:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")

    local visualTable = {
        edgeFile="Interface\\ChatFrame\\ChatFrameBackground",
        edgeSize =  1,
    }
    
    local r, g, b, a = GRAY_FONT_COLOR:GetRGBA()
    
	self:SetBackdrop(visualTable)
	self:SetBackdropBorderColor(r, g, b, a)
end




MIOG_MainFrameLastGroupPanelSpellButtonMixin = {}

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:ClearSpellID()
    self:ClearAttribute("spell")

end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:SetSpellID(spellID)
    self:SetAttribute("spell", spellID)

    local spell = Spell:CreateFromSpellID(spellID)

    spell:ContinueOnSpellLoad(function()
        local spellInfo = C_Spell.GetSpellInfo(spellID)

        self:SetNormalTexture(spellInfo.iconID)
        self:GetNormalTexture():SetDrawLayer("BORDER")
    end)
end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:UpdateCooldown()
    local spellID = self:GetAttribute("spell")

    if(spellID) then
        local spellCooldownInfo = C_Spell.GetSpellCooldown(spellID)

        if(spellCooldownInfo.isActive) then
            self.Cooldown:SetCooldown(spellCooldownInfo.startTime, spellCooldownInfo.duration)

        else
            spellCooldownInfo = C_Spell.GetSpellCooldown(61304)

            self.Cooldown:SetCooldown(spellCooldownInfo.startTime, spellCooldownInfo.duration)

        end
    end
end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:OnEnter()
    local spellID = self:GetAttribute("spell")

    if(spellID) then
        local spell = Spell:CreateFromSpellID(spellID)

        spell:ContinueOnSpellLoad(function()
            local spellInfo = C_Spell.GetSpellInfo(spellID)

            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip_AddHighlightLine(GameTooltip, spellInfo.name)
            GameTooltip:AddLine(C_Spell.GetSpellDescription(spellID) )
            GameTooltip:Show()
        end)
    end
end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:OnEvent()
    self:UpdateCooldown()

end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:OnLoad()
    self:RegisterEvent("SPELL_UPDATE_COOLDOWN")

end

function MIOG_MainFrameLastGroupPanelSpellButtonMixin:OnShow()
    self:UpdateCooldown()

end