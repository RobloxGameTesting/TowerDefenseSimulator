local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "SpaceDebris",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.9333333373069763, 0.37254902720451355, 0)),
			ColorSequenceKeypoint.new(
				0.24221454560756683,
				Color3.new(0.9529411792755127, 0.545098066329956, 0.04313725605607033)
			),
			ColorSequenceKeypoint.new(0.42659759521484375, Color3.new(1, 0.9490196108818054, 0.7411764860153198)),
			ColorSequenceKeypoint.new(
				0.6183074116706848,
				Color3.new(0.8823529481887817, 0.5960784554481506, 0.9529411792755127)
			),
			ColorSequenceKeypoint.new(1, Color3.new(0.48235294222831726, 0.1568627506494522, 0.9333333373069763))
		}),
		Name = "UIGradient",
		Rotation = -33
	},
	stroke = {
		Color = Color3.new(0.3333333432674408, 0.09803922474384308, 0.09803922474384308),
		Name = "UIStroke",
		Thickness = 4,
		Transparency = 0.5
	}
})