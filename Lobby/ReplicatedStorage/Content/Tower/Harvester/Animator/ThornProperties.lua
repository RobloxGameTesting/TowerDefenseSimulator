local ThornProperties = {}

ThornProperties.Default = {
	Base = {
		BaseColor = Color3.fromRGB(86, 66, 54),
		Material = Enum.Material.Ground,
		ThornsColor = Color3.fromRGB(184, 165, 160),
		ThornsBrightness = 0
	},
	Max = {
		BaseColor = Color3.fromRGB(89, 34, 89),
		Material = Enum.Material.Ground,
		ThornsColor = Color3.fromRGB(223, 80, 230),
		ThornsBrightness = 10
	}
}

ThornProperties.Wasteland = {
	Base = {
		BaseColor = Color3.fromRGB(83, 12, 7),
		Material = Enum.Material.Ground,
		ThornsColor = Color3.fromRGB(184, 48, 48),
		ThornsBrightness = 0
	},
	Max = {
		BaseColor = Color3.fromRGB(115, 29, 5),
		BaseEndColor = Color3.fromRGB(66, 17, 3),
		Material = Enum.Material.Neon,
		ThornsColor = Color3.new(1, 1, 1),
		ThornsEndColor = Color3.new(1, 1, 1),
		ThornsBrightness = 10,
		ThornsEndBrightness = 0
	}
}

ThornProperties.Lunar = ThornProperties.Default

return ThornProperties