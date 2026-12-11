local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Comma = require(ReplicatedStorage.Client.Modules.Comma)
require(ReplicatedStorage.Shared.Data.GameModeData)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Change = React.Change
local Event = React.Event
local memo = React.memo
local useSpring = ReactFlow.useSpring

local function convertMinutesToMS(p: number)
	local v = math.floor(p * 60 + 0.5)
	local v2 = math.floor(v / 60)
	local v3 = v % 60
	return string.format("%d:%02d", v2, v3)
end

local function GameModeCard(p)
	local rewardHolderSize = p.rewardInfo.RewardHolderSize or UDim2.fromScale(1, 0.6)
	local rewardItemSize = p.rewardInfo.RewardItemSize or UDim2.fromScale(0.8, 0.23)

	local v, v2 = useBinding(0)
	local ref = useRef(nil)

	local v3, v4 = useSpring({ target = 1, start = 1, damper = 0.8, speed = 29 })

	local v5, v6 = useSpring({ target = 1, start = 1, damper = 0.4, speed = 12 })

	useEffect(function()
		if ref.current then
			v2(ref.current.AbsoluteSize.Y)
		end
	end, { ref })
	local children = {}

	for k, reward in p.rewardInfo.Rewards do
		local children2 = {
			UIScale = createElement("UIScale", { Scale = 0.8 }),
			UILayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Amount = 0,
			IconHolder = 0
		}

		local v7 = {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Text = 0,
			TextColor3 = 0,
			TextSize = 0,
			AutomaticSize = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 1,
			BorderColor3 = 0,
			BorderSizePixel = 0,
			Size = 0,
			LayoutOrder = 5
		}
		local text

		if reward.Max == reward.Min then
			text = `{Comma(reward.Min)}`
		else
			text = `{Comma(reward.Min)} - {Comma(reward.Max)}`
		end

		v7.Text = text

		v7.TextColor3 = Color3.fromRGB(255, 255, 255)
		v7.TextSize = v:map(function(p2)
			return p2 / 10
		end)

		v7.AutomaticSize = Enum.AutomaticSize.X
		v7.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

		v7.BorderColor3 = Color3.fromRGB(0, 0, 0)

		v7.Size = UDim2.fromOffset(0, 50)
		children2.Amount = createElement("TextLabel", v7, {
			uIStroke = React.createElement("UIStroke", { Thickness = 2, Transparency = 0.77 })
		})

		children2.IconHolder = createElement(
			"Frame",
			{ Size = UDim2.fromScale(0.2, 1), BackgroundTransparency = 1, LayoutOrder = -1 },
			{
				Icon = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons[k] or Icons.Default,
					ZIndex = 2
				}),
				IconShadow = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons[k] or Icons.Default,
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromOffset(2, 2),
					ImageTransparency = 0.45
				})
			}
		)
		children[k] = createElement("Frame", { Size = rewardItemSize, BackgroundTransparency = 1 }, children2)
	end

	children.Boss = createElement("Frame", {
		Size = rewardItemSize,
		BackgroundTransparency = 1,
		LayoutOrder = -99
	}, {
		UILayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		IconHolder = createElement(
			"Frame",
			{ Size = UDim2.fromScale(0.2, 1), BackgroundTransparency = 1, LayoutOrder = -1 },
			{
				Icon = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons.Boss,
					ZIndex = 2
				}),
				IconShadow = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons.Boss,
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromOffset(2, 2),
					ImageTransparency = 0.45
				})
			}
		),
		Title = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			RichText = true,
			Text = `<font weight="Heavy">{p.rewardInfo.Boss}</font>`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = v:map(function(p2)
				return p2 / 10
			end),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(0, 50),
			AutomaticSize = Enum.AutomaticSize.X
		}, {
			uIStroke = React.createElement("UIStroke", { Transparency = 0.76 })
		})
	})

	local v7 = {
		UIScale = createElement("UIScale", { Scale = 0.8 }),
		UILayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		IconHolder = createElement(
			"Frame",
			{ Size = UDim2.fromScale(0.2, 1), BackgroundTransparency = 1, LayoutOrder = -1 },
			{
				Icon = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons.Cooldown,
					ZIndex = 2
				}),
				IconShadow = createElement("ImageLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = Icons.Cooldown,
					ImageColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.fromOffset(2, 2),
					ImageTransparency = 0.45
				})
			}
		),
		Title = 0
	}

	local v8 = {
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		RichText = false,
		Text = 0,
		TextColor3 = 0,
		TextSize = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		AnchorPoint = 0,
		Size = 0,
		AutomaticSize = 0
	}
	local v9 = math.floor(p.rewardInfo.EstimatedTime * 60 + 0.5)
	local v10 = math.floor(v9 / 60)
	local v11 = v9 % 60
	v8.Text = `{string.format("%d:%02d", v10, v11)}`
	v8.TextColor3 = Color3.fromRGB(255, 255, 255)
	v8.TextSize = v:map(function(p2)
		return p2 / 10
	end)

	v8.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v8.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v8.Position = UDim2.fromScale(0.5, 0.5)
	v8.AnchorPoint = Vector2.new(0.5, 0.5)
	v8.Size = UDim2.fromOffset(0, 50)
	v8.AutomaticSize = Enum.AutomaticSize.X
	v7.Title = createElement("TextLabel", v8, {
		uIStroke = React.createElement("UIStroke", { Transparency = 0.76 })
	})
	children.EstTime = createElement(
		"Frame",
		{ Size = rewardItemSize, BackgroundTransparency = 1, LayoutOrder = 10 },
		v7
	)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = p.size or UDim2.fromScale(1, 0.5),
		BackgroundTransparency = 0.18,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		ref = ref,
		[Change.AbsoluteSize] = function(p2)
			v2(p2.AbsoluteSize.Y)
		end,
		ZIndex = 999
	}, {
		UICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
		UIGradient = createElement("UIGradient", {
			Rotation = -90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new()),
				ColorSequenceKeypoint.new(1, Color3.new())
			}),
			Offset = v3:map(function(p2)
				return Vector2.new(0, p2)
			end),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.6, 0),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	}, {
		hover = createElement("Frame", {
			Size = UDim2.fromScale(1, 2),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[Event.MouseEnter] = function()
				v4({ target = 0 })

				v6({ target = 0 })
			end,
			[Event.MouseLeave] = function()
				v4({ target = 1 })

				v6({ target = 1 })
			end
		}),
		holder = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1),
			Size = rewardHolderSize,
			BackgroundTransparency = 1,
			ClipsDescendants = true
		}, {
			UIScale = createElement("UIScale", {
				Scale = v5:map(function(p2)
					return 1 - p2 * 0.2
				end)
			}),
			holderFrame = createElement("Frame", {
				Position = v3:map(function(p2)
					return UDim2.fromScale(0.5, 0.5 + p2)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1
			}, {
				UILayout = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			}, children)
		})
	})
end

return memo(GameModeCard)