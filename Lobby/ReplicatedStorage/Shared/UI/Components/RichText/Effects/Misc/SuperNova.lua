local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "SuperNova",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.4745098054409027, 0.12941177189350128, 0.3137255012989044)),
			ColorSequenceKeypoint.new(0.3454231321811676, Color3.new(0.38823530077934265, 0, 0.8627451062202454)),
			ColorSequenceKeypoint.new(0.6943005323410034, Color3.new(0.019743651151657104, 0, 0.21693497896194458)),
			ColorSequenceKeypoint.new(
				0.872193455696106,
				Color3.new(0.8947746753692627, 0.17853106558322906, 0.023286819458007812)
			),
			ColorSequenceKeypoint.new(
				0.9430052042007446,
				Color3.new(0.9772485494613647, 0.7209542393684387, 0.4322740137577057)
			),
			ColorSequenceKeypoint.new(1, Color3.new(1, 0.8705882430076599, 0.545098066329956))
		}),
		Name = "UIGradient"
	},
	stroke = {
		Color = Color3.new(0, 0.3176470696926117, 0.2549019753932953),
		Name = "UIStroke",
		Thickness = 4,
		Transparency = 0.5
	}
})