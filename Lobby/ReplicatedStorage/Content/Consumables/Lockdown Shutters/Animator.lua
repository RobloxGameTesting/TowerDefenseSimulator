local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local PlayerReplicator = require(ReplicatedStorage.Client.Modules.Replicators.PlayerReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local LockdownShutter = ReplicatedStorage.Assets.Effects.Client.LockdownShutter

local function createLockdownShutter(team, replicator)
	local pathName = replicator.State.Context.pathName
	local pathToEnd = replicator.State.Context.pathToEnd
	local path = GameState.getPath(team, pathName)
	local v = path.PathDistance - pathToEnd

	local scalar = path:GetScalar(v)
	local scalar2 = path:GetScalar(v - 0.1)
	local cframe = CFrame.lookAt(scalar, scalar2)

	local clone = LockdownShutter:Clone()
	clone.Parent = workspace.Consumables
	clone:PivotTo(cframe)

	return clone
end

return {
	OnUse = function(p)
		return TypedPromise.new(function(callback, _, _)
			local replicator = p.Replicator
			local playerByUserId = Players:GetPlayerByUserId(p.PlayerId)

			if not playerByUserId.Character then
				return
			end

			local lockdownShutter = createLockdownShutter(
				PlayerReplicator.GetEntityFromPlayer(playerByUserId).Team,
				replicator
			)
			local cframe = lockdownShutter.Root.CFrame + Vector3.new(0, 1, 0)
			lockdownShutter.Root.CFrame = cframe * CFrame.new(0, -4, 0)

			EmitterManager.toggle(lockdownShutter.PrimaryPart, true)
			spr.target(lockdownShutter.Root, 0.7, 0.5, { CFrame = cframe })

			EmitterManager.toggle(lockdownShutter.PrimaryPart, false)
			TimescaleUtilities.Wait(2.5)
			spr.target(lockdownShutter.Root, 0.7, 0.5, {
				CFrame = cframe * CFrame.new(0, -4, 0)
			})

			TimescaleUtilities.Wait(0.7)
			lockdownShutter:Destroy()
			callback()
		end)
	end
}