local addonName, miog = ...

function miog.HasActiveRestrictions()
	for k, v in pairs(Enum.AddOnRestrictionType) do
		if(C_RestrictedActions.IsAddOnRestrictionActive(v)) then
			return false
			
		end
	end
end

function miog.CanAccessTable(table)
	return canaccesstable(table)
end

function miog.CanAccessValue(value)
	return canaccessvalue(value)
end

function miog.GetSecureActiveEntryInfo()
	local activeEntry = C_LFGList.GetActiveEntryInfo()

	if(activeEntry and miog.CanAccessValue(activeEntry.comment)) then
		return activeEntry

	end
end

function miog.GetSecureApplicantData(applicantID)
	local applicantData = C_LFGList.GetApplicantInfo(applicantID)

	if(applicantData and miog.CanAccessValue(applicantData.isNew)) then
		return applicantData

	end
end

function miog.GetSecureSearchResultInfo(resultID)
	local searchResultInfo = C_LFGList.GetSearchResultInfo(resultID)

	if(searchResultInfo and miog.CanAccessTable(searchResultInfo.activityIDs) and miog.CanAccessValue(searchResultInfo.activityIDs[1])) then
		return searchResultInfo

	end
end

function miog.GetSecureSearchResultPlayerInfo(resultID, index)
    local memberInfo = C_LFGList.GetSearchResultPlayerInfo(resultID, index)

	if(memberInfo and miog.CanAccessValue(memberInfo.isLeaver)) then
		return memberInfo

	end
end