local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Party = ReplicatedStorage.Client.Interfaces.Lobby.Components.Party

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local SearchResult = require(Party.PlayerSearch.SearchResult)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useState = React.useState
local useContext = React.useContext
local useEffect = React.useEffect
local memo = React.memo

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local function createPlayers(searchText: string, players, state)
	local children = {}

	for _, item in players do
		if not (item ~= state and (searchText == "" or string.find(
			item.DisplayName:lower(),
			searchText:lower(),
			1,
			true
		))) then
			continue
		end

		table.insert(children, (createElement(SearchResult, {
			player = item,
			players = players,
			layoutOrder = 0
		})))
	end

	return children
end

local function createFriends(searchText: string, friends, state)
	local children = {}

	for _, item in friends do
		if not (searchText == "" or string.find(item.DisplayName:lower(), searchText:lower(), 1, true)) then
			continue
		end

		if Players:GetPlayerByUserId(item.VisitorId) then
			continue
		end

		table.insert(
			children,
			(createElement(SearchResult, {
				friend = item,
				friends = friends,
				host = state,
				layoutOrder = 2
			}))
		)
	end

	return children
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

	v2(p.visible and "enable" or "disable")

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
			title = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				FontWeight = "ExtraBold",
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
			subTitle = createElement(TextLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				FontWeight = "Medium",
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

return function(p)
	local v2 = useContext(PartyContext)

	local searchText = p.searchText
	local state, setState = useState(v2.host)

	useEffect(function()
		setState(v2.host)
	end, { v2.host })

	local v3 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0.2,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(1, -192, 0.5, 0),
		Size = UDim2.fromOffset(384, 384)
	}
	local children = {
		emptyList = createElement(v, {
			visible = #p.players == 0 and #v2.friends == 0
		}),
		scrollList = 0
	}

	local v4 = {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BottomImage = "rbxassetid://6275896591",
		ElasticBehavior = Enum.ElasticBehavior.Never,
		MidImage = "rbxassetid://6275893557",
		TopImage = "rbxassetid://6275890853",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0, 0.5),
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		CanvasSize = UDim2.fromScale(0, 0),
		ZIndex = 2
	}

	local v5 = {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Wraps = true
		}),
		padding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 5),
			PaddingBottom = UDim.new(0, 5)
		}),
		serverTextLabel = 0,
		friendsTextLabel = 0,
		searchResults = 0,
		friendSearchResults = 0
	}
	local serverTextLabel

	if #p.players > 1 and #v2.friends > 0 then
		serverTextLabel = createElement(TextLabel, {
			FontWeight = "Bold",
			FontStyle = "Italic",
			LayoutOrder = -1,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "In Server",
			TextScaled = true,
			StrokeThickness = 2,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			})
		})
	end

	v5.serverTextLabel = serverTextLabel
	local friendsTextLabel

	if #v2.friends > 0 then
		friendsTextLabel = createElement(TextLabel, {
			FontWeight = "Bold",
			FontStyle = "Italic",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 28),
			Text = "Your Friends",
			TextScaled = true,
			StrokeThickness = 2,
			StrokeColor = Color3.fromRGB(0, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			padding = createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5)
			})
		})
	end

	v5.friendsTextLabel = friendsTextLabel
	local searchResults

	if #p.players > 1 then
		searchResults = createElement(React.Fragment, nil, createPlayers(searchText, p.players, state))
	end

	v5.searchResults = searchResults
	local friendSearchResults

	if #v2.friends > 0 then
		friendSearchResults = createElement(React.Fragment, nil, createFriends(searchText, v2.friends, state))
	end

	v5.friendSearchResults = friendSearchResults
	children.scrollList = createElement("ScrollingFrame", v4, v5)
	return createElement("Frame", v3, children)
end