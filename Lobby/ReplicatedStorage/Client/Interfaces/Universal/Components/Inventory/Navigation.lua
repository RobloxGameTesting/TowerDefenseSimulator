local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local useEffect = React.useEffect
local createElement = React.createElement

local function Navigation(props)
	local ref = React.useRef(nil)
	local state, setState = React.useState(Vector2.new(0, 0))

	local v = useScale(1, nil, true)

	useEffect(function()
		local function updateSize() -- 1 equivalent call inferred from this helper
			local absoluteSize = ref.current.AbsoluteSize

			if absoluteSize then
				setState(absoluteSize)
			end
		end

		if ref.current then
			updateSize() -- inferred equivalent call
			ref.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSize)
		end
	end, { ref })

	local children = {}

	if props.children ~= nil then
		for k, child in props.children do
			if not (k ~= "otherChildren" and typeof(child) == "table" and child.props) then
				continue
			end

			child.props.flipped = props.flipped
			children[k] = child
		end
	end

	return createElement("Frame", {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Position = props.position or UDim2.fromScale(0.5, 0.04 * v),
		Size = props.size or UDim2.fromScale(1, 0) + UDim2.fromOffset(0, 80),
		ZIndex = 2,
		Rotation = props.flipped and 90 or 0,
		Visible = props.Visible
	}, {
		background = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(state.X + (props.paddingX or 50), state.Y + (props.paddingY or 15)),
			ZIndex = -1
		}, {
			uICorner = createElement("UICorner", {
				CornerRadius = props.cornerRadius or UDim.new(0.12, 0)
			}),
			uIStroke = createElement("UIStroke", {
				Color = Color3.new(1, 1, 1),
				Thickness = 3,
				Transparency = 0.8
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(63, 63, 63)),
					ColorSequenceKeypoint.new(0.379965, Color3.fromRGB(15, 15, 15)),
					ColorSequenceKeypoint.new(1, Color3.new())
				}),
				Rotation = props.flipped and 0 or 90
			})
		}),
		buttons = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0, 1),
			ref = ref,
			AutomaticSize = Enum.AutomaticSize.X
		}, {
			uiScale = createElement("UIScale", {
				Scale = props.unscaled and 1 or v * (props.scaleMult or 1)
			}),
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = props.childPadding or UDim.new(0, 30),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			padding = props.padding and createElement("UIPadding", {
				PaddingLeft = props.padding.left,
				PaddingRight = props.padding.right,
				PaddingTop = props.padding.top,
				PaddingBottom = props.padding.bottom
			}),
			children = createElement(React.Fragment, nil, children)
		})
	}, props.children and props.children.otherChildren or {})
end

return React.memo(Navigation)