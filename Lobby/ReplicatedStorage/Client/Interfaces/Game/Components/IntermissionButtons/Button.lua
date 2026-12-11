local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

return function(props)
	local imageColor, v = useSpring(props.ButtonColor, 1, 40, true)
	local scale, v2 = useSpring(1, 0.6, 40, true)

	local lerped = props.ButtonColor:Lerp(Color3.new(0, 0, 0), 0.2)
	local lerped2 = props.ButtonColor:Lerp(Color3.new(1, 1, 1), 0.2)
	local v3

	if props.Disabled == nil then
		v3 = false
	else
		v3 = props.Disabled
	end

	local state, setState = useState(false)
	local state2, setState2 = useState(nil)

	useEffect(function()
		if v3 then
			v(Color3.new(0.5, 0.5, 0.5))
		else
			v(props.ButtonColor)
		end

		v2(1)
	end, { v3 })

	useEffect(function()
		if not state then
			return
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			if tick() - state2 >= 0.2 then
				setState(false)
			end
		end)

		return function()
			if heartbeatConnection.Connected then
				heartbeatConnection:Disconnect()
			end
		end
	end, { state, state2 })

	return createElement("ImageButton", {
		Image = "rbxassetid://8429088937",
		ImageColor3 = imageColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(8, 8, 152, 32),
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Size = props.Size,
		[React.Event.MouseEnter] = function()
			if v3 then
				return
			end

			v(lerped2)
			v2(1.1)
		end,
		[React.Event.MouseLeave] = function()
			if v3 then
				return
			end

			v(props.ButtonColor)
			v2(1)
		end,
		[React.Event.MouseButton1Down] = function()
			if v3 then
				return
			end

			v(lerped)
			v2(0.9)
		end,
		[React.Event.MouseButton1Up] = function()
			if v3 then
				return
			end

			v(props.ButtonColor)
			v2(1)
			Sound("Click"):Play()
		end,
		[React.Event.Activated] = function()
			if v3 or state then
				return
			end

			setState2(tick())
			setState(true)

			if props.OnClick then
				props.OnClick()
			end
		end
	}, {
		value = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = props.TextSize,
			AnchorPoint = Vector2.new(0.5, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Position = UDim2.fromScale(0.625, 0.5),
			Size = UDim2.fromScale(0, 0.5)
		}, {
			stroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Thickness = 2,
				Transparency = 0.5
			})
		}),
		icon = createElement("ImageLabel", {
			Image = props.Icon,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.075, 0.5),
			Size = UDim2.fromOffset(24, 24),
			SizeConstraint = Enum.SizeConstraint.RelativeYY
		}),
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 16),
			PaddingRight = UDim.new(0, 16)
		}),
		scale = createElement("UIScale", { Scale = scale })
	})
end