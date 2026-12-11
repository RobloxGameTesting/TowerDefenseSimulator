local CommerceService = game:GetService("CommerceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local channel = NewNetwork.Channel("Shopify")

return {
	prompt = function(value: string, flag: boolean)
		if not flag or type(value) ~= "string" then
			return false
		end

		local success, result = pcall(function()
			return channel:invokeServer("CanPromptPurchase", value)
		end)

		if not success or result ~= true then
			return false
		end

		local success2, result2 = pcall(function()
			CommerceService:PromptCommerceProductPurchase(Players.LocalPlayer, value)
		end)

		if not success2 then
			warn("Failed to prompt commerce product purchase:", result2)
		end

		return success2
	end
}