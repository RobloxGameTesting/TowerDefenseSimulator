local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local MissionMap = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Missions.MissionMap)
local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement

local function MapSelection(props)
	local v = useScale(1)

	local v2, v3 = useTween(0, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), true, true)

	local udim = UDim2.fromOffset(200 * v, 200 * v)
	local completed = props.completed or {}
	local disabled = props.disabled or {}
	local loading = props.loading or {}

	local v4 = props.Visible == nil or props.Visible
	local chosen = props.chosen

	local children = {}

	for k, map in props.maps do
		children[map] = createElement(MissionMap, {
			LayoutOrder = k,
			name = map,
			title = `Mission {k}`,
			mode = props.mode,
			filterMapName = props.filterMapName,
			loading = table.find(loading, map) ~= nil,
			disabled = table.find(disabled, map) ~= nil,
			completed = table.find(completed, map) ~= nil,
			tooltip = props.tooltips and props.tooltips[k],
			clicked = function()
				if chosen then
					local v5 = map
					local v6

					if props.matchmakeModes and props.matchmakeModes[k] then
						v6 = props.matchmakeModes[k]
					elseif props.matchmakeModes then
						v6 = props.matchmakeModes[1]
					end

					chosen(v5, v6)
				end
			end
		})
	end

	React.useEffect(function()
		v3(v4 and 1 or 0)
	end, { v4 })

	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		Visible = v2:map(function(p)
			return v4 and p > 0
		end)
	}, {
		background = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = v2:map(function(p)
				return 1 - p * 0.6
			end),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(2, 2),
			ZIndex = 0
		}, {
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
					ColorSequenceKeypoint.new(0.632, Color3.fromRGB(2, 0, 6)),
					ColorSequenceKeypoint.new(0.794, Color3.fromRGB(0, 103, 103)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 67, 67))
				}),
				Rotation = 90
			})
		}),
		content = createElement("Frame", {
			Size = UDim2.fromScale(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 1,
			Position = v2:map(function(p)
				return UDim2.new(0.5, 0, 0.5, 100 * v - 100 * v * p)
			end)
		}, {
			uiListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 40 * v)
			}),
			titlebar = createElement(
				"Frame",
				{
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Position = UDim2.fromScale(0, 0),
					BackgroundTransparency = 1
				},
				{
					uiListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 0)
					}),
					title = createElement("TextLabel", {
						FontFace = Font.new(
							"rbxassetid://11702779517",
							Enum.FontWeight.ExtraBold,
							Enum.FontStyle.Normal
						),
						Text = "Mission Selection",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextScaled = true,
						TextSize = 14,
						TextWrapped = true,
						AnchorPoint = Vector2.new(0, 1),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0, 0.98),
						Size = UDim2.new(1, -90 * v, 0, 50 * v),
						LayoutOrder = -1
					}, {
						uIStroke1 = createElement("UIStroke", { Thickness = 2, Transparency = 0.7 })
					}),
					cancel = createElement(IconButton, {
						Position = UDim2.fromScale(1, 0.5),
						Size = UDim2.fromOffset(50 * v, 50 * v),
						AnchorPoint = Vector2.new(1, 0.5),
						Color = Color3.fromRGB(255, 60, 60),
						Clicked = props.cancelled
					})
				}
			),
			items = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(0, 0),
					AutomaticSize = Enum.AutomaticSize.XY,
					LayoutOrder = 1
				},
				{
					uiGridLayout = createElement("UIGridLayout", {
						CellSize = udim,
						CellPadding = UDim2.fromOffset(30 * v, 30 * v),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder
					}, {
						uiAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
							AspectRatio = 1
						})
					}),
					content = React.createElement(React.Fragment, {}, children)
				}
			)
		})
	})
end

return MapSelection