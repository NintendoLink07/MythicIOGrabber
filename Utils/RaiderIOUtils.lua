local addonName, miog = ...

local isLoaded = false
local seasonID

-- Priority order: Current > Difficulty > Kills
local function calculateMapDifficultyWeight(isCurrent, difficulty, kills)
	local currentRank = isCurrent and 1 or 0
	local killCount = kills or 0

	-- Multipliers chosen so lower tiers never overflow into higher tiers:
	-- Max kills per season/entry < 1000, max difficulty tiers < 100
	return (currentRank * 100000) + (difficulty * 1000) + killCount
end

function miog.GetProfileRaidProgress(profile)
	local raidList = profile and profile.raidProfile and profile.raidProfile.raidProgress

	if not raidList or not miog.SEASONAL_RAID_MAP_DATA then
		return nil
	end

	local currentSeason = C_MythicPlus.GetCurrentSeason()

	local progress = {
		ordered = {},
		mapIDs = {},
	}

	for _, data in ipairs(raidList) do
		if(not data.isMainProgress) then
			local mapID = data.raid.mapId

			local bossCount = data.raid.bossCount

			for _, difficultyData in ipairs(data.progress) do
				local difficulty = difficultyData.difficulty
				local kills = difficultyData.kills

				tinsert(progress.ordered, {
					difficulty = difficulty,
					kills = kills,
					bossCount = bossCount,
					parsed = kills .. "/" .. bossCount,
					mapID = mapID,
					ordinal = data.raid.ordinal,
					shortName = data.raid.shortName,
					weight = calculateMapDifficultyWeight(data.current, difficulty, kills),
					current = data.current,
				})
			end
		end
	end
	
	table.sort(progress.ordered, function(k1, k2) return k1.weight > k2.weight end)

	for k, v in pairs(progress.ordered) do
		progress[v.mapID] = progress[v.mapID] or {}
		
		tinsert(progress[v.mapID], v)

	end


	return progress
end

function miog.GetRaidProgress(name, realm, region)
    if(not isLoaded) then
        isLoaded = C_AddOns.IsAddOnLoaded("RaiderIO")

        if(isLoaded) then
            local profile = RaiderIO.GetProfile(name, realm, region)
            return miog.GetProfileRaidProgress(profile)

        end
    else
        local profile = RaiderIO.GetProfile(name, realm, region)
        return miog.GetProfileRaidProgress(profile)

    end
end

function miog.GetBlizzardDifficultyFromRaiderIODifficulty(difficultyID)
	return difficultyID == 1 and 14 or difficultyID == 2 and 15 or difficultyID == 3 and 16 
end