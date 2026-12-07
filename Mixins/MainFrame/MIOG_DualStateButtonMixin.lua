MIOG_DualStateButtonMixin = {}

function MIOG_DualStateButtonMixin:Reset()
    self.state = 1

end

function MIOG_DualStateButtonMixin:OnLoad()
    self.textures = {
        {},
        {}
    }

    self:Reset()
end

function MIOG_DualStateButtonMixin:SetState(number)
    self.state = number

    self:RefreshTextures()
end

function MIOG_DualStateButtonMixin:GetState()
    return self.state

end

function MIOG_DualStateButtonMixin:PostClick()
    self.state = self.state == 1 and 2 or 1

    self:RefreshTextures()
end

function MIOG_DualStateButtonMixin:RefreshTextures()
    local textures = self.textures[self:GetState()]

    self:SetNormalTexture(textures.normal)
    self:SetHighlightTexture(textures.highlight)

end

function MIOG_DualStateButtonMixin:SetTextureA(normal, highlight)
    self.textures[1] = {normal = normal, highlight = highlight}

    self:RefreshTextures()
end

function MIOG_DualStateButtonMixin:SetTextureB(normal, highlight)
    self.textures[2] = {normal = normal, highlight = highlight}

end