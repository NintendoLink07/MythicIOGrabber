local addonName, miog = ...

MIOG_TabulatorParentMixin = {}

function MIOG_TabulatorParentMixin:OnLoad()
    self.tabulatorElements = {}

end

function MIOG_TabulatorParentMixin:GetNextElement(currentIndex)
    local nextIndex = currentIndex + 1
    local nextElement = self.tabulatorElements[nextIndex]

    if(not nextElement) then
        nextElement = nil
        
    elseif(not nextElement:IsVisible()) then
        nextElement = self:GetNextElement(nextIndex)

    end

    return nextElement
end

function MIOG_TabulatorParentMixin:AddTabulatorChildren(...)
    local children = {...}

    for index, element in ipairs(children) do
        tinsert(self.tabulatorElements, element)
        element:HookScript("OnKeyDown", function(selfElement, key)
            if(key == "TAB") then
                local nextElement = self:GetNextElement(index)

                if(nextElement) then
                    nextElement:SetFocus()

                elseif(self.tabulatorElements[1]:IsShown()) then
                    self.tabulatorElements[1]:SetFocus()

                else
                    element:ClearFocus()

                end
            end
        end)
    end
end