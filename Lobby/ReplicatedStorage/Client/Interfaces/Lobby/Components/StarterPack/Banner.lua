local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)

local IconButton = require(Components.IconButton)
local Loader = require(Components.Loader)

local useMediaQuery = require(Hooks.useMediaQuery)
local useProductInfo = require(Hooks.useProductInfo)
local useReactBindings = require(Hooks.useReactBindings)
local useScale = require(Hooks.useScale)
local useTween = require(Hooks.useTween)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

return {
	Banner = function(props)
		local state, setState = useState(true)

		local mapped = props.Visible:map(function(p)
			return p and state
		end)

		local v = not useMediaQuery("large")
		local visible, v2 = useProductInfo(Enum.InfoType.Product, 1759399952)

		local scale = useScale(1.5)
		local v3, v4 = useTween(
			props.Visible:getValue() and 1 or 0,
			TweenInfo.new(0.3, Enum.EasingStyle.Sine),
			true,
			true
		)

		local mapped2 = v3:map(function(p)
			return 1 - p
		end)

		local v5 = visible and 0 or v2.PriceInRobux
		local v6 = v5 < 740

		useReactBindings(function(p)
			v4(p and 1 or 0)
		end, { mapped }, { state })

		return React.createElement("ImageLabel", {
			Image = "rbxassetid://9063805762",
			ImageColor3 = Color3.fromRGB(141, 141, 141),
			ImageTransparency = mapped2,
			ScaleType = Enum.ScaleType.Crop,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = mapped2,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = v3:map(function(p)
				return UDim2.new(0.5, 0, 0, (v and 0 or 32) * p)
			end),
			Size = UDim2.new(0, 288, 0, 80),
			Visible = v3:map(function(p): boolean
				return p > 0
			end)
		}, {
			React.createElement("UIScale", { Scale = scale }),
			React.createElement("TextButton", {
				Visible = visible,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				ZIndex = 4,
				BackgroundTransparency = 0.5,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			}, {
				loader = createElement(Loader, {
					Size = UDim2.fromScale(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.1),
					BackgroundTransparency = 1,
					Visible = visible
				})
			}),
			React.createElement(IconButton, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(30, 30),
				Rotation = 5,
				Color = Color3.fromRGB(255, 60, 60),
				Clicked = function()
					return setState(false)
				end,
				Transparency = mapped2,
				ZIndex = 10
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
				TextTransparency = mapped2,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.new(0.7, 0, 0, 24),
				ZIndex = 5
			}, { React.createElement(
					"UIStroke",
					{ Color = Color3.fromRGB(255, 255, 255), Transparency = mapped2, Thickness = 6 },
					{ React.createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 17, 17)),
								ColorSequenceKeypoint.new(0.347, Color3.fromRGB(19, 19, 19)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(61, 61, 61))
							}),
							Transparency = mapped2:map(function(p)
								return NumberSequence.new(p)
							end),
							Rotation = -90
						}) }
				) }),
			React.createElement("TextLabel", {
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
				TextTransparency = mapped2,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 22),
				Size = UDim2.new(0.35, 0, 0, 20),
				ZIndex = 5
			}, { React.createElement("UIStroke", {
					Color = Color3.fromRGB(17, 17, 17),
					Transparency = mapped2,
					Thickness = 6
				}) }),
			React.createElement("ImageLabel", {
				Image = "rbxassetid://16455010681",
				ImageTransparency = mapped2,
				ScaleType = Enum.ScaleType.Crop,
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, 0),
				Size = UDim2.new(1, 0, 0.9, 0),
				ZIndex = 3
			}, { React.createElement("UICorner") }),
			React.createElement("ImageButton", {
				Image = "rbxassetid://8429088937",
				ImageColor3 = Color3.fromRGB(10, 220, 80),
				ImageTransparency = mapped2,
				Visible = not visible,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 152, 32),
				Active = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 64, 1, 0),
				Size = UDim2.new(0, 106, 0, 36),
				ZIndex = 5
			}, {
				React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8)
				}),
				React.createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = ` {v5}`,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 32,
					TextWrapped = true,
					TextTransparency = mapped2,
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 0, 20)
				}, { React.createElement("UIStroke", { Thickness = 2, Transparency = mapped2 }) })
			}),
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
				TextTransparency = mapped2,
				Visible = v6 and not visible,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, -64, 1, 0),
				Size = UDim2.new(0, 106, 0, 22),
				ZIndex = 5
			}, {
				React.createElement("UIStroke", { Thickness = 2, Transparency = mapped2 }),
				React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BackgroundTransparency = mapped2,
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Rotation = -8,
					Size = UDim2.new(0.85, 0, 0, 4)
				}, { React.createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 39, 39)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 39, 39))
						}),
						Transparency = mapped2:map(function(p)
							return NumberSequence.new({
								NumberSequenceKeypoint.new(0, p * 1),
								NumberSequenceKeypoint.new(0.2, 0),
								NumberSequenceKeypoint.new(0.8, 0),
								NumberSequenceKeypoint.new(1, p * 1)
							})
						end)
					}) }),
				React.createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					Text = `{math.round((1 - v5 / 740) * 100)}% OFF!`,
					TextColor3 = Color3.fromRGB(232, 232, 232),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					TextTransparency = mapped2,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0, -20),
					Size = UDim2.new(1, 0, 0, 16)
				}, { React.createElement("UIStroke", { Transparency = mapped2 }) })
			}),
			React.createElement("UICorner"),
			React.createElement("TextButton", {
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Text = "",
				TextColor3 = Color3.fromRGB(0, 0, 0),
				TextSize = 14,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
				ZIndex = 10,
				[React.Event.MouseButton1Down] = props.Clicked
			}),
			React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = mapped2
			}),
			React.createElement("ImageLabel", {
				Image = "rbxassetid://9239716855",
				ImageTransparency = mapped2:map(function(p)
					return 0.2 + 0.8 * p
				end),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			})
		})
	end
}