local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)

local Button = require(Components.Button)
local IconButton = require(Components.IconButton)

local useMouse = require(Hooks.useMouse)
local useProductInfo = require(Hooks.useProductInfo)
local useReactBindings = require(Hooks.useReactBindings)
local useScale = require(Hooks.useScale)
local useSpring = require(Hooks.useSpring)
local useTween = require(Hooks.useTween)
local useViewportSize = require(Hooks.useViewportSize)

local function Reward(props)
	local image = "rbxassetid://" .. tostring(props.Icon)
	local description = props.Description
	local guiVisible = props.GuiVisible
	return React.createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(124, 124, 124),
		BackgroundTransparency = guiVisible:map(function(p)
			return 0.8 + 0.2 * p
		end),
		Size = UDim2.fromOffset(128, 144)
	}, {
		React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = guiVisible:map(function(p)
				return 0.5 + 0.5 * p
			end)
		}),
		React.createElement("ImageLabel", {
			Image = image,
			ImageTransparency = guiVisible,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(109, 109, 109),
			BackgroundTransparency = guiVisible:map(function(p)
				return 0.5 + 0.5 * p
			end),
			Position = UDim2.new(0.5, 0, 0, 12),
			Size = UDim2.fromScale(0.8, 0.8)
		}, {
			React.createElement("UIAspectRatioConstraint"),
			React.createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = guiVisible:map(function(p)
					return 0.8 + 0.2 * p
				end)
			})
		}),
		React.createElement("UICorner"),
		React.createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = description,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextTransparency = guiVisible,
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, -2),
			Size = UDim2.new(1, -20, 0, 24),
			ZIndex = 2
		}, { React.createElement("UIStroke", { Thickness = 2, Transparency = guiVisible }) })
	})
end

local function Rewards(p)
	local guiVisible = p.GuiVisible
	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, 0, 0, 64),
		Size = UDim2.fromOffset(128, 80)
	}, {
		React.createElement("UIListLayout", {
			Padding = UDim.new(0, 16),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		React.createElement(Reward, {
			Index = 1,
			Icon = 16129614723,
			Description = "Militant",
			GuiVisible = guiVisible
		}),
		React.createElement(Reward, {
			Index = 2,
			Icon = 5870325711,
			Description = "3500 Coins",
			GuiVisible = guiVisible
		}),
		React.createElement(Reward, {
			Index = 3,
			Icon = 5798487154,
			Description = "x3 Premium Crate",
			GuiVisible = guiVisible
		})
	})
end

local function Parallax(p)
	local guiVisible = p.GuiVisible
	local v, v2 = useMouse()
	local mapped = React.joinBindings({ x = v, y = v2 }):map(function(p2)
		return Vector2.new(p2.x, p2.y)
	end)

	local mouseSpringTarget, v3 = useSpring(mapped:getValue(), 1, 10, true)
	local _, v4 = useSpring(mapped:getValue(), 1, 15, true)
	local viewportSize = useViewportSize(true)

	local spring1Value, v5 = useSpring(p.Visible:getValue() and 1 or 0, 0.5, 10, true)

	local spring2Value, v6 = useSpring(p.Visible:getValue() and 1 or 0, 0.5, 9, true)
	local joinBindings = React.joinBindings({
		spring1Value = spring1Value,
		mouseSpringTarget = mouseSpringTarget,
		viewportSize = viewportSize
	})

	local joinBindings2 = React.joinBindings({
		spring2Value = spring2Value,
		mouseSpringTarget = mouseSpringTarget,
		viewportSize = viewportSize
	})

	useReactBindings(function(p2)
		v5(p2 and 1 or 0)
		v6(p2 and 1 or 0)
	end, { p.Visible })
	useReactBindings(function(p2)
		v3(p2)
		v4(p2)
	end, { mapped })
	return React.createElement(React.Fragment, {}, {
		React.createElement("ImageLabel", {
			key = "coins",
			Image = "rbxassetid://16455010681",
			ImageTransparency = guiVisible,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = joinBindings:map(function(data)
				local v7 = (data.mouseSpringTarget - data.viewportSize * 0.5) * 0.03
				return UDim2.new(0.5, v7.X, 0, -70 - 30 * data.spring1Value + v7.Y)
			end),
			Size = UDim2.new(0, 409, 0, 100),
			ZIndex = 2
		}, { React.createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.8, 0),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Rotation = 90
			}) }),
		React.createElement("ImageLabel", {
			key = "character",
			Image = "rbxassetid://16455010332",
			ImageTransparency = guiVisible,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.4, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = joinBindings2:map(function(data)
				local v7 = (data.mouseSpringTarget - data.viewportSize * 0.5) * 0.015
				return UDim2.new(0.5, v7.X, 0, -140 - 60 * data.spring2Value + v7.Y)
			end),
			Size = UDim2.fromOffset(200, 200),
			ZIndex = 0
		})
	})
end

return {
	Reward = Reward,
	Rewards = Rewards,
	Parallax = Parallax,
	Modal = function(props)
		local visible = props.Visible
		local scale = useScale(1.8)
		local v, v2 = useTween(
			props.Visible:getValue() and 1 or 0,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine),
			true,
			true
		)

		local mapped = v:map(function(p)
			return 1 - p
		end)

		local v3, v4 = useProductInfo(Enum.InfoType.Product, 1759399952)

		local v5 = v3 and 0 or v4.PriceInRobux

		useReactBindings(function(p)
			v2(p and 1 or 0)
		end, { visible })
		return React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = mapped:map(function(p)
				return 0.3 + 0.7 * p
			end),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = mapped:map(function(p)
				return UDim2.new(0.5, 0, 0.5, 64 * p + (120 - 120 * scale))
			end),
			Size = UDim2.fromOffset(600, 256),
			Visible = v:map(function(p): boolean
				return p > 0
			end)
		}, {
			React.createElement("UIScale", { Scale = scale }),
			React.createElement("UIStroke", { Thickness = 0.5, Transparency = mapped }),
			React.createElement("UICorner"),
			React.createElement(Parallax, { GuiVisible = mapped, Visible = visible }),
			React.createElement("ImageLabel", {
				Image = "rbxassetid://9239716855",
				ImageTransparency = mapped:map(function(p)
					return 0.2 + 0.8 * p
				end),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			}),
			React.createElement(Rewards, { GuiVisible = mapped }),
			React.createElement(Button, {
				Position = UDim2.new(0.5, 80, 1, -40),
				Size = UDim2.fromOffset(160, 46),
				Clicked = props.Purchase,
				TextTransparency = mapped,
				TextStrokeTransparency = mapped,
				BackgroundTransparency = mapped,
				Text = ` {v5}`
			}),
			React.createElement(IconButton, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(44, 44),
				Rotation = 5,
				Transparency = mapped,
				Color = Color3.fromRGB(255, 60, 60),
				Clicked = props.LeaveModal
			}),
			React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = "Starter Bundle!",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextTransparency = mapped,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0.5, 0, 0, 48),
				ZIndex = 3
			}, { React.createElement(
					"UIStroke",
					{ Color = Color3.fromRGB(255, 255, 255), Transparency = mapped, Thickness = 8 },
					{ React.createElement("UIGradient", {
							Transparency = mapped:map(function(p)
								return NumberSequence.new(p)
							end),
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 17, 17)),
								ColorSequenceKeypoint.new(0.347, Color3.fromRGB(19, 19, 19)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(61, 61, 61))
							}),
							Rotation = -90
						}) }
				) }),
			React.createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = ` {740}`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 32,
				TextWrapped = true,
				TextTransparency = mapped,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, -80, 1, -28),
				Size = UDim2.fromOffset(160, 28)
			}, {
				React.createElement("UIStroke", { Transparency = mapped, Thickness = 2 }),
				React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = mapped,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Rotation = -8,
					Size = UDim2.new(0.85, 0, 0, 4)
				}, { React.createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 39, 39)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 39, 39))
						}),
						Transparency = mapped:map(function(p)
							return NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1 * p),
								NumberSequenceKeypoint.new(0.2, 0),
								NumberSequenceKeypoint.new(0.8, 0),
								NumberSequenceKeypoint.new(1, 1 * p)
							})
						end)
					}) }),
				React.createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = not v5 and "??% OFFF" or `{math.round((1 - v5 / 740) * 100)}% OFF!`,
					TextColor3 = Color3.fromRGB(232, 66, 66),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					TextTransparency = mapped,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0, -20),
					Size = UDim2.new(1, 0, 0, 16)
				}, { React.createElement("UIStroke", { Transparency = mapped }) })
			}),
			React.createElement("TextLabel", {
				key = "timer",
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.Duration,
				TextColor3 = Color3.fromRGB(255, 192, 103),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextTransparency = mapped,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 32),
				Size = UDim2.new(0.5, 0, 0, 32),
				ZIndex = 4
			}, { React.createElement("UIStroke", {
					Color = Color3.fromRGB(17, 17, 17),
					Transparency = mapped,
					Thickness = 6
				}) })
		})
	end
}