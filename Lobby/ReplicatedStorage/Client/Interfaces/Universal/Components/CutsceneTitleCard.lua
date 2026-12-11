local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef

local Tween = ReactFlow.Tween
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation

local rbxassetfontsfamiliesGothamSSmjson = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

local rbxassetfontsfamiliesGothamSSmjson2 = Font.new(
	"rbxasset://fonts/families/GothamSSm.json",
	Enum.FontWeight.Medium,
	Enum.FontStyle.Normal
)

local tweenInfo = TweenInfo.new(2.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local tweenInfo2 = TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local tweenInfo4 = TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local color = Color3.fromRGB(190, 190, 190)

local function TrackedText(props)
	local count = 0
	local children = {}

	for _, v in utf8.codes(props.text) do
		count += 1
		children[`letter{count}`] = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			FontFace = props.font,
			LayoutOrder = count,
			Size = UDim2.fromOffset(0, 0),
			Text = utf8.char(v),
			TextColor3 = props.color,
			TextSize = props.textSize,
			TextTransparency = props.transparency,
			ZIndex = 11
		})
	end

	children.layout = createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, (math.floor(props.textSize * props.tracking))),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center
	})

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromOffset(0, 0),
		ZIndex = 11
	}, children)
end

local function CutsceneTitleCard(props)
	local ref = useRef(nil)
	local textSize = useFontScale({ scale = 0.85, ref = ref })
	local textSize2 = useFontScale({ scale = 0.44, ref = ref })
	local v = useFontScale({ scale = 0.5, ref = ref })
	local v2, v3 = useGroupAnimation({
		shown = useAnimation({
			blackout = Tween({ target = 0, info = tweenInfo }),
			title = Tween({ target = 0, info = tweenInfo2, delay = 2.5 }),
			caption = Tween({ target = 0, info = tweenInfo3, delay = 5 })
		}),
		hidden = useAnimation({
			blackout = Tween({ target = 1, info = tweenInfo4 }),
			title = Tween({ target = 1, info = tweenInfo4 }),
			caption = Tween({ target = 1, info = tweenInfo4 })
		})
	}, { blackout = 1, title = 1, caption = 1 })

	useEffect(function()
		v3(props.visible and "shown" or "hidden")
	end, { v3, props.visible })
	local v4

	if props.caption == nil then
		v4 = false
	else
		v4 = props.caption ~= ""
	end

	local v5 = {
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = v2.blackout,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		Visible = v2.blackout:map(function(p): boolean
			return p < 1
		end),
		ZIndex = 10,
		ref = ref
	}

	local v6 = {
		layout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, v),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		title = createElement(TrackedText, {
			text = props.title,
			font = rbxassetfontsfamiliesGothamSSmjson,
			textSize = textSize,
			tracking = 0.22,
			color = Color3.new(1, 1, 1),
			transparency = v2.title,
			layoutOrder = 1
		}),
		caption = 0
	}
	local caption

	if v4 then
		caption = createElement(TrackedText, {
			text = props.caption,
			font = rbxassetfontsfamiliesGothamSSmjson2,
			textSize = textSize2,
			tracking = 0.32,
			color = color,
			transparency = v2.caption,
			layoutOrder = 2
		})
	end

	v6.caption = caption
	return createElement("Frame", v5, v6)
end

return CutsceneTitleCard