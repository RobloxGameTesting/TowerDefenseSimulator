local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConsumablesEntry = require(script.Parent.ConsumablesEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useConsumables = require(ReplicatedStorage.Client.Interfaces.Hooks.useConsumables)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement

return function()
	local mapped = useCharmBinding(SandboxStore.getState):map(function(p): boolean
		return p.SelectedTab == "Consumables"
	end)

	local v = useSandboxWhitelist("Consumables")
	local v2 = useConsumables()

	local v3 = React.useMemo(function()
		local children = {}

		for k, v3 in v2 do
			if v[k] then
				children[k] = createElement(ConsumablesEntry, {
					id = k,
					name = v3.Name,
					icon = v3.Icon,
					description = v3.Description,
					enabled = true,
					idx = 1
				})
			end
		end

		return children
	end, { v2, v })

	return createElement("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		TopImage = "",
		BottomImage = "",
		BorderSizePixel = 0
	}, {
		content = React.createElement(React.Fragment, {}, v3),
		padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 15),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 0)
		}),
		grid = createElement("UIGridLayout", {
			CellSize = UDim2.fromOffset(138, 138),
			CellPadding = UDim2.fromOffset(15, 15),
			SortOrder = Enum.SortOrder.Name,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}, {
			ratio = createElement("UIAspectRatioConstraint")
		})
	})
end