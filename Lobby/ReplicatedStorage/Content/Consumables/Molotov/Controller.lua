local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local NapalmEffect = ReplicatedStorage.Assets.Effects.Client.NapalmEffect
local Controller = {}

function Controller.CreateContext(state)
	local playerByUserId = Players:GetPlayerByUserId(state.playerId)

	state.lifeTime = math.max(
		0.5,
		((not (playerByUserId and playerByUserId.Character) and Vector3.new(0, 0, 0) or playerByUserId.Character.PrimaryPart.Position) - state.position).Magnitude / 100
	)
	state.noise = Random.new():NextNumber()
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)

		if not playerByUserId then
			callback2("Invalid player")
			return
		end

		local total = 0
		local handle = ReplicatedStorage.Assets.Effects.Client.Molotov:Clone().Handle
		handle.Anchored = true
		handle:PivotTo(playerByUserId.Character.RightHand.CFrame)

		local v = Projectile:throwWithPhysics({
			asset = handle,
			duration = context.lifeTime,
			start = handle.Position,
			target = context.position,
			rotation = function(vector3: Vector3)
				total += 0.1 * vector3.Magnitude / 2
				return CFrame.Angles(context.noise + total, context.noise + total, 0)
			end,
			include = { workspace:WaitForChild("Map") }
		}):andThen(function(vector3: Vector3)
			local map = workspace:FindFirstChild("Map")

			if map then
				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = { map }

				local raycastResult = workspace:Raycast(vector3, Vector3.new(0, -50, 0), raycastParams)
				vector3 = raycastResult and raycastResult.Position or vector3
			end

			local clone = NapalmEffect:Clone()
			clone.Anchored = true

			clone.CanCollide = false
			clone.CanQuery = false
			clone.Size = Vector3.new(0.156, 6.5, 6.5)
			clone.CFrame = CFrame.new(vector3) * CFrame.Angles(0, 0, 1.5707963267948966)
			clone.Parent = workspace.Terrain

			local create = Create("Sound", { SoundId = "rbxassetid://17437522590", Volume = 0.7 })

			create.Parent = clone
			create:Play()

			local heartbeatConnection = nil

			TimescaleUtilities.Delay(10, function()
				clone:Destroy()
				heartbeatConnection:Disconnect()
			end)

			local lastTime = tick()

			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if tick() - lastTime >= 0.2 / GameState.TimeScale then
					lastTime = tick()

					local targets = TeamOctrees.getTargets(Enum2.Team.Player, vector3, 3.25)

					for _, target in pairs(targets) do
						if target.Type ~= "Towers" then
							target:ApplyDebuff(Enum2.DebuffType.Burn, 6 / GameState.TimeScale, {
								DefenseMelt = 15,
								BurnDamage = 10,
								BurnTickRate = 0.5
							})
						end
					end
				end
			end)
		end)

		v:finally(function()
			v = nil
			handle:Destroy()

			callback()
		end)

		callback3(function()
			if v then
				v:cancel()
			end
		end)
	end)
end

return Controller