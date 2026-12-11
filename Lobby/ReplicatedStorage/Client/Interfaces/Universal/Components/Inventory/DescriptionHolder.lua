local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local useAspectRatio = require(ReplicatedStorage.Client.Interfaces.Hooks.useAspectRatio)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function DescriptionHolder(props)
	local v = not useMediaQuery("large")

	local v2 = useAspectRatio()

	local scale = useScale(v and 2.2 or 1.4, nil, true)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local v3 = Maid.new()

		if ref.current then
			v3:Mark(ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				props.setDescriptionSize(ref.current.AbsoluteSize)
			end))
			props.setDescriptionSize(ref.current.AbsoluteSize)
		end

		return function()
			v3:Sweep()
		end
	end, { ref })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.597501),
		Size = UDim2.fromScale(0.9, 0.243),
		ZIndex = 99999
	}, {
		uIScale = createElement("UIScale", { Scale = scale }),
		holder = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.4,
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, 1.04106e-6),
			Size = UDim2.fromScale(1, 0),
			ref = ref
		}, {
			uIGradient = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.0992098, 0),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.899034, 0),
					NumberSequenceKeypoint.new(1, 1)
				})
			}),
			Padding = createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10 * scale / v2),
				PaddingBottom = UDim.new(0, 10 * scale / v2)
			}),
			uIListLayout = createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 15 * scale / v2),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top
			}),
			description = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.0727308),
				Size = UDim2.fromScale(0.81009, 0),
				Text = props.description or "N/A",
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = v and 12 or 21 * scale / v2,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				Visible = props.description ~= ""
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.57 })
			}),
			buttons = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.95),
				Size = UDim2.new(1, 0, 0, (v and 60 or 50) * scale),
				LayoutOrder = 2
			}, {
				buttons = createElement(React.Fragment, nil, props.buttons),
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 10 * scale / v2),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				})
			})
		}),
		children = React.createElement(React.Fragment, nil, props.children)
	})
end

return React.memo(DescriptionHolder)