local addonName, miog = ...

MIOG_ConnectorFrameMixin = {}

function MIOG_ConnectorFrameMixin:OnLoad()

end

function MIOG_ConnectorFrameMixin:OnShow()

end

function MIOG_ConnectorFrameMixin:OnEnter()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("When enabled with one other option (tank/heal/dps):\ngroups will be checked if they have enough of either option a or option b.")

    local isEnabled = self:GetChecked()

    GameTooltip:AddLine("Current status: " .. (isEnabled and VIDEO_OPTIONS_ENABLED or VIDEO_OPTIONS_DISABLED))
    GameTooltip:Show()
end

function MIOG_ConnectorFrameMixin:OnClick()

end