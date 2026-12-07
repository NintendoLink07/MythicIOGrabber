local addonName, miog = ...

miog.CLASS_FILE_TO_ID = {}

for i = 1, GetNumClasses(), 1 do
    local _, classFile = GetClassInfo(i)

    if(classFile) then
        miog.CLASS_FILE_TO_ID[classFile] = i

    end
end

function miog.GetClassIDFromFilename(fileName)
    return miog.CLASS_FILE_TO_ID[fileName]
end

miog.BETTER_DIFFICULTY_ORDER = {
	[0] = 0,

	--DUNGEONS
	[205] = 13,
	[24] = 10,
	[1] = 11,
	[2] = 12,
	[23] = 13,
	[8] = 14,

	--OLD RAIDS
	[7] = 20,
	[9] = 21,
	[3] = 22,
	[4] = 23,
	[5] = 24,
	[6] = 25,

	--NEW RAIDS
	[220] = 30,
	[250] = 31,
	[17] = 32,
	[33] = 33,
	[14] = 34,
	[15] = 35,
	[233] = 36,
	[16] = 37,

	--DELVE
	[208] = 40
}

function miog.GetBetterDifficultyOrder(difficultyID)
    return miog.BETTER_DIFFICULTY_ORDER[difficultyID]
    
end


miog.SEASONAL_CURRENCIES = {
	[18] = {
		{id = 3442,},
		{id = 3443,},
		{id = 3444,},
		{id = 3445,},
		{id = 3446,},
		{id = 3465,}, --manaflux
		--{id = 3310,}, --cofferkey shards
		{id = 3509,}, --spark
		{id = 3316,}, --voidlight
	}
}

function miog.GetSeasonalCurrencies(seasonID)
	return miog.SEASONAL_CURRENCIES[seasonID]
end


miog.ACTIVITY_GROUP_TO_TELEPORT = {
    --VANILLA
    [18] = {131232},
    [30] = {131231},
    [31] = {131229},

    --WOTLK
    [52] = {1254555},

    --CATA
    [54] = {424142},
    [56] = {445424},
    --[58] Stonecore
    [59] = {410080},

    --MOP
    [61] = {131204},
    [62] = {131205},
    [63] = {131206},
    [64] = {131222},
    [65] = {131228},
    [66] = {131225},

    --WOD
    [6] = {159895},
    [7] = {159896},
    [8] = {159897},
    [9] = {159898},
    [10] = {159900},
    [11] = {159901},
    [12] = {159899},
    [13] = {159902},

    --LEGION
    [113] = {424163},
    [114] = {393764},
    [115] = {410078},
    [118] = {424153},
    [120] = {393766},
    [127] = {373262},
    [128] = {373262},
    [133] = {1254551},

    --BFA
    [137] = {424187},
    [138] = {410074},
    [139] = {1286828},
    [140] = {467553, 467555},
    [141] = {1286831},
    [142] = {410071},
    [145] = {424167},
    [146] = {445418, 464256},
    [256] = {373274},
    [257] = {373274},

    --SL
    [259] = {354463},
    [260] = {354467},
    [261] = {354465},
    [262] = {354464},
    [263] = {354467},
    [264] = {354466},
    [265] = {354462},
    [266] = {354467},
    [267] = {373190},
    [271] = {373191},
    [280] = {367416},
    [281] = {367416},
    [282] = {373192},
    
    --DF
    [302] = {393273},
    [303] = {393267},
    [304] = {393283},
    [305] = {393276},
    [306] = {393256},
    [307] = {393279},
    [308] = {393262},
    [309] = {393222},
    [310] = {432254},
    [313] = {432257},
    [316] = {424197},
    [317] = {424197},
    [319] = {432258},

    --TWW
    [322] = {445441},
    [323] = {445417},
    [324] = {445444},
    [325] = {445443},
    [326] = {445414},
    [327] = {445440},
    [328] = {445269},
    [329] = {445416},
    [371] = {1216786},
    [381] = {1237215},
    [377] = {1226482},
    [378] = {1239155},

    --MN
    [370] = {1254400},
    [382] = {1286801},
    [392] = {1286807},
    [396] = {1286809},
    [398] = {1286804},
    [399] = {1254572},
    [400] = {1254559},
    [401] = {1254563},
    [420] = {1286812},
}

function miog.GetTeleportSpellID(groupID)
	if(groupID) then
		return miog.ACTIVITY_GROUP_TO_TELEPORT[groupID]

	end
end





miog.DIFFICULTY_ID_TO_COLOR = {
	[DifficultyUtil.ID.DungeonNormal] = _G["ITEM_QUALITY_COLORS"][2].color,
	[DifficultyUtil.ID.DungeonHeroic] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.Raid10Normal] = _G["ITEM_QUALITY_COLORS"][2].color,
	[DifficultyUtil.ID.Raid25Normal] = _G["ITEM_QUALITY_COLORS"][2].color,
	[DifficultyUtil.ID.Raid10Heroic] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.Raid25Heroic] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.RaidLFR] = _G["ITEM_QUALITY_COLORS"][1].color,
	[DifficultyUtil.ID.DungeonChallenge] = _G["ITEM_QUALITY_COLORS"][4].color,
	[DifficultyUtil.ID.Raid40] = _G["ITEM_QUALITY_COLORS"][2].color,
	[DifficultyUtil.ID.PrimaryRaidNormal] = _G["ITEM_QUALITY_COLORS"][2].color,
	[DifficultyUtil.ID.PrimaryRaidHeroic] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.PrimaryRaidMythic] = _G["ITEM_QUALITY_COLORS"][4].color,
	[DifficultyUtil.ID.PrimaryRaidLFR] = _G["ITEM_QUALITY_COLORS"][1].color,
	[DifficultyUtil.ID.DungeonMythic] = _G["ITEM_QUALITY_COLORS"][4].color,
	[DifficultyUtil.ID.DungeonTimewalker] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.RaidTimewalker] = _G["ITEM_QUALITY_COLORS"][3].color,
	[DifficultyUtil.ID.RaidStory] = _G["ITEM_QUALITY_COLORS"][1].color,
	[DifficultyUtil.ID.RaidMythicFlexible] = _G["ITEM_QUALITY_COLORS"][4].color,
	[DifficultyUtil.ID.RaidWorld] = _G["ITEM_QUALITY_COLORS"][1].color,
}

function miog.GetDifficultyColor(difficultyID)
    return miog.DIFFICULTY_ID_TO_COLOR[difficultyID]

end



miog.DIFFICULTY_ID_TO_SHORT_NAME = {
	[DifficultyUtil.ID.DungeonNormal] = "N",
	[DifficultyUtil.ID.DungeonHeroic] = "H",
	[DifficultyUtil.ID.Raid10Normal] = "10N",
	[DifficultyUtil.ID.Raid25Normal] = "25N",
	[DifficultyUtil.ID.Raid10Heroic] = "10H",
	[DifficultyUtil.ID.Raid25Heroic] = "25H",
	[DifficultyUtil.ID.RaidLFR] = "25RF",
	[DifficultyUtil.ID.DungeonChallenge] = "M+",
	[DifficultyUtil.ID.Raid40] = "40",
	[DifficultyUtil.ID.PrimaryRaidNormal] = "N",
	[DifficultyUtil.ID.PrimaryRaidHeroic] = "H",
	[DifficultyUtil.ID.PrimaryRaidMythic] = "M",
	[DifficultyUtil.ID.PrimaryRaidLFR] = "LFR",
	[DifficultyUtil.ID.DungeonMythic] = "M",
	[DifficultyUtil.ID.DungeonTimewalker] = "TW",
	[DifficultyUtil.ID.RaidTimewalker] = "TW",
	[DifficultyUtil.ID.RaidStory] = "ST",
	[DifficultyUtil.ID.RaidMythicFlexible] = "M",
	[DifficultyUtil.ID.RaidWorld] = "W",
}

function miog.ConvertDifficultyIDToShortName(difficultyID)
	return miog.DIFFICULTY_ID_TO_SHORT_NAME[difficultyID]

end




miog.APPLICANT_STATUS_INFO = {
	--["applied"] = {text = "APPLIED", color = "FF3D9970"},
	["invited"] = {text = LFG_LIST_APP_INVITED, color = CreateColorFromHexString("FFFFFF00")},
	["failed"] = {text = FAILED, color = CreateColorFromHexString("FFFF009D")},
	["cancelled"] = {text = LFG_LIST_APP_CANCELLED, color = CreateColorFromHexString("FFFFA600")},
	["timedout"] = {text = LFG_LIST_APP_TIMED_OUT, color = CreateColorFromHexString("FF8400FF")},
	["inviteaccepted"] = {text = LFG_LIST_APP_INVITE_ACCEPTED, color = CreateColorFromHexString("FF39B904")},
	["invitedeclined"] = {text = LFG_LIST_APP_INVITE_DECLINED, color = CreateColorFromHexString("FFCF2D1B")},
	["declined"] = {text = LFG_LIST_APP_DECLINED, color = CreateColorFromHexString("FFCF2D1B")},
	["declined_full"] = {text = LFG_LIST_APP_FULL, color = CreateColorFromHexString("FFCF2D1B")},
	["declined_delisted"] = {text = LFG_LIST_ENTRY_DELISTED, color = CreateColorFromHexString("FFCF2D1B")},
    ["roleCheck"] = {text = LFG_LIST_ROLE_CHECK, color = CreateColorFromHexString("FFFFFF00")},
}

function miog.GetApplicantStatusInfo(status)
    return miog.APPLICANT_STATUS_INFO[status]

end


miog.ORDERED_LFG_CATEGORIES = {
	1,
	2,
	3,
	121,
	4,
    7,
    8,
	9,
	6,
}

function miog.GetOrderedLFGCategories()
    return miog.ORDERED_LFG_CATEGORIES
end



miog.LOCALIZED_SPECIALIZATION_NAME_TO_ID = {}

for classID = 1, 13, 1 do
--for _, classID in ipairs(C_SpecializationInfo.GetAllClassIDs()) do
    for i = 1, C_SpecializationInfo.GetNumSpecializationsForClassID(classID), 1 do
        --[[local specID, name, description, icon, role, primaryStat, pointsSpent, background, previewPointsSpent, isUnlocked = C_SpecializationInfo.GetSpecializationInfo(i, false, false, nil, nil, nil, classID)

        print(i, classID, specID, name, role)
        --local _, localizedName, _, icon, _, fileName = GetSpecializationInfoByID(i)

        if(classFile) then
            if(name == "") then
                name = "Initial"
            end

            miog.LOCALIZED_SPECIALIZATION_NAME_TO_ID[name .. "-" .. classFile] = classID
        end]]

        local className, classFile, classID = GetClassInfo(classID)
        local specID, localizedName, _, icon, _, fileName = GetSpecializationInfoForClassID(classID, i)

		if(classFile) then
			if(localizedName == "") then
				localizedName = "Initial"
			end

			miog.LOCALIZED_SPECIALIZATION_NAME_TO_ID[localizedName .. "-" .. classFile] = specID
		end

    end
end

function miog.GetSpecIDForLocalizedSpecNameAndClassFileName(specName, classFile)
    return miog.LOCALIZED_SPECIALIZATION_NAME_TO_ID[specName .. "-" .. classFile]
end




miog.COLOR_BREAKPOINTS = {
	[0] = {breakpoint = 0, color = CreateColorFromHexString("ff9d9d9d")},
	[1] = {breakpoint = 800, color = CreateColorFromHexString("ffffffff")},
	[2] = {breakpoint = 1600, color = CreateColorFromHexString("ff1eff00")},
	[3] = {breakpoint = 2400, color = CreateColorFromHexString("ff0070dd")},
	[4] = {breakpoint = 3200, color = CreateColorFromHexString("ffa335ee")},
	[5] = {breakpoint = 4000, color = CreateColorFromHexString("ffff8000")},
	[6] = {breakpoint = 4800, color = CreateColorFromHexString("ffe6cc80")},
}

miog.COLOR_BREAKPOINTS_SPACING = miog.COLOR_BREAKPOINTS[2].breakpoint - miog.COLOR_BREAKPOINTS[1].breakpoint

miog.GetColorBreakpoints = function()
    return miog.COLOR_BREAKPOINTS

end

miog.GetColorBreakpointsSpacing = function()
    return miog.COLOR_BREAKPOINTS_SPACING
end


miog.ABBREVIATED_GROUP_NAMES = {
    [0] = "WB",

    [396] = "MR",
    [420] = "AOF",
    [306] = "RLP",
    [370] = "WS",
    [382] = "BV",
    [392] = "DON",
    [398] = "VA",
    [399] = "MT",
    [400] = "MC",
    [401] = "NPX",
    [139] = "TOS",
    [141] = "KR",

    [427] = "UOK",
    [424] = "VA",
    [429] = "TG",
    [422] = "SF",
    [402] = "VS",
    [403] = "MOQ",
    [404] = "DR",
}

function miog.GetAbbreviatedNameForGroup(groupID)
    return miog.ABBREVIATED_GROUP_NAMES[groupID]

end



miog.RAIDERIO_MAPS = {
    [2912] = 2912,
    [2913] = 2912,
    [2939] = 2912,
    [1592] = 1592,
    [2987] = 2987,
    [3004] = 3004,
    [3095] = 3095,

}

function miog.TranslateMapIDToRaiderIOMapID(mapID)
    return miog.RAIDERIO_MAPS[mapID]

end



miog.SEASONAL_RAID_MAP_DATA = {
    [17] = {
        mapIDs = {2912, 2913, 2939, 1592},
        numOfBosses = 10,
    },
    [18] = {
        mapIDs = {3004, 3095, 2987},
        numOfBosses = 10,
    },
}

miog.MAP_IDS_TO_SEASON = {}

for k, v in pairs(miog.SEASONAL_RAID_MAP_DATA) do
    local mapIDs = v.mapIDs
    local numOfMapIDs = #mapIDs

    for i = 1, numOfMapIDs, 1 do
        local mapID = mapIDs[i]
        miog.MAP_IDS_TO_SEASON[mapID] = k

    end
end

function miog.GetSeasonFromMapID(mapID)
    return miog.MAP_IDS_TO_SEASON[mapID]

end

function miog.GetNumberOfBossesFromSeason(seasonID)
    return miog.SEASONAL_RAID_MAP_DATA[seasonID] and miog.SEASONAL_RAID_MAP_DATA[seasonID].numOfBosses

end