local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local PartyContext = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Party.PartyContext)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local useTween = require(Hooks.useTween)

local createElement = React.createElement
local useEffect = React.useEffect
local useBinding = React.useBinding

return function(props)
	local v = React.useContext(PartyContext)

	local v2 = useBinding(tick())
	local v3, v4 = useBinding(false)
	local v5, v6 = useBinding(30)

	local v7, v8 = ReactFlow.useSpring({ start = 1, damper = 0.6, speed = 40 })

	local v9, v10 = useTween(UDim2.fromScale(0, 1), TweenInfo.new(v5:getValue(), Enum.EasingStyle.Linear), true, true)

	useEffect(function()
		if v3:getValue() then
			return
		end

		local thread = task.spawn(function()
			v6(30)
			v10(UDim2.fromScale(1, 1))
			v8({ start = 1, target = 0 })

			while tick() - v2:getValue() < 30 do
				task.wait(0.5)
			end

			v10(UDim2.fromScale(0, 1))
			v6(0)
			v4(true)
		end)

		return function()
			task.cancel(thread)
		end
	end, { v3 })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(370, 120),
		Visible = v3:map(function(p): boolean
			return not p
		end)
	}, {
		bin = createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Position = v7:map(function(p)
				return UDim2.new(p, -8, 0, 0)
			end)
		}, {
			background = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.4,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 0
			}, { uICorner = createElement("UICorner") }),
			buttons = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 4,
				Position = UDim2.new(0.5, 0, 1, -20),
				Size = UDim2.fromScale(1, 0)
			}, {
				uiListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 8),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				uIPadding = createElement("UIPadding", { PaddingBottom = UDim.new(0, -8) }),
				declineButton = createElement(Button, {
					Size = UDim2.fromOffset(160, 40),
					Color = Color3.fromRGB(253, 41, 41),
					Text = "Deny",
					Clicked = function()
						v.denyInvite(props.player)
					end
				}),
				acceptButton = createElement(Button, {
					Size = UDim2.fromOffset(160, 40),
					Color = Color3.fromRGB(58, 222, 64),
					Text = "Accept",
					Clicked = function()
						v.acceptInvite(props.player)
					end
				})
			}),
			dropShadow = createElement(ImageLabel, {
				Image = "rbxassetid://9239716855",
				ImageTransparency = 0.2,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			}),
			sender = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.fromOffset(0, 55)
			}, {
				uiListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 10),
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Bottom
				}),
				info = createElement(
					"Frame",
					{
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						LayoutOrder = 1,
						Size = UDim2.new(1, -45, 1, 0)
					},
					{
						uiListLayout = createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center
						}),
						padding = createElement("UIPadding", {
							PaddingBottom = UDim.new(0, 1),
							PaddingTop = UDim.new(0, 1)
						}),
						player = createElement(TextLabel, {
							FontWeight = "Heavy",
							Text = props.displayName,
							TextColor3 = Color3.fromRGB(255, 255, 255),
							TextSize = 20,
							TextXAlignment = Enum.TextXAlignment.Left,
							LayoutOrder = 1,
							Size = UDim2.fromScale(1, 0.6),
							StrokeThickness = 2,
							StrokeTransparency = 0.5
						}),
						description = createElement(TextLabel, {
							FontWeight = "SemiBold",
							Text = "invited you to a party!",
							TextColor3 = Color3.fromRGB(255, 255, 255),
							TextSize = 20,
							TextXAlignment = Enum.TextXAlignment.Left,
							LayoutOrder = 2,
							Size = UDim2.fromScale(1, 0.35),
							StrokeThickness = 2,
							StrokeTransparency = 0.5
						})
					}
				),
				icon = createElement(
					ImageLabel,
					{
						Image = `rbxthumb://type=AvatarHeadShot&id={props.userId}&w=180&h=180`,
						Size = UDim2.fromOffset(90, 90),
						BackgroundTransparency = 1
					},
					{
						gradient = createElement("UIGradient", {
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0),
								NumberSequenceKeypoint.new(0.9, 0),
								NumberSequenceKeypoint.new(1, 1)
							}),
							Rotation = 90
						})
					}
				)
			}),
			timer = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = UDim2.new(1, -16, 0, 2)
			}, {
				frame = createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					Size = v9:map(function(udim: UDim2)
						return UDim2.fromScale(1 - udim.X.Scale, udim.Y.Scale)
					end)
				})
			})
		})
	})
end