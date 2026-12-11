local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local LoginReward = require(script.Parent.LoginReward)
local React = require(ReplicatedStorage.Shared.UI.React)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local function LoginRewards(props)
	local buttonPosition = props.buttonPosition
	local day = props.day

	local v = {}
	local children = {}

	for k, reward in props.rewards do
		local v2 = math.ceil(k / 5)
		v[v2] = v[v2] or {}
		tbl.insert(v[v2], reward)
	end

	for k, v2 in v do
		local children2 = {}

		for k2, v3 in v2 do
			children2[`reward{k2}`] = createElement(LoginReward, tbl.merge({
				LayoutOrder = v3.day,
				InnerPosition = buttonPosition,
				disabled = v3.day < day,
				current = v3.day == day
			}, v3))
		end

		children[`row{k}`] = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 120),
			LayoutOrder = k
		}, {
			layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			content = React.createElement(React.Fragment, {}, children2)
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1)
	}, {
		uIGridLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		content = React.createElement(React.Fragment, {}, children)
	})
end

local function LoginWindow(props)
	local rewards = props.rewards or {}
	local visible = props.Visible ~= false
	local day = props.day

	local scale, v = useSpring(0, 1, 30, true)
	local v2, v3 = useSpring(100, 1, 20, true)
	local v4, v5 = useSpring(-300, 1, 25, true)
	local buttonPosition, v6 = useSpring(1, 1, 25, true)
	local scale2 = useScale(1.2)

	local ref = useRef()

	local mapped = scale:map(function(p)
		return 1 - p
	end)

	local children = {}

	for i, reward in ipairs(rewards) do
		children[`week{i}`] = createElement(LoginRewards, {
			buttonPosition = buttonPosition,
			rewards = reward,
			day = day,
			scale = scale2
		})
	end

	useEffect(function()
		v(visible and 1 or 0)
		v3(visible and 0 or 100)
		v5(visible and 0 or -300)
		v6(visible and 0 or 1)
	end, { visible })

	useEffect(function()
		local current = ref.current

		if not current then
			return
		end

		current:JumpToIndex(props.week - 1)
	end, { props.week })

	return createElement("ImageLabel", {
		Image = "rbxassetid://17524202802",
		ImageTransparency = mapped,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		BackgroundTransparency = scale:map(function(p)
			return 1 - p * 0.85
		end),
		Size = UDim2.fromOffset(640, 364),
		Visible = scale:map(function(p): boolean
			return p > 0.01
		end),
		Position = v2:map(function(p)
			return UDim2.new(0.5, 0, 0.5, p)
		end)
	}, {
		scale = createElement("UIScale", { Scale = scale2 }),
		confirm = createElement("Frame", {
			Position = UDim2.new(0.5, 0, 1, 80),
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(300, 100),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = -1
		}, {
			button = createElement(Button, {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = v4:map(function(p)
					return UDim2.new(0.5, 0, 1, p - 8)
				end),
				Text = props.claimable and "CLAIM" or "CLOSE",
				TextSize = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(192, 56),
				Font = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Color = props.claimable and Color3.fromRGB(77, 231, 113) or Color3.fromRGB(150, 150, 150),
				Clicked = props.clicked
			})
		}),
		streak = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Position = UDim2.new(0.5, 0, 1, -28),
			Size = UDim2.new(0.5, 0, 0, 18),
			BackgroundTransparency = mapped
		}, {
			uIGradient = createElement("UIGradient", {
				Transparency = scale:map(function(p)
					return NumberSequence.new({
						NumberSequenceKeypoint.new(0, p),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, p)
					})
				end)
			}),
			streak1 = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Text = `{day} day streak!`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = mapped,
				TextSize = 32,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 0, 0, 32)
			}, {
				uIStroke1 = createElement("UIStroke", { Transparency = mapped, Thickness = 3 })
			}),
			uiScale = createElement("UIScale", { Scale = scale })
		}),
		weeks = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 72),
			Size = UDim2.new(1, 0, 0, 240),
			ClipsDescendants = true
		}, {
			uiPageLayout = createElement("UIPageLayout", {
				EasingStyle = Enum.EasingStyle.Exponential,
				TweenTime = 0.5,
				ref = ref
			}),
			content = React.createElement(React.Fragment, {}, children)
		}),
		coins = createElement("ImageLabel", {
			Image = "rbxassetid://16455010681",
			ImageTransparency = mapped,
			ImageColor3 = Color3.fromRGB(150, 150, 150),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 1),
			Size = UDim2.new(1, 0, 0, 150),
			ZIndex = 0
		}),
		dropShadow = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1
		}),
		uICorner = createElement("UICorner"),
		uIGradient1 = createElement("UIGradient", {
			Transparency = mapped:map(function(p)
				return NumberSequence.new(p)
			end),
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 238, 238)),
				ColorSequenceKeypoint.new(0.477, Color3.fromRGB(77, 77, 77)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(31, 31, 31))
			}),
			Rotation = 45
		}),
		frame = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(0.5, 0, 0, 64)
		}, {
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = "Login Rewards",
				TextTransparency = mapped,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 64, 0.5, 0),
				Size = UDim2.new(1, -72, 0.5, 9),
				ZIndex = 4
			}, {
				uIStroke2 = createElement("UIStroke", {
					Color = Color3.fromRGB(30, 30, 30),
					Transparency = mapped,
					Thickness = 4
				})
			}),
			icon = createElement("ImageLabel", {
				Image = "rbxassetid://17834969496",
				ImageTransparency = mapped,
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 32, 0.5, 0),
				Size = UDim2.fromOffset(48, 48)
			})
		}),
		textLabel1 = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.SemiBold,
				Enum.FontStyle.Normal
			),
			Text = "Rewards scale with your login streak!",
			TextTransparency = mapped,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 8, 0, 32),
			Size = UDim2.new(0.5, -24, 0, 28),
			ZIndex = 4
		}, {
			uIStroke3 = createElement("UIStroke", {
				Color = Color3.fromRGB(30, 30, 30),
				Transparency = mapped,
				Thickness = 3
			})
		}),
		top = createElement("ImageLabel", {
			Image = "rbxassetid://17834720091",
			ImageTransparency = scale:map(function(p)
				return 1 - p * 0.4
			end),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(8, 8, 56, 64),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 64),
			ZIndex = -1
		}, {
			uIGradient2 = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.4, 0),
					NumberSequenceKeypoint.new(0.535, 0.0625),
					NumberSequenceKeypoint.new(0.639, 0.175),
					NumberSequenceKeypoint.new(0.714, 0.462),
					NumberSequenceKeypoint.new(0.793, 0.812),
					NumberSequenceKeypoint.new(0.881, 0.931),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}),
		uIStroke4 = createElement(
			"UIStroke",
			{ Color = Color3.fromRGB(255, 255, 255), Transparency = mapped, Thickness = 4 },
			{
				uIGradient3 = createElement("UIGradient", {
					Rotation = 45,
					Transparency = scale:map(function(p)
						return NumberSequence.new({
							NumberSequenceKeypoint.new(0, 0),
							NumberSequenceKeypoint.new(0.5, p),
							NumberSequenceKeypoint.new(1, 0)
						})
					end)
				})
			}
		)
	})
end

return LoginWindow