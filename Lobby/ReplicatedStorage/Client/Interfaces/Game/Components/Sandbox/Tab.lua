local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local SandboxStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.SandboxStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local Container = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.Container)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewUpgrade.Alignments.BaseComponents.ImageLabel)

local createElement = React.createElement

local udim = UDim.new(0, 6)

return function(props)
	local v = useCharmSelector(SandboxStore.getState, function(p)
		return p.SelectedTab
	end)

	local selected, v2 = useSpring(0, 1, 30, true)
	local hovered, v3 = useSpring(0, 1, 30, true)

	React.useEffect(function()
		v2(v == props.id and 1 or 0)
	end, { v, props.id })

	local joinBindings = React.joinBindings({ selected = selected, hovered = hovered })

	return createElement(Container, {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(99, 99, 99),
		BackgroundTransparency = 0.6,
		CornerRadius = 8,
		StrokeColor = Color3.fromRGB(43, 92, 167),
		StrokeThickness = selected:map(function(p: number)
			return p * 2
		end),
		Transparency = joinBindings:map(function(p)
			return (1 - p.selected) * ((1 - p.hovered) * 0.5 + 0.5)
		end),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(0, 200, 1, 0),
		ZIndex = 1,
		LayoutOrder = props.layoutOrder
	}, {
		uICorner = createElement("UICorner", { CornerRadius = udim }),
		inputSinker = createElement("ImageButton", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1000,
			Active = true,
			[React.Event.MouseButton1Click] = function()
				props.onClick(props.id)
			end,
			[React.Event.MouseEnter] = function()
				v3(1)
			end,
			[React.Event.MouseLeave] = function()
				v3(0)
			end
		}),
		uIGradient = createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 0),
				NumberSequenceKeypoint.new(1, 0.2)
			})
		}),
		dropShadow = createElement(ImageLabel, {
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1,
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			Transparency = selected:map(function(p: number)
				return 1 - p
			end)
		}),
		selectedHighlight = createElement("Frame", {
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -10),
			Size = UDim2.new(1, 10, 0.1, 10)
		}, {
			interior = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 10),
				BackgroundColor3 = Color3.fromRGB(43, 92, 167),
				BackgroundTransparency = selected:map(function(p)
					return 1 - p
				end),
				Size = selected:map(function(p)
					return UDim2.new(0, 0, 2, 0):Lerp(UDim2.new(1, -10, 2, 0), p)
				end)
			}, {
				uICorner = createElement("UICorner", { CornerRadius = udim })
			})
		}),
		text = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0, 1),
			ZIndex = 4,
			Text = props.id,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			TextSize = 25,
			Font = Enum.Font.GothamBold
		}, {
			stroke = createElement("UIStroke", {
				Transparency = 0,
				Thickness = 2,
				LineJoinMode = Enum.LineJoinMode.Round
			})
		})
	})
end