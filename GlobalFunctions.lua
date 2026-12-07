local addonName, miog = ...

function miog.QueueForDungeon(categoryID, dungeonID)
    ClearAllLFGDungeons(categoryID)
    SetLFGDungeon(categoryID, dungeonID)
    JoinSingleLFG(categoryID, dungeonID)

end

function miog.RequeueForLastDungeons()
    local config = miog.Config:GetConfig("lastQueues")
        
    if(config) then
        if(config.subtypeID == "SPECIFIC") then
            for k, v in pairs(config.dungeonTable) do
                LFGEnabledList[v] = v

            end
            
            LFG_JoinDungeon(1, "specific", config.dungeonTable, {})
            
        else
            miog.QueueForDungeon(config.subtypeID == 2 and 1 or config.subtypeID, config.dungeonID)

        end
    end
end

function miog.IsPlayerAtMaxLevel()
	local maxLevel = GameRulesUtil.GetEffectiveMaxLevelForPlayer()

	return UnitLevel("player") >= maxLevel
    
end