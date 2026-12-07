local addonName, miog = ...

MIOG_EntryCreationMixin = {}

function MIOG_EntryCreationMixin:OnShow()

end

function MIOG_EntryCreationMixin:OnEvent()

end

function MIOG_EntryCreationMixin:OnLoad()
    --[[hooksecurefunc("LFGListSearchPanel_SetCategory", function(panel, categoryID, filters, baseFilters)
        self.categoryID = categoryID
        self.filters = filters
        self.baseFilters = baseFilters
    
    end)]]

    miog.initAndAddGrayBorder(self, 1)
    miog.initAndAddGrayBorder(self.BorderFrame, 1)

    self.GroupsDropdown:SetupMenu(function(dropdown, rootDescription)
    
    end)

    --self:RegisterAllEvents()
end