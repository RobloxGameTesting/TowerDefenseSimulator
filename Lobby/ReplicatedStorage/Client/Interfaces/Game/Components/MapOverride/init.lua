local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local fzy = require(ReplicatedStorage.Shared.Modules.fzy)

local CategoryButton = require(script.CategoryButton)
local List = require(script.List)
local Scale = require(script.Parent.Scale)
local Searchbox = require(script.Searchbox)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
return React.memo(function(props)
	local categories = props.Categories

	local state, setState = useState("All")
	local state2, setState2 = useState(props.Maps)
	local state3, setState3 = useState(Enum.SortOrder.Name)

	local state4, setState4 = useState(workspace.CurrentCamera.ViewportSize.Y * 0.5)

	useEffect(function()
		local function onResize() -- 1 equivalent call inferred from this helper
			local v = workspace.CurrentCamera.ViewportSize.Y * 0.5

			if v ~= state4 then
				setState4(v)
			end
		end

		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(onResize)
		onResize() -- inferred equivalent call
		return function()
			if viewportSizeChangedConnection.Connected then
				viewportSizeChangedConnection:Disconnect()
			end
		end
	end, { state4 })

	useEffect(function()
		local maps = {}

		for k, map in props.Maps do
			if not (map.MapType ~= Enum2.MapType.Community or props.IsPrivateServer) or map.Skip then
				continue
			end

			maps[k] = map
		end

		setState2(maps)
	end, { props.IsPrivateServer })

	local function filterSelectedMaps(fn)
		local maps = {}

		for k, map in props.Maps do
			if fn(map, k) then
				maps[k] = map
			end
		end

		setState2(maps)
	end

	local children = {}

	for k, category in categories do
		children[category] = createElement(CategoryButton, {
			CatagoryName = category,
			LayoutOrder = k,
			Selected = state == k,
			OnClick = function()
				setState(k)
				filterSelectedMaps(function(data): boolean
					if data.MapType == Enum2.MapType.Community and not props.IsPrivateServer then
						return false
					end

					return not data.Skip and data.Difficulty == k
				end)
			end
		})
	end

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 540, 0.7, 0),
		Position = UDim2.fromScale(0.5, 0.5),
		ZIndex = 2,
		Visible = props.Visible
	}
	local children2 = {
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		uiScale = createElement(Scale, { Max = 1 }),
		searchbox = createElement(Searchbox, {
			OnSearch = function(p: string)
				if p == "" then
					filterSelectedMaps(function(p2): boolean
						if p2.MapType == Enum2.MapType.Community and not props.IsPrivateServer then
							return false
						end

						if state == "All" then
							return true
						elseif state == "Community" then
							return p2.MapType == Enum2.MapType.Community
						end

						return p2.Difficulty == state
					end)

					setState3(Enum.SortOrder.Name)
				else
					local v2 = {}

					for k in state2 do
						table.insert(v2, k)
					end

					local filtered = fzy.filter(p, v2, false)
					table.sort(filtered, function(a, b): boolean
						return a[3] > b[3]
					end)

					filterSelectedMaps(function(p2, p3): boolean
						if p2.MapType == Enum2.MapType.Community and not props.IsPrivateServer then
							return false
						end

						for _, v3 in filtered do
							if v2[v3[1]] == p3 and v3[2] then
								return true
							end
						end

						return false
					end)

					setState3(Enum.SortOrder.LayoutOrder)
				end
			end
		}),
		list = createElement(List, {
			Position = UDim2.fromOffset(0, 72),
			Size = UDim2.fromScale(1, 0.8),
			Items = state2,
			SortOrder = state3,
			OnClick = props.OnClick,
			MaxSize = state4
		}),
		categories = 0,
		exitLabel = 0
	}

	local v2 = {
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, 0, 0, 24)
	}
	local v3 = {
		[1] = nil,
		createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		all = createElement(CategoryButton, {
			CatagoryName = "All Maps",
			LayoutOrder = -1,
			Selected = state == "All",
			OnClick = function()
				setState("All")
				filterSelectedMaps(function(p)
					return (p.MapType ~= Enum2.MapType.Community or props.IsPrivateServer) and true or false
				end)
			end
		}),
		(React.createElement(React.Fragment, {}, children))
	}
	local community

	if props.IsPrivateServer then
		community = createElement(CategoryButton, {
			CatagoryName = "Community",
			Selected = state == "Community",
			LayoutOrder = 0,
			OnClick = function()
				setState("Community")
				filterSelectedMaps(function(p): boolean
					return p.MapType == Enum2.MapType.Community
				end)
			end
		})
	end

	v3.community = community
	children2.categories = createElement("Frame", v2, v3)

	children2.exitLabel = createElement("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = "Press 'ESC' or click anywhere off the menu to exit.",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 14,
		TextStrokeTransparency = 0.6,
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(0, 16)
	})
	return createElement("Frame", v, children2)
end)