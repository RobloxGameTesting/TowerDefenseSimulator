local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChallengesEntry = require(script.Parent.ChallengesEntry)
require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Paywall = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Paywall)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useChallenges = require(ReplicatedStorage.Client.Interfaces.Hooks.useChallenges)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)

local createElement = React.createElement

return function()
	local mapped = useCharmBinding(SandboxStore.getState):map(function(p): boolean
		return p.SelectedTab == "Challenges"
	end)

	local v = useHasSandboxGamepass()
	local v2 = useChallenges()

	local v3 = React.useMemo(function()
		local children = {}

		for k, v3 in v2 do
			children[k] = createElement(ChallengesEntry, {
				name = v3.title or v3.name,
				id = k,
				enabled = true,
				idx = 1
			})
		end

		return children
	end, { v2 })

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
			}),
			content = createElement(React.Fragment, {}, v3)
		})
	end

	return createElement(Paywall)
end