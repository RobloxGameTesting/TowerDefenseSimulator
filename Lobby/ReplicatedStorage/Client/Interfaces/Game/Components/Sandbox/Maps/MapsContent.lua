local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local NewMaps = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewMaps)
local MapsEntry = require(script.Parent.MapsEntry)
local React = require(ReplicatedStorage.Shared.UI.React)
local Searchbox = require(script.Parent.Parent.Searchbox)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useSandboxUnlock = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxUnlock)

local useMaps = require(ReplicatedStorage.Client.Interfaces.Hooks.useMaps)
local useSandboxWhitelist = require(ReplicatedStorage.Client.Interfaces.Hooks.useSandboxWhitelist)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

return function()
	local v = useSandboxWhitelist("Maps")
	local v2, visible = useMaps()

	local state, setState = useState(Enum.SortOrder.Name)
	local state2, setState2 = useState(nil)

	local v3 = useSandboxUnlock("Maps")
	local v4 = useHasSandboxGamepass()

	local v5 = useMemo(function()
		local v5 = state2 ~= nil
		local result = {}

		for _, v6 in v2 do
			if not ((not v5 or state2[v6]) and v[v6]) then
				continue
			end

			local newMaps = NewMaps(v6)

			if not newMaps then
				return
			end

			local v7 = Enum2.Difficulty.ToString(newMaps.Difficulty) or "Normal"
			local v8 = v7 == "VeryEasy" and "Easy" or v7

			if not result[v8] then
				result[v8] = {}
			end

			table.insert(result[v8], v6)
		end

		return result
	end, { v2, state2, v })

	local v6 = useMemo(function()
		local children = {}

		for k, v6 in v5 do
			local children2 = {}
			local flag = false

			for _, v7 in v6 do
				local newMaps = NewMaps(v7)

				if not newMaps then
					return
				end

				local locked

				if v4 then
					locked = false
				else
					locked = not v3[v7]
				end

				local communityMap = newMaps.MapType == Enum2.MapType.Community

				if communityMap then
					locked = not v4
				end

				children2[v7] = createElement(MapsEntry, {
					name = newMaps.DisplayName or v7,
					enabled = true,
					locked = locked,
					communityMap = communityMap,
					idx = 1
				})
				flag = true
			end

			if not flag then
				continue
			end

			children2.grid = createElement("UIGridLayout", {
				CellSize = UDim2.fromOffset(138, 138),
				CellPadding = UDim2.fromOffset(15, 15),
				SortOrder = state,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}, {
				ratio = createElement("UIAspectRatioConstraint")
			})

			children[k] = createElement(Collapsible, {
				name = k,
				content = children2,
				layoutOrder = tonumber(Enum2.Difficulty[k]) or 0
			})
		end

		return children
	end, { v5, v3, v4 })

	local v7 = React.useCallback(function(callback)
		local set = {}

		for _, v7 in v2 do
			if callback(v7) then
				set[v7] = true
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
			loader = createElement(Loader, {
				Visible = visible,
				BackgroundTransparency = 1,
				ZIndex = 20,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5)
			}),
			searchbox = createElement(Searchbox, {
				Text = "Search for Maps",
				OnSearch = function(p: string)
					if p == "" then
						setState2(nil)

						setState(Enum.SortOrder.Name)
					else
						local filtered = fzy.filter(p, v2, false, true)
						table.sort(filtered, function(a, b): boolean
							return a[3] > b[3]
						end)

						v7(function(p2): boolean
							for _, v8 in filtered do
								if v2[v8[1]] == p2 and v8[2] then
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
				content = React.createElement(React.Fragment, {}, v6),
				padding = createElement("UIPadding", {
					PaddingTop = UDim.new(0, 15),
					PaddingBottom = UDim.new(0, 10),
					PaddingLeft = UDim.new(0, 12),
					PaddingRight = UDim.new(0, 0)
				}),
				list = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Vertical,
					Padding = UDim.new(0, 10)
				})
			})
		}
	)
end