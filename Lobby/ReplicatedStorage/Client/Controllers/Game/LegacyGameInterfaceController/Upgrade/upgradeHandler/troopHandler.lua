local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local UsernameFromId = require(ReplicatedStorage.Shared.Modules.UsernameFromId)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local TowerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.TowerReplicator)

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local LocalPlayer = Players.LocalPlayer

local TroopHandler = {}
TroopHandler.__index = TroopHandler

local v = {
	Hidden = function(p)
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer
		return statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.HiddenDetection) or false
	end,
	HiddenBuff = function(p): number
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.HiddenDetection) then
			return 100
		end

		return 0
	end,
	FireworkBuff = function(p): number
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.FireworkBuff) then
			return 100
		end

		return 0
	end,
	Coordination = function(p)
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer
		local v = statusEffectRenderer and statusEffectRenderer:get(Enum2.StatusEffect.Coordination)
		return v and v.value or 0
	end,
	SharedOptics = function(p): number
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.SharedOptics) then
			return 100
		end

		return 0
	end,
	Lead = function(p)
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer
		return statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.LeadDetection) or false
	end,
	Flying = function(p)
		local statusEffectRenderer = p.troopEntity.StatusEffectRenderer
		return statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.FlyingDetection) or false
	end,
	Buildzone = function(p)
		return p.troopEntity.Stats.Attributes.Buildzone or p.troopEntity.Stats.Attributes.FortifyRadius
	end,
	Deadzone = function(p)
		return p.troopEntity.Stats.Attributes.Deadzone
	end,
	Path = function(p)
		return p._troopPath
	end
}

function TroopHandler.new(troopModel)
	local object = setmetatable({}, TroopHandler)

	object._troopMaid = Maid.new()
	object._troopModel = troopModel

	object._valueCache = {}
	object._activeTimers = {}

	object.humanoidRootPart = troopModel.PrimaryPart
		or troopModel:FindFirstChild("HumanoidRootPart")
		or troopModel:FindFirstChild("RootPart")

	TowerReplicator.waitForTowerByModel(troopModel)

	local towerByModel = TowerReplicator.getTowerByModel(troopModel)
	object.troopEntity = towerByModel
	object.owns = object

	object.updateEvent = Signal.new()

	local ancestryChangedConnection = nil
	ancestryChangedConnection = object.humanoidRootPart.AncestryChanged:Connect(function()
		if not object.humanoidRootPart:IsDescendantOf(workspace) then
			ancestryChangedConnection:Disconnect()

			object.updateEvent:Fire("Removed")
		end
	end)

	local target = troopModel:WaitForChild("Target")

	object._targetEnemy = towerByModel:FindTarget()
	object._troopOptions = towerByModel.Options
	object._troopPath = towerByModel.Replicator:Get("Path")

	object._troopMaid:Mark(towerByModel.Replicator:GetStateChangedSignal("Options"):Connect(function(troopOptions)
		object._troopOptions = troopOptions
		object.updateEvent:Fire("TroopOptions", object._troopOptions)
	end))

	object._troopMaid:Mark(target:GetPropertyChangedSignal("Value"):Connect(function()
		object._targetEnemy = object.troopEntity:FindTarget()
		object.updateEvent:Fire("TargetEnemy", object._targetEnemy)
	end))

	object._troopMaid:Mark(towerByModel.Replicator:GetStateChangedSignal("Path"):Connect(function(troopPath)
		object._troopPath = troopPath
		object.updateEvent:Fire("Path", object._troopPath)
	end))

	object._troopMaid:Mark(towerByModel.Replicator.Changed:Connect(function()
		object:update()
		object:updateTroop()
	end))

	if towerByModel.StatusEffectRenderer then
		object._troopMaid:Mark(towerByModel.StatusEffectRenderer.Changed:Connect(function()
			object:update()
			object:updateTroop()

			for k, v2 in v do
				object.updateEvent:Fire(k, v2(object))
			end
		end))
	end

	object:update()

	return object
end

function TroopHandler:Destroy()
	self._troopMaid:Sweep()
end

function TroopHandler:update()
	for _, v2 in pairs(self._valueCache) do
		local baseValue = v2._baseValue
		local searchString = v2._searchString

		local value = (self.troopEntity[v2._searchString] and {
			Value = self.troopEntity[v2._searchString]
		} or baseValue).Value

		if value == v2.Value then
			continue
		end

		v2.Value = value

		self.updateEvent:Fire("Value", value)
		self.updateEvent:Fire(searchString, value)
	end
end

function TroopHandler:getOwner()
	return self.troopEntity.OwnerId
end

function TroopHandler:getOwnerName()
	local owner = self:getOwner()

	if owner then
		return UsernameFromId(owner)
	end

	return ""
end

function TroopHandler:isParent(): boolean
	return self:getOwner() == LocalPlayer.UserId
end

function TroopHandler:_createHandler(searchString, baseValue)
	local v2 = {}
	v2.Value = baseValue.Value

	return Promise.new(function(callback)
		v2._baseValue = baseValue
		v2._searchString = searchString

		callback(v2)

		self.updateEvent:Fire(searchString, v2.Value)
		self.updateEvent:Fire("Value", v2.Value)
	end)
end

function TroopHandler:getHandler(value)
	if v[value] then
		return { Value = v[value](self) }
	end

	local v2 = self._valueCache[value]

	if v2 then
		return v2
	end

	local v3 = string.split(value, ".")

	if v3 then
		local _troopModel = self._troopModel

		local v4 = {
			Value = self.troopEntity[v3[#v3]]
		}

		if v4 then
			local v5, v6 = self:_createHandler(value, v4):awaitStatus()

			if v5 and v6 then
				self._valueCache[value] = v6

				return v6
			end
		end
	end
end

function TroopHandler:getValue(p)
	local handler = self:getHandler(p)

	return handler and handler.Value or 0
end

function TroopHandler:createTimer(identifier, p)
	tbl.insert(self._activeTimers, {
		Identifier = identifier,
		Time = tick() + p
	})
end

function TroopHandler:updateTroop()
	for k, activeTimer in pairs(self._activeTimers) do
		local time = activeTimer.Time
		local identifier = activeTimer.Identifier
		local floor = Math.floor(time - tick())

		if not (floor > 0) then
			tbl.remove(self._activeTimers, k)
		end

		self.updateEvent:Fire("Timer", identifier, floor)
	end
end

function TroopHandler:onUpdate(p, callback)
	return self.updateEvent:Connect(function(p2, ...)
		if p2 == p then
			pcall(callback, ...)
		end
	end)
end

function TroopHandler:listenTo(p, callback)
	if p == "TargetEnemy" then
		callback(self._targetEnemy)
		return self:onUpdate(p, callback)
	elseif p == "TroopOptions" then
		callback(self._troopOptions)
		return self:onUpdate(p, callback)
	elseif p == "Path" then
		callback(self._troopPath)
		return self:onUpdate(p, callback)
	end

	Promise.new(function(callback2, callback3)
		local value = self:getValue(p)

		if value then
			local success, result = pcall(callback, value)

			if not success then
				callback3("The desired function threw an unexpected exception: " .. result)
			end
		else
			callback3("Could not obtain the desired value.")
		end

		return callback2()
	end):catch(print)

	return self:onUpdate(p, callback)
end

function TroopHandler.getRange(p)
	return p.troopEntity:GetRange()
end

function TroopHandler:getFlightRange()
	return (self:getValue("FlightRange"))
end

function TroopHandler:getDeadzone()
	return (self:getValue("Deadzone"))
end

function TroopHandler:getBuildzone()
	return (self:getValue("Buildzone"))
end

function TroopHandler:getWorth()
	return Math.floor(self:getValue("Worth") / 3)
end

function TroopHandler:getMaxAmmo()
	return self:getValue("MaxAmmo")
end

function TroopHandler:getPath()
	return self:getValue("Path")
end

return TroopHandler