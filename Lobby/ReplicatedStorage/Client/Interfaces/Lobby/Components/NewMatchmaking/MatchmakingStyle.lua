local MatchmakingStyle = {
	aspectRatios = {
		compact = 16 / 9,
		regular = 4 / 3
	},
	colors = {
		background = Color3.fromRGB(7, 13, 18),
		backgroundGradientEnd = Color3.fromRGB(3, 7, 10),
		backgroundGradientStart = Color3.fromRGB(6, 31, 42),
		border = Color3.fromRGB(83, 96, 109),
		borderMuted = Color3.fromRGB(112, 115, 124),
		danger = Color3.fromRGB(255, 103, 103),
		overlay = Color3.fromRGB(8, 9, 11),
		success = Color3.fromRGB(76, 210, 104),
		surface = Color3.fromRGB(16, 17, 20),
		text = Color3.fromRGB(255, 255, 255),
		textMuted = Color3.fromRGB(177, 189, 201),
		textStrong = Color3.fromRGB(247, 249, 252)
	},
	transparency = {
		background = 0.2,
		border = 0.35,
		dropShadow = 0.2,
		stroke = 0.2,
		surface = 0.08
	},
	spacing = { micro = 1, small = 8, medium = 14, large = 18 },
	cornerRadius = {
		tag = UDim.new(0, 7),
		small = UDim.new(0, 8),
		details = UDim.new(0, 9),
		panel = UDim.new(0, 10),
		card = UDim.new(0, 12),
		navigationCompact = UDim.new(0, 18),
		navigation = UDim.new(0, 22)
	},
	strokeThickness = { thin = 1, regular = 1.5, thick = 2 },
	motion = {
		cardHoverScale = 1.1,
		cardPressedScale = 0.95,
		cardRevealStagger = 0.05,
		navigationScrollDuration = 0.45,
		parallaxSensitivity = 2,
		restingScale = 1,
		tileHoverScale = 1.04,
		tilePressedScale = 0.97,
		tileRevealDuration = 0.45,
		tileRevealStagger = 0.04
	}
}

local function fontScale(size: number, min: number, max: number) -- 20 equivalent calls inferred from this helper
	return { max = max, min = min, scale = 1, size = size }
end

local v = {
	header1 = { compact = fontScale(25, 20, 38), regular = fontScale(32, 20, 38) }, -- inferred equivalent call
	subheader1 = { compact = fontScale(17, 14, 23), regular = fontScale(20, 14, 23) }, -- inferred equivalent call
	header2 = { compact = fontScale(17, 14, 24), regular = fontScale(20, 14, 24) }, -- inferred equivalent call
	subheader2 = { compact = fontScale(14, 12, 19), regular = fontScale(16, 12, 19) }, -- inferred equivalent call
	header3 = { compact = fontScale(15, 13, 21), regular = fontScale(18, 13, 21) }, -- inferred equivalent call
	body = { compact = fontScale(15, 13, 20), regular = fontScale(17, 13, 20) }, -- inferred equivalent call
	bodySmall = { compact = fontScale(14, 12, 18), regular = fontScale(15, 12, 18) }, -- inferred equivalent call
	caption = { compact = fontScale(12, 11, 17), regular = fontScale(14, 11, 17) }, -- inferred equivalent call
	micro = { compact = fontScale(11, 10, 15), regular = fontScale(13, 10, 15) }, -- inferred equivalent call
	button = { compact = fontScale(16, 14, 23), regular = fontScale(20, 14, 23) } -- inferred equivalent call
}

function MatchmakingStyle.getFontSize(p: string, flag: boolean?)
	local v2 = v[p]

	return if flag then v2.compact else v2.regular
end

return MatchmakingStyle