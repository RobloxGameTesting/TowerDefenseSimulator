local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local OnEvent = Fusion.OnEvent

return function(props)
	return New("TextButton")({
		Text = props.Text,
		BackgroundTransparency = props.BackgroundTransparency,
		BackgroundColor3 = props.Color or Color3.fromRGB(68, 74, 113),
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		Size = props.Size,
		[Cleanup] = props[Cleanup],
		[OnEvent("Activated")] = props.Clicked,
		[OnEvent("MouseEnter")] = props.MouseEnter,
		[OnEvent("MouseLeave")] = props.MouseLeave,
		[Children] = {
			New("UICorner")({}),
			New("UIStroke")({
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Thickness = props.StrokeThickness or 1,
				Color = props.StrokeColor or Color3.fromRGB(255, 255, 255)
			}),
			props[Children]
		}
	})
end