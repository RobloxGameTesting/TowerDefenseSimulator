game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local planeBomb = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Projectile"):WaitForChild("PlaneBomb")
local NapalmEffect = ReplicatedStorage.Assets.Effects.Client.NapalmEffect

local v = {}

DebugController.createGizmo("Napalm Bombs", function()
	DebugController.Gizmo.SetStyle(Color3.fromRGB(0, 255, 0))

	for _, v2 in v do
		DebugController.Gizmo.Cylinder:Draw(v2[1], v2[2] / 2, 1, 15)
	end
end)

local function airStrike(data)
	local v2 = CatRom.new(data.positions)

	local clone = ReplicatedStorage.Assets.Effects.Client.Tomcat:Clone()
	clone.Parent = workspace.Terrain
	clone.PrimaryPart.Passby.PlaybackSpeed = 1 * GameState.TimeScale
	clone.PrimaryPart.Passby:Play()

	local v3 = TypedPromise.new(function(callback, _, callback2)
		local v3 = workspace:GetServerTimeNow() - data.started
		local steppedConnection = nil

		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			v3 += dt * GameState.TimeScale

			if v3 > data.duration then
				steppedConnection:Disconnect()
				callback()
			else
				local solveUniformRotCFrame = v2:SolveUniformRotCFrame(v3 / data.duration)
				clone:PivotTo(solveUniformRotCFrame * CFrame.Angles(0, 3.141592653589793, 3.141592653589793))

				if data.updated then
					data.updated(v3, solveUniformRotCFrame)
				end
			end
		end)

		callback2(function()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end
		end)
	end)

	v3:finally(function()
		clone:Destroy()
		v2:Destroy()
	end)

	return v3
end

local function dropBomb(data)
	local cframe = CFrame.Angles(Random.new():NextInteger(-2, 2), 0, 0)

	local cframe2 = CFrame.new(data.startPosition)
	local v2 = CFrame.new(data.endPosition) * CFrame.Angles(-1.5707963267948966, 0, 0) + Vector3.new(0, planeBomb.Size.X, 0)

	local clone = planeBomb:Clone()
	clone.Mesh.Scale *= 1.5
	clone.CFrame = cframe2
	clone.Parent = workspace.Terrain

	local v3 = TypedPromise.new(function(callback, _, callback2)
		local tween = TweenService:Create(
			clone,
			TweenInfo.new(data.duration, Enum.EasingStyle.Linear),
			function(p: number)
				clone.CFrame = cframe2:Lerp(v2, p ^ 2) * CFrame.identity:Lerp(cframe, p / 2)
			end
		)

		tween._time = workspace:GetServerTimeNow() - data.started
		tween.PlaybackState = Enum.PlaybackState.Paused
		tween:Play()

		tween.Completed:Connect(function()
			callback()
		end)

		callback2(function()
			tween:Cancel()
		end)
	end)

	v3:finally(function()
		clone:Destroy()
	end)

	return v3
end

local function napalm(data)
	local clone = NapalmEffect:Clone()
	clone.Anchored = true

	clone.CanCollide = false
	clone.CanQuery = false
	clone.Size = Vector3.new(0.156, data.radius, data.radius)
	clone.CFrame = data.cframe * CFrame.Angles(0, 0, 1.5707963267948966)
	clone.Parent = workspace.Terrain

	v[clone] = { data.cframe, data.radius }

	EmitterManager.Emit("NapalmStrike", data.cframe, data.radius / 8)

	local v2 = TypedPromise.new(function(callback, _, callback2)
		local v2 = nil

		TimescaleUtilities.Delay(data.duration, function()
			v2 = nil
			v[clone] = nil

			callback()
		end)

		callback2(function()
			if v2 then
				task.cancel(v2)
			end
		end)
	end)

	v2:finally(function()
		v[clone] = nil
		clone:Destroy()
	end)

	return v2
end

local function createSound(humanoidRootPart)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://17410058393"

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

		local clone = ReplicatedStorage.Assets.Effects.Client.Radio:Clone()
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ clone })

		if state.Executor == Players.LocalPlayer then
			local v2 = Animation.new({
				Track = clone.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local v3 = Animation.new({
				Track = clone.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			v3:Play(0)
			v2:Play(0)

			state.currentAnimations = { v3, v2 }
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

	return TypedPromise.new(function(p2, p3)
		local context = p.Context
		local v2 = workspace:GetServerTimeNow() - context.started
		local clone = table.clone(context.bombs)

		local v3 = CFrame.identity
		local v4 = { (airStrike({
				positions = context.airstrikePositions,
				duration = context.airstrikeDuration,
				started = context.started,
				updated = function(_, p4)
					v3 = p4
				end
			}):catch(warn)) }

		for _, v5 in clone do
			local v6 = TypedPromise.new(function(callback, _, callback2)
				local v6 = false
				callback2(function()
					v6 = true
				end)

				TimescaleUtilities.Wait(v5.startsAt - v2 - 0.4)

				if not v6 then
					callback()
				end
			end):andThen(function()
				return dropBomb({
					startPosition = v3.Position,
					endPosition = v5.endPosition,
					duration = 0.4,
					started = workspace:GetServerTimeNow()
				})
			end):andThen(function()
				return napalm({
					radius = v5.radius,
					cframe = CFrame.new(v5.endPosition),
					duration = context.bombDuration
				})
			end)

			v6:catch(warn)
			table.insert(v4, v6)
		end

		TypedPromise.all(v4):andThen(p2):catch(p3)
	end)
end

return Animator