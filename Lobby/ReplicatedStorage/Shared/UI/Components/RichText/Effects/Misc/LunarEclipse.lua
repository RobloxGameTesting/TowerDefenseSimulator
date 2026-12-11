local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "LunarEclipse",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.007843137718737125, 0.019607843831181526, 0.0784313753247261)),
			ColorSequenceKeypoint.new(
				0.20552676916122437,
				Color3.new(0.125490203499794, 0.05098039284348488, 0.3529411852359772)
			),
			ColorSequenceKeypoint.new(
				0.4317789375782013,
				Color3.new(0.2235294133424759, 0.29411765933036804, 0.9372549057006836)
			),
			ColorSequenceKeypoint.new(0.6303972601890564, Color3.new(0.4588235318660736, 0.6666666865348816, 1)),
			ColorSequenceKeypoint.new(1, Color3.new(0.6666666865348816, 0.800000011920929, 1))
		}),
		Name = "UIGradient",
		Offset = Vector2.new(0.30000001192092896, 0),
		Rotation = -83
	},
	stroke = {
		Color = Color3.new(0.41960787773132324, 0.27843138575553894, 0),
		Name = "UIStroke",
		Thickness = 4,
		Transparency = 0.5
	}
})