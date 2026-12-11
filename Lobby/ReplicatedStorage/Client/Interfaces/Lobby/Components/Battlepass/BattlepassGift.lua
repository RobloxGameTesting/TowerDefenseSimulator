local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.Data.Seasons)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local BattlepassButton = require(script.Parent.BattlepassButton)
local IconButton = require(Components.IconButton)
local ImageLabel = require(Components.ImageLabel)

local useEvent = require(Hooks.useEvent)
require(Hooks.useTransparencyModifier)

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local memo = React.memo
local Event = React.Event
local Fragment = React.Fragment
local useState = React.useState
local useEffect = React.useEffect
local useMemo = React.useMemo
local useCallback = React.useCallback
local useBinding = React.useBinding
local joinBindings = React.joinBindings
local createElement = React.createElement

local function sortPlayers(p)
	tbl.sort(p, function(p2, p3): boolean
		return p2.Name < p3.Name
	end)
end

local function usePlayers()
	local state, setState = useState(function()
		local v = {}

		for _, v2 in Players:GetPlayers() do
			if v2 ~= Players.LocalPlayer then
				tbl.insert(v, v2)
			end
		end

		tbl.sort(v, function(p, p2): boolean
			return p.Name < p2.Name
		end)

		return v
	end)

	useEvent(Players.PlayerAdded, function(p)
		if p == Players.LocalPlayer then
			return
		end

		setState(function(p2)
			local clone = tbl.clone(p2)

			if not tbl.find(clone, p) then
				tbl.insert(clone, p)
			end

			return clone
		end)
	end, {})

	useEvent(Players.PlayerRemoving, function(p)
		if p == Players.LocalPlayer then
			return
		end

		setState(function(p2)
			local clone = tbl.clone(p2)
			local v = tbl.find(clone, p)

			if not v then
				return p2
			end

			tbl.remove(clone, v)
			tbl.sort(clone, function(p3, p4): boolean
				return p3.Name < p4.Name
			end)

			return clone
		end)
	end, {})

	return state
end

local v = memo(function(p)
	local v, v2 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.15), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.3), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.3) })

	v2(p.Visible and "enable" or "disable")

	return createElement(
		"Frame",
		{
			Size = UDim2.fromScale(0.94, 0.825),
			Position = v.position,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1
		},
		{
			listLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			frame = createElement(
				"Frame",
				{
					Size = UDim2.fromScale(0.5, 0.5),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					BackgroundTransparency = 1
				},
				{
					image = createElement(ImageLabel, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						BackgroundTransparency = 1,
						ImageTransparency = v.transparency,
						ScaleType = Enum.ScaleType.Fit,
						Image = "rbxassetid://104789469370491",
						ZIndex = 1,
						LayoutOrder = 0
					})
				},
				{
					padding = createElement("UIPadding", { PaddingBottom = UDim.new(0.1, 0) })
				}
			),
			title = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(0.7, 0.09),
				Text = "Uh oh...",
				TextTransparency = v.transparency,
				TextColor3 = Color3.fromRGB(165, 165, 165),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 1,
				LayoutOrder = 1
			}),
			subTitle = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Medium,
					Enum.FontStyle.Normal
				),
				Size = UDim2.fromScale(0.7, 0.09),
				Text = "what happened to all the players?",
				TextTransparency = v.transparency,
				TextColor3 = Color3.fromRGB(165, 165, 165),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 1,
				LayoutOrder = 2
			})
		}
	)
end)

local v2 = memo(function(props)
	local layoutOrder = props.LayoutOrder
	local onGift = props.onGift
	local player = props.player

	return createElement("Frame", {
		BackgroundTransparency = props.Transparency,
		BackgroundColor3 = Color3.fromRGB(22, 22, 22),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 0.127),
		LayoutOrder = layoutOrder
	}, {
		uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(0.108, 0) }),
		giftButton = createElement(BattlepassButton, {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(0.983, 0.5),
			Size = UDim2.fromScale(0.088, 0.65),
			icon = 78029059209884,
			background = 136115219080104,
			transparency = props.Transparency,
			clicked = function()
				if onGift then
					onGift(player)
				end
			end
		}),
		playerName = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.449, 0.535),
			Size = UDim2.fromScale(0.622, 0.459),
			Text = `@{player.Name}`,
			TextTransparency = props.Transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}),
		playerHeadshot = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = `rbxthumb://type=AvatarHeadShot&id={player and player.UserId or 0}&w=150&h=150`,
			ImageTransparency = props.Transparency,
			Position = UDim2.fromScale(0.0589, 0.5),
			Size = UDim2.fromScale(0.0842, 0.676)
		}, {
			uICorner2 = createElement("UICorner", { CornerRadius = UDim.new(0, 2) })
		})
	})
end)

local v3 = memo(function(props)
	local players = props.players or {}
	local transparency = props.Transparency
	local onGift = props.onGift

	return createElement("ScrollingFrame", {
		Active = true,
		AnchorPoint = Vector2.new(0.5, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 0.999,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromScale(0.5, 0.15),
		ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
		ScrollBarThickness = 0,
		Size = UDim2.fromScale(0.94, 0.825)
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		players = createElement(Fragment, nil, tbl.reduce(players, function(p, player, layoutOrder)
			p[tostring(player.UserId)] = createElement(v2, {
				LayoutOrder = layoutOrder,
				Transparency = transparency,
				onGift = onGift,
				player = player
			})

			return p
		end, {}))
	})
end)

local function BattlepassGift(props)
	local players = props.players or usePlayers()
	local visible = props.Visible ~= false

	local v4, v5 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.6), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.6) })

	useEffect(function()
		v5(visible and "enable" or "disable")
	end, { visible })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = v4.position,
		Size = props.Size or UDim2.fromScale(0.414, 0.765),
		Visible = v4.transparency:map(function(p): boolean
			return p < 0.99
		end),
		ZIndex = 4
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 0.9 }),
		closeButton = createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0),
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			Position = UDim2.fromScale(0.962, 0.0346),
			Size = UDim2.fromScale(0.0728, 0.065),
			Color = Color3.fromRGB(255, 60, 60),
			Transparency = v4.transparency,
			Clicked = props.closed
		}),
		players = createElement(v3, {
			players = players,
			onGift = props.onGift,
			Transparency = v4.transparency
		}),
		emptyPlayer = createElement(v, {
			Visible = not next(players) and visible
		}),
		bG = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://139735184273975",
			ImageTransparency = v4.transparency,
			Position = UDim2.fromScale(0.5, 0.511),
			Size = UDim2.fromScale(1.31, 1.28),
			ZIndex = 0
		}),
		icon = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://118883411077405",
			ImageTransparency = v4.transparency,
			Position = UDim2.fromScale(0.0411, 0.0339),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromScale(0.0696, 0.0678)
		}),
		title = createElement("TextLabel", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Position = UDim2.fromScale(0.145, 0.035),
			Size = UDim2.fromScale(0.685, 0.0763),
			Text = "Players",
			TextTransparency = v4.transparency,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		})
	})
end

return memo(BattlepassGift)