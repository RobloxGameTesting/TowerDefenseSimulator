local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AssetService = game:GetService("AssetService")

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local v = {}

v.Places = {}
v.OnPlacesLoaded = Signal.new()

local v2 = { "tower defense simulator", "tds", "game", "lobby" }

local function isNameValid(name: string): boolean
	local lower = name:lower()

	for _, v3 in v2 do
		if lower:find(v3:lower()) then
			return true
		end
	end

	return false
end

function v:Init()
	pcall(function()
		self:LoadPlaces()
	end)

	self.HasPlaces = true
	self.OnPlacesLoaded:Fire()
end

function v:LoadPlaces()
	local placeId = game.PlaceId
	local v3 = GameType:Get()
	local v4 = v3 == "Lobby" and "Game" or "Lobby"

	self.Places[v3] = placeId

	local gamePlacesAsync = AssetService:GetGamePlacesAsync()

	while true do
		for _, v5 in gamePlacesAsync:GetCurrentPage() do
			local placeId2 = v5.PlaceId

			if isNameValid(v5.Name) and placeId2 ~= placeId then
				self.Places[v4] = placeId2
			end
		end

		if not gamePlacesAsync.IsFinished then
			break
		end

		gamePlacesAsync:AdvanceToNextPageAsync()
	end
end

function v:GetPlaceId(p)
	if not self.HasPlaces then
		self.OnPlacesLoaded:Wait()
	end

	return self.Places[p]
end

task.spawn(function()
	v:Init()
end)

return function(p)
	return v:GetPlaceId(p)
end