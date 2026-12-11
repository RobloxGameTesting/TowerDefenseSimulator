local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModifiersEntry = require(script.Parent.ModifiersEntry)
local Paywall = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Paywall)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useGlobalModifiers = require(ReplicatedStorage.Client.Interfaces.Hooks.useGlobalModifiers)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement

return function()
	local mapped = useCharmBinding(SandboxStore.getState):map(function(p): boolean
		return p.SelectedTab == "Modifiers"
	end)

	local v = useHasSandboxGamepass()
	local v2 = useSandboxWhitelist("Modifiers")
	local v3 = useGlobalModifiers()

	local v4 = React.useMemo(function()
		local children = {}

		for k, v4 in v3 do
			if v4.icon and v4.displayName and v2[k] then
				children[k] = createElement(ModifiersEntry, {
					name = v4.displayName,
					icon = v4.icon,
					description = v4.description,
					id = k,
					enabled = true,
					idx = 1
				})
			end
		end

		return children
	end, { v3, v2 })

	if v then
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
			content = React.createElement(React.Fragment, {}, v4),
			padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			}),
			grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(148, 148),
				CellPadding = UDim2.fromOffset(5, 5),
				SortOrder = Enum.SortOrder.Name,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})
		})
	end

	return createElement(Paywall)
end