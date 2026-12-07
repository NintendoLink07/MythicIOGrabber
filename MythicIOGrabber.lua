local addonName, miog = ...

miog.MainFrame = CreateFrame("Frame", addonName .. "_MainFrame", UIParent, "MIOG_MainFrame")

SLASH_MIOG21 = '/miog'

local function handler(msg, editBox)
	local command, rest = msg:match("^(%S*)%s*(.-)$")

	if(command == "") then

	elseif(command == "options") then

	end
end

SlashCmdList["MIOG"] = handler