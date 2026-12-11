local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local legacyInterface = ReplicatedStorage:WaitForChild("Client").Interfaces.LegacyInterface

local ItemController = require(legacyInterface.Controllers.ItemController)

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)

local clicked = Signal.new()
local finished = Signal.new()

local Hotbar = {}
Hotbar.Clicked = clicked
Hotbar.Finished = finished
task.spawn(function()
	local cache = Cache("Equipped.Troops")
	local cache2 = Cache("Inventory.Troops")

	local class = {}

	local v = nil

	function class:Start(p)
		self:Stop()

		v = p

		if v then
			v.ImageTransparency = 0
		end
	end

	function class:Stop()
		if v then
			v.ImageTransparency = 0
			v = nil
		end
	end

	finished:Connect(function()
		class:Stop()
	end)

	ItemController:init()

	local function formatNumber(p: number, fn)
		if Math.abs(p) == Math.huge then
			return if Math.sign(p) == 1 then " ∞" else " -∞"
		end

		if p ~= p then
			return "???"
		end

		if fn then
			p = fn(p)
		end

		return Comma(p)
	end

	local v2 = {}

	function Hotbar.Update()
		local equipTroopsUpdate = cache:Get():andThen(function(equipped)
			return cache2:Get():andThen(function(inventory)
				return { Equipped = equipped, Inventory = inventory }
			end)
		end):andThen(function(p)
			for k, v3 in pairs(v2) do
				local troop = p.Equipped[k]

				if troop then
					local v4 = p.Inventory[troop] or { Skin = "Default" }

					if v4 then
						v3:Fire({ Troop = troop, Skin = v4.Skin, GoldenPerks = v4.GoldenPerks })
					end
				else
					v3:Fire(nil)
				end
			end
		end)

		equipTroopsUpdate:finally(function()
			Hotbar.equipTroopsUpdate = nil
		end)

		Hotbar.equipTroopsUpdate = equipTroopsUpdate
		return equipTroopsUpdate
	end

	cache.Updated:Connect(Hotbar.Update)
	cache2.Updated:Connect(Hotbar.Update)

	local v3 = GameType:IsA("Game") and { "Cash", "Troops" } or { "Triumphs", "Wins", "Loses" }

	for _, v4 in pairs(v3) do
		task.spawn(function()
			local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)

			if v4 == "Cash" then
				PlayerReplicator.GetLocalPlayer():andThen(function(p)
					p.Replicator:GetStateChangedSignal("Cash"):Connect(function(p2)
						formatNumber(p2, function(p3)
							return string.format("%.f", p3)
						end)
					end)
				end)
			end
		end)
	end

	Hotbar.Update()
end)

return Hotbar