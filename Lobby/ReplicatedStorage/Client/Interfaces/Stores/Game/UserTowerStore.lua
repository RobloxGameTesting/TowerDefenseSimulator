local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cache = require(ReplicatedStorage:WaitForChild("Client").Modules.Cache)
local Charm = require(ReplicatedStorage.Packages.Charm)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({
	equipped = { "Scout", "Sniper" },
	inventory = {
		Scout = { Skin = "Default", Equipped = true, GoldenPerks = false },
		Sniper = { Skin = "Default", Equipped = true, GoldenPerks = false }
	}
})

local UserTowerStore = {}
UserTowerStore.getState = signal
local flag = false

function UserTowerStore.setInventory(inventory)
	v((tbl.merge({}, signal(), { inventory = inventory })))
end

function UserTowerStore.setEquipped(equipped)
	v((tbl.merge({}, signal(), { equipped = equipped })))
end

local function cacheObserver(p: string, fn)
	local cache = Cache(p)

	local flag2 = false
	local updatedConnection = cache.Updated:Connect(function(p2)
		fn(p2)
	end)

	cache:Get():andThen(function(p2)
		if flag2 then
			return
		end

		fn(p2)
	end)

	return function()
		flag2 = true
		updatedConnection:Disconnect()
	end
end

function UserTowerStore.start()
	if flag then
		return
	end

	flag = true

	cacheObserver("Equipped.Troops", function(p)
		UserTowerStore.setEquipped(p)
	end)

	cacheObserver("Inventory.Troops", function(p)
		UserTowerStore.setInventory(p)
	end)
end

UserTowerStore.start()

return UserTowerStore