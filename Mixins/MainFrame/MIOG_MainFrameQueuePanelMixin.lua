local addonName, miog = ...

local busyColor = CreateColor(1, 1, 0, 1)

local forceHideFramesTable = {}

MIOG_MainFrameQueuePanelMixin = {}

--QueueStatusFrame events for queues
function MIOG_MainFrameQueuePanelMixin:RegisterAllEvents()
	--For Plunderstorm 
	self:RegisterEvent("LOBBY_MATCHMAKER_QUEUE_STATUS_UPDATE");
	self:RegisterEvent("LOBBY_MATCHMAKER_QUEUE_ABANDONED");
	self:RegisterEvent("LOBBY_MATCHMAKER_QUEUE_POPPED");
	self:RegisterEvent("LOBBY_MATCHMAKER_QUEUE_EXPIRED");
	self:RegisterEvent("LOBBY_MATCHMAKER_QUEUE_ERROR");

	--For LFG
	self:RegisterEvent("LFG_UPDATE");
	self:RegisterEvent("LFG_ROLE_CHECK_UPDATE");
	self:RegisterEvent("LFG_READY_CHECK_UPDATE");
	self:RegisterEvent("LFG_PROPOSAL_UPDATE");
	self:RegisterEvent("LFG_PROPOSAL_FAILED");
	self:RegisterEvent("LFG_PROPOSAL_SUCCEEDED");
	self:RegisterEvent("LFG_PROPOSAL_SHOW");
	self:RegisterEvent("LFG_QUEUE_STATUS_UPDATE");

	--For LFGList
	self:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE");
	self:RegisterEvent("LFG_LIST_SEARCH_RESULTS_RECEIVED");
	self:RegisterEvent("LFG_LIST_SEARCH_RESULT_UPDATED");
	self:RegisterEvent("LFG_LIST_APPLICANT_UPDATED");

	--For PvP
	self:RegisterEvent("UPDATE_BATTLEFIELD_STATUS");
	self:RegisterEvent("PVP_BRAWL_INFO_UPDATED");

	--For World PvP stuff
	self:RegisterEvent("ZONE_CHANGED_NEW_AREA");
	self:RegisterEvent("ZONE_CHANGED");

	--For Pet Battles
	self:RegisterEvent("PET_BATTLE_QUEUE_STATUS");

    self:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")

    EventRegistry:RegisterCallback("Miog.QueuePanel.Hide", function(_, resultID)
        forceHideFramesTable[resultID] = true
        self:Refresh()
    end, self)
end

function MIOG_MainFrameQueuePanelMixin:OnShow()
    self:Refresh()
    
end

function MIOG_MainFrameQueuePanelMixin:OnLoad()
    local view = CreateScrollBoxListLinearView(1, 1, 1, 2, 4)

    local function Initializer(frame, data)
        frame.StatusFrame:Hide()
        frame.CancelButton:Show()
        frame:Refresh()

	end

    view:SetElementFactory(function(factory, data)
		factory(data.template, Initializer)

    end)
    view:SetElementResetter(function(frame, data)
        frame:Reset()

    end)
    
    local visualTable = {
        edgeFile="Interface\\ChatFrame\\ChatFrameBackground",
        edgeSize =  1,
    }
    
    local r, g, b, a = GRAY_FONT_COLOR:GetRGBA()
    
	self:SetBackdrop(visualTable)
	self:SetBackdropBorderColor(r, g, b, a)

    self.ScrollBox:Init(view)
    self:RegisterAllEvents()
end

function MIOG_MainFrameQueuePanelMixin:RefreshQueues(dataProvider)
    for categoryID = 1, NUM_LE_LFG_CATEGORYS do
		local mode, submode = GetLFGMode(categoryID)

		if(mode and submode ~= "noteleport") then
			local queuedList = GetLFGQueuedList(categoryID, nil) or {}
			
			local length = 0

			for _ in pairs(queuedList) do
				length = length + 1

			end
		
			local activeID = select(18, GetLFGQueueStats(categoryID))
			local isRaidFinder = categoryID == LE_LFG_CATEGORY_RF

			for queueID, queued in pairs(queuedList) do
				local isCurrentlyActive = activeID == queueID
				
				if(isCurrentlyActive or isRaidFinder) then
                    dataProvider:Insert({
                        template = "MIOG_MainFrameQueuePanelLFGQueueFrameTemplate",
                        type = "queue",
                        index = queueID,
                        categoryID = categoryID,
                        queueID = queueID,
                        isSpecific = categoryID == LE_LFG_CATEGORY_LFD and length > 1,
                        isRaidFinder = isRaidFinder,
                        minimized = true
                    })
				end
			end
		end
	end
end

function MIOG_MainFrameQueuePanelMixin:UpdatePVPQueues(dataProvider)
	for i=1, GetMaxBattlefieldID() do
		local status = GetBattlefieldStatus(i);

		if(status and status ~= "none" and status ~= "error") then
			dataProvider:Insert({
				template = "MIOG_MainFrameQueuePanelFrameTemplate",
				index = i,
				type = "battlefield"
			})
		end
	end
end

function MIOG_MainFrameQueuePanelMixin:UpdatePetBattleQueue(dataProvider)
	if(C_PetBattles.GetPVPMatchmakingInfo()) then
		dataProvider:Insert({
			template = "MIOG_MainFrameQueuePanelFrameTemplate",
            index = -1,
			type = "petbattle",
		})

	end
end

function MIOG_MainFrameQueuePanelMixin:RefreshGroupFinderApplications(dataProvider)
    local applications = C_LFGList.GetApplications()

	if(applications and #applications > 0) then
		for appIndex, v in ipairs(applications) do
			local resultID, appStatus, pendingStatus, appDuration, appRole = C_LFGList.GetApplicationInfo(v)

			if(resultID and miog.CanAccessValue(appDuration) and not (appStatus == "inviteaccepted" or appStatus == "cancelled") and not forceHideFramesTable[resultID]) then
				dataProvider:Insert({
					template = "MIOG_MainFrameQueuePanelApplicationFrameTemplate",
                    index = resultID,
                    applied = appStatus == "applied",
                    type = "application",
					resultID = resultID,
				})
			end
		end
	end
end

function MIOG_MainFrameQueuePanelMixin:RefreshListing(dataProvider)
	local isActive = C_LFGList.HasActiveEntryInfo()

	if (isActive) then
        dataProvider:Insert({
            template = "MIOG_MainFrameQueuePanelListingFrameTemplate",
            index = -1,
            type = "listing"
        })
	end
end

function MIOG_MainFrameQueuePanelMixin:RefreshAllPanels(dataProvider)
	self:RefreshQueues(dataProvider)
    self:RefreshListing(dataProvider)
    self:RefreshGroupFinderApplications(dataProvider)
    self:UpdatePVPQueues(dataProvider)
    self:UpdatePetBattleQueue(dataProvider)
end

local function IndexSort(k1, k2)
    return k1.index < k2.index

end

local function ComplexSort(k1, k2)
    if(k1.applied ~= k2.applied) then
        return k1.applied

    end

    return k1.index < k2.index
end

local currentSort = IndexSort


function MIOG_MainFrameQueuePanelMixin:Refresh()
    local dataProvider = CreateDataProvider()
    
    self:RefreshAllPanels(dataProvider)

    self.Title:SetShown(dataProvider:GetSize() == 0 and self.expanded ~= false)

    dataProvider:SetSortComparator(currentSort)

    self.ScrollBox:SetDataProvider(dataProvider)
end


function MIOG_MainFrameQueuePanelMixin:OnEvent(event, ...)
    if(event == "LFG_LIST_SEARCH_RESULTS_RECEIVED") then
        forceHideFramesTable = {}

    elseif(event == "LFG_LIST_APPLICATION_STATUS_UPDATED") then
        currentSort = ComplexSort

        local resultID, newStatus, oldStatus = ...

        if(newStatus == "cancelled") then
            forceHideFramesTable[resultID] = true

        end

    elseif(event == "LFG_LIST_SEARCH_RESULTS_RECEIVED") then
        currentSort = IndexSort

    end

    self:Refresh()
end




MIOG_MainFrameQueuePanelFrameMixin = {}

function MIOG_MainFrameQueuePanelFrameMixin:Refresh()

end

function MIOG_MainFrameQueuePanelFrameMixin:OnLoad()
    self.backgroundKey = "buttonImage2"
    self.iconKey = "buttonImage2"

    self.Background:SetPoint("TOPLEFT", 2, -2)
    self.Background:SetPoint("BOTTOMRIGHT", -2, 2)
    
    self.duration = C_DurationUtil.CreateDuration()

    self.ProgressBar:SetMinMaxValues(0, 1)
    self.ProgressBar:SetValue(0)

    if NumyFunctionProfiler then
        NumyFunctionProfiler:WrapModules('MythicIOGrabber', 'miog_queuepanel', self, 5);
    end
end

function MIOG_MainFrameQueuePanelFrameMixin:Reset()
    self.duration:SetToDefaults()

    if(self.timer) then
        self.timer:Cancel()
    
    end

    self:Show()
end

function MIOG_MainFrameQueuePanelFrameMixin:SetInfoByActivityID(activityID)
    if(activityID) then
        local activityInfo =  miog.GetActivityInfo(activityID)
        --self.Background:SetTexture(activityInfo[self.backgroundKey], "MIRROR", "MIRROR")
        self.Icon:SetTexture(activityInfo[self.iconKey], "MIRROR", "MIRROR")

    end
end

function MIOG_MainFrameQueuePanelFrameMixin:SetInfoByMapID(mapID)
    if(mapID) then
        local mapInfo = miog.GetMapInfo(mapID)
        --self.Background:SetTexture(mapInfo[self.backgroundKey], "MIRROR", "MIRROR")
        self.Icon:SetTexture(mapInfo[self.iconKey], "MIRROR", "MIRROR")

    end
end



MIOG_MainFrameQueuePanelFrameCancelButtonMixin = {}

function MIOG_MainFrameQueuePanelFrameCancelButtonMixin:OnClick()
    local data = self:GetParent():GetData()

    if(data) then
        if(data.type == "queue") then
            LeaveSingleLFG(data.categoryID, data.queueID)

        elseif(data.type == "application") then
            local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

            if(searchResultInfo) then
                EventRegistry:TriggerEvent("Miog.QueuePanel.Hide", data.resultID)
                C_LFGList.CancelApplication(data.resultID)

            end

        elseif(data.type == "listing") then
            C_LFGList.RemoveListing()

        end
    end
end




local secondsFormatter = C_StringUtil.CreateSecondsFormatter();
secondsFormatter:SetDefaultAbbreviation(Enum.SecondsFormatterAbbreviation.OneLetter);
secondsFormatter:SetRounding(Enum.SecondsFormatterRounding.Truncate);
--secondsFormatter:SetCanRoundUpLastUnit(true);
secondsFormatter:SetMinInterval(Enum.SecondsFormatterInterval.Seconds);
secondsFormatter:SetStripIntervalWhitespace(true)
--secondsFormatter:SetMaxIntervalCurve(maxIntervalCurve);
--efaultAuraDurationFormatter:SetDesiredUnitCount(1);

MIOG_MainFrameQueuePanelApplicationFrameMixin = {}

function MIOG_MainFrameQueuePanelApplicationFrameMixin:TimerFunction(resultID)
    if(resultID) then
        local _, appStatus, pendingStatus, appDuration, appRole = C_LFGList.GetApplicationInfo(resultID)

        if(appDuration and miog.CanAccessValue(appDuration)) then
            self.duration:SetTimeFromEnd(GetTime(), appDuration)

            self.ProgressBarText:SetText(self.duration:FormatElapsedDuration(secondsFormatter, 1))
            self.ProgressBar:SetValue(appDuration)

        end
    end
end

function MIOG_MainFrameQueuePanelApplicationFrameMixin:OnEnter()
    local data = self:GetData()
    local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT", 25, 0);

    if(searchResultInfo) then
        LFGListUtil_SetSearchEntryTooltip(GameTooltip, data.resultID);

        if(canaccessvalue(searchResultInfo.crossFactionListing)) then
            LFGListSearchPanel_EvaluateTutorial(LFGListFrame.SearchPanel, self)
        end

    else
        GameTooltip:SetText(ERR_NOT_IN_COMBAT)

    end

    GameTooltip:Show();
end

function MIOG_MainFrameQueuePanelApplicationFrameMixin:UpdateStatus(resultID)
    local _, appStatus, pendingStatus, appDuration, appRole = C_LFGList.GetApplicationInfo(resultID)

    if(miog.CanAccessValue(appDuration) and appStatus ~= "none" and appStatus ~= "applied") then
        local roleCheck = pendingStatus == "applied" and C_LFGList.GetRoleCheckInfo()

        local statusString = roleCheck and "roleCheck" or appStatus
        local statusInfo = miog.GetApplicantStatusInfo(statusString)

        if(statusInfo) then
            self.StatusFrame.Text:SetText(statusInfo.text)
            self.StatusFrame.Text:SetTextColor(statusInfo.color:GetRGBA())
            
        else
            self.StatusFrame.Text:SetText("MISSING")
            self.StatusFrame.Text:SetTextColor(WHITE_FONT_COLOR:GetRGBA())

        end

        self.StatusFrame:Show()

    end
end

function MIOG_MainFrameQueuePanelApplicationFrameMixin:Refresh()
    local data = self:GetData()
    local searchResultInfo = miog.GetSecureSearchResultInfo(data.resultID)

    if(searchResultInfo) then
        self.resultID = data.resultID

        self.TopText:SetText(searchResultInfo.name)

        local activityID = searchResultInfo.activityIDs[1]
        local activityInfo =  miog.GetActivityInfo(activityID)
        self.BottomText:SetText(activityInfo.fullName)
        miog.SetTextColorsWithSearchResultAndActivity(self.BottomText, searchResultInfo, activityInfo)

        self.ProgressBar:SetMinMaxValues(0, 300)
        self:SetInfoByActivityID(activityID)

        if(not self.timer or self.timer:IsCancelled()) then
            self.timer = C_Timer.NewTicker(1, function() self:TimerFunction(data.resultID) end)

        end

        self:UpdateStatus(data.resultID)
    else
        self.CancelButton:Hide()
        self.StatusFrame.Text:SetText(ERR_NOT_IN_COMBAT)
        self.StatusFrame.Text:SetTextColor(WHITE_FONT_COLOR:GetRGBA())
        self.StatusFrame:Show()

    end

    -- if filtered then red
    -- if invited then green / if multi invite click on frame to accept specific invite
end




MIOG_MainFrameQueuePanelLFGQueueFrameMixin = {}

function MIOG_MainFrameQueuePanelLFGQueueFrameMixin:TimerFunction(queuedTime)
    if(queuedTime and miog.CanAccessValue(queuedTime)) then
        self.duration:SetTimeFromStart(queuedTime, GetTime())

        self.ProgressBarText:SetText(self.duration:FormatElapsedDuration(secondsFormatter, 1))
        self.ProgressBar:SetValue(self.duration:GetElapsedDuration())

    end
end

function MIOG_MainFrameQueuePanelLFGQueueFrameMixin:OnEnter()
    local data = self:GetData()
    local queueID = data.queueID
    local categoryID = data.categoryID

    local name, typeID, subtypeID, minLevel, maxLevel, recLevel, minRecLevel, maxRecLevel, expansionLevel, groupID, fileID, difficulty, maxPlayers, description, isHoliday, bonusRep, minPlayersDisband, isTimewalker, altName, minGearLevel, isScalingDungeon, mapID = GetLFGDungeonInfo(queueID)
    local hasData, leaderNeeds, tankNeeds, healerNeeds, dpsNeeds, totalTanks, totalHealers, totalDPS, instanceType, instanceSubType, instanceName, averageWait, tankWait, healerWait, damageWait, myWait, queuedTime = GetLFGQueueStats(categoryID, queueID)

    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(data.isSpecific and MULTIPLE_DUNGEONS or name)

    if(altName and name ~= altName) then
        GameTooltip:AddLine(altName)
        
    end

    if(data.isSpecific) then
        local queuedList = GetLFGQueuedList(data.categoryID, {})
        local sortedList = {}

        for separateQueueID in pairs(queuedList) do
            local separateName, _, _, _, _, _, _, _, _, _, _, separateDifficultyID = GetLFGDungeonInfo(separateQueueID)

            tinsert(sortedList, {
                name = separateName,
                difficultyID = separateDifficultyID,
                dungeonID = separateQueueID
            })
        end

        table.sort(sortedList, function(k1, k2)
            if(k1.difficultyID ~= k2.difficultyID) then
                return k2.difficultyID
            end

            return k2.dungeonID > k1.dungeonID
        end)

        for _, v in ipairs(sortedList) do
            GameTooltip:AddLine(GetDifficultyInfo(v.difficultyID) .. " " .. v.name)

        end

    else
        GameTooltip:AddLine(GetDifficultyInfo(difficulty))

    end

    if(miog.IsPlayerAtMaxLevel() and minLevel == UnitLevel("player")) then
        GameTooltip:AddLine(CLUB_FINDER_MAX_LEVEL_ONLY)

    end

    GameTooltip_AddBlankLineToTooltip(GameTooltip)
    GameTooltip:AddLine(string.format("%d - %d players", minPlayersDisband and minPlayersDisband > 0 and minPlayersDisband or 1, maxPlayers))

    if(isTimewalker) then
        GameTooltip_AddBlankLineToTooltip(GameTooltip)
        GameTooltip:AddLine(PLAYER_DIFFICULTY_TIMEWALKER)

    end

    if(isHoliday) then
        GameTooltip_AddBlankLineToTooltip(GameTooltip)
        GameTooltip:AddLine(CALENDAR_FILTER_HOLIDAYS)

    end

    if(bonusRep > 0) then
        GameTooltip_AddBlankLineToTooltip(GameTooltip)
        GameTooltip:AddLine(string.format(LFG_BONUS_REPUTATION, bonusRep))
        
    end

    if(hasData) then
        GameTooltip_AddBlankLineToTooltip(GameTooltip)
        GameTooltip:AddLine(string.format(LFG_LIST_TOOLTIP_MEMBERS, totalTanks + totalHealers + totalDPS - tankNeeds - healerNeeds - dpsNeeds, totalTanks - tankNeeds, totalHealers - healerNeeds, totalDPS - dpsNeeds))

        if(queuedTime > 0) then
            GameTooltip_AddBlankLineToTooltip(GameTooltip)
            GameTooltip:AddLine(string.format(TIME_IN_QUEUE, SecondsToClock(GetTime() - queuedTime)))

        end

        local myWaitOk = myWait > 0
        local averageWaitOk = averageWait > 0
        local tankWaitOk = tankWait > 0
        local healerWaitOk = healerWait > 0
        local damageWaitOk = damageWait > 0
        
        if(myWaitOk or averageWaitOk or tankWaitOk or healerWaitOk or damageWaitOk) then
            GameTooltip_AddBlankLineToTooltip(GameTooltip)
            GameTooltip:AddLine("Wait times:")

            if (myWaitOk) then
                GameTooltip:AddLine(string.format("~ |cffffffff%s|r", SecondsToClock(myWait)))
            end

            if (averageWaitOk) then
                GameTooltip:AddLine(string.format("Ø |cffffffff%s|r", SecondsToClock(averageWait)))
            end

            if (tankWaitOk) then
                GameTooltip:AddLine(string.format("|A:GO-icon-role-Header-Tank:14:14|a |cffffffff%s|r", SecondsToClock(tankWait)))
            end

            if (healerWaitOk) then
                GameTooltip:AddLine(string.format("|A:GO-icon-role-Header-Healer:14:14|a |cffffffff%s|r", SecondsToClock(healerWait)))
            end

            if (damageWaitOk) then
                GameTooltip:AddLine(string.format("|A:GO-icon-role-Header-DPS:14:14|a |cffffffff%s|r", SecondsToClock(damageWait)))
            end

        end
    end
        
    GameTooltip:Show()
end

function MIOG_MainFrameQueuePanelLFGQueueFrameMixin:GetDifficultyStringForCurrentQueue()
    local difficultyString
    local data = self:GetData()

    if(data) then
        if(data.isSpecific) then
            local difficultiesDone = {}
            local queuedList = GetLFGQueuedList(data.categoryID, {})

            for separateQueueID in pairs(queuedList) do
                local _, _, _, _, _, _, _, _, _, _, _, separateDifficulty = GetLFGDungeonInfo(separateQueueID)

                if(not difficultiesDone[separateDifficulty]) then
                    if(not difficultyString) then
                        difficultyString = GetDifficultyInfo(separateDifficulty)
                        
                    else
                        difficultyString = difficultyString .. " & " .. GetDifficultyInfo(separateDifficulty)

                    end

                    difficultiesDone[separateDifficulty] = true
                end
            end

            return difficultyString
        else
            local _, _, _, _, _, _, _, _, _, _, _, difficultyID = GetLFGDungeonInfo(data.queueID)
            return GetDifficultyInfo(difficultyID)

        end
    else
        return ""

    end
end

function MIOG_MainFrameQueuePanelLFGQueueFrameMixin:Refresh()
    local data = self:GetData()
    --local hasQueueData, leaderNeeds, tankNeeds, healerNeeds, dpsNeeds, totalTanks, totalHealers, totalDPS, instanceType, instanceSubType, instanceName, averageWait, tankWait, healerWait, damageWait, myWait, queuedTime = GetLFGQueueStats(data.categoryID, data.queueID)

    local name, typeID, subtypeID, minLevel, maxLevel, recLevel, minRecLevel, maxRecLevel, expansionLevel, groupID, fileID, difficulty, maxPlayers, description, isHoliday, bonusRep, minPlayersDisband, isTimewalker, name2, minGearLevel, isScalingDungeon, mapID = GetLFGDungeonInfo(data.queueID)
    local hasData, leaderNeeds, tankNeeds, healerNeeds, dpsNeeds, totalTanks, totalHealers, totalDPS, instanceType, instanceSubType, instanceName, averageWait, tankWait, healerWait, damageWait, myWait, queuedTime = GetLFGQueueStats(data.categoryID, data.queueID)

    if(hasData) then
        self.TopText:SetText(data.isSpecific and MULTIPLE_DUNGEONS or instanceName)

        local difficultyString = self:GetDifficultyStringForCurrentQueue()

        self.BottomText:SetText(string.format(DUNGEON_DIFFICULTY_BANNER_TOOLTIP, difficultyString))
        self.ProgressBar:SetMinMaxValues(0, myWait and myWait > 0 and myWait or averageWait and averageWait > 0 and averageWait or 3600)

        if(tankNeeds and healerNeeds and dpsNeeds) then
            local totalNumOfPlayers = maxPlayers - tankNeeds - healerNeeds - dpsNeeds

            if(totalNumOfPlayers > 1) then
                self.TopText:SetTextColor(busyColor:GetRGBA())
                self.TopText:SetText("(" .. (totalNumOfPlayers / maxPlayers * 100) .. "%) " .. self.TopText:GetText())

                --CREATE MINIMIZED TEMPLATE
                if(self.minimized) then
                    self.BackgroundOverlay:Show()
                    self.BackgroundOverlay:SetVertexColor(busyColor:GetRGBA())

                else
                    self.BackgroundOverlay:Hide()

                end
            else
                self.TopText:SetTextColor(1, 1, 1, 1)

            end
        end

        if(not self.timer or self.timer:IsCancelled()) then
            self.timer = C_Timer.NewTicker(1, function() self:TimerFunction(queuedTime) end)

        end

        self.CancelButton:Show()

        if(mapID and not data.isSpecific) then
            self:SetInfoByMapID(mapID)

        else
            self.Icon:SetTexture("Interface/LFGFRAME/UI-LFG-BACKGROUND-RANDOMDUNGEON.blp")

        end

    else
        self.TopText:SetText("No data yet")
        self.BottomText:SetText("")
        self.Icon:SetTexture()

    end
end





MIOG_MainFrameQueuePanelMiniPanel = {}

function MIOG_MainFrameQueuePanelMiniPanel:OnLoad()
    

end





MIOG_MainFrameQueuePanelListingFrameMixin = {}

function MIOG_MainFrameQueuePanelListingFrameMixin:TimerFunction(duration)
    if(duration and miog.CanAccessValue(duration)) then
        self.offset = self.offset + 1

        self.duration:SetTimeFromEnd(GetTime() + self.offset, duration)

        self.ProgressBar:SetValue((duration - self.offset) / 1800)
        self.ProgressBarText:SetText(self.duration:FormatElapsedDuration(secondsFormatter, 1))

    end
end

function MIOG_MainFrameQueuePanelListingFrameMixin:OnEnter()
    local activeEntryInfo = miog.GetSecureActiveEntryInfo()
    
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

    if(activeEntryInfo) then
        GameTooltip:SetText(activeEntryInfo.name)
        GameTooltip:AddLine(QUEUED_STATUS_LISTED)
        GameTooltip:AddLine(activeEntryInfo.comment)

	    local numApplicants, numActiveApplicants = C_LFGList.GetNumApplicants()
        GameTooltip:AddLine(string.format(LFG_LIST_PENDING_APPLICANTS, numActiveApplicants))
        

    else
        GameTooltip:SetText("Can't access secret values at this moment")

    end

    GameTooltip:Show()
end

function MIOG_MainFrameQueuePanelListingFrameMixin:Refresh()
    --local data = self:GetData()
    local activeEntryInfo = miog.GetSecureActiveEntryInfo()
    
    self.ProgressBar:SetMinMaxValues(0, 1)
    self.offset = 0

    if(activeEntryInfo) then
        self.TopText:SetText(activeEntryInfo.name)

        local _, numActiveApplicants = C_LFGList.GetNumApplicants()
        self.BottomText:SetText(string.format(LFG_LIST_PENDING_APPLICANTS, numActiveApplicants))

        if(numActiveApplicants > 0) then
            self.BackgroundBorder:SetVertexColor(busyColor:GetRGBA())
            self.BottomText:SetTextColor(busyColor:GetRGBA())

        else
            local r, g, b, a = GRAY_FONT_COLOR:GetRGBA()
            self.BackgroundBorder:SetVertexColor(r, g, b, a)
            self.BottomText:SetTextColor(1, 1, 1, 1)

        end
        
        self:SetInfoByActivityID(activeEntryInfo.activityIDs[1])

	    self.CancelButton:SetShown(UnitIsGroupLeader("player"))

        if(not self.timer or self.timer:IsCancelled()) then
            self.timer = C_Timer.NewTicker(1, function() self:TimerFunction(activeEntryInfo.duration) end)

        end
    end
end