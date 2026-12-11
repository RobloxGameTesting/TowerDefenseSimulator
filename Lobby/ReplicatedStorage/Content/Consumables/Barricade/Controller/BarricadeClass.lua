local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Damage = require(ServerStorage.Server.Modules.Damage)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)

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
	object.alive = true

	object._enemiesDamaged = {}
	object._maid = Maid.new()
	object.onDeath = Signal.new()
	object._maid:Mark(object.onDeath)

	object.replicator:Set("Health", object.health)
	object.replicator:Set("MaxHealth", object.maxHealth)
	object.replicator:Set("Position", object.position)

	return object
end

function BarricadeClass:_getNearbyEnemies()
	return TeamOctrees.getTargets(self.team, self.position, self.radius)
end

function BarricadeClass:_canDetect(p): boolean
	if not self.alive or self._enemiesDamaged[p] and (tick() - self._enemiesDamaged[p]) * GameState.TimeScale > 1.5 then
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

	if self.health <= 0 and self.alive then
		self:_died()
	end
end

function BarricadeClass:_died()
	self.onDeath:Fire()
	self:Destroy()
end

function BarricadeClass:step()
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
end

function BarricadeClass:Destroy()
	self.alive = false
	self._maid:Sweep()
end

return BarricadeClass