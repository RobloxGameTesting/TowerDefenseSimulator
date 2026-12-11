local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function ItemScrollingFrame(props)
	local v = useScale(1, nil, true)

	local ref = React.useRef(nil)

	React.useEffect(function()
		local current = ref.current

		if not current or (not props.selected or props.selected == "") then
			return
		end

		local v2 = true
		task.defer(function()
			if not v2 then
				return
			end

			local towerContainer = current:FindFirstChild("towerContainer")

			if not (towerContainer and towerContainer:IsA("GuiObject")) then
				return
			end

			local guiObject = towerContainer:FindFirstChild(props.selected, true)

			if guiObject and guiObject:IsA("GuiObject") then
				local v3 = guiObject.AbsolutePosition.Y - current.AbsolutePosition.Y - towerContainer.AbsolutePosition.Y

				TweenService:Create(
					current,
					TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{
						CanvasPosition = Vector2.new(0, (math.clamp(v3, 0, 1e999)))
					}
				):Play()
			end
		end)

		return function()
			v2 = false
		end
	end, { props.selected, ref })

	if props.Visible == false then
		return
	end

	return createElement("ScrollingFrame", {
		Visible = props.Visible,
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BottomImage = "",
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		MidImage = "rbxassetid://95591733073455",
		Position = UDim2.fromScale(0.500246, 0.54092),
		ScrollBarImageColor3 = Color3.fromRGB(172, 172, 172),
		ScrollBarThickness = 4,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.fromScale(0.985791, 0.918161),
		TopImage = "",
		ref = ref
	}, {
		towerContainer = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 0)
		}, {
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 16 * v),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Wraps = true
			}),
			items = createElement(React.Fragment, nil, props.children),
			uIPadding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 20 * v)
			})
		}),
		padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 12 * v),
			PaddingTop = UDim.new(0, 8 * v)
		})
	})
end

return React.memo(ItemScrollingFrame)