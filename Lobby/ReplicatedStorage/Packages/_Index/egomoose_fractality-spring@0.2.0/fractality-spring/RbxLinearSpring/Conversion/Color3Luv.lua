local min = math.min

local function inverseGammaCorrectD65(p: number) -- 3 equivalent calls inferred from this helper
	return p < 0.0404482362771076 and p / 12.92 or (p + 0.055) ^ 2.4 * 0.87941546140213
end

local function gammaCorrectD65(p: number) -- 3 equivalent calls inferred from this helper
	return p < 0.0031306684425 and p * 12.92 or p ^ (5 / 12) * 1.055 - 0.055
end

local Color3Luv = {}

function Color3Luv.rgbToLuv(color: Color3)
	local r = color.R
	local g = color.G
	local b = color.B
	local v = inverseGammaCorrectD65(r) -- inferred equivalent call
	local v2 = inverseGammaCorrectD65(g) -- inferred equivalent call
	local v3 = inverseGammaCorrectD65(b) -- inferred equivalent call
	local v4 = 0.9257063972951867 * v - 0.8333736323779866 * v2 - 0.09209820666085898 * v3
	local v5 = 0.2125862307855956 * v + 0.7151703037034108 * v2 + 0.0722004986433362 * v3
	local v6 = 3.6590806972265884 * v + 11.442689580057424 * v2 + 4.114991502426484 * v3

	local v7 = v5 > 0.008856451679035631 and 116 * v5 ^ (1 / 3) - 16 or 903.296296296296 * v5
	local v8, v9

	if v6 > 1e-14 then
		v8 = v7 * v4 / v6
		v9 = v7 * (9 * v5 / v6 - 0.46832)
	else
		v8 = -0.19783 * v7
		v9 = -0.46832 * v7
	end

	return { v7, v8, v9 }
end

function Color3Luv.luvToRgb(list)
	local item = list[1]

	if item < 0.0197955 then
		return Color3.new(0, 0, 0)
	end

	local v = list[2] / item + 0.19783
	local v2 = list[3] / item + 0.46832

	local v3 = (item + 16) / 116
	local v4 = v3 > 6 / 29 and v3 * v3 * v3 or v3 * (108 / 841) - 0.01771290335807126
	local v5 = v4 * v / v2
	local v6 = v4 * ((3 - v * 0.75) / v2 - 5)

	local v7 = v5 * 7.2914074 - v4 * 1.537208 - v6 * 0.4986286
	local v8 = v5 * -2.180094 + v4 * 1.8757561 + v6 * 0.0415175
	local v9 = v5 * 0.1253477 - v4 * 0.2040211 + v6 * 1.0569959

	if v7 < 0 and v7 < v8 and v7 < v9 then
		v8 -= v7
		v9 -= v7
		v7 = 0
	elseif v8 < 0 and v8 < v9 then
		v7 -= v8
		v9 -= v8
		v8 = 0
	elseif v9 < 0 then
		v7 -= v9
		v8 -= v9
		v9 = 0
	end

	return Color3.new(min(gammaCorrectD65(v7), 1), min(gammaCorrectD65(v8), 1), (min(gammaCorrectD65(v9), 1))) -- inferred equivalent call
end

return Color3Luv