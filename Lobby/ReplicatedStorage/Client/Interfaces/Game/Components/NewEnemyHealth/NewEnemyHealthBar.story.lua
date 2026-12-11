local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local function render()
	local _, setState = useState(100)
	local _, _ = useState(100)
	local _, _ = useState(0)

	useEffect(function()
		local thread = task.spawn(function()
			task.wait(3)

			for i = 0, 100, 10 do
				setState(100 - i)
				task.wait(1)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local state, setState2 = React.useState({})
	local count = tbl.count(state)

	local v = React.useCallback(function(p)
		setState2(function(p2)
			local clone = tbl.clone(p2)
			clone[p] = nil
			return clone
		end)
	end, {})
	local v2 = React.useCallback(function(enemyName)
		setState2(function(p)
			local clone = tbl.clone(p)
			clone[enemyName] = createElement(parentModule, {
				health = 100,
				maxHealth = 100,
				shieldHealth = 0,
				enemyName = enemyName,
				revealAnchorPoint = 0,
				markers = { rage = 0.7 }
			})

			return clone
		end)
	end, {})

	useEffect(function()
		v2("Fallen King")

		task.delay(2, function()
			v2("Skeletal Sorcerer")
		end)

		task.delay(3, function()
			v2("Void Reaver")
		end)

		task.delay(3, function()
			v2("Void Reaver")
		end)

		task.delay(3, function()
			v2("ERGTBGREWAGREWGREWGREW")
		end)

		task.delay(8, function()
			v("Fallen King")
		end)
	end, {})

	return React.createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.2),
			Size = UDim2.fromScale(2, 1.2)
		},
		{
			uIScale = createElement("UIScale", {
				Scale = math.clamp(math.map(count, 2, 3, 1, 0.8), 0.5, 1) * 1.07
			}),
			iListLayout = React.createElement("UIListLayout", {
				FillDirection = count > 3 and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.03, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Wraps = true
			}),
			uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 2.26823
			}),
			fullBars = createElement(ReactFlow.DynamicList, nil, state)
		}
	)
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render, {}))

	return function()
		root:unmount()
	end
end