local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local FlyingEnemies = {}
FlyingEnemies.displayName = "Flying Enemies"
FlyingEnemies.description = "All enemies are Flying (from wave 5)"
FlyingEnemies.icon = 122227082729039
FlyingEnemies.rewardMultiplier = 0.15
FlyingEnemies.canToggle = true

function FlyingEnemies.onEnableServer(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, p2)
			if not p2 then
				return nil
			end

			if GameState.Wave < 5 then
				return p2
			end

			p2.StatusEffects:apply(Enum2.StatusEffect.Flying, "FlyingEnemiesModifier")

			return p2
		end
	))
end

function FlyingEnemies.onEnableClient(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, state)
			if not state then
				return nil
			end

			if
				GameState.Wave < 5
				or state.Stats.Attributes and table.find(state.Stats.Attributes, Enum2.Modifier.Flying)
			then
				return state
			end

			local v = state.Model:GetExtentsSize().Y / 2.8 * state.Model:GetScale() * 0.8

			local enemyWings = ReplicatedStorage.Assets.Effects.Misc:FindFirstChild("EnemyWings")
			local clone

			if enemyWings then
				clone = enemyWings:Clone()
			end

			if clone and clone.PrimaryPart then
				local torso = state.Model:FindFirstChild("Torso") or state.Model.PrimaryPart

				local weldConstraint = Instance.new("WeldConstraint")

				clone:ScaleTo(v)
				clone:PivotTo(torso.CFrame + Vector3.new(0, 0, torso.Size.Z / 2))

				weldConstraint.Part0 = torso
				weldConstraint.Part1 = clone.PrimaryPart
				weldConstraint.Parent = clone.PrimaryPart
				clone.Parent = state.Model
			end

			state.PositionOffset += Vector3.new(0, 3, 0)
			state.FlyingAnimation = true

			if clone and clone.Parent then
				Animation.new({
					Id = 107337155537008,
					Target = clone.AnimationController,
					Speed = 0.75,
					Properties = { Looped = true }
				}):Play()
			end

			return state
		end
	))
end

return FlyingEnemies