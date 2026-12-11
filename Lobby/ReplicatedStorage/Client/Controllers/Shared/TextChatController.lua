local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

local v = {
	VIP = "<font color='#F5CD30'>[VIP+]</font>",
	Developer = "<font color='#FF0000'>[DEV]</font>",
	Owner = "<font color='#FF0000'>[OWNER]</font>"
}
local TextChatController = {
	init = function()
		if workspace.Type.Value == "Lobby" then
			local chatWindowConfiguration = TextChatService:WaitForChild("ChatWindowConfiguration")
			chatWindowConfiguration.HeightScale = 0.75
		end

		TextChatService.OnIncomingMessage = function(p)
			local playerByUserId = p.TextSource and Players:GetPlayerByUserId(p.TextSource.UserId)

			if not playerByUserId then
				return
			end

			local entity = PlayerReplicator.GetEntityFromPlayer(playerByUserId)

			if not entity then
				return
			end

			local textChatMessageProperties = Instance.new("TextChatMessageProperties")
			local flair = playerByUserId:FindFirstChild("Flair")

			if flair and flair:GetAttribute("Enabled") == true and v[flair.Value] then
				textChatMessageProperties.PrefixText = `{v[flair.Value]} {p.PrefixText}`
				return textChatMessageProperties
			end

			if not entity.Replicator:Get("VIPPlus") then
				return
			end

			textChatMessageProperties.PrefixText = `<font color='#F5CD30'>[VIP+]</font> {p.PrefixText}`
			return textChatMessageProperties
		end
	end
}

task.spawn(TextChatController.init)

return TextChatController