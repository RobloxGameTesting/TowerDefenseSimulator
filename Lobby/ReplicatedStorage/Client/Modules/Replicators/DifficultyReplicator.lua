local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DifficultyStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.DifficultyStore)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Difficulty")
local v = Maid.new()

return {
	Listen = function()
		v:Mark(channel:On("Ready", function(p: number)
			DifficultyStore.setReadyCount(p)

			if #Players:GetPlayers() <= p then
				DifficultyStore.setReadyVisible(false)
			end
		end))
	end
}