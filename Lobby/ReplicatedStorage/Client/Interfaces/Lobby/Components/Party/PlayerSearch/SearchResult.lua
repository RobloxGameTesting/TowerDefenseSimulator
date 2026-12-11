local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local usePlayerValue = require(Hooks.usePlayerValue)

local useSpring = ReactFlow.useSpring
local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local LocalPlayer = Players.LocalPlayer

return function(props)
	local v = React.useContext(PartyContext)

	local player = props.player or props.friend
	local v2

	if props.player then
		v2 = usePlayerValue("Level", player, 1, true)
	else
		v2 = useBinding(0)
	end

	local players = props.players or {}
	local friends = v.friends or {}

	local v3 = players[1] or props.host
	local invited = v and v.invited
	local membersCanInvite = v.partyParams and v.partyParams.membersCanInvite

	local v4 = invited and table.find(invited, player) ~= nil
	local v5 = v.players and table.find(v.players, player) ~= nil

	local v6, v7 = useBinding(true)
	local v8, v9 = useBinding(tick())
	local v10, v11 = useBinding(props.friend and "Online" or "")

	local scale, v12 = useSpring({ start = 1, speed = 30, damper = 0.7 })

	useEffect(function()
		if v3 == LocalPlayer then
			v7(true)
		elseif membersCanInvite then
			v7(true)
		else
			v7(false)
		end
	end, { membersCanInvite, players, v3, friends })

	useEffect(function()
		if v5 then
			v11("In Party")
		elseif v4 then
			v11("Invited")
		else
			v11(props.friend and "Online" or "")
		end
	end, { v5, v4, v.friend })

	return createElement(
		"Frame",
		{
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.new(0.3, 0, 0, 90),
			LayoutOrder = props.layoutOrder
		},
		{
			bin = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				ClipsDescendants = true
			}, {
				scale = createElement("UIScale", { Scale = scale }),
				corner = createElement("UICorner"),
				stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 2,
					Transparency = 0.8
				}),
				playerIcon = createElement(ImageLabel, {
					Image = `rbxthumb://type=AvatarHeadShot&id={player.UserId or player.VisitorId}&w=150&h=150`,
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.fromScale(0.9, 0.9),
					SizeConstraint = Enum.SizeConstraint.RelativeYY
				}, {
					gradient = createElement("UIGradient", {
						Transparency = NumberSequence.new({
							NumberSequenceKeypoint.new(0, 1),
							NumberSequenceKeypoint.new(0.05, 1),
							NumberSequenceKeypoint.new(0.125, 0),
							NumberSequenceKeypoint.new(0.817, 0),
							NumberSequenceKeypoint.new(0.95, 1),
							NumberSequenceKeypoint.new(1, 1)
						})
					})
				}),
				playerName = createElement(TextLabel, {
					ZIndex = 5,
					FontWeight = "Black",
					AnchorPoint = Vector2.new(0.5, 0),
					Text = `{player.DisplayName}`,
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Center,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.fromScale(1, 0.3),
					AutoLocalize = false,
					StrokeThickness = 2,
					StrokeColor = Color3.fromRGB(0, 0, 0),
					StrokeLineJoinMode = Enum.LineJoinMode.Round
				}, {
					padding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 5),
						PaddingRight = UDim.new(0, 5)
					}),
					textConstraint = createElement("UITextSizeConstraint", { MaxTextSize = 18 })
				}),
				statusFrame = createElement("Frame", {
					Size = UDim2.fromScale(0.9, 0.15),
					Position = UDim2.fromScale(0.5, 1),
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					ZIndex = 5
				}, {
					listLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 5),
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					padding = createElement("UIPadding", { PaddingLeft = UDim.new(0.1, 0) }),
					statusDot = createElement("Frame", {
						Visible = v10:map(function(p): boolean
							return p == "Online"
						end),
						BackgroundColor3 = Color3.fromRGB(91, 226, 91),
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 2,
						Size = UDim2.fromScale(0.5, 0.5),
						SizeConstraint = Enum.SizeConstraint.RelativeYY,
						LayoutOrder = 1
					}, {
						corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
					}),
					status = createElement(TextLabel, {
						LayoutOrder = 2,
						ZIndex = 5,
						FontWeight = "Bold",
						Text = React.joinBindings({ v10, v2 }):map(function(list)
							if list[1] == "" then
								return `Lvl. {list[2]}`
							end

							return list[1]
						end),
						TextScaled = true,
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1),
						StrokeThickness = 2,
						StrokeColor = Color3.fromRGB(0, 0, 0),
						StrokeLineJoinMode = Enum.LineJoinMode.Round
					})
				}),
				invite = createElement(Button, {
					BackgroundIcon = "",
					AnchorPoint = Vector2.new(0, 0),
					Position = UDim2.fromScale(0, 0),
					Size = UDim2.fromScale(1, 1),
					Visible = v6:map(function(p)
						return p and not (v5 or v4)
					end),
					OnHover = function()
						v12({ target = 1.1 })
					end,
					OnUnhover = function()
						v12({ target = 1 })
					end,
					Clicked = function()
						if tick() - v8:getValue() < 0.2 then
							return
						end

						v9(tick())

						v12({ target = 1.1 })
						v.invitePlayer(player)
					end,
					OnHold = function()
						v12({ target = 0.9 })
					end
				})
			})
		}
	)
end