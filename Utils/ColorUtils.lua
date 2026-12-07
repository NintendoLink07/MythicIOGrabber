local addonName, miog = ...

miog.CreateCustomColorForRating = function(score)
	if(score and score > 0) then
        local colorBreakpoints = miog.GetColorBreakpoints()

		for k, v in ipairs(colorBreakpoints) do
			if(score < v.breakpoint) then
				local percentage = (v.breakpoint - score) / miog.GetColorBreakpointsSpacing()
                local r, g, b, a = v.color:GetRGBA()
                local formerR, formerG, formerB, formerA = miog.COLOR_BREAKPOINTS[k - 1].color:GetRGBA()

				return CreateColor(r + (formerR - r) * percentage, g + (formerG - g) * percentage, b + (formerB - b) * percentage)

			end
		end
	end
end

function miog.SetTextColorsWithSearchResultAndActivity(textFrame, searchResultInfo, activityInfo)
	local isQuestCategory = activityInfo.categoryID == 1
    local isCustomCategory = activityInfo.categoryID == 6
    local isPVPCategory = activityInfo.categoryID == 4 or activityInfo.categoryID == 9
    local declineData = LFGListFrame.declines and LFGListFrame.declines[searchResultInfo.partyGUID]

	local color

	if(searchResultInfo.autoAccept) then
		color = BLUE_FONT_COLOR

	elseif((isQuestCategory or isCustomCategory) and searchResultInfo.isWarMode) then
		color = YELLOW_FONT_COLOR

	elseif(declineData == "declined") then
		color = DULL_RED_FONT_COLOR

	elseif(declineData == "declined_delisted") then
		color = ORANGE_FONT_COLOR

	elseif(isPVPCategory) then
		if(searchResultInfo.activityIDs[1] == 6) then
			color = miog.GetDifficultyColor(15)
			
		else
			color = miog.GetDifficultyColor(16)

		end

	elseif(activityInfo.redirectedDifficultyID) then
		color = miog.GetDifficultyColor(activityInfo.redirectedDifficultyID)

	end

	textFrame:SetTextColor((color or WHITE_FONT_COLOR):GetRGBA())
end