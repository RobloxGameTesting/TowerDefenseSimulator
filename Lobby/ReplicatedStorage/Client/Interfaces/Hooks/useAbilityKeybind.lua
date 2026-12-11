local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AbilityKeybinds = require(ReplicatedStorage.Shared.Data.SharedData.AbilityKeybinds)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Charm = require(ReplicatedStorage.Packages.Charm)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local TowerStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TowerStore)

local React = require(ReplicatedStorage.Shared.UI.React)
local useState = React.useState
local useEffect = React.useEffect

local UserId = Players.LocalPlayer.UserId

local AutomaticPriority = AbilityKeybinds.AutomaticPriority

local v = {}

local v2 = {}
local v3 = {}
local v4 = {}
local v5 = {}
local v6 = {}

local v7 = Signal.new()
local v8 = Signal.new()

local function getPriorityKey(p: string) -- 1 equivalent call inferred from this helper
	return v4[p]
end

local function recalculatePriorities()
	local clone = table.clone(v3)
	table.clear(v4)

	for i = 1, AbilityKeybinds.Count do
		local v9 = v2[i]

		if v9 == AutomaticPriority then
			continue
		end

		local index = table.find(clone, v9)

		if index then
			table.remove(clone, index)
		end
	end

	for i = 1, AbilityKeybinds.Count do
		local v9 = v2[i]
		v9 = v9 == AutomaticPriority and table.remove(clone, 1) or v9

		if v9 ~= AutomaticPriority then
			v4[v9] = AbilityKeybinds.getHotkeySetting(i)
		end
	end

	v8:Fire()
end

local function updateKeybinds()
	local Game = SettingsStore.getState().Game or {}

	for i = 1, AbilityKeybinds.Count do
		v2[i] = Game[AbilityKeybinds.getPrioritySetting(i)] or AutomaticPriority
	end

	v7:Fire()
end

local function incrementAbility(name: string): boolean -- 1 equivalent call inferred from this helper
	local v9 = v[name] or 0
	v[name] = v9 + 1

	if v9 > 0 then
		return false
	end

	if not table.find(v3, name) then
		table.insert(v3, name)
	end

	return true
end

local function decrementAbility(k: string): boolean -- 2 equivalent calls inferred from this helper
	local v9 = v[k] or 0

	if v9 <= 0 then
		return false
	end

	local v10 = v9 - 1
	local v11

	if v10 > 0 then
		v11 = v10
	end

	v[k] = v11

	if v10 > 0 then
		return false
	end

	local index = table.find(v3, k)

	if index then
		table.remove(v3, index)
	end

	return true
end

local function reconcileTowerAbilities(p, flag: boolean)
	local v9 = v5[p] or {}
	local nameSet = {}
	local v10 = false

	for _, availableAbility in p.AvailableAbilities do
		nameSet[availableAbility.Name] = true

		if not v9[availableAbility.Name] then
			v10 = incrementAbility(availableAbility.Name) or v10 -- inferred equivalent call
		end
	end

	for k in v9 do
		if not nameSet[k] then
			v10 = decrementAbility(k) or v10 -- inferred equivalent call
		end
	end

	v5[p] = nameSet

	if v10 and flag then
		v7:Fire()
	end
end

local function addTower(p)
	if p.Replicator:Get("OwnerId") ~= UserId then
		return
	end

	if v5[p] then
		reconcileTowerAbilities(p, true)
		return
	end

	v5[p] = {}
	v6[p] = p.OnAbilitiesUpdated:Connect(function()
		reconcileTowerAbilities(p, true)
	end)

	reconcileTowerAbilities(p, true)
end

local function removeTower(p)
	if p.Replicator:Get("OwnerId") ~= UserId then
		return
	end

	local v9 = false

	local connection = v6[p]

	if connection then
		connection:Disconnect()
		v6[p] = nil
	end

	for k in v5[p] or {} do
		v9 = decrementAbility(k) or v9 -- inferred equivalent call
	end

	v5[p] = nil

	if v9 then
		v7:Fire()
	end
end

TowerStore.TowerAdded:Connect(addTower)
TowerStore.TowerRemoved:Connect(removeTower)
Charm.listen(SettingsStore.getState, updateKeybinds)
v7:Connect(recalculatePriorities)

updateKeybinds()
local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

for _, v9 in TowerReplicator.getTowers() do
	addTower(v9)
end

return function(p: string)
	local state, setState = useState()

	useEffect(function()
		local flag = false

		local function updated() -- 1 equivalent call inferred from this helper
			if flag then
				return
			end

			flag = true
			task.defer(function()
				flag = false
			end)

			setState(getPriorityKey(p)) -- inferred equivalent call
		end

		local connection = v8:Connect(updated)
		updated() -- inferred equivalent call
		return function()
			connection:Disconnect()
		end
	end, { p })

	return state
end