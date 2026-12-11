local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local Searchbox = require(script.Parent.Parent.Searchbox)
local UnitsEntry = require(script.Parent.UnitsEntry)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)
local useUnitsList = require(ReplicatedStorage.Client.Interfaces.Hooks.useUnitsList)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

return function()
	local v = useCharmBinding(SandboxStore.getState)

	local state, setState = useState(Enum.SortOrder.Name)
	local state2, setState2 = useState(nil)

	local mapped = v:map(function(p): boolean
		return p.SelectedTab == "Units"
	end)

	local v2 = useSandboxWhitelist("Units")
	local v3 = useUnitsList()

	local v4 = useMemo(function()
		local v4 = state2 ~= nil
		local children = {}

		for _, name in v3 do
			if (not v4 or state2[name]) and v2[name] then
				children[name] = createElement(UnitsEntry, { name = name, enabled = true, idx = 1 })
			end
		end

		return children
	end, { v3, state2, v2 })

	local v5 = React.useCallback(function(callback)
		local set = {}

		for _, v5 in v3 do
			if callback(v5) then
				set[v5] = true
			end
		end

		setState2(set)
	end, { v3 })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true
	}, {
		searchbox = createElement(Searchbox, {
			Text = "Search for Units",
			OnSearch = function(p: string)
				if p == "" then
					setState2(nil)

					setState(Enum.SortOrder.Name)
				else
					local filtered = fzy.filter(p, v3, false, true)
					table.sort(filtered, function(a, b): boolean
						return a[3] > b[3]
					end)

					v5(function(p2): boolean
						for _, v6 in filtered do
							if v3[v6[1]] == p2 and v6[2] then
								return true
							end
						end

						return false
					end)

					setState(Enum.SortOrder.LayoutOrder)
				end
			end
		}),
		content = createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -45),
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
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
				PaddingTop = UDim.new(0, 15),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 0)
			}),
			grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(138, 138),
				CellPadding = UDim2.fromOffset(15, 15),
				SortOrder = state,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})
		})
	})
end