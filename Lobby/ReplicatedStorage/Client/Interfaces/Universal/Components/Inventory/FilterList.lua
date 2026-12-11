local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function divider()
	return createElement("Frame", {
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Size = UDim2.fromScale(1, 0.005),
		BackgroundTransparency = 0.5
	})
end

local function container(props)
	return createElement(
		"Frame",
		{
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 0)
		},
		{
			textLabel = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				AutomaticSize = Enum.AutomaticSize.XY,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.new(0, 40, 0.5, 0),
				Text = props.filterName,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 22,
				TextXAlignment = Enum.TextXAlignment.Left
			}),
			checkbox = createElement("Frame", {
				BackgroundColor3 = Color3.new(),
				Size = UDim2.fromOffset(30, 30)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.176253, 0) }),
				uIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(51, 51, 51),
					Thickness = 2
				}),
				Button = createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					[React.Event.Activated] = function()
						props.onClick(props.filterName, not props.active)
					end
				}),
				imageLabel = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = "rbxassetid://17275148743",
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Fit,
					Size = UDim2.fromScale(0.8, 0.8),
					Visible = props.active
				})
			}),
			uIPadding = createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) })
		}
	)
end

local function FilterList(props)
	local list = props.list
	local v = #list * 42 + 24
	local v2 = useScale(1.5, nil, true)
	local scale = props.scale or v2
	local v3, v4 = React.useBinding(v)
	local width = props.width or 200
	local maxHeight = props.maxHeight
	local children = {}

	for _, item in list do
		if item.divider then
			table.insert(children, createElement(divider, {}))
		elseif item.filterName then
			table.insert(children, createElement(container, {
				filterName = item.filterName,
				active = item.active == true,
				onClick = function(p, p2)
					props.filterItemChanged(p, p2)
				end
			}))
		end
	end

	local children2 = {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 12),
			SortOrder = Enum.SortOrder.LayoutOrder,
			[React.Change.AbsoluteContentSize] = function(p)
				v4(p.AbsoluteContentSize.Y + 24)
			end
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12)
		}),
		filterItems = createElement(React.Fragment, nil, children)
	}

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(Vector2.new())

	React.useEffect(function()
		if props.enabled then
			setState2(UserInputService:GetMouseLocation())
		end
	end, { props.enabled })

	React.useEffect(function()
		local v5 = Maid.new()

		v5:Mark(UserInputService.InputEnded:Connect(function(input)
			if not props.enabled then
				return
			end

			if
				(input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
				and not state
			then
				props.clickedOutside()
			end
		end))

		return function()
			v5:Sweep()
		end
	end, { state, props.enabled })
	local automaticSize

	if maxHeight then
		automaticSize = Enum.AutomaticSize.None
	else
		automaticSize = Enum.AutomaticSize.Y
	end

	local v5 = {}
	v5.AutomaticSize = automaticSize
	v5.BackgroundColor3 = Color3.new()
	v5.BackgroundTransparency = 0.3
	v5.Position = props.position or UDim2.fromOffset(state2.X, state2.Y)
	local size

	if maxHeight then
		size = v3:map(function(p)
			return UDim2.fromOffset(width, (math.min(p, maxHeight)))
		end)
	else
		size = UDim2.fromOffset(width, 0)
	end

	v5.Size = size

	v5.ZIndex = props.zIndex or 3
	v5.AutoButtonColor = false
	v5.AnchorPoint = props.anchorPoint or Vector2.new(0, 0)
	v5.Visible = props.enabled
	v5.Image = ""
	v5.Modal = true
	v5[React.Event.MouseEnter] = function()
		setState(true)
	end
	v5[React.Event.MouseLeave] = function()
		setState(false)
	end
	local v6 = {
		uIScale = createElement("UIScale", { Scale = scale }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 3,
			Transparency = 0.8
		}),
		scroll = 0,
		content = 0
	}
	local scroll

	if maxHeight then
		scroll = createElement("ScrollingFrame", {
			Active = true,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			BottomImage = "",
			CanvasSize = v3:map(function(p)
				return UDim2.fromOffset(0, p)
			end),
			ScrollBarThickness = props.scrollBarThickness or 8,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Size = UDim2.fromScale(1, 1),
			TopImage = "",
			ZIndex = props.zIndex or 3
		}, children2)
	end

	v6.scroll = scroll
	local content

	if not maxHeight then
		content = createElement(React.Fragment, nil, children2)
	end

	v6.content = content
	return createElement("ImageButton", v5, v6)
end

return React.memo(FilterList)