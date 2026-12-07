local addonName, miog = ...

MIOG_ConfigPanelMixin = {}

function MIOG_ConfigPanelMixin:OnLoad()
    self.ResetBarsButton:SetScript("OnClick", function()
        miog.Config:SetConfig("reputationBarsPinned", {})
        miog.Config:SetConfig("progressBarsPinned", {})
        miog.Config:SetConfig("areFramesUnlocked", true)

        EventRegistry:TriggerEvent("Miog.MainFrame.RefreshBars")
    end)

end