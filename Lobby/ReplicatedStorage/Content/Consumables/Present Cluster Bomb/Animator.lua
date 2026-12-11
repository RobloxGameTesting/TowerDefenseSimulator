local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Network = require(ReplicatedStorage.Shared.UI.Network)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

Network.Channel("ConsumableEvent"):On("SupplyDropEffect", function(position: Vector3)
	EmitterManager.Emit("SellEffect", CFrame.new(position), 2.5)
end)

local ChristmasConsumables = ReplicatedStorage.Assets.Effects.Client.ChristmasConsumables

local function createSound(_) end

local function cluster(p)
	for _, goal2 in p.Context.ClusterData do
		local v = {
			start = p.Context.position,
			goal = goal2,
			dtMultiplier = 7,
			gravity = -1,
			velocity = 3
		}

		local clone = ChristmasConsumables.Gifts.Small:GetChildren()[math.random(
			1,
			#ChristmasConsumables.Gifts.Small:GetChildren()
		)]:Clone()
		clone.Position = p.Context.position

		clone.Parent = workspace.Trash

		local v2 = math.random(45, 95)
		local v3 = math.random(5, 12)
		local v4 = math.random(30, 56)

		ItemDrop.Drop(v.start, v.goal, clone, v.dtMultiplier, v.gravity, v.velocity, function(p2, _, _)
			return CFrame.Angles(math.rad(p2 * v2), -math.rad(p2 * v3), (math.rad(p2 * v4)))
		end):andThen(function()
			local goal = v.goal

			EasySound.Create({
				id = 115146935131644,
				parent = clone,
				volume = 0.4,
				playbackSpeed = Random.new():NextNumber(0.9, 1.1),
				soundGroupName = "Towers",
				timeScaled = true
			}):Play()

			clone.Transparency = 1

			TimescaleUtilities.CleanUp(clone, 3)

			local v5 = math.random(1, 2) == 1 and "Red" or "Green"

			EmitterManager.Emit(`PresentExplosion{v5}Small`, CFrame.new(goal), 1)
		end)

		TimescaleUtilities.Wait(0.06)
	end
end

local function bomb(p, position)
	local v = {
		start = position,
		goal = p.Context.position,
		dtMultiplier = 6,
		gravity = -2,
		velocity = 0
	}

	local clone = ChristmasConsumables.Gifts.Big:GetChildren()[math.random(
		1,
		#ChristmasConsumables.Gifts.Big:GetChildren()
	)].Mesh:Clone()

	clone.Position = position

	v.start = clone.CFrame.Position

	clone.CFrame = CFrame.new(v.start)
	clone.Parent = workspace

	ItemDrop.Drop(v.start, v.goal, clone, v.dtMultiplier, v.gravity, v.velocity, function(p2, _, _)
		return CFrame.Angles(math.rad(p2 * 20), 0, 0)
	end):andThen(function()
		task.spawn(function()
			cluster(p)
		end)

		local goal = v.goal

		clone.Transparency = 1
		TimescaleUtilities.CleanUp(clone, 3)

		EasySound.Create({
			id = 115146935131644,
			parent = clone,
			volume = 0.6,
			playbackSpeed = 0.6,
			soundGroupName = "Towers",
			timeScaled = true
		}):Play()

		local v2 = math.random(1, 2) == 1 and "Red" or "Green"

		EmitterManager.Emit(`PresentExplosion{v2}`, CFrame.new(goal), 1)
	end)
end

local function airStrike(p) -- 1 equivalent call inferred from this helper
	return (TypedPromise.new(function(callback, _, _)
		local v = p.Context.started

		local v2 = CatRom.new(p.Context.positionData)

		local v3 = false

		local clone = ChristmasConsumables.SantaSleigh:Clone()
		clone.Parent = workspace
		clone.Sleigh.Passby.PlaybackSpeed = GameState.TimeScale
		clone.Sleigh.Passby:Play()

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
						bomb(p, solveUniformRotCFrame.Position)
					end)
				end

				clone:PivotTo(solveUniformRotCFrame)

				v = workspace:GetServerTimeNow()
			end
		end)
	end))
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local festiveRadio = ReplicatedStorage.Assets.Effects.Client.FestiveRadio
		state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ festiveRadio })

		if state.Executor == Players.LocalPlayer then
			local v = Animation.new({
				Track = festiveRadio.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v2 = Animation.new({
				Track = festiveRadio.Animations.Idle,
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

function Animator.OnUnequip(state)
	return TypedPromise.new(function(callback)
		if not Players:GetPlayerByUserId(state.PlayerId).Character then
			return
		end

		if state.clearAccessories then
			state.clearAccessories()
			state.clearAccessories = nil
		end

		if state.Executor == Players.LocalPlayer then
			for _, currentAnimation in state.currentAnimations do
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
			local _humanoidRootPart = character.HumanoidRootPart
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