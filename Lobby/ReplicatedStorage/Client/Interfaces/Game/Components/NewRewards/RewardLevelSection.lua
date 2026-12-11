local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local Experience = require(ReplicatedStorage.Shared.Modules.Experience)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local useConfetti = require(ReplicatedStorage.Client.Interfaces.Hooks.useConfetti)

local createElement = React.createElement
local memo = React.memo

local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring
local useTween = ReactFlow.useTween

local v = {
	{
		Amount = 30,
		Direction = Vector2.new(-1, 0),
		Lifetime = 0.23,
		Force = 10,
		Radius = 30,
		AlwaysOnTop = false
	}
}

local function RwardLevelSection(props)
	local v2, v3 = useTween({
		start = 0,
		target = 0,
		info = TweenInfo.new(0.35, Enum.EasingStyle.Linear)
	})

	local v4, v5 = useSpring({ target = 0, start = 0, damper = 0.5, speed = 12 })

	local scale, v6 = useSpring({ start = 0, target = 0, damper = 0.5, speed = 13 })

	useEffect(function()
		v6({
			target = props.visible and 1 or 0
		})
	end, { props.visible })

	local ref = React.useRef(nil)

	local v7, v8 = useConfetti(v)

	local state, setState = React.useState(props.previousLevel)
	local state2, setState2 = React.useState(props.newLevel)

	local mapped = v2:map(function(p)
		return Vector2.new(-0.5 + p)
	end)

	useEffect(function()
		if v7.current and ref.current then
			v7.current.Parent = ref.current
		end
	end, { v7, ref })

	useEffect(function()
		local thread = task.spawn(function()
			if not props.visible then
				return
			end

			task.wait()

			for i = 1, math.max(0, props.newLevel - props.previousLevel) do
				setState(props.previousLevel + i - 1)
				setState2(props.previousLevel + i)

				v3({
					start = 0,
					target = 1,
					info = TweenInfo.new(0.5, Enum.EasingStyle.Linear)
				})

				v5({ force = 10 })

				v8()

				task.wait(0.55)
			end

			local experience = Experience(props.newLevel)
			local target = math.clamp(props.currentXP / experience, 0, 1)

			setState(props.newLevel)
			setState2(props.newLevel + 1)

			v3({
				start = 0,
				target = target,
				info = TweenInfo.new(0.35, Enum.EasingStyle.Linear)
			})
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.newLevel, props.previousLevel, props.currentXP, props.visible })

	local createElement2 = React.createElement
	local fragment = React.Fragment
	local v9 = {
		confetti = createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(2, 2),
			ZIndex = 99999,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.15, 0.3),
			ref = ref,
			Visible = props.visible
		}),
		other = 0
	}

	local v10 = {
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.0197133, 0.112281),
		Size = UDim2.fromScale(0.549283, 0.205263)
	}

	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = v4:map(function(p)
			return UDim2.fromScale(0.5, 0.5 + p * 0.2)
		end),
		Size = UDim2.fromScale(0.968089, 0.931624)
	}
	local v12 = {
		UIScale = createElement("UIScale", { Scale = scale }),
		currentLevel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			LineHeight = 1.1,
			Position = UDim2.fromScale(-0.00168506, 0.895587),
			Size = UDim2.fromScale(0.1, 1.06824),
			Text = state,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 60, 255)),
					ColorSequenceKeypoint.new(0.248705, Color3.fromRGB(35, 152, 255)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(207, 251, 255))
				}),
				Rotation = -90
			}),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(21, 56, 94),
				Thickness = 2
			}),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 50 })
		}),
		title = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(-0.0016851, -0.547656),
			Size = UDim2.fromScale(0.1, 0.375),
			Text = "Lv.",
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(33, 33, 33),
				Thickness = 2
			}),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 30 })
		}),
		frame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.3,
			Position = UDim2.fromScale(0.500473, 1.6219),
			Size = UDim2.fromScale(1.02285, 0.56872)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 20) }),
			currentExp = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.978814, 0.9),
				Text = Comma(props.currentXP),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextStrokeTransparency = 0,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 3
			}, {
				uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
			}),
			requiredExp = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.978814, 0.9),
				Text = Comma(Experience(props.newLevel)),
				TextColor3 = Color3.new(1, 1, 1),
				TextScaled = true,
				TextStrokeTransparency = 0,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 3
			}, {
				uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 14 })
			}),
			markers = createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			}, {
				frame = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				frame2 = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				frame3 = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				frame4 = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				frame5 = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				frame6 = createElement("Frame", {
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.6,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.00847458, 1)
				}),
				uIListLayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				})
			}),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(22, 22, 22),
				Thickness = 2
			}),
			bar = createElement(
				"ImageLabel",
				{
					BackgroundColor3 = Color3.new(1, 1, 1),
					Image = "rbxassetid://76876230251877",
					Size = UDim2.fromScale(1, 1)
				},
				{
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(87, 210, 255)),
							ColorSequenceKeypoint.new(0.231434, Color3.fromRGB(42, 117, 255)),
							ColorSequenceKeypoint.new(0.523316, Color3.fromRGB(0, 170, 255)),
							ColorSequenceKeypoint.new(0.765112, Color3.fromRGB(245, 252, 255)),
							ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1))
						}),
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.499414, 0),
							NumberSequenceKeypoint.new(0.5, 1),
							NumberSequenceKeypoint.new(1, 1)
						}),
						Offset = mapped
					}),
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 20) })
				}
			),
			dropShadow = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "http://www.roblox.com/asset/?id=9239716855",
				ImageTransparency = 0.2,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(1, 16, 1, 16),
				SliceCenter = Rect.new(14, 14, 64, 24),
				ZIndex = -1
			}, {
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 20) })
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(74, 74, 74)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
				}),
				Rotation = 90
			})
		}),
		nextlevel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			LineHeight = 1.1,
			Position = UDim2.fromScale(0.99663, 0.895587),
			Size = UDim2.fromScale(0.1, 1.06824),
			Text = state2,
			TextColor3 = Color3.fromRGB(148, 177, 202),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(21, 56, 94),
				Thickness = 2
			}),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 50 })
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			AspectRatio = 12.5,
			AspectType = Enum.AspectType.ScaleWithParentSize
		}),
		uISizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 45) }),
		title2 = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.827382, -0.547657),
			Size = UDim2.fromScale(0.241548, 0.375),
			Text = "Lv.",
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(33, 33, 33),
				Thickness = 2
			}),
			uITextSizeConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 30 })
		}),
		matchXP = 0,
		imageLabel = 0
	}
	local matchXP

	if props.xpEarned and props.xpEarned > 0 then
		matchXP = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.320168, -0.442337),
			Size = UDim2.fromScale(0.337019, 1.05318),
			Text = `+{Comma(props.xpEarned)} XP`,
			TextColor3 = Color3.new(1, 1, 1),
			TextScaled = true
		}, {
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(154, 90, 0),
				Thickness = 4
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 201, 7)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 144, 11))
				}),
				Rotation = 90
			})
		})
	end

	v12.matchXP = matchXP
	local imageLabel

	if props.xpEarned and props.xpEarned > 0 then
		imageLabel = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://16691356182",
			ImageColor3 = Color3.fromRGB(255, 190, 61),
			ImageTransparency = 0.76,
			Position = UDim2.fromScale(0.211285, -1.17957),
			Size = UDim2.fromScale(0.595713, 2.50658),
			ZIndex = 0
		})
	end

	v12.imageLabel = imageLabel
	v9.other = createElement("Frame", v10, {
		level = createElement("Frame", v11, v12)
	})
	return createElement2(fragment, nil, v9)
end

return memo(RwardLevelSection)