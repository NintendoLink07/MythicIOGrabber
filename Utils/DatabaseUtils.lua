local addonName, miog = ...

local db = {
    customActivity = {
        [6] = {
            abbreviatedName = "2v2",
        },
        [7] = {
            abbreviatedName = "3v3",
        },
    },
    activity = {},
    map = {},
    group = {
        [0] = {
            abbreviatedName = "WORLD",
            fullName = "World Bosses",
            orderIndex = 99,
        }
    },
    journalInstance = {}
}

function miog.LoadDatabase()

end

function miog.SaveJournalInstanceInfo(journalInstanceID)
    local instanceName, description, bgImage, buttonImage1, loreImage, buttonImage2, dungeonAreaMapID, link, shouldDisplayDifficulty, mapID, covenantID, isRaid = EJ_GetInstanceInfo(journalInstanceID)

    local bossTable = {}

	local bossIndex = 1
	local bossName, _, journalEncounterID, _, _, _, dungeonEncounterID, _ = EJ_GetEncounterInfoByIndex(bossIndex, journalInstanceID);

	--if(journalDB.mapID > 0) then
	--	EJ_SelectInstance(journalInstanceID)

	--end

    if(not bossName and instanceName) then
        EJ_SelectInstance(journalInstanceID)
        bossName, _, journalEncounterID, _, _, _, dungeonEncounterID, mapID = EJ_GetEncounterInfoByIndex(bossIndex, journalInstanceID)

    end

	while bossName do
		local id, altName, _, creatureDisplayInfoID, icon, _ = EJ_GetCreatureInfo(1, journalEncounterID) --always get first creature of encounter (boss)

		local db = {
			name = bossName,
			altName = altName,
			journalEncounterID = journalEncounterID,
			journalInstanceID = journalInstanceID,
			dungeonEncounterID = dungeonEncounterID,
			--abbreviatedInstanceName = journalDB.abbreviatedName,
			mapID = mapID,
			id = id,
			creatureDisplayInfoID = creatureDisplayInfoID,
			icon = icon,
			index = bossIndex,
		}

        bossTable[bossIndex] = db

		bossIndex = bossIndex + 1
		bossName, _, journalEncounterID, _, _, _, dungeonEncounterID, mapID = EJ_GetEncounterInfoByIndex(bossIndex, journalInstanceID)

	end

    db.journalInstance[journalInstanceID] = {
        instanceName = instanceName,
        bgImage = bgImage,
        buttonImage1 = buttonImage1,
        loreImage = loreImage,
        buttonImage2 = buttonImage2,
        mapID = mapID,
        isRaid = isRaid,
        bosses = bossTable,
    }
end

function miog.LoadAllExtraDataForMap(mapID)
    if(mapID and mapID > 0) then
        local mapInfo = db.map[mapID]
        local journalInstanceID = C_EncounterJournal.GetInstanceForGameMap(mapID)
        local journalInstanceInfo = miog.GetJournalInstanceInfo(journalInstanceID)

        if(journalInstanceID) then
            if(journalInstanceInfo) then
                mapInfo.bgImage = journalInstanceInfo.bgImage
                mapInfo.loreImage = journalInstanceInfo.loreImage
                mapInfo.buttonImage1 = journalInstanceInfo.buttonImage1
                mapInfo.buttonImage2 = journalInstanceInfo.buttonImage2

            end
        end
    end
end

function miog.LoadAllExtraDataForActivity(activityID)
    local activityInfo = db.activity[activityID]
    local mapID = activityInfo.mapID

    if(mapID) then
        if(mapID > 0) then
            local mapInfo = miog.GetMapInfo(mapID)
            local journalInstanceID = C_EncounterJournal.GetInstanceForGameMap(mapID)
            local journalInstanceInfo = miog.GetJournalInstanceInfo(journalInstanceID)

            if(mapInfo) then
                activityInfo.abbreviation = mapInfo.abbreviation

                tinsert(mapInfo.activityIDs, activityID)

            end

            if(journalInstanceID) then
                if(journalInstanceInfo) then
                    activityInfo.bgImage = journalInstanceInfo.bgImage
                    activityInfo.loreImage = journalInstanceInfo.loreImage
                    activityInfo.buttonImage1 = journalInstanceInfo.buttonImage1
                    activityInfo.buttonImage2 = journalInstanceInfo.buttonImage2
                    activityInfo.bosses = journalInstanceInfo.bosses

                end
            end

            activityInfo.abbreviatedName = miog.GetAbbreviatedNameForGroup(activityInfo.groupFinderActivityGroupID)
            
        else
            --print(mapID, activityID)

        end
    end
end

function miog.SaveMapInfo(mapID)
    local mapInfo = {
        activityIDs = {},
    }

    db.map[mapID] = mapInfo

    miog.LoadAllExtraDataForMap(mapID)
end

function miog.SaveGroupInfo(groupID)
    local groupName, groupOrder = C_LFGList.GetActivityGroupInfo(groupID)
    local groupInfo = {
        fullName = groupName,
        orderIndex = groupOrder,
    }

    db.group[groupID] = groupInfo

    local activities = C_LFGList.GetAvailableActivities(nil, groupID)

    for k, activityID in pairs(activities) do
        local activityInfo = miog.GetActivityInfo(activityID)

        if(activityInfo and not groupInfo.abbreviatedName) then
            groupInfo.abbreviatedName = activityInfo.abbreviatedName
            return

        end
    end
end

function miog.SaveActivityInfo(activityID)
    local activityInfo = C_LFGList.GetActivityInfoTable(activityID)

    db.activity[activityID] = activityInfo

    if(activityInfo) then
        miog.LoadAllExtraDataForActivity(activityID)

    end
end

function miog.GetActivityInfo(activityID)
    if(activityID and activityID > 0) then
        if(not db.activity[activityID]) then
            miog.SaveActivityInfo(activityID)
            
        end

        return db.activity[activityID]
    end
end

function miog.GetCustomActivityInfo(activityID)
    if(activityID and activityID > 0) then
        if(db.customActivity[activityID]) then
            return db.customActivity[activityID]
            
        end
    end
end

function miog.GetGroupInfo(groupID)
    if(groupID) then
        if(not db.group[groupID]) then
            miog.SaveGroupInfo(groupID)
            
        end

        return db.group[groupID]
    end
end

function miog.GetMapInfo(mapID)
    if(mapID and mapID > 0) then
        if(not db.map[mapID]) then
            miog.SaveMapInfo(mapID)
            
        end

        return db.map[mapID]
    end
end

function miog.GetJournalInstanceInfo(journalInstanceID)
    if(journalInstanceID and journalInstanceID > 0) then
        if(not db.journalInstance[journalInstanceID]) then
            miog.SaveJournalInstanceInfo(journalInstanceID)
            
        end

        return db.journalInstance[journalInstanceID]
    end
end