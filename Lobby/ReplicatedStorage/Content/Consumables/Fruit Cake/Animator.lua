local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local LocalPlayer = Players.LocalPlayer

local function createSound(soundId: string, head)
	local sound = Create("Sound", { SoundId = soundId, Volume = 1, Parent = head })

	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)

	return sound
end

local Animator = {}

function Animator.OnEquip(p)
	return TypedPromise.new(function(callback)
		local executor = p.Executor
		local character = executor.Character

		local fruitcake = ReplicatedStorage.Assets.Effects.Client:WaitForChild("Fruitcake")
		p.clearAccessories = PlayerCharacterReplicator.GetEntityFromModel(character):AddAccessories({ fruitcake })

		if executor == LocalPlayer then
			local animator = character:WaitForChild("Humanoid").Animator

			local idle = Animation.new({
				Track = fruitcake.Animations.Idle,
				Target = animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local equip = Animation.new({
				Track = fruitcake.Animations.Equip,
				Target = animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local eat = Animation.new({
				Track = fruitcake.Animations.Eat,
				Target = animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			idle:Play(0)
			equip:Play(0)

			p.animations = { Idle = idle, Equip = equip, Eat = eat }
		end

		callback()
	end)
end

function Animator.OnUse(state)
	return TypedPromise.new(function(callback)
		local executor = state.Executor
		local character = executor.Character

		state.eating = true

		if executor == LocalPlayer and state.animations then
			state.animations.Eat:Play()
		end

		task.spawn(function()
			local fruitcake = character:FindFirstChild("Fruitcake")

			if not fruitcake then
				return
			end

			TimescaleUtilities.Wait(0.5)
			fruitcake["Fruitcake" .. 3].Transparency = 1
			TimescaleUtilities.Wait(0.5)
			fruitcake["Fruitcake" .. 2].Transparency = 1
			TimescaleUtilities.Wait(0.5)
			fruitcake["Fruitcake" .. 1].Transparency = 1
		end)

		createSound("rbxassetid://122394077610728", character.Head)

		TimescaleUtilities.Delay(2, function()
			if state.clearAccessories then
				state.clearAccessories()
				state.clearAccessories = nil
			end
		end)

		callback()
	end)
end

function Animator.OnUnequip(state)
	return TypedPromise.new(function(callback)
		local executor = state.Executor

		if not state.eating and state.clearAccessories then
			state.clearAccessories()
			state.clearAccessories = nil
		end

		if executor == LocalPlayer then
			state.animations.Idle:Stop()
			state.animations.Equip:Stop()
		end

		callback()
	end)
end

return Animator