local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(85, 170, 0)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(225, 255, 178))
})

local colorSequence2 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(170, 0, 0)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 178, 178))
})

local colorSequence3 = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 170, 170)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(178, 255, 255))
})

local color = Color3.fromRGB(37, 74, 0)
local color2 = Color3.fromRGB(74, 0, 0)
local color3 = Color3.fromRGB(0, 74, 74)

local function RadioTextBox(props)
	local radioState = props.radioState

	local createElement = React.createElement
	local v = {
		Active = true,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.5, 0.4),
		Selectable = true,
		Size = props.Size or UDim2.fromScale(0.46, 0.3)
	}
	local children = {
		uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		uIGradient = 0,
		textBox = 0,
		uIStroke = 0
	}

	local createElement2 = React.createElement
	local color4

	if radioState == "incorrect" then
		color4 = colorSequence2
	elseif radioState == "correct" then
		color4 = colorSequence3
	else
		color4 = colorSequence
	end

	children.uIGradient = createElement2("UIGradient", { Color = color4, Rotation = 90 })

	local createElement3 = React.createElement
	local v2 = {
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		["AnchorPoint"] = nil,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
	}
	local placeholderColor

	if radioState == "incorrect" then
		placeholderColor = color2
	elseif radioState == "correct" then
		placeholderColor = color3
	else
		placeholderColor = color
	end

	v2.PlaceholderColor3 = placeholderColor

	v2.PlaceholderText = radioState == "incorrect" and "[ REJECTED ]"
		or radioState == "sending" and "[ SENDING ]"
		or radioState == "correct" and "[ ACCEPTED ]"
		or "[ ENTER CODE ]"

	v2.Position = UDim2.fromScale(0.5, 0.5)
	v2.Size = UDim2.fromScale(1, 1)
	v2.Text = props.Text or ""
	v2.TextColor3 = Color3.fromRGB(0, 0, 0)
	v2.TextScaled = true
	v2.TextSize = 14
	v2.TextEditable = radioState ~= "incorrect"
	v2.TextWrapped = true

	v2[React.Change.Text] = function(p)
		if props.onTextChanged then
			props.onTextChanged(p.Text)
		end
	end

	children.textBox = createElement3("TextBox", v2, {
		uICorner1 = React.createElement("UICorner", { CornerRadius = UDim.new(0.15, 0) }),
		uIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0.35, 0),
			PaddingLeft = UDim.new(0.05, 0),
			PaddingRight = UDim.new(0.05, 0),
			PaddingTop = UDim.new(0.35, 0)
		})
	})

	children.uIStroke = React.createElement("UIStroke", {
		Color = Color3.fromRGB(204, 204, 204),
		Thickness = 2
	})
	return createElement("Frame", v, children)
end

return RadioTextBox