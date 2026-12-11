local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)

local EnemiesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.EnemiesStore)

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local bosses = {}

function bosses.Add(data, compact: boolean?)
	if bosses[data] then
		return
	end

	local v = Maid.new()
	local replicator = data.Replicator

	assert(replicator, "Boss must have a replicator")
	local folder = replicator.Folder or data

	local function dispatchUpdate(_, _, p: string)
		local displayName = replicator:Get("DisplayName") or data.Name

		local max = Math.max(data.Shield or 0, 0)
		local max2 = Math.max(data.MaxHealth or 0, 0)
		local clamped = Math.clamp(data.Health or max2, 0, max2)
		local phase = data.phase

		local v2 = {
			id = folder,
			health = clamped,
			maxHealth = max2,
			shield = max,
			displayName = displayName,
			name = replicator:Get("ModelName") or data.Name,
			team = replicator:Get("Team"),
			compact = compact,
			phase = phase
		}

		if p == "addEnemy" then
			EnemiesStore.addEnemy(v2)
		else
			EnemiesStore.updateEnemy(v2)
		end
	end

	v:Mark(replicator:GetStateChangedSignal("MaxHealth"):Connect(dispatchUpdate))
	v:Mark(replicator:GetStateChangedSignal("Health"):Connect(dispatchUpdate))
	v:Mark(replicator:GetStateChangedSignal("Shield"):Connect(dispatchUpdate))
	v:Mark(function()
		EnemiesStore.setVisibility(folder, false)

		task.delay(0.6, function()
			EnemiesStore.removeEnemy(folder)
		end)
	end)

	dispatchUpdate(nil, nil, "addEnemy")

	bosses[data] = v
end

function bosses.Remove(p)
	local v = bosses[p]

	if not v then
		return
	end

	v:Sweep()
	bosses[p] = nil
end

return { Bosses = bosses }