local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local import = require(ReplicatedStorage2:WaitForChild("rbxts"):WaitForChild("RuntimeLib")).import
local script = script
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local v = import(script, ReplicatedStorage3, "Client", "Interfaces", "Universal", "Components", "Outline")

return {
	Thumbnail = function(props)
		local v2 = {
			Size = props.Size,
			Position = props.Position,
			AnchorPoint = props.AnchorPoint,
			BackgroundTransparency = 1,
			Image = props.Image,
			ScaleType = Enum.ScaleType.Crop
		}

		local children = { React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }) }

		local count = #children
		local v3 = {
			Size = props.Size + UDim2.fromOffset(16, 16)
		}
		children[count + 1] = React.createElement(v, v3)
		children[count + 2] = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(0.9, 0, 0, 32),
			Position = UDim2.new(0.5, 0, 1, -32),
			FontFace = Font.fromEnum(Enum.Font.Cartoon),
			TextColor3 = Color3.fromRGB(255, 233, 120),
			TextScaled = true,
			Text = props.Description
		}, { React.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 4,
				Transparency = 0.5,
				Color = Color3.fromRGB(0, 0, 0)
			}) })

		return React.createElement("ImageLabel", v2, children)
	end
}