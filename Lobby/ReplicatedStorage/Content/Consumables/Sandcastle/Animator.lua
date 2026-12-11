local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local ConsumableHealth = require(ReplicatedStorage.Client.Interfaces.Game.Components.ConsumableHealth)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Sandcastle = ReplicatedStorage.Assets.Effects.Client.Sandcastle

local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local function lookAtPos(position: Vector3, position2: Vector3)
	return CFrame.lookAt(position, (Vector3.new(position2.X, position.Y, position2.Z)))
end

local function createSound(soundId: string, parent)
	local sound = Create("Sound", { SoundId = soundId, Volume = 1, Parent = parent })

	sound:Play()
	sound.Ended:Connect(function()
		sound:Destroy()
	end)

	return sound
end

local function createBarricade(team, replicator)
	local pathName = replicator.State.Context.pathName
	local pathToEnd = replicator.State.Context.pathToEnd
	local path = GameState.getPath(team, pathName)
	local v = path.PathDistance - pathToEnd

	local scalar = path:GetScalar(v)
	local scalar2 = path:GetScalar(v - 0.1)
	local cframe = CFrame.lookAt(scalar, scalar2)

	local clone = Sandcastle:Clone()
	clone.Parent = workspace.Consumables
	clone:PivotTo(cframe)

	return clone
end

local Animator = {}

function Animator.OnEquip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local hammer = ReplicatedStorage.Assets.Effects.Client.Hammer
		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ hammer })

		state.equipSound = createSound(hammer.Handle.Sound.SoundId, playerByUserId.Character.HumanoidRootPart)
		state.building = false

		if state.Executor == Players.LocalPlayer then
			local idle = Animation.new({
				Track = hammer.Animations.Idle,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local equip = Animation.new({
				Track = hammer.Animations.Equip,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			local build = Animation.new({
				Track = hammer.Animations.Build,
				Target = playerByUserId.Character.Humanoid.Animator,
				IsPersistent = true,
				IgnorePriority = true
			})

			idle:Play(0)
			equip:Play(0)

			state.currentAnimations = { idle = idle, equip = equip, build = build }
		end

		callback()
	end)
end

function Animator.OnUnequip(state)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)

		if not state.building then
			entity:RemoveAccessories(true)
		end

		state.equipSound:Stop()
		state.equipSound = nil

		if state.Executor == Players.LocalPlayer then
			state.currentAnimations.idle:Stop()
			state.currentAnimations.equip:Stop()
		end

		callback()
	end)
end

function Animator.OnUse(state)
	return TypedPromise.new(function(callback, _, callback2)
		local replicator = state.Replicator

		local playerByUserId = Players:GetPlayerByUserId(state.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
		local barricade = createBarricade(PlayerReplicator.GetEntityFromPlayer(playerByUserId).Team, replicator)
		local cframe = barricade.Root.CFrame
		barricade.Root.CFrame = cframe * CFrame.new(0, -4, 0)
		spr.target(barricade.Root, 0.7, 0.5, { CFrame = cframe })

		local element = React.createElement(ConsumableHealth, {
			health = replicator.State.Health,
			maxHealth = replicator.State.MaxHealth,
			adornee = barricade.Root,
			replicator = replicator,
			StudsOffsetWorldSpace = Vector3.new(0, 4, 0)
		})

		local create = Create("ScreenGui", {
			Name = "Barricade",
			ResetOnSpawn = false,
			Parent = PlayerGui
		})

		local root = ReactRoblox.createRoot(create)
		root:render(element)

		local v = replicator.State.Health
		local connection = nil
		connection = replicator:GetStateChangedSignal("Health"):Connect(function(p)
			if not p then
				return
			end

			if v and p < v then
				createSound(barricade.Particles.Hit.SoundId, barricade.Particles)
			end

			v = p

			if p <= 0 then
				connection:Disconnect()

				local particles = barricade.Particles
				particles.Anchored = true
				particles.Parent = barricade.Parent
				barricade:Destroy()
				root:unmount()
				create:Destroy()
				particles.Smoke.Enabled = false
				particles.Dirt.Enabled = false
				particles.Smoke:Emit(50)
				particles.Break:Play()
				TimescaleUtilities.Wait(4)
				particles:Destroy()

				callback()
			end
		end)
		local renderSteppedConnection

		if state.Executor == Players.LocalPlayer then
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local character = playerByUserId.Character

				if not character then
					return
				end

				character:PivotTo(lookAtPos(character:GetPivot().Position, barricade:GetPivot().Position))
			end)
		else
			renderSteppedConnection = nil
		end

		callback2(function()
			if connection then
				connection:Disconnect()
			end

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end

			root:unmount()
			create:Destroy()
			barricade:Destroy()
		end)

		state.building = true

		barricade.Particles.Poof:Play()
		barricade.Particles.Build:Play()
		barricade.Particles.Smoke.Enabled = true
		barricade.Particles.Dirt.Enabled = true

		task.spawn(function()
			for _ = 1, 3 do
				if state.currentAnimations then
					state.currentAnimations.build:Play()
				end

				TimescaleUtilities.Wait(0.5)
			end

			if barricade.Parent ~= nil then
				barricade.Particles.Smoke.Enabled = false
				barricade.Particles.Dirt.Enabled = false
			end

			entity:RemoveAccessories(true)

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end)
	end)
end

return Animator