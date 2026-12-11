local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PVPConstants = require(ReplicatedStorage.Shared.Modules.PVPConstants)
local React = require(ReplicatedStorage.Shared.UI.React)
local ZombieSpawnEntry = require(script.Parent.ZombieSpawnEntry)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local usePlayerReplicator = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicator)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useMemo = React.useMemo

return function(p)
	local v, v2 = useSpring(p.enabled and 1 or 0, 1, 40, true)
	local mapped = v:map(function(p2)
		return 1 - p2
	end)

	React.useEffect(function()
		v2(p.enabled and 1 or 0)
	end, { p.enabled })

	local v3 = usePlayerReplicator()

	local wave = useGameStateValue("Wave")
	local difficulty = useGameStateValue("Difficulty")
	local totalWaves = useGameStateValue("TotalWaves")
	local zombieSpawnData = useReplicatedState(v3, "ZombieSpawnData")

	local v4 = useMemo(function()
		local v4 = {}
		local result = {}

		for k, v5 in PVPConstants.getSpawnableEnemies(difficulty) do
			tbl.insert(v4, { k, v5 })
		end

		tbl.sort(v4, function(list, list2): boolean
			return list[2].Cost < list2[2].Cost
		end)

		for k, v5 in v4 do
			result[v5[1]] = {
				name = v5[1],
				entry = v5[2],
				wave = wave,
				difficulty = difficulty,
				enabled = p.enabled,
				idx = k,
				zombieSpawnData = zombieSpawnData,
				totalWaves = totalWaves
			}
		end

		return result
	end, { wave, difficulty, p.enabled })

	local reduced = tbl.reduce(v4, function(p2, p3, p4)
		p2[p4] = createElement(ZombieSpawnEntry, p3)
		return p2
	end, {})

	return createElement("Frame", {
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(672, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(35, 32, 53),
		BackgroundTransparency = v:map(function(p2)
			return math.map(p2, 0, 1, 1, 0.25)
		end),
		AnchorPoint = Vector2.new(0.5, 1),
		Visible = v:map(function(p2): boolean
			return p2 > 0.01
		end)
	}, {
		scale = createElement("UIScale", {
			Scale = v:map(function(p2)
				return math.map(p2, 0, 1, 0.5, 1)
			end)
		}),
		corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		stroke = createElement(
			"UIStroke",
			{ Color = Color3.fromRGB(88, 217, 159), Transparency = mapped, Thickness = 2 },
			{
				gradient = createElement("UIGradient", {
					Rotation = 45,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.1, 0.75),
						NumberSequenceKeypoint.new(0.2, 1),
						NumberSequenceKeypoint.new(0.8, 1),
						NumberSequenceKeypoint.new(0.9, 0.75),
						NumberSequenceKeypoint.new(1, 0)
					})
				})
			}
		),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10)
		}),
		grid = createElement("UIGridLayout", {
			CellSize = UDim2.fromOffset(80, 80),
			CellPadding = UDim2.fromOffset(15, 15),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		enemies = React.createElement(React.Fragment, {}, reduced)
	})
end