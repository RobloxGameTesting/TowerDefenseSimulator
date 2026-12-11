local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collapsible = require(ReplicatedStorage.Client.Interfaces.Game.Components.Sandbox.Collapsible)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local Searchbox = require(script.Parent.Parent.Searchbox)
local Troops = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local TowerAvailability = require(ReplicatedStorage.Shared.Modules.TowerAvailability)
local TowersEntry = require(script.Parent.TowersEntry)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)

local Troops2 = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Troops)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useCharmBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmBinding)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)

local useHasSandboxGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useHasSandboxGamepass)
local useTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useTowers)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

return function()
	local v = useFFlag(TowerAvailability.FLAG_KEY, {})
	local v2 = useFFlag("towers.hidden", {})
	local v3 = typeof(v2) ~= "table" and { v2 } or v2

	local v4 = useCharmBinding(SandboxStore.getState)

	local state, setState = useState(Enum.SortOrder.Name)
	local state2, setState2 = useState(nil)

	local mapped = v4:map(function(p): boolean
		return p.SelectedTab == "Towers"
	end)

	local v5 = useCache("Inventory.Troops", {})
	local v6 = useTowers()
	local v7 = useHasSandboxGamepass()

	local v8 = useMemo(function()
		local result = {}
		local set = {}

		for k, _ in v5 do
			if not TowerAvailability.isWhitelisted(k, v) then
				continue
			end

			table.insert(result, k)
			set[k] = true
		end

		if not v7 then
			return result
		end

		for k, _ in pairs(v6) do
			if not TowerAvailability.isWhitelisted(k, v) or (set[k] or table.find(v3, k)) then
				continue
			end

			local troops2 = Troops2(k)

			if troops2 and troops2.Properties.Category ~= Enum2.TowerCategory.Exclusive then
				table.insert(result, k)
			end
		end

		return result
	end, { v6, v7, v5, v3, v })

	local v9 = useMemo(function()
		local v9 = state2 ~= nil
		local result = {}

		for _, v10 in v8 do
			if not (not v9 or state2[v10]) then
				continue
			end

			local troops = Troops(v10)

			if not troops then
				continue
			end

			local v11 = Enum2.TowerCategory.ToString(troops.Properties.Category) or "Exclusive"

			if not result[v11] then
				result[v11] = {}
			end

			table.insert(result[v11], v10)
		end

		return result
	end, { v8, state2 })

	local v10 = useMemo(function()
		local children = {}

		for k, v10 in v9 do
			local children2 = {}
			local flag = false

			for _, name in v10 do
				children2[name] = createElement(TowersEntry, {
					name = name,
					skin = "Default",
					enabled = true,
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
				layoutOrder = tonumber(Enum2.TowerCategory[k]) or 0
			})
		end

		return children
	end, { v9 })

	local v11 = React.useCallback(function(callback)
		local set = {}

		for _, v11 in v8 do
			if callback(v11) then
				set[v11] = true
			end
		end

		setState2(set)
	end, { v8 })

	return createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Visible = mapped,
		ClipsDescendants = true
	}, {
		searchbox = createElement(Searchbox, {
			Text = "Search for Towers",
			OnSearch = function(p: string)
				if p == "" then
					setState2(nil)

					setState(Enum.SortOrder.Name)
				else
					local filtered = fzy.filter(p, v8, false, true)
					table.sort(filtered, function(a, b): boolean
						return a[3] > b[3]
					end)

					v11(function(p2): boolean
						for _, v12 in filtered do
							if v8[v12[1]] == p2 and v12[2] then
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
			content = React.createElement(React.Fragment, {}, v10),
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
	})
end