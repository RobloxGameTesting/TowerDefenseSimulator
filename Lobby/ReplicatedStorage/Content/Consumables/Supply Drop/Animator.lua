local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.UI.Network)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

Network.Channel("ConsumableEvent"):On("SupplyDropEffect", function(position: Vector3)
	EmitterManager.Emit("SellEffect", CFrame.new(position), 2.5)
end)

local function createSound(humanoidRootPart)
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://17410058052"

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
		state.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ radio })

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
			createSound(character.HumanoidRootPart)
		end
	end)

	return TypedPromise.new(function(callback, _, callback2)
		local clone = ReplicatedStorage.Assets.Effects.Misc.C130:FindFirstChild("Default", true):Clone()
		clone.Parent = workspace.Terrain

		clone.PrimaryPart.Anchored = true
		clone:PivotTo(p.Context.startPosition)

		local rotation = clone.PrimaryPart.CFrame.Rotation

		local motor6Ds = {}
		local flag = true
		local clone2 = nil

		for _, motor6D in clone.PrimaryPart:GetChildren() do
			if not (motor6D:IsA("Motor6D") and string.match(motor6D.Name, "^turbine")) then
				continue
			end

			table.insert(motor6Ds, motor6D)
		end

		clone.PrimaryPart.Passby.PlaybackSpeed = GameState.TimeScale
		clone.PrimaryPart.Passby:Play()

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			local timeScale = GameState.TimeScale

			for _, v in ipairs(motor6Ds) do
				v.C0 *= CFrame.Angles(0, 0, 15.707963267948966 * dt * timeScale)
			end
		end)

		TweenService:Create(clone.PrimaryPart, TweenInfo.new(p.Context.tweenTime, Enum.EasingStyle.Linear), {
			CFrame = CFrame.new(p.Context.endPosition.Position) * rotation
		}):Play()

		TimescaleUtilities.Delay(p.Context.tweenTime / 2, function()
			if not flag then
				return
			end

			local create = Create("Sound", {
				SoundId = "rbxassetid://17431361400",
				Volume = 1,
				Looped = true
			})

			create:Play()

			clone2 = ReplicatedStorage.Assets.Effects.Client["Supply Drop"]:Clone()
			clone2.PrimaryPart.UI.BillboardGui:Destroy()

			create.Parent = clone2.PrimaryPart

			clone2:PivotTo(CFrame.new(p.Context.position) * CFrame.new(0, 60, 0))

			TimescaleUtilities.Delay(4.1, function()
				clone2.PrimaryPart.CanTouch = true

				clone2.PrimaryPart.Touched:Connect(function(otherPart)
					local playerFromCharacter = Players:GetPlayerFromCharacter(otherPart.Parent)

					if playerFromCharacter and playerFromCharacter.UserId ~= p.Context.playerId then
						return
					end

					if otherPart.Parent:FindFirstChild("Humanoid") then
						otherPart.Parent.Humanoid.Health = 0
					end
				end)
			end)

			clone2.Parent = workspace.Terrain
			local y = clone2.PrimaryPart.Size.Y

			local tween = TweenService:Create(
				clone2.PrimaryPart,
				TweenInfo.new(5.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				{
					CFrame = CFrame.new(p.Context.position) * CFrame.new(0, y + 0.5, 0)
				}
			)

			tween:Play()

			tween.Completed:Connect(function()
				Shaker:Shake({ 1, 30, 0.1, 1 }, 0.1, 0.5)

				if flag then
					clone2:Destroy()
				end
			end)

			Animation.new({ Track = clone2.Animations.Loop, Target = clone2.AnimationController }):Play()
		end)

		TimescaleUtilities.Delay(p.Context.tweenTime, function()
			if not flag then
				return
			end

			clone:Destroy()
			heartbeatConnection:Disconnect()
			callback()
		end)

		callback2(function()
			heartbeatConnection:Disconnect()

			if clone2 then
				clone2:Destroy()
			end

			flag = false
			clone:Destroy()
		end)
	end)
end

return Animator