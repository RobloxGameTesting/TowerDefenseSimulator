game:GetService("MarketplaceService")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local useGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamepass)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local Event = React.Event

local v = {
	{ Icon = 10361109002, Value = Enum2.CharacterScale.Normal },
	{ Icon = 10361126349, Value = Enum2.CharacterScale.Large },
	{ Icon = 10361137090, Value = Enum2.CharacterScale.Small }
}

local function CharacterScale(props)
	local color = props.Selected and Color3.fromRGB(13, 238, 103) or Color3.fromRGB(63, 63, 63)
	local owned = props.Owned == true

	if not owned then
		color = color:Lerp(Color3.new(), 0.4)
	end

	local backgroundColor, v2 = useTween(color, TweenInfo.new(0.1, Enum.EasingStyle.Sine), nil, true)

	useEffect(function()
		v2(color)
	end, { color })

	return createElement("TextButton", {
		Text = "",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = backgroundColor,
		LayoutOrder = props.LayoutOrder,
		Position = UDim2.new(1, -76, 0.5, 0),
		Selectable = true,
		Size = UDim2.fromOffset(68, 68),
		AutoButtonColor = owned,
		[Event.Activated] = props.Updated
	}, {
		uICorner = createElement("UICorner"),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(189, 189, 189):Lerp(Color3.new(), owned and 0 or 0.5),
			Thickness = 2
		}),
		icon = createElement("ImageLabel", {
			Image = "rbxassetid://" .. props.Type.Icon,
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = Color3.fromRGB(255, 255, 255):Lerp(Color3.new(), owned and 0 or 0.6),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255):Lerp(Color3.new(), owned and 0 or 0.6),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(64, 64)
		})
	})
end

return function(p)
	local clicked = p.Clicked or function(_) end

	local v2 = useSound("Click")
	local owned, v3 = useGamepass(65949871)
	local elements = {}

	for k, v4 in v do
		local element = createElement(CharacterScale, {
			Type = v4,
			LayoutOrder = k,
			Selected = tostring(v4.Value) == tostring(p.Current),
			Owned = owned,
			Updated = function()
				v2()

				if owned then
					clicked(v4.Value)
				else
					v3()
				end
			end
		})

		elements[tostring(k)] = element
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = owned and 1 or 0.6,
		ZIndex = 2
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		buttons = createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -16, 0.5, 0),
			Size = UDim2.fromOffset(0, 48)
		}, {
			uIListLayout = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			content = React.createElement(React.Fragment, {}, elements)
		})
	})
end