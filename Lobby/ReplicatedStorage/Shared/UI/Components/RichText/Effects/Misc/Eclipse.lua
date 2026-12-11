local AuthoredNametag = require(script.Parent.Parent.Parent.AuthoredNametag)

return AuthoredNametag({
	particle = "Eclipse",
	textColor = Color3.new(1, 1, 1),
	fontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
	gradient = {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(0.019607843831181526, 0, 0.06666667014360428)),
			ColorSequenceKeypoint.new(0.1487889289855957, Color3.new(0.11838897317647934, 0, 0.05945946276187897)),
			ColorSequenceKeypoint.new(0.25605538487434387, Color3.new(0.2235294133424759, 0, 0.05098039284348488)),
			ColorSequenceKeypoint.new(
				0.2849740982055664,
				Color3.new(0.43529412150382996, 0.05882352963089943, 0.05882352963089943)
			),
			ColorSequenceKeypoint.new(
				0.33851468563079834,
				Color3.new(0.6431372761726379, 0.18039216101169586, 0.12156862765550613)
			),
			ColorSequenceKeypoint.new(0.3840830624103546, Color3.new(0.9333333373069763, 0.34117648005485535, 0)),
			ColorSequenceKeypoint.new(
				0.4000000059604645,
				Color3.new(0.9333333373069763, 0.7372549176216125, 0.41960784792900085)
			),
			ColorSequenceKeypoint.new(
				0.4204152524471283,
				Color3.new(0.9333333373069763, 0.4470588266849518, 0.125490203499794)
			),
			ColorSequenceKeypoint.new(0.44982701539993286, Color3.new(0.21960784494876862, 0.05098039284348488, 0)),
			ColorSequenceKeypoint.new(0.550000011920929, Color3.new(0.12941177189350128, 0.0313725508749485, 0)),
			ColorSequenceKeypoint.new(
				0.5799999833106995,
				Color3.new(0.9333333373069763, 0.4470588266849518, 0.125490203499794)
			),
			ColorSequenceKeypoint.new(
				0.6000000238418579,
				Color3.new(0.9333333373069763, 0.7372549176216125, 0.41960784792900085)
			),
			ColorSequenceKeypoint.new(0.6200000047683716, Color3.new(0.9333333373069763, 0.34117648005485535, 0)),
			ColorSequenceKeypoint.new(
				0.6470588445663452,
				Color3.new(0.6431372761726379, 0.18039216101169586, 0.12156862765550613)
			),
			ColorSequenceKeypoint.new(
				0.6782007217407227,
				Color3.new(0.43529412150382996, 0.05882352963089943, 0.05882352963089943)
			),
			ColorSequenceKeypoint.new(0.7612457275390625, Color3.new(0.2138424515724182, 0, 0.052495043724775314)),
			ColorSequenceKeypoint.new(0.8529412150382996, Color3.new(0.1028098464012146, 0, 0.06059613451361656)),
			ColorSequenceKeypoint.new(0.9463667869567871, Color3.new(0.03233284503221512, 0, 0.0657382383942604)),
			ColorSequenceKeypoint.new(1, Color3.new(0.019607843831181526, 0, 0.06666667014360428))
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