local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "Solar2026",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.7843137383460999, 0.2862745225429535, 0)),
			ColorSequenceKeypoint.new(
				0.06563039869070053,
				Color3.new(0.9365599155426025, 0.4461156725883484, 0.008389178663492203)
			),
			ColorSequenceKeypoint.new(
				0.1364421397447586,
				Color3.new(0.9529411792755127, 0.8196078538894653, 0.05098039284348488)
			),
			ColorSequenceKeypoint.new(
				0.3816925585269928,
				Color3.new(0.9835153222084045, 0.9036867618560791, 0.49940118193626404)
			),
			ColorSequenceKeypoint.new(0.7132987976074219, Color3.new(1, 0.9490196108818054, 0.7411764860153198)),
			ColorSequenceKeypoint.new(
				0.8290155529975891,
				Color3.new(0.9529411792755127, 0.8235294222831726, 0.09803921729326248)
			),
			ColorSequenceKeypoint.new(1, Color3.new(0.9333333373069763, 0.37254902720451355, 0))
		}),
		Name = "UIGradient",
		Rotation = -12
	},
	stroke = { Name = "UIStroke", Thickness = 4, Transparency = 0.5 }
})