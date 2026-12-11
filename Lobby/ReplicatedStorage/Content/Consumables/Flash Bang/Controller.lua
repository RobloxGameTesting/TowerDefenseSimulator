local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(state)
	local playerByUserId = Players:GetPlayerByUserId(state.playerId)

	state.lifeTime = math.max(
		0.5,
		((not (playerByUserId and playerByUserId.Character) and Vector3.new(0, 0, 0) or playerByUserId.Character.PrimaryPart.Position) - state.position).Magnitude / 100
	)
	state.noise = Random.new():NextNumber()
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local total = 0
		local clone = ReplicatedStorage.Assets.Effects.Projectile.Flashbang:Clone()
		clone.Position = playerByUserId.Character.RightHand.Position

		local v = Projectile:throwWithPhysics({
			asset = clone,
			duration = context.lifeTime,
			start = clone.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total += 0.1 * vector3.Magnitude / 10
				return CFrame.Angles(context.noise + total, context.noise + total, 0)
			end,
			include = { workspace:WaitForChild("Map") }
		}):andThen(function(vector3: Vector3)
			local targets = TeamOctrees.getTargets(Enum2.Team.Player, vector3, 6.5)

			for _, target in pairs(targets) do
				if target.Type == "Towers" then
					continue
				end

				if target.StatusEffects:has(Enum2.StatusEffect.Boss) then
					target:ApplyDebuff(Enum2.DebuffType.Slowness, 5, { SlowPercent = 50 })
				else
					target:ApplyDebuff(Enum2.DebuffType.Stun, 5, {
						StunTime = 5,
						DefenseMelt = 0,
						Tower = nil
					})
				end
			end
		end)

		v:finally(function()
			v = nil
			clone:Destroy()

			callback()
		end)

		callback3(function()
			if v then
				v:cancel()
			end
		end)
	end)
end

return Controller