local addonName, miog = ...

MIOG_ApplicationViewerMixin = {}

local treeDataProvider = CreateTreeDataProvider()

function MIOG_ApplicationViewerMixin:AddApplicant(applicantID)
    if(applicantID) then
        local activeEntry = miog.GetSecureActiveEntryInfo()

        if(activeEntry) then
            local applicantData = miog.GetSecureApplicantData(applicantID)
            
            if(applicantData) then
                local activityInfo = miog.GetActivityInfo(activeEntry.activityIDs[1])
                local multipleMembers = applicantData.numMembers > 1
                local parent

                if(multipleMembers) then
                    parent = treeDataProvider:Insert({
                        template = "MIOG_ApplicationViewerMultiApplicantFrameTemplate",
                        applicantID = applicantID
                    })

                else
                    parent = treeDataProvider

                end

                for i = 1, applicantData.numMembers, 1 do
                    parent:Insert({
                        template = "MIOG_ApplicationViewerApplicantFrameTemplate",
                        applicantID = applicantID,
                        categoryID = activityInfo.categoryID,
                        applicantIndex = i
                    })
                end
            end
        end
    end
end

function MIOG_ApplicationViewerMixin:Refresh()
    treeDataProvider:Flush()

	local applicantList = C_LFGList.GetApplicants()

	if(applicantList and #applicantList > 0) then
		for _, applicantID in ipairs(applicantList) do
			self:AddApplicant(applicantID)

		end
	end

	self.ScrollBox:SetDataProvider(treeDataProvider)
    
end

function MIOG_ApplicationViewerMixin:OnEvent(event, ...)
	if(event == "LFG_LIST_ACTIVE_ENTRY_UPDATE") then
		local justCreated = ...

    elseif(event == "LFG_LIST_APPLICANT_LIST_UPDATED") then
		local newEntry, withData = ...
        
        if(withData or newEntry == nil) then
            self:Refresh()

        end
    elseif(event == "LFG_LIST_APPLICANT_UPDATED") then
		local applicantID = ...

    end
end
function MIOG_ApplicationViewerMixin:RegisterAllEvents()
    self:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE")
    self:RegisterEvent("LFG_LIST_APPLICANT_UPDATED")
    self:RegisterEvent("LFG_LIST_APPLICANT_LIST_UPDATED")
    self:RegisterEvent("PARTY_LEADER_CHANGED")
    
end


function MIOG_ApplicationViewerMixin:OnLoad()
    --miog.initAndAddGrayBorder(self, 1)
    miog.initAndAddGrayBorder(self.BorderFrame, 1)

	local view = CreateScrollBoxListTreeListView(8, 2, 2, 2, 2, 4)
    local function Initializer(frame, data)
        frame:Refresh()

	end

    view:SetElementFactory(function(factory, node)
        local data = node:GetData()
		factory(data.template, Initializer)

    end)
    view:SetElementResetter(function(frame, data)
        frame:Reset()

    end)

    self.ScrollBox:Init(view)

    self:RegisterAllEvents()
end

function MIOG_ApplicationViewerMixin:OnShow()
    self:Refresh()
    
end





MIOG_ApplicationViewerApplicantFrameMixin = {}

function MIOG_ApplicationViewerApplicantFrameMixin:OnLoad()
    
end

function MIOG_ApplicationViewerApplicantFrameMixin:Refresh()
    local data = self:GetData()

    if(data) then
	    local name, class, localizedClass, level, itemLevel, honorlevel, tank, healer, damager, assignedRole, relationship, dungeonScore, pvpItemLevel, faction, raceID, specID, isLeaver  = C_LFGList.GetApplicantMemberInfo(data.applicantID, data.applicantIndex)
        self.Name:SetText(name)
        
        if(class) then
            local color = C_ClassColor.GetClassColor(class)

            if(color) then
                local r, g, b, a = color:GetRGBA()
                self.Background:SetColorTexture(r, g, b, 0.65)
                --self.Name:SetTextColor(color:GetRGBA())

            end
        end
        
        if(assignedRole) then
            self.Role:SetAtlas(LFG_LIST_GROUP_DATA_ATLASES[assignedRole])

        end
    
        if(specID) then
            local id, name, description, icon, role, recommended, allowedForBoost, masterySpell1, masterySpell2 = GetSpecializationInfoForSpecID(specID)
            self.Spec:SetTexture(icon)

        end

        if(data.categoryID == 2) then
            self.Rating1:SetText(dungeonScore)

        end

        local canInvite = LFGListUtil_IsEntryEmpowered()
        self.InviteButton:SetEnabled(canInvite)
        self.DeclineButton:SetEnabled(canInvite)
    end
end

function MIOG_ApplicationViewerApplicantFrameMixin:Reset()
    
end





MIOG_ApplicationViewerMultiApplicantFrameMixin = {}

function MIOG_ApplicationViewerMultiApplicantFrameMixin:OnLoad()
    
end

function MIOG_ApplicationViewerMultiApplicantFrameMixin:Refresh()
    local data = self:GetData()

    if(data) then
        local applicantData = miog.GetSecureApplicantData(data.applicantID)
        local nameTable = {}

        for i = 1, applicantData.numMembers, 1 do
            if(#nameTable > 0) then
                tinsert(nameTable, ", ")

            end

            local name, class, localizedClass, level, itemLevel, honorlevel, tank, healer, damager, assignedRole, relationship, dungeonScore, pvpItemLevel, faction, raceID, specID, isLeaver  = C_LFGList.GetApplicantMemberInfo(data.applicantID, i)
            local formattedName = name
            
            --[[if(class) then
                local color = C_ClassColor.GetClassColor(class)

                if(color) then
                    formattedName = WrapTextInColorCode(formattedName, color:GenerateHexColor())

                end
            end]]


            if(assignedRole) then
                tinsert(nameTable, "|A:" .. LFG_LIST_GROUP_DATA_ATLASES[assignedRole] .. ":16:16|a")

            end
        end

        if(#nameTable > 0) then
            self.Name:SetText(table.concat(nameTable))

        else
            self.Name:SetText("MISSING")

        end
    end
end

function MIOG_ApplicationViewerMultiApplicantFrameMixin:Reset()
    
end