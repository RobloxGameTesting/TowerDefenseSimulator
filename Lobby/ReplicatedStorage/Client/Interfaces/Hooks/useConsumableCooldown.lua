local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Consumables = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Consumables)
require(ReplicatedStorage.Shared.Modules.GameState)
local React = require(ReplicatedStorage.Shared.UI.React)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local useReactBinding = require(script.Parent.useReactBinding)

local useEffect = React.useEffect
local LocalPlayer = Players.LocalPlayer
local v

if workspace.Type.Value == "Game" then
	local consumableCooldownReplicator = ReplicatedStorage:WaitForChild("StateReplicators"):WaitForChild("ConsumableCooldownReplicator")

	v = TagReplicator.getReplicatorEntityFromFolder(consumableCooldownReplicator)
else
	v = nil
end

local function stepEvent(p: number, callback) -- 2 equivalent calls inferred from this helper
	local heartbeatConnection = nil
	heartbeatConnection = RunService.Heartbeat:Connect(function(_)
		local v2 = p - ServerTicks.getTime()

		if v2 <= 0 then
			heartbeatConnection:Disconnect()
		else
			callback(v2)
		end
	end)

	return heartbeatConnection
end

local function useConsumableCooldown(value: string)
	local queued, v2 = useReactBinding(false)
	local cooldown, v3 = useReactBinding(0)
	local v4, maxCooldown

	if value and value ~= "" then
		v4 = Consumables(value)
		maxCooldown = v4.Cooldown or 1
	else
		v4 = nil
		maxCooldown = 1
	end

	useEffect(function()
		if v4 and v then
			local v5 = value:gsub(" ", "")
			local state = v.State

			local connection = nil

			local changedConnection = v.Changed:Connect(function(p, value2)
				if p ~= v5 and p ~= `{LocalPlayer.UserId}_{v5}` then
					return
				end

				if value2 == nil then
					if connection and connection.Connected then
						connection:Disconnect()
					end

					v2(false)
					v3(0)
				else
					if queued:getValue() ~= true then
						v2(true)
					end

					if typeof(value2) ~= "number" then
						v3(0)

						return
					end

					v3((math.max(value2 - ServerTicks.getTime(), 0)))

					if connection and connection.Connected then
						connection:Disconnect()
					end

					connection = stepEvent(value2, v3) -- inferred equivalent call
				end
			end)

			local v6 = state[v5] or state[`{LocalPlayer.UserId}_{v5}`]
			v2(v6 ~= nil)

			if typeof(v6) == "number" then
				v3((math.max(v6 - ServerTicks.getTime(), 0)))
				connection = stepEvent(v6, v3) -- inferred equivalent call
			else
				v3(0)
			end

			return function()
				if connection and connection.Connected then
					connection:Disconnect()
				end

				changedConnection:Disconnect()
			end
		end

		v2(false)
		v3(0)
	end, { value })

	return { queued = queued, cooldown = cooldown, maxCooldown = maxCooldown }
end

return useConsumableCooldown