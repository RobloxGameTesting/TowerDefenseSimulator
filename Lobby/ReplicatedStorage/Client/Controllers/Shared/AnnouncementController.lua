local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local function getRGB(color: Color3) -- 2 equivalent calls inferred from this helper
	return `rgb({math.floor(color.R * 255)},{math.floor(color.G * 255)},{math.floor(color.B * 255)})`
end

local AnnouncementController = {
	init = function()
		NewNetwork.Channel("Announcement"):onUnreliableEvent(
			"DisplayAnnouncement",
			function(p: string, color: Color3?, flag: boolean?)
				local v = color or Color3.fromRGB(255, 0, 0)

				local textChannels = TextChatService:FindFirstChild("TextChannels")

				local rbxSystem = textChannels and textChannels:FindFirstChild("RBXSystem")
				rbxSystem:DisplaySystemMessage(`{flag and "" or `<font color="{getRGB(v)}" face="Montserrat" size="14"><b>[Server]</b></font> `}<font color="{getRGB(Color3.fromRGB(255, 255, 255))}">{p}</font>`) -- inferred equivalent call
			end
		)
	end
}

task.spawn(AnnouncementController.init)
return AnnouncementController