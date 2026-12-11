local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function bomb(p, position, clone)
	local number = Random.new():NextNumber(-p.Context.BombData.Radius, p.Context.BombData.Radius)

	local v = {
		start = position,
		goal = p.Context.position + Vector3.new(number, 0, number),
		dtMultiplier = 6,
		gravity = -3,
		velocity = 0
	}

	local children = {}

	for _, child in clone:GetChildren() do
		if child.Name == "Bomb" then
			table.insert(children, child)
		end
	end

	local v2 = children[math.random(1, #children)]

	for _, emitter in v2:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = true
		end
	end

	v2.Weld:Destroy()

	v.start = v2.CFrame.Position

	v2.CFrame = CFrame.new(v.start)
	v2.Parent = workspace

	ItemDrop.Drop(v.start, v.goal, v2, v.dtMultiplier, v.gravity, v.velocity, function(_, p2, p3)
		return CFrame.new(p3, p2).Rotation
	end):andThen(function()
		local goal = v.goal

		v2:Destroy()

		EffectsController.Explosion({ Position = goal, Radius = p.Context.BombData.ExplosionRadius })
	end)
end

local function airStrike(p) -- 1 equivalent call inferred from this helper
	return (TypedPromise.new(function(callback, _, _)
		local v = p.Context.started

		local v2 = CatRom.new(p.Context.positionData)

		local v3 = false

		local clone = ReplicatedStorage.Assets.Effects.Client.Tomcat:Clone()
		clone.Parent = workspace
		clone.PrimaryPart.Passby.PlaybackSpeed = GameState.TimeScale
		clone.PrimaryPart.Passby:Play()

		local v4 = v2:SolveLength() / p.Context.duration

		local total = 0
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			total += (workspace:GetServerTimeNow() - v) * GameState.TimeScale

			if total / v4 > 1 then
				v2:Destroy()
				heartbeatConnection:Disconnect()
				clone:Destroy()
				callback()
			else
				local v5 = total / v4
				local solveUniformRotCFrame = v2:SolveUniformRotCFrame(v5)

				if p.Context.bombDropTime <= v5 and not v3 then
					v3 = true
					task.spawn(function()
						for _ = 1, p.Context.BombData.Amount do
							bomb(p, solveUniformRotCFrame.Position, clone)
							TimescaleUtilities.Wait(0.045)
						end
					end)
				end

				clone:PivotTo(solveUniformRotCFrame * CFrame.Angles(0, 3.141592653589793, 3.141592653589793))

				v = workspace:GetServerTimeNow()
			end
		end)
	end))
end

local function createSound(humanoidRootPart)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://17410058179"

	if not sound.Loaded then
		sound.Loaded:Wait()
	end

	sound.PlaybackSpeed = 1 * GameState.TimeScale
	sound.Parent = humanoidRootPart
	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local radio = ReplicatedStorage.Assets.Effects.Client.Radio
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ radio })

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = radio.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = radio.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			v2:Play(0)
			v:Play(0)

			state.currentAnimations = { v2, v }
		end

		callback()
	end)
end

function Animator.OnUnequip(data)
	return TypedPromise.new(function(callback)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

		if not playerByUserId.Character then
			return
		end

		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):RemoveAccessories(true)

		if data.Executor == Players.LocalPlayer then
			for _, currentAnimation in data.currentAnimations do
				currentAnimation:Stop(0)
			end
		end

		callback()
	end)
end

function Animator.OnUse(p)
	task.spawn(function()
		local character = Players:GetPlayerByUserId(p.PlayerId).Character

		if character and character:FindFirstChild("HumanoidRootPart") then
			createSound(character.HumanoidRootPart)
		end
	end)

	return TypedPromise.new(function(callback)
		airStrike(p):andThen(function() -- inferred equivalent call
			callback()
		end)
	end):catch(function(p2)
		warn(p2)
	end)
end

return Animator