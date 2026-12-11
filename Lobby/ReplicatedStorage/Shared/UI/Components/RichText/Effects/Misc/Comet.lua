local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "Comet",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.9764705896377563, 0.9019607901573181, 1)),
			ColorSequenceKeypoint.new(
				0.2089810073375702,
				Color3.new(0.6669020056724548, 0.41066667437553406, 0.7967451214790344)
			),
			ColorSequenceKeypoint.new(0.3454231321811676, Color3.new(0.38823530077934265, 0, 0.8627451062202454)),
			ColorSequenceKeypoint.new(0.6943005323410034, Color3.new(0.019743651151657104, 0, 0.21693497896194458)),
			ColorSequenceKeypoint.new(1, Color3.new(0.007843137718737125, 0, 0.062745101749897))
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