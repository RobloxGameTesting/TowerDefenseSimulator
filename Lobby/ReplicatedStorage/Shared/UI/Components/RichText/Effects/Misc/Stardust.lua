local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "Stardust",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0, 0.7607843279838562, 0.9333333373069763)),
			ColorSequenceKeypoint.new(0.3927335739135742, Color3.new(0.38823530077934265, 0, 0.8627451062202454)),
			ColorSequenceKeypoint.new(1, Color3.new(0.007843137718737125, 0, 0.19607843458652496))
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