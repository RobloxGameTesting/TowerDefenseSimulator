local Lighting = game:GetService("Lighting")
game:GetService("MarketplaceService")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("TweenService")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local isRunning = RunService:IsRunning()

local Client = ReplicatedStorage:WaitForChild("Client")
local Cache = require(Client.Modules.Cache)
require(script.Properties)

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Network = require(ReplicatedStorage.Shared.Modules.Network)
local channel = Network.Channel("Settings")

local _ = {
	Slider = { UIInstance = "Slider" },
	Switch = { UIInstance = "Switch" },
	CharacterScale = { UIInstance = "Character" },
	UIScale = { UIInstance = "UIScale" }
}

local cache = Cache("Settings")
local updated = Signal.new()
local Game = {}

Game.Close = Signal.new()

local all = {}

updated:Connect(function(p, p2)
	if p == "Show Shadows" then
		Lighting.GlobalShadows = p2 == true
	end
end)

function Game.Set(_, p, p2)
	if not isRunning then
		return
	end

	if p == "Character Scale" and LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Emoting") then
		(nil).Create({
			Text = "Error: You cannot change character scale while emoting!",
			Color = Color3.fromRGB(255, 0, 0)
		})
	elseif channel:InvokeServer("Update", p, p2) then
		updated:Fire(p, p2)

		all[p] = p2
	end
end

function Game:Get(p)
	return all[p]
end

function Game.GetAll(_)
	return all
end

function Game.On(_, p, callback)
	return updated:Connect(function(p2, p3)
		return p == p2 and callback(p3)
	end)
end

Game.Updated = updated

local function _updateSettings(items)
	if not items then
		return
	end

	for k, item in pairs(items) do
		local v = all[k]

		if not (v and item ~= v or not v) then
			continue
		end

		all[k] = item

		updated:Fire(k, item)
	end
end

cache.Updated:Connect(_updateSettings)
cache:Get():andThen(_updateSettings)

return Game