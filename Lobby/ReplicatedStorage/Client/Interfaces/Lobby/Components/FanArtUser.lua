local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useFontScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useFontScale)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement

local function FanArtUser(props)
	local v = useFontScale({ scale = 0.08 })

	local v2, v3 = ReactFlow.useTween({
		info = TweenInfo.new(0.85, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		start = 0,
		target = 0
	})

	local v4, v5 = ReactFlow.useTween({
		info = TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		start = 1,
		target = 1
	})

	local state, setState = React.useState("")

	React.useEffect(function()
		if props.userName ~= "" then
			setState(props.userName)
		end
	end, { props.userName })

	local v6 = useTransparencyModifier(v4)

	React.useEffect(function()
		if props.enabled then
			v3({
				target = 1,
				info = TweenInfo.new(0.45, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
			})

			v5({
				target = 0,
				info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			})
		else
			v3({
				target = 0.5,
				info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			})

			v5({
				target = 1,
				info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			})
		end
	end, { props.enabled })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = v6(0.5),
		Position = props.position
	}, {
		textLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0, 0.5),
			Text = `🎨 @{state}`,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 20,
			TextTransparency = v6(0)
		}),
		uIStroke = React.createElement("UIStroke", {
			BorderOffset = UDim.new(0.05, 0),
			Color = Color3.new(1, 1, 1),
			StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
			Thickness = 0.05,
			Transparency = v6(0)
		}),
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
		uIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 15),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 15)
		}),
		uIScale = React.createElement("UIScale", {
			Scale = v2:map(function(p)
				return v * p
			end)
		})
	})
end

return React.memo(FanArtUser)