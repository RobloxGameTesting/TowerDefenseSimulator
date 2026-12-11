local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local Controller = {}

function Controller.CreateContext(p)
	p.dropInfo = {
		gravity = -1,
		velocity = 1,
		deltaMultiplier = 6,
		startPosition = p.position + Vector3.new(0, 20, 0) + Vector3.new(math.random(-10, 10), 0, math.random(-10, 10)),
		endPosition = p.position
	}

	p.lifeTime = 30
end

function Controller.OnUse(p)
	local v = Cooldown.new()

	return TypedPromise.new(function(callback, _, callback2)
		local dropInfo = p.Context.dropInfo
		local heartbeatConnection = nil

		local v2 = ItemDrop.GetTimeToDestinationWithGV(
			dropInfo.startPosition,
			dropInfo.endPosition,
			dropInfo.gravity,
			dropInfo.velocity
		) / dropInfo.deltaMultiplier

		TimescaleUtilities.Delay(v2, function()
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				if not v:isActive() then
					v:setTime(0.25)

					local targets = TeamOctrees.getTargets(Enum2.Team.Player, p.Context.position, 12)

					for _, target in targets do
						if target.Type ~= "Towers" then
							target:ApplyDebuff(Enum2.DebuffType.Freeze, 0.35 / GameState.TimeScale, {
								DefenseMelt = -0.5
							})
						end
					end
				end
			end)
		end)

		TimescaleUtilities.Delay(v2 + p.Context.lifeTime, function()
			heartbeatConnection:Disconnect()
			TimescaleUtilities.Wait(15)
			callback()
		end)

		callback2(function()
			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end)
	end)
end

return Controller