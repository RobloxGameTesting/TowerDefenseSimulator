local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "TriumphOfAllNights",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.007843137718737125, 0.007843137718737125, 0.05098039284348488)),
			ColorSequenceKeypoint.new(1, Color3.new(0.6392157077789307, 0.6274510025978088, 1))
		}),
		Name = "UIGradient",
		Rotation = 11
	},
	stroke = {
		Color = Color3.new(0.01568627543747425, 0, 0.0941176563501358),
		Name = "UIStroke",
		Thickness = 4,
		Transparency = 0.5
	}
})