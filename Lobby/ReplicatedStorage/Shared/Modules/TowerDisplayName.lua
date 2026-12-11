local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)

local TowerDisplayName = {}

local function getString(value) -- 6 equivalent calls inferred from this helper
	if type(value) == "string" and value ~= "" then
		return value
	end

	return nil
end

local function getStateValue(object, p: string)
	if not object then
		return nil
	end

	local v = object[p]

	if v ~= nil then
		return v
	end

	local state = object.State

	if state and state[p] ~= nil then
		return state[p]
	end

	local replicator = object.Replicator

	if replicator and type(replicator.Get) == "function" then
		local v2 = replicator:Get(p)

		if v2 ~= nil then
			return v2
		end
	end

	if type(object.Get) == "function" then
		return object:Get(p)
	end

	return nil
end

local function getTowerName(p: string?, p2)
	p = getString(p) -- inferred equivalent call

	if p then
		return p
	end

	p = getStateValue(p2, "Name")
	p = getString(p) -- inferred equivalent call

	if p then
		return p
	end

	p = getStateValue(p2, "Type")
	p = getString(p) -- inferred equivalent call

	if p then
		return p
	end

	local stateValue = getStateValue(p2, "TowerName")

	if type(stateValue) == "string" and stateValue ~= "" then
		return stateValue
	end

	p = nil
	return p
end

function TowerDisplayName.fromAsset(p: string, p2: string?)
	local troops = Troops(p)
	local properties = troops and troops.Properties
	local skinData = properties and properties.SkinData
	local v = skinData and p2 and skinData[p2]

	local v2 = v and v.DisplayName
	v2 = getString(v2) -- inferred equivalent call

	if not v2 then
		local displayName = properties and properties.DisplayName
		displayName = getString(displayName) -- inferred equivalent call
		return displayName or p
	end

	return v2
end

function TowerDisplayName.resolve(p: string?, p2, _)
	local towerName = getTowerName(p, p2)

	if not towerName then
		return "Tower"
	end

	return getString(getStateValue(p2, "DisplayName")) or TowerDisplayName.fromAsset(towerName, nil) -- inferred equivalent call
end

return TowerDisplayName