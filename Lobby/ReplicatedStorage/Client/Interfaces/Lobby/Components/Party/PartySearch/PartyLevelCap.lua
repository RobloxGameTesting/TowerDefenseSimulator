local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)
local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function formatNumber(p: number) -- 2 equivalent calls inferred from this helper
	if not p then
		return ""
	end

	if p <= 9999 then
		return Comma(p)
	end

	return Abbreviate(p)
end

return function(p)
	local partyParams = p.party.partyParams

	local v = {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0, 1)
	}
	local v2 = {
		uiListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		textLabel = 0
	}

	local v3 = {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = 0,
		TextColor3 = 0,
		TextSize = 20,
		TextXAlignment = 0,
		AutomaticSize = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 0.8,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Position = 0,
		Size = 0
	}

	local v4 = formatNumber(partyParams.minimumLevel) -- inferred equivalent call
	local v5 = formatNumber(partyParams.maximumLevel) -- inferred equivalent call
	v3.Text = `Lvl. {v4} - {v5}`

	v3.TextColor3 = Color3.fromRGB(255, 255, 255)

	v3.TextXAlignment = Enum.TextXAlignment.Left
	v3.AutomaticSize = Enum.AutomaticSize.X
	v3.BackgroundColor3 = Color3.fromRGB(0, 0, 0)

	v3.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v3.Position = UDim2.fromOffset(86, 48)
	v3.Size = UDim2.fromOffset(0, 24)
	v2.textLabel = createElement("TextLabel", v3, {
		uiStroke = createElement("UIStroke", { Thickness = 2 }),
		uiPadding = createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8)
		}),
		uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) })
	})
	return createElement("Frame", v, v2)
end