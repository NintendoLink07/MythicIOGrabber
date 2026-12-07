local addonName, miog = ...

function miog.initAndAddColorBorder(frame, edgeSize, color)
     local visualTable = {
        edgeFile="Interface\\ChatFrame\\ChatFrameBackground",
        edgeSize = edgeSize or 1
    }
    
	frame:SetBackdrop(visualTable)
	frame:SetBackdropBorderColor(color:GetRGBA())
end

function miog.initAndAddGrayBorder(frame, edgeSize)    
    miog.initAndAddColorBorder(frame, edgeSize, GRAY_FONT_COLOR)
    
end

function miog.initWithBackdropInfoAndAddGrayBorder(frame, backdropInfo)
    local r, g, b, a = GRAY_FONT_COLOR:GetRGBA()
    
	frame:SetBackdrop(backdropInfo)
	frame:SetBackdropBorderColor(r, g, b, a)
end