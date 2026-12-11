local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local function Toast(props)
	local remove = props.remove
	local destroy = props.destroy

	local scale, v = useSpring({ speed = 20, damper = 1, start = 1, target = 1 })

	local textTransparency, v2 = useTween({
		info = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = 1,
		target = 0
	})

	local merged = Sift.Dictionary.merge({
		TextColor3 = props.color or Color3.new(1, 1, 1),
		TextTransparency = textTransparency,
		RichText = true,
		TextScaled = true,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = props.text,
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.25, 1)
	}, props.native or {})

	useEffect(function()
		if not remove then
			v2({ target = 0 })

			return
		end

		v({ target = 0 })
		v2({ target = 1 })

		if destroy then
			task.delay(0.5, destroy)
		end
	end, { remove })

	return createElement("TextLabel", merged, {
		UIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(125, 125, 125),
			Thickness = 3,
			Transparency = 0.5
		}),
		Scale = createElement("UIScale", { Scale = scale })
	})
end

return memo(Toast)