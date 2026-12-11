local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnemyQueueEntry = require(script.Parent.EnemyQueueEntry)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
require(ReplicatedStorage.Shared.Modules.PromiseQueue)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local createElement = React.createElement

local useMemo = React.useMemo

local channel = NewNetwork.Channel("PVP")

return function()
	local v = useTagReplicatorInstance(Players.LocalPlayer, "Replicator", "EnemyQueue")
	local v2 = useGameStateValue("Difficulty", "PVP_lowRanks")

	local v3 = useMemo(function()
		return PVPConstants.getSpawnableEnemies(v2)
	end, { v2 })

	local v4 = useReplicatedState(v, "NextSpawnsAt", 0)

	local v5 = useReplicatedState(v, "Content", {})

	local v6 = useMemo(function()
		return tbl.reduce(v5, function(p, p2, idx)
			local id2 = string.split(p2.id, "__")[1]
			local v6 = v3[id2]
			local main = idx == 1
			local id = p2.id
			local timer

			if main then
				timer = v4
			end

			local maxTimer

			if v6 then
				maxTimer = v6.SpawnTimer
			end

			p[id] = createElement(EnemyQueueEntry, {
				id = id2,
				idx = idx,
				main = main,
				timer = timer,
				maxTimer = maxTimer,
				count = tonumber(p2.data) or 0,
				onCancel = function()
					channel:fireServer("Cancel", p2.id)
				end
			})

			return p
		end, {})
	end, { v5 })

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 72),
			Size = UDim2.fromOffset(320, 80),
			BackgroundTransparency = 1
		},
		{
			list = createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 0)
			}),
			content = React.createElement(React.Fragment, {}, v6)
		}
	)
end