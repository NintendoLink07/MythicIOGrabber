local addonName, miog = ...

local activityIndices = {
    Enum.WeeklyRewardChestThresholdType.Raid,
    Enum.WeeklyRewardChestThresholdType.Activities,
    Enum.WeeklyRewardChestThresholdType.World,
}

local DataManager = {}
DataManager.__index = DataManager

    --[[local greatVault = {
        resetTime = resetTime,
        canClaimRewards = C_WeeklyRewards.CanClaimRewards(),
        hasGeneratedRewards = C_WeeklyRewards.HasGeneratedRewards(),
        hasAvailableRewards = C_WeeklyRewards.HasAvailableRewards(),
        areRewardsForCurrentRewardPeriod = C_WeeklyRewards.AreRewardsForCurrentRewardPeriod(),
        activities = activitiesData,
        raidEncounterData = raidEncounterData,
        exampleRewardsData = exampleRewardsData,
        runHistory = C_MythicPlus.GetRunHistory(false, true),
        worldHistory = C_WeeklyRewards.GetSortedProgressForActivity(Enum.WeeklyRewardChestThresholdType.World, true),
        numHeroic = numHeroic,
        numMythic = numMythic,
        numMythicPlus = numMythicPlus
    }]]

function DataManager:GetRaidEncounterInfo()
    local data = miog.Config:GetConfig("greatVault")

    if(data) then
        return data.encounterInfo
    
    end
end

function DataManager:GetActivityTypeInfo(activityType)
    if(activityType) then
        local data = miog.Config:GetConfig("greatVault")

        if(data) then
            return data.activities[activityType]
        
        end
    end
end

function DataManager:GetAllItemlevels(activityType)
    if(activityType) then
        local data = miog.Config:GetConfig("greatVault")

        if(data) then
            local table = {}
            local exampleRewards = data.activities[activityType].exampleRewards

            for i = 1, 3, 1 do
                local item = exampleRewards[i].hyperlink

                local ilvl = C_Item.GetDetailedItemLevelInfo(item)

                if(ilvl) then
                    tinsert(table, ilvl)

                end
            end
            
            return table
        end
    end
end

function DataManager:GetGreatVaultData()
    return miog.Config:GetConfig("greatVault")

end

function DataManager:Refresh()
    local numHeroic, numMythic, numMythicPlus = C_WeeklyRewards.GetNumCompletedDungeonRuns()

    local data = {
        activities = {},
        encounterInfo = C_WeeklyRewards.GetActivityEncounterInfo(Enum.WeeklyRewardChestThresholdType.Raid, 3),
        runHistory = C_MythicPlus.GetRunHistory(false, true),
        worldHistory = C_WeeklyRewards.GetSortedProgressForActivity(Enum.WeeklyRewardChestThresholdType.World, true),
        numHeroic = numHeroic,
        numMythic = numMythic,
        numMythicPlus = numMythicPlus,
        canClaimRewards = C_WeeklyRewards.CanClaimRewards(),
        hasGeneratedRewards = C_WeeklyRewards.HasGeneratedRewards(),
        hasAvailableRewards = C_WeeklyRewards.HasAvailableRewards(),
        areRewardsForCurrentRewardPeriod = C_WeeklyRewards.AreRewardsForCurrentRewardPeriod(),
        resetTime = time() + C_DateAndTime.GetSecondsUntilWeeklyReset()
    }

    for _, index in ipairs(activityIndices) do
		local activities = C_WeeklyRewards.GetActivities(index)

        data.activities[index] = {
            activityInfo = {},
            exampleRewards = {},

        }

        local currentTable = data.activities[index]

        for activityIndex, activityInfo in ipairs(activities) do
            currentTable.activityInfo[activityIndex] = activityInfo

            local hyperlink, upgradeHyperlink = C_WeeklyRewards.GetExampleRewardItemHyperlinks(activityInfo.id)

            currentTable.exampleRewards[activityIndex] = {
                hyperlink = hyperlink,
                upgradeHyperlink = upgradeHyperlink,
            }
        end
    end

    miog.Config:SetConfig("greatVault", data)
end

miog.GreatVaultDataManager = DataManager