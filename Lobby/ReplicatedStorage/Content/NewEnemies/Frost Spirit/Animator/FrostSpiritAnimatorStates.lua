local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local CurrentCamera = workspace.CurrentCamera
local FrostSpiritAnimatorStates = {}

FrostSpiritAnimatorStates.Spawn = {
	name = "Spawn",
	onEnter = function(object)
		local primaryPart = object.Model.PrimaryPart
		object:playAnimation("Spawn")
		object:Wait(0.53)
		EffectsController.GroundSmash(primaryPart.Node.WorldCFrame, 30)
		EasySound.Play({
			name = "GroundImpact",
			id = 82764043213693,
			parent = primaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
}

FrostSpiritAnimatorStates.Walk = {
	name = "Walk",
	onEnter = function(object)
		local v

		if object.Replicator:Get("RageWalk") then
			v = object:playAnimation("RageWalk")
		else
			v = object:playAnimation("Walk")
		end

		object.Stopped = false

		return { v }
	end,
	onLeave = function(object)
		object:Stop()
	end
}

FrostSpiritAnimatorStates.IceStorm = {
	name = "IceStorm",
	onEnter = function(object)
		object:playAnimation("IceStorm")
		EasySound.Play({
			id = 75818865677869,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
}

FrostSpiritAnimatorStates.Summon = {
	name = "Summon",
	onEnter = function(object)
		object:playAnimation("Summon")
		EasySound.Play({
			id = 75818865677869,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Summoning:Clone()
		clone.Position = object.Model.PrimaryPart.Position
		clone.Parent = CurrentCamera

		local v = EasySound.Play({
			id = 129001330597344,
			parent = clone,
			looped = true,
			volume = 0,
			soundGroupName = "Enemies"
		})

		local volume = 0
		local v2 = 1
		local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
			volume = math.lerp(volume, v2, dt * 1.5 * GameState.TimeScale)
			v.Volume = volume
			clone.CFrame *= CFrame.Angles(0, math.rad(volume * 180) * dt * GameState.TimeScale, 0)
		end)

		object:Wait(6)

		v2 = 0

		for _, emitter in ipairs(clone:GetChildren()) do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end

		object:Wait(3)

		renderSteppedConnection:Disconnect()
		clone:Destroy()
	end
}

FrostSpiritAnimatorStates.FrostSpikes = {
	name = "FrostSpikes",
	onEnter = function(object, vector3: Vector3)
		object:playAnimation("FrostSpikes")
		local face = object:face(vector3, 0.5)
		object.Rotation = CFrame.new() * face.Rotation
		EasySound.Play({
			id = 103021026949087,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		TimescaleUtilities.Delay(0.9, function()
			local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Slash:Clone()
			clone.CFrame = face
			clone.Parent = CurrentCamera
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 2)
		end)

		TimescaleUtilities.Delay(1, function()
			local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.IceSpikes:Clone()
			local position = object.Model.PrimaryPart.Node.WorldCFrame.Position
			clone:PivotTo((CFrame.lookAt(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))))
			clone.Parent = CurrentCamera

			EasySound.Play({
				id = 140082119813309,
				parent = clone.PrimaryPart,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})

			EasySound.Play(
				{
					id = 126908890778057,
					parent = clone.PrimaryPart,
					destroyOnEnd = true,
					soundGroupName = "Enemies"
				},
				2
			)

			for i = 1, #clone:GetChildren() do
				local v = clone[i]

				for _, child in ipairs(v:GetChildren()) do
					local cframe = child.CFrame
					local size = child.Size

					child.Transparency = 0.35
					child.Size *= 0.5
					child.CFrame *= CFrame.new(0, -size.Y, size.Z / 2)
					local v2 = child
					TimescaleUtilities.Delay(i * 0.1, function()
						TweenService:Create(v2, TweenInfo.new(i * 0.05 + 0.35, Enum.EasingStyle.Quint), {
							CFrame = cframe,
							Size = size
						}):Play()

						object:Wait(2)

						TweenService:Create(
							v2,
							TweenInfo.new(i * 0.5 + 4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
							{
								Size = v2.Size * 0,
								CFrame = v2.CFrame * CFrame.new(0, 0, size.Z * 100 / 100 / 2) - Vector3.new(0, size.Y * 100 / 100, 0)
							}
						):Play()
					end)
				end
			end
		end)
	end
}

FrostSpiritAnimatorStates.RageMode = {
	name = "RageMode",
	onEnter = function(object)
		object:_cleanupBeam()
		object:_stopLaserSweepLoopSound()

		local primaryPart = object.Model.PrimaryPart
		local halo1 = object.Model.Halo1
		local halo2 = object.Model.Halo2
		local chain_Wings = object.Model.Chain_Wings
		local chain_Neck = object.Model.Chain_Neck

		object:playAnimation("RageMode")
		EasySound.Play({
			id = 97840919081408,
			parent = primaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		}):Play()

		TimescaleUtilities.Delay(1.5, function()
			Shaker:Shake({ 0.5, 10, 0, 1.5 }, 0.5, 1, {
				position = primaryPart.Position,
				radius = 100
			})

			halo1.Transparency = 1
			halo2.Transparency = 0
			chain_Neck.Transparency = 1
			chain_Wings.Transparency = 1
		end)

		TimescaleUtilities.Delay(6.2, function()
			Shaker:Shake({ 1.5, 10, 0, 1.5 }, 0.5, 1, {
				position = primaryPart.Position,
				radius = 100
			})

			EffectsController.GroundSmash(primaryPart.Node.WorldCFrame, 30)
			EasySound.Play({
				name = "GroundImpact",
				id = 82764043213693,
				audioGroup = "Enemies",
				parent = primaryPart,
				destroyOnEnd = true
			})
		end)
	end
}

FrostSpiritAnimatorStates.SwitchPath = {
	name = "SwitchPath",
	onEnter = function(object, _: number, _: number, state, p: number)
		local primaryPart = object.Model.PrimaryPart

		state.startPosition = primaryPart.Position
		state.endPosition = state.endPosition

		object:playAnimation("Leap")
		local v = object:playAnimation("LeapLoop")
		local face = object:face(state.endPosition, 0.6)
		object.Rotation = CFrame.new() * face.Rotation

		local v2 = p - workspace:GetServerTimeNow()
		TimescaleUtilities.Delay(math.max(v2 - 0.3, 0), function()
			object:playAnimation("Land")
		end)

		TimescaleUtilities.Delay(0.6, function()
			local rotation = CFrame.new(state.startPosition, state.endPosition).Rotation
			ItemDrop.Drop(
				state.startPosition,
				state.endPosition,
				primaryPart,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function()
					return rotation
				end
			):andThen(function()
				v:Stop()
				Shaker:Shake({ 1.5, 10, 0, 1.5 }, 0.5, 1, {
					position = state.endPosition,
					radius = 100
				})

				EffectsController.GroundSmash(primaryPart.Node.WorldCFrame, 30)
			end)
		end)
	end
}

FrostSpiritAnimatorStates.IceBeaconIntro = {
	name = "IceBeaconIntro",
	onEnter = function(object)
		object:playAnimation("IceBeaconIntro")

		local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Heal:Clone()
		clone.Motor6D.Part1 = object.Model.PrimaryPart
		clone.Parent = object.Model

		object:Wait(1.1)

		if object:getCurrentStateName() == "IceBeaconIntro" then
			object:playAnimation("IceBeaconLoop", 0.1)
		end
	end
}

FrostSpiritAnimatorStates.IceBeaconOutro = {
	name = "IceBeaconOutro",
	onEnter = function(object)
		object:playAnimation("IceBeaconOutro", 0)
		local healREMOVING = object.Model:FindFirstChild("Heal")

		if healREMOVING then
			healREMOVING.Name = "HealREMOVING"

			for _, emitter in ipairs(healREMOVING:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			TimescaleUtilities.CleanUp(healREMOVING, 2)
		end
	end
}

FrostSpiritAnimatorStates.LaserSweepIntro = {
	name = "LaserSweepIntro",
	onEnter = function(object, vector3: Vector3)
		object:_beginBeam()
		object:playAnimation("LaserSweepIntro")
		EasySound.Play({
			name = "LaserSweepIntro",
			id = 73534800715296,
			audioGroup = "Enemies",
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true
		})

		local face = object:face(vector3, 1)
		object.Rotation = CFrame.new() * face.Rotation
		object:Wait(1)

		if object:getCurrentStateName() ~= "LaserSweepIntro" then
			return
		end

		object:playAnimation("LaserSweepLoop")
		object._laserSweepLoopSound = EasySound.Play({
			name = "LaserSweepLoop",
			id = 108286306228021,
			volume = 3,
			parent = object.Model.PrimaryPart,
			looped = true,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
}

FrostSpiritAnimatorStates.LaserSweepOutro = {
	name = "LaserSweepOutro",
	onEnter = function(object)
		object:_cleanupBeam()
		object:_stopLaserSweepLoopSound()
		object:playAnimation("LaserSweepOutro")

		EasySound.Play({
			name = "LaserSweepOutro",
			id = 137078432726531,
			parent = object.Model.PrimaryPart,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})
	end
}

FrostSpiritAnimatorStates.Death = {
	name = "Death",
	onEnter = function(object)
		local primaryPart = object.Model.PrimaryPart

		object:playAnimation("Death")

		EasySound.Play({
			id = 85803699873223,
			position = primaryPart.Position,
			destroyOnEnd = true,
			soundGroupName = "Enemies"
		})

		local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.PortalVFX:Clone()
		clone.Position = primaryPart.Node.WorldCFrame.Position + Vector3.new(0, 1, 0)
		clone.Parent = CurrentCamera

		local clone2 = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.WingsVFX:Clone()
		clone2.RootPart.HumanoidRootPart.Part1 = primaryPart
		clone2.Parent = CurrentCamera

		TimescaleUtilities.Delay(1.2, function()
			EmitterManager.manualEmit(clone2.RightVFX)
		end)

		TimescaleUtilities.Delay(1.6, function()
			EmitterManager.manualEmit(clone2.LeftVFX)
		end)

		TimescaleUtilities.Delay(1, function()
			for _, emitter in ipairs(clone:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			object:Wait(3)

			for _, emitter in ipairs(clone:GetDescendants()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			object:Wait(3)

			clone2:Destroy()
			clone:Destroy()
		end)
	end
}

return FrostSpiritAnimatorStates