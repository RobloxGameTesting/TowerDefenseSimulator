local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement
local useBinding = React.useBinding
local Event = React.Event

return function(props)
	local v, v2 = useBinding(false)
	local position, v3 = useBinding(props.Position or UDim2.fromScale(0.5, 0.5))
	local v4 = useScale()

	local v5 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = position,
		Size = UDim2.fromOffset(props.Size or 100, props.Size or 100),
		ZIndex = props.FireStick and 90 or 1
	}
	local v6 = {
		uIScale = createElement("UIScale", {
			Scale = v:map(function(p)
				return (p and 1.3 or 1) * (v4 * 1.5)
			end)
		}),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 }),
		textLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 1, -props.Size / 1.3),
			Text = props.Text or "",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamMedium,
			TextScaled = true
		}),
		icon = createElement("ImageLabel", {
			Image = props.Icon or "rbxassetid://5138247197",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(props.Size or 100, props.Size or 100)
		}),
		button = 0,
		stickEnabled = 0
	}
	local button

	if props.FireStick then
		button = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 10, 1, 10),
			[Event.InputBegan] = function(_, p)
				if
					p.UserInputType == Enum.UserInputType.Touch
					or p.UserInputType == Enum.UserInputType.MouseButton1
				then
					v2(true)

					if props.CallBack then
						props.CallBack(true)
					end
				end
			end,
			[Event.InputChanged] = function(_, p)
				if not props.FireStick then
					return
				end

				if v:getValue() then
					v3(UDim2.fromOffset(p.Position.X, p.Position.Y))
				end
			end,
			[Event.InputEnded] = function(_, p)
				if
					p.UserInputType == Enum.UserInputType.Touch
					or p.UserInputType == Enum.UserInputType.MouseButton1
				then
					v2(false)
					v3(props.Position or UDim2.fromScale(0.5, 0.5))

					if props.CallBack then
						props.CallBack(false)
					end
				end
			end
		})
	else
		button = createElement("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 10, 1, 10),
			Active = true,
			ZIndex = 10,
			[Event.MouseButton1Down] = function()
				if props.CallBack then
					v2(true)
					props.CallBack(true)
				end
			end,
			[Event.MouseButton1Click] = function()
				if props.CallBack then
					v2(false)
					props.CallBack(false)
				end
			end
		})
	end

	v6.button = button

	v6.stickEnabled = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.6,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset((props.Size or 100) - 30, (props.Size or 100) - 30),
		ZIndex = -5,
		Visible = props.FireStick or false
	}, {
		uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
		uIStroke1 = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
	})
	return createElement("Frame", v5, v6)
end