local addonName, miog = ...
<<<<<<< HEAD
_G.MythicIOGrabber = miog

--miog.openRaidLib = LibStub:GetLibrary("LibOpenRaid-1.0")

local funcList = {}

miog.debug = {}

miog.referencePVPButtons = {}

miog.debug.currentAverageExecuteTime = {}
miog.debug.timer = nil

local function loadBaseData()
	C_LFGList.RequestAvailableActivities()
	
	--miog:CreateJournalDB()

	for _, categoryID in pairs(miog.CUSTOM_CATEGORY_ORDER) do
		for _, activityID in ipairs(C_LFGList.GetAvailableActivities(categoryID)) do
			miog:CreateGroupAndSiblingActivitiesFromActivity(activityID)

		end
	end
end

local function mainEvents(_, event, ...)
	if(event == "PLAYER_LOGIN") then
        miog.F.CURRENT_DATE = C_DateAndTime.GetCurrentCalendarTime()

		local id = select(3, BNGetInfo())

		if(id) then
			local bnetInfo = C_BattleNet.GetAccountInfoByID(id)

			if(bnetInfo.battleTag == "Rhany#21903") then
				miog.F.IS_IN_DEBUG_MODE = true

			end
		end

		miog.loadNewSettings()
		miog.loadRawData()
		miog.createFrames()
		
		if(miog:GetSecureActiveEntryInfo()) then
			miog.setActivePanel(nil, LFGListFrame.ApplicationViewer)

		end

		if NumyFunctionProfiler then
			NumyFunctionProfiler:WrapModules('MythicIOGrabber', 'miog', miog, 4);
		end
	elseif(event == "PLAYER_ENTERING_WORLD") then
		--miog.checkAllSeasonalMapIDs()
		loadBaseData()
		
		if(miog.pveFrame2) then
			miog.MainFrame.TitleBar.RaiderIOLoaded:SetShown(not C_AddOns.IsAddOnLoaded("RaiderIO"))

		end

		if(MIOG_NewSettings.raidToDungeonGraphics) then
			if (C_CVar.GetCVar("RAIDsettingsEnabled")) then
				local _, type = GetInstanceInfo()

				if(type == "party") then
					if(GetCurrentGraphicsSetting() == 0) then
						SetCurrentGraphicsSetting(1)

					end

					UIErrorsFrame:AddExternalWarningMessage("[MIOG]: " .. GRAPHICS_SETTING_RAID_NOTICE)
				end
			end

		end
		--[[local isLogin, isReload = ...

		if(isLogin or isReload) then
			local accInfo = C_BattleNet.GetAccountInfoByGUID(UnitGUID("player"))
			if(accInfo and accInfo.battleTag == "Rhany#21903") then
				--miog.AceComm:RegisterComm("MIOG_DEBUG", printMIOGPlayers)

			end
		end]]

    elseif(event == "MYTHIC_PLUS_CURRENT_AFFIX_UPDATE") then
		C_MythicPlus.GetCurrentAffixes() -- Safety call, so Affixes are 100% available
		miog.setAffixes()
	
	elseif(event == "CURRENCY_DISPLAY_UPDATE") then
		if(miog.MainTab) then
			miog.updateCurrencies()
		end
		
	elseif(event == "PLAYER_REGEN_DISABLED") then
		if(miog.MainFrame:IsShown()) then
			miog.F.MAINFRAME_WAS_VISIBLE = true
			miog.MainFrame:Hide()
			
		end
	elseif(event == "PLAYER_REGEN_ENABLED") then
		if(miog.F.MAINFRAME_WAS_VISIBLE) then
			miog.F.MAINFRAME_WAS_VISIBLE = false
			miog.MainFrame:Show()

		end		
	elseif(event == "LFG_LIST_AVAILABILITY_UPDATE") then
		if(C_LFGList.HasActiveEntryInfo()) then
			if(miog.EntryCreation and not miog.EntryCreation:IsVisible()) then
            	local activeEntryInfo = miog:GetSecureActiveEntryInfo()

				if(activeEntryInfo) then
					local activityInfo = miog:GetActivityInfo(activeEntryInfo.activityIDs[1])

					LFGListEntryCreation_ClearAutoCreateMode(LFGListFrame.EntryCreation);

					--local isDifferentCategory = LFGListFrame.CategorySelection.selectedCategory ~= categoryFrame.categoryID
					--local isSeparateCategory = C_LFGList.GetLfgCategoryInfo(categoryFrame.categoryID).separateRecommended

					LFGListFrame.CategorySelection.selectedCategory = activityInfo.categoryID
					LFGListFrame.CategorySelection.selectedFilters = activityInfo.filters

					LFGListSearchPanel_SetCategory(LFGListFrame.SearchPanel, activityInfo.categoryID, activityInfo.filters, LFGListFrame.baseFilters)

					LFGListEntryCreation_SetBaseFilters(LFGListFrame.EntryCreation, LFGListFrame.CategorySelection.selectedFilters)
					--LFGListEntryCreation_Select(LFGListFrame.EntryCreation, LFGListFrame.CategorySelection.selectedFilters, LFGListFrame.CategorySelection.selectedCategory);
					
					miog.initializeActivityDropdown()
				end
			end
		end

	elseif(event == "CHALLENGE_MODE_START") then
		miog.increaseStatistic("CHALLENGE_MODE_START")

	elseif(event == "CHALLENGE_MODE_RESET") then
		miog.increaseStatistic("CHALLENGE_MODE_RESET")

	elseif(event == "CHALLENGE_MODE_COMPLETED") then
		miog.increaseStatistic("CHALLENGE_MODE_COMPLETED")

	elseif(event == "LFG_LIST_APPLICATION_STATUS_UPDATED") then
		local resultID, new = ...
		
		miog.increaseStatistic(new)

		if(new == "inviteaccepted") then
			local searchResultInfo = miog:GetSecureSearchResultInfo(resultID)

			if(searchResultInfo) then
				local activityInfo = miog:GetActivityInfo(searchResultInfo.activityIDs[1])
				local lastGroup = activityInfo.fullName

				local lastGroupFrame = miog.MainTab.QueueInformation.LastGroup

				lastGroupFrame.Text:SetText(lastGroup)

				miog.refreshLastGroupTeleport(activityInfo.mapID)

				MIOG_CharacterSettings.lastGroupMap = activityInfo.mapID
				MIOG_CharacterSettings.lastGroup = lastGroup

			end
		end
	end
end

function miog:CallAfterCombat(id, func)
	funcList[id] = funcList[id] or {}
	funcList[id][1] = func

end


SLASH_MIOG1 = '/miog'
=======

miog.MainFrame = CreateFrame("Frame", addonName .. "_MainFrame", UIParent, "MIOG_MainFrame")

SLASH_MIOG21 = '/miog'
>>>>>>> 2f6d2df (Init for v4)

local function handler(msg, editBox)
	local command, rest = msg:match("^(%S*)%s*(.-)$")

	if(command == "") then

	elseif(command == "options") then
<<<<<<< HEAD
		MIOG_OpenInterfaceOptions()

	elseif(command == "debugon_av") then
		if(IsInGroup()) then
			miog.F.IS_IN_DEBUG_MODE = true
			print("Debug mode on - No standard applicants coming through")

			--PVEFrame:Show()
			--LFGListFrame:Show()
			--LFGListPVEStub:Show()
			--LFGListFrame.ApplicationViewer:Show()

			LFGListFrame_SetActivePanel(LFGListFrame, LFGListFrame.ApplicationViewer)

			miog.createFullEntries(33)

			miog.ApplicationViewer:Show()
		end
	elseif(command == "debugon_av_self") then
		if(IsInGroup()) then
			miog.F.IS_IN_DEBUG_MODE = true
			print("Debug mode on - No standard applicants coming through")

			--PVEFrame:Show()
			--LFGListFrame:Show()
			--LFGListPVEStub:Show()
			--LFGListFrame.ApplicationViewer:Show()

			LFGListFrame_SetActivePanel(LFGListFrame, LFGListFrame.ApplicationViewer)

			miog.createAVSelfEntry(rest)

			miog.ApplicationViewer:Show()
		end
	elseif(command == "debugoff_av") then
		miog.resetArrays()

	elseif(command == "debugon") then
		miog.F.IS_IN_DEBUG_MODE = true
		print("Debug mode on - No standard applicants coming through")

	elseif(command == "debugoff") then
		print("Debug mode off - Normal applicant mode")
		miog.F.IS_IN_DEBUG_MODE = false

	elseif(command == "debug_av_perfstart") then
		miog.F.IS_IN_DEBUG_MODE = true
		print("Debug mode on - No standard applicants coming through")

		local index = 1
		local tickRate = 0.2
		local numberOfEntries = 33
		local testLength = (tonumber(rest) or 10) / tickRate -- in seconds

		miog.debug.currentAverageExecuteTime = {}

		miog.debug.debugTimer = C_Timer.NewTicker(tickRate, function(self)

			miog.createFullEntries(numberOfEntries)

			print(miog.debug.currentAverageExecuteTime[#miog.debug.currentAverageExecuteTime])

			index = index + 1

			if(index == testLength) then
				self:Cancel()

				local avg = 0

				for _, v in ipairs(miog.debug.currentAverageExecuteTime) do
					avg = avg + v
				end

				print("Avg exec time: "..(avg / #miog.debug.currentAverageExecuteTime))

				print("Debug mode off - Normal applicant mode")
				miog.F.IS_IN_DEBUG_MODE = false
				miog.resetArrays()
			end
		end)

	elseif(command == "debug_av_perfstop") then
		if(miog.debug.debugTimer) then
			miog.debug.debugTimer:Cancel()

			local avg = 0

			for _,v in ipairs(miog.debug.currentAverageExecuteTime) do
				avg = avg + v
			end

			print("Avg exec time: "..avg / #miog.debug.currentAverageExecuteTime)
		end

		print("Debug mode off - Normal applicant mode")
		miog.F.IS_IN_DEBUG_MODE = false
		miog.resetArrays()

	elseif(command == "debug_sp_perfstart") then
		miog.F.IS_IN_DEBUG_MODE = true
		print("Debug mode on - No standard applicants coming through")

		local index = 1
		local tickRate = 0.2
		local testLength = (tonumber(rest) or 10) / tickRate -- in seconds

		miog.debug.currentAverageExecuteTime = {}

		miog.debug.debugTimer = C_Timer.NewTicker(tickRate, function(self)

			local startTime = GetTimePreciseSec()
			miog.SearchFrame:Refresh()
			local endTime = GetTimePreciseSec()
		
			miog.debug.currentAverageExecuteTime[#miog.debug.currentAverageExecuteTime+1] = endTime - startTime

			print(miog.debug.currentAverageExecuteTime[#miog.debug.currentAverageExecuteTime])

			index = index + 1

			if(index == testLength) then
				self:Cancel()

				local avg = 0

				for _, v in ipairs(miog.debug.currentAverageExecuteTime) do
					avg = avg + v
				end

				print("Avg exec time: "..(avg / #miog.debug.currentAverageExecuteTime))

				print("Debug mode off - Normal search result mode")
				miog.F.IS_IN_DEBUG_MODE = false
			end
		end)

	elseif(command == "debug_sp_perfstop") then
		if(miog.debug.debugTimer) then
			miog.debug.debugTimer:Cancel()

			local avg = 0

			for _,v in ipairs(miog.debug.currentAverageExecuteTime) do
				avg = avg + v
			end

			print("Avg exec time: "..avg / #miog.debug.currentAverageExecuteTime)
		end

		print("Debug mode off - Normal search result mode")
		miog.F.IS_IN_DEBUG_MODE = false
=======
>>>>>>> 2f6d2df (Init for v4)

	end
end

<<<<<<< HEAD
SlashCmdList["MIOG"] = handler

local eventReceiver = CreateFrame("Frame", "MythicIOGrabber_EventReceiver")
eventReceiver:RegisterEvent("PLAYER_ENTERING_WORLD")
eventReceiver:RegisterEvent("PLAYER_LOGIN")
eventReceiver:RegisterEvent("MYTHIC_PLUS_CURRENT_AFFIX_UPDATE")
eventReceiver:RegisterEvent("PLAYER_REGEN_DISABLED")
eventReceiver:RegisterEvent("PLAYER_REGEN_ENABLED")
eventReceiver:RegisterEvent("LFG_LIST_AVAILABILITY_UPDATE")
eventReceiver:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
eventReceiver:RegisterEvent("OPEN_RECIPE_RESPONSE")
eventReceiver:RegisterEvent("LFG_LIST_APPLICATION_STATUS_UPDATED")

eventReceiver:RegisterEvent("CHALLENGE_MODE_START")
eventReceiver:RegisterEvent("CHALLENGE_MODE_RESET")
eventReceiver:RegisterEvent("CHALLENGE_MODE_COMPLETED")

eventReceiver:RegisterEvent("WEEKLY_REWARDS_UPDATE")

eventReceiver:SetScript("OnEvent", mainEvents)

function miog:GetGroupLeader()
	local numOfMembers = GetNumGroupMembers()
	local prefix = UnitInRaid("player") and "raid" or UnitInParty("player") and "party" or "solo"

	for groupIndex = 1, numOfMembers, 1 do
		local unitID = ((IsInRaid() or (IsInGroup() and (numOfMembers ~= 1 and groupIndex ~= numOfMembers))) and prefix .. groupIndex) or "player"

		if(UnitIsGroupLeader(unitID)) then
			return UnitName(unitID), (UnitGUID(unitID) == UnitGUID("player") and "player" or unitID)

		end
	end
end

function miog:GetImageForMapID(mapID)
	if(mapID) then
		return self.MAP_INFO[mapID] and self.MAP_INFO[mapID].horizontal

	end
end
=======
SlashCmdList["MIOG"] = handler
>>>>>>> 2f6d2df (Init for v4)
