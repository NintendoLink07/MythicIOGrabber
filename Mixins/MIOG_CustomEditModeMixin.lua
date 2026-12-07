MIOG_CustomEditModeMixin = {}

function MIOG_CustomEditModeMixin:SetConfigFrames(table)
    self.configFrames = table

end

function MIOG_CustomEditModeMixin:SetPermanentVisibleFrames(table)
    self.visibleFrames = table

end

function MIOG_CustomEditModeMixin:ChangeVisibility()
    if(self.editmode == true) then
        if(not self.oldFrames) then
            self.oldFrames = {}

            for k, v in pairs({self:GetChildren()}) do
                tinsert(self.oldFrames, {frame = v, visible = v:IsShown()})

                v:Hide()
            end

            for k, v in pairs({self:GetRegions()}) do
                tinsert(self.oldFrames, {frame = v, visible = v:IsShown()})

                v:Hide()
            end
        end
    elseif(self.oldFrames) then
        for k, v in pairs(self.oldFrames) do
            v.frame:SetShown(v.visible)

        end

        self.oldFrames = false
    end

    local visible = self.editmode

    if(self.configFrames) then
        for k, v in pairs(self.configFrames) do
            v:SetShown(visible)

        end
    end

    if(self.visibleFrames) then
        for k, v in pairs(self.visibleFrames) do
            v:SetShown(true)

        end
    end
end

function MIOG_CustomEditModeMixin:SetEditMode(bool)
    self.editmode = bool

    self:ChangeVisibility()
end

function MIOG_CustomEditModeMixin:ToggleEditMode()
    self.editmode = not self.editmode

    self:ChangeVisibility()
end