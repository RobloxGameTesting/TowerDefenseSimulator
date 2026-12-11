local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local MapSidebarModes = require(script.MapSidebarModes)
local MapSidebarScores = require(script.MapSidebarScores)

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween
local memo = React.memo
local useMemo = React.useMemo
local useEffect = React.useEffect
local createElement = React.createElement
Content("Maps")

local colors = {
	[Enum2.Difficulty.VeryEasy] = Color3.fromRGB(0, 255, 127),
	[Enum2.Difficulty.Easy] = Color3.fromRGB(0, 255, 127),
	[Enum2.Difficulty.Medium] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Normal] = Color3.fromRGB(0, 170, 255),
	[Enum2.Difficulty.Hard] = Color3.fromRGB(255, 56, 56),
	[Enum2.Difficulty.Insane] = Color3.fromRGB(170, 0, 255),
	[Enum2.Difficulty.Event] = Color3.fromRGB(255, 242, 90),
	[Enum2.Difficulty.Special] = Color3.fromRGB(255, 242, 90)
}

local v = memo(function(props)
	local v = colors[props.difficulty] or colors[Enum2.Difficulty.Special]

	local v2, v3 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 15 })

	local v4, v5 = useSpring({ start = 0, target = 0, damper = 0.6, speed = 15 })

	local imageColor, v6 = useTween({
		start = v,
		target = v,
		info = TweenInfo.new(0.5, Enum.EasingStyle.Exponential)
	})

	useEffect(function()
		v3({ force = 2 })

		v5({ force = 2 })
	end, { props.name })
	useEffect(function()
		v6({ target = v })
	end, { v })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromScale(1, 0.457),
		BackgroundTransparency = 1
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 1.25,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		stroke = createElement("UIStroke", {
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 2,
			Transparency = 0.8
		}),
		icon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Image = `rbxassetid://{props.icon or 5080134628}`,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Crop,
			Size = v2:map(function(p)
				return UDim2.fromScale(1 + p, 1 + p)
			end),
			ZIndex = 0
		}, {
			innerGlow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Image = "rbxassetid://85104292402513",
				ImageColor3 = imageColor,
				ImageTransparency = 0.2,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			})
		}),
		title = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(139, 139, 139),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = v4:map(function(p)
				return UDim2.fromScale(0.5, 0.0139 - p)
			end),
			Size = UDim2.fromScale(1, 0.139),
			Text = props.name,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 16,
			TextStrokeTransparency = 0.7,
			TextWrapped = true,
			ZIndex = 4
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 3, Transparency = 0.25 })
		})
	})
end)

return (memo(function(props)
	local _transparency = props.transparency
	local _setIsLoading = props.setIsLoading

	local selectedMap = props.selectedMap

	if selectedMap then
		return createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(5, 9, 12),
			BackgroundTransparency = 0.1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0
		}, {
			uICorner = createElement("UICorner"),
			scrollingFrame = createElement("ScrollingFrame", {
				Active = true,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(12, 12, 12),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				BottomImage = "",
				Position = UDim2.fromScale(0, 0.5),
				ScrollBarThickness = 8,
				Size = UDim2.new(1, -8, 1, 0),
				CanvasSize = UDim2.fromScale(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				TopImage = ""
			}, {
				uIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 16),
					PaddingLeft = UDim.new(0, 16),
					PaddingRight = UDim.new(0, 24),
					PaddingTop = UDim.new(0, 16)
				}),
				uIListLayout = createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 16),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				map = createElement(v, {
					name = selectedMap.name,
					icon = selectedMap.icon,
					difficulty = selectedMap.difficulty
				}),
				scores = createElement(MapSidebarScores, {
					map = selectedMap.name,
					scores = selectedMap.scores
				}),
				modes = createElement(MapSidebarModes, {
					map = selectedMap.name,
					modes = selectedMap.modes
				})
			})
		})
	end

	return nil
end))