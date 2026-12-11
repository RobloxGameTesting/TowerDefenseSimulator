local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MusicController = require(ReplicatedStorage.Client.Controllers.Shared.MusicController)
local MusicEntry = require(script.Parent.MusicEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
local Searchbox = require(script.Parent.Parent.Searchbox)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement
local useState = React.useState

return function()
	local state, setState = useState(Enum.SortOrder.Name)
	local state2, setState2 = useState(nil)

	local v = useSandboxWhitelist("Music")
	local tracks = MusicController.Tracks

	local v2 = React.useMemo(function()
		local result = {}

		for k in tracks do
			table.insert(result, k)
		end

		return result
	end, { tracks })

	local v3 = React.useMemo(function()
		local children = {}

		for k in state2 or tracks do
			if v[k] then
				children[k] = createElement(MusicEntry, { id = k, enabled = true, idx = 1 })
			end
		end

		return children
	end, { state2, tracks, v })

	local v4 = React.useCallback(function(callback)
		local set = {}

		for _, v4 in v2 do
			if callback(v4) then
				set[v4] = true
			end
		end

		setState2(set)
	end, { v2 })

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5)
		},
		{
			searchbox = createElement(Searchbox, {
				Text = "Search for Music",
				OnSearch = function(p: string)
					if p == "" then
						setState2(nil)

						setState(Enum.SortOrder.Name)
					else
						local filtered = fzy.filter(p, v2, false, true)
						table.sort(filtered, function(a, b): boolean
							return a[3] > b[3]
						end)

						v4(function(p2): boolean
							for _, v5 in filtered do
								if v2[v5[1]] == p2 and v5[2] then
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
				ClipsDescendants = true,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				TopImage = "",
				BottomImage = "",
				BorderSizePixel = 0
			}, {
				padding = createElement("UIPadding", {
					PaddingTop = UDim.new(0, 5),
					PaddingBottom = UDim.new(0, 5),
					PaddingLeft = UDim.new(0, 5),
					PaddingRight = UDim.new(0, 5)
				}),
				gridLayout = createElement("UIGridLayout", {
					CellSize = UDim2.fromOffset(148, 148),
					CellPadding = UDim2.fromOffset(5, 5),
					SortOrder = state,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Horizontal
				}),
				content = createElement(React.Fragment, {}, v3)
			})
		}
	)
end