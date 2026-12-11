local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local PlayerCharacterReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerCharacterReplicator)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Tombstone = ReplicatedStorage.Assets.Effects.Client.Tombstone
local GraveyardShovel = ReplicatedStorage.Assets.Effects.Client.GraveyardShovel

local function lookAtPos(position: Vector3, position2: Vector3)
	return CFrame.lookAt(position, (Vector3.new(position2.X, position.Y, position2.Z)))
end

local function createGraveyard(p, replicator)
	local pathName = replicator.State.Context.pathName
	local pathToEnd = replicator.State.Context.pathToEnd
	local path = GameState.getPath(p, pathName)
	local v = path.PathDistance - pathToEnd

	local scalar = path:GetScalar(v)
	local scalar2 = path:GetScalar(v - 0.1)
	local cframe = CFrame.lookAt(scalar, scalar2)

	local clone = Tombstone:Clone()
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

		PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character):AddAccessories({ GraveyardShovel })
		state.digging = false

		if state.Executor == Players.LocalPlayer and not state.currentAnimations then
			state.currentAnimations = {
				idle = Animation.new({
					Track = GraveyardShovel.Animations.Idle,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				equip = Animation.new({
					Track = GraveyardShovel.Animations.Equip,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					Preload = true
				}),
				dig = Animation.new({
					Track = GraveyardShovel.Animations.Dig,
					Target = playerByUserId.Character.Humanoid.Animator,
					IsPersistent = true,
					IgnorePriority = true,
					Preload = true
				})
			}

			state.currentAnimations.equip:Play()
			TimescaleUtilities.Wait(0.73)
			state.currentAnimations.idle:Play()
		end

		callback()
	end)
end

function Animator.OnUnequip(data)
	return TypedPromise.new(function(callback, _, _)
		local playerByUserId = Players:GetPlayerByUserId(data.PlayerId)

		if not playerByUserId.Character then
			return
		end

		local entity = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)

		if not data.digging then
			entity:RemoveAccessories(true)
		end

		if data.Executor == Players.LocalPlayer then
			data.currentAnimations.idle:Stop()
			data.currentAnimations.equip:Stop()
			data.currentAnimations.dig:Stop()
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

		local entity = PlayerReplicator.GetEntityFromPlayer(playerByUserId)
		local entity2 = PlayerCharacterReplicator.GetEntityFromModel(playerByUserId.Character)
		local v

		if entity.Team == Enum2.Team.Red then
			v = Enum2.Team.Blue
		else
			v = Enum2.Team.Red
		end

		state.digging = true

		local graveyard = createGraveyard(v, replicator)
		local cframe = graveyard.Root.CFrame + Vector3.new(0, 1, 0)
		graveyard.Root.CFrame = cframe * CFrame.new(0, -4, 0)
		EasySound.Play({
			id = "rbxassetid://124953984393636",
			volume = 0.5,
			destroyOnEnd = true,
			parent = graveyard,
			soundGroupName = "Towers"
		})
		local renderSteppedConnection

		if state.Executor == Players.LocalPlayer then
			state.currentAnimations.idle:Stop()
			state.currentAnimations.equip:Stop()
			state.currentAnimations.dig:Play()
			task.spawn(function()
				for _ = 1, 3 do
					if not state.digging then
						break
					end

					if not state.currentAnimations.dig.Controller.IsPlaying then
						state.currentAnimations.dig:Play()
					end

					TimescaleUtilities.Wait(0.1)
				end
			end)
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local character = playerByUserId.Character

				if not character then
					return
				end

				character:PivotTo(lookAtPos(character:GetPivot().Position, graveyard:GetPivot().Position))
			end)
		else
			renderSteppedConnection = nil
		end

		local function stop() -- 1 equivalent call inferred from this helper
			state.digging = false
			entity2:RemoveAccessories(true)

			if renderSteppedConnection then
				renderSteppedConnection:Disconnect()
			end
		end
		callback2(stop)

		EmitterManager.toggle(graveyard.PrimaryPart, true)
		spr.target(graveyard.Root, 0.7, 0.5, { CFrame = cframe })

		TimescaleUtilities.Wait(state.Context.animTime)
		EmitterManager.toggle(graveyard.PrimaryPart, false)
		stop() -- inferred equivalent call
		TimescaleUtilities.Wait(state.Context.lifetime - state.Context.animTime)
		spr.target(graveyard.Root, 0.7, 0.5, {
			CFrame = cframe * CFrame.new(0, -4, 0)
		})

		TimescaleUtilities.Wait(2)
		graveyard:Destroy()
		callback()
	end)
end

return Animator