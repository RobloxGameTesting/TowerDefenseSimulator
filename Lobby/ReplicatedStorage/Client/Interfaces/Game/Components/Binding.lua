local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local useIsTutorialMatch = require(ReplicatedStorage.Client.Interfaces.Hooks.useIsTutorialMatch)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local useKeyBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useKeyBinding)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function getTextAspectRatio(list: string) -- 1 equivalent call inferred from this helper
	local count = #list

	if count <= 1 then
		return 1
	end

	return (math.clamp((count - 1) * 0.25 + 1, 1, 2.25))
end

return function(props)
	if not (UserInputService.KeyboardEnabled or UserInputService.GamepadEnabled) then
		return
	end

	local state, setState = React.useState(false)
	local v = useIsTutorialMatch()

	local visible = props.Visible ~= false
	local disabled = props.Disabled == true
	local v2 = visible and not disabled
	local size = props.Size or UDim2.fromScale(0.3, 0.3)
	local binding = props.Binding
	local callback = props.Callback
	local dark = props.Dark == true
	local fitText = props.FitText == true
	local color

	if dark then
		color = Color3.fromRGB(0, 0, 0)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	local color2

	if dark then
		color2 = Color3.fromRGB(255, 255, 255)
	else
		color2 = Color3.fromRGB(156, 156, 156)
	end

	local backgroundTransparency = dark and 0.2 or props.Transparency
	local v3 = dark and 0 or props.Transparency

	local v4, v5 = useKeyBinding(binding, function()
		if not v2 then
			return
		end

		if callback then
			callback()
		end
	end, function(flag: boolean)
		if props.Pressed then
			props.Pressed(flag)
		end
	end, props.DisableOnGameState)

	local scale, v6 = useTween(v4:getValue() and 0.8 or 1, tweenInfo, nil, true)

	useReactBindings(function(p)
		setState(p)
	end, { props.Locked })

	useReactBindings(function(p)
		v6(p and 0.8 or 1)
	end, { v4 })

	local mapped = v5:map(function(p)
		return p or props.DefaultText or "?"
	end)
	local size2

	if fitText then
		size2 = mapped:map(function(list)
			local textAspectRatio = getTextAspectRatio(list) -- inferred equivalent call
			return UDim2.new(
				size.Y.Scale * textAspectRatio,
				size.Y.Offset * textAspectRatio,
				size.Y.Scale,
				size.Y.Offset
			)
		end)
	else
		size2 = size
	end

	local v7 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		Text = mapped,
		Visible = 0,
		TextColor3 = 0,
		TextScaled = true,
		TextSize = 20,
		TextTransparency = 0,
		TextWrapped = true,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0,
		BorderColor3 = 0,
		Position = 0,
		Size = 0,
		AnchorPoint = 0,
		AutomaticSize = 0,
		ZIndex = 0,
		LayoutOrder = 0
	}
	local visible2

	if state or v then
		visible2 = false
	else
		visible2 = v5:map(function(p)
			return visible and p ~= ""
		end)
	end

	v7.Visible = visible2

	v7.TextColor3 = color2

	v7.TextTransparency = v3

	v7.BackgroundColor3 = color
	v7.BackgroundTransparency = backgroundTransparency
	v7.BorderColor3 = Color3.fromRGB(27, 42, 53)
	v7.Position = props.Position or UDim2.new(1, -8, 1, -8)
	v7.Size = size2
	v7.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
	v7.AutomaticSize = Enum.AutomaticSize.None
	v7.ZIndex = props.ZIndex or 1
	v7.LayoutOrder = props.LayoutOrder or 1
	return createElement("TextLabel", v7, {
		uiAspectRatioConstraint = not fitText and createElement("UIAspectRatioConstraint", {
			AspectRatio = 1
		}),
		uiScale = createElement("UIScale", { Scale = scale }),
		uiPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.08, 0),
			PaddingLeft = UDim.new(0.08, 0),
			PaddingRight = UDim.new(0.08, 0),
			PaddingTop = UDim.new(0.08, 0)
		}),
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
		uiStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = color2,
			Transparency = v3
		})
	})
end