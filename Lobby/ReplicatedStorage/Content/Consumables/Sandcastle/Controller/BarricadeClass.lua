local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Damage = require(ServerStorage.Server.Modules.Damage)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local UnitService = require(ServerStorage.Server.Services.Game.UnitService)

local BarricadeClass = {}
BarricadeClass.__index = BarricadeClass

function BarricadeClass.new(p, data)
	local object = setmetatable({}, BarricadeClass)

	object.replicator = p.Replicator
	object.health = data.health
	object.maxHealth = data.maxHealth
	object.owner = data.owner
	object.radius = data.radius
	object.position = data.position
	object.team = Enum2.Team.Player
	object.spawnrate = data.spawnrate
	object.alive = true

	object.lastCrabSpawn = tick()
	object._enemiesDamaged = {}
	object._maid = Maid.new()
	object.onDeath = Signal.new()
	object._maid:Mark(object.onDeath)

	object.replicator:Set("Health", object.health)
	object.replicator:Set("MaxHealth", object.maxHealth)
	object.replicator:Set("Position", object.position)

	object.replicator:GetStateChangedSignal("Health"):Connect(function(p2)
		if p2 <= 0 and object.alive then
			object:_died()
		end
	end)

	object:_getClosestPathPoint()

	return object
end

function BarricadeClass:_getClosestPathPoint(): nil | boolean
	local path = GameState.Paths[self.team]

	if not path then
		warn("No paths found for team", self.team)
		return nil
	end

	local v = 1e999
	local path2 = nil
	local closestPathName = nil
	local closestPathPoint = 0

	for k, v2 in pairs(path) do
		if not tonumber(k) then
			continue
		end

		local closestPoint, v3 = v2:GetClosestPoint(self.position)
		local magnitude = (closestPoint - self.position).Magnitude

		if not (magnitude < v) then
			continue
		end

		closestPathPoint = v3
		closestPathName = k
		path2 = v2
		v = magnitude
	end

	if not path2 then
		return nil
	end

	self.path = path2
	self.closestPathName = closestPathName
	self.closestPathPoint = closestPathPoint
	return true
end

function BarricadeClass:_makeUnit(name, spawnPathPosition)
	return (UnitService.CreateNewUnit({
		name = name,
		owner = self.owner,
		spawner = self,
		pathName = self.closestPathName,
		spawnPathPosition = spawnPathPosition,
		upgrade = 0
	}))
end

function BarricadeClass:_getNearbyEnemies()
	return TeamOctrees.getTargets(self.team, self.position, self.radius)
end

function BarricadeClass:_canDetect(p): boolean
	if not self.alive or self._enemiesDamaged[p] and (tick() - self._enemiesDamaged[p]) * GameState.TimeScale > 1 then
		return false
	end

	return not p.StatusEffects:has(Enum2.StatusEffect.Flying)
end

function BarricadeClass:_damageEnemy(p)
	if not self:_canDetect(p) then
		return 0
	end

	local dealDamage = Damage.dealDamage({ Owner = self.owner }, p, self.health, Enum2.DamageType.UnitCollision)

	self._enemiesDamaged[p] = tick()

	return dealDamage
end

function BarricadeClass:_changeHealth(value: number)
	self.health = math.clamp(value, 0, self.maxHealth)
	self.replicator:Set("Health", self.health)
end

function BarricadeClass:_died()
	self.onDeath:Fire()
	self:Destroy()
end

function BarricadeClass:step()
	local now = tick()

	if not self.alive then
		return
	end

	local nearbyEnemies = self:_getNearbyEnemies()

	if nearbyEnemies and #nearbyEnemies > 0 then
		for _, nearbyEnemy in ipairs(nearbyEnemies) do
			if nearbyEnemy.Type == "Towers" then
				continue
			end

			local damageEnemy = self:_damageEnemy(nearbyEnemy)
			self:_changeHealth(self.health - damageEnemy)
		end
	end

	if self.alive and now - self.lastCrabSpawn > TimescaleUtilities.GetScaledTime(self.spawnrate) then
		self.lastCrabSpawn = now

		self:_makeUnit("Crab", self.path.PathDistance - self.closestPathPoint)
		self:_changeHealth(self.health - 25)
	end
end

function BarricadeClass:Destroy()
	self.alive = false
	self._maid:Sweep()
end

return BarricadeClass