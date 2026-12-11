local function stringReplaceAll(value, close, open)
	local v = string.find(value, close, 1, true)

	if v == nil then
		return value
	end

	local v2 = #close
	local v3 = ""
	local v4 = 1

	repeat
		v3 ..= string.sub(value, v4, v - 1) .. close .. open
		v4 = v + v2
		v = string.find(value, close, v4, true)
	until v == nil

	return v3 .. string.sub(value, v4)
end

local function stringEncaseCRLFWithFirstIndex(value, close, open, p)
	local v = ""
	local v2 = 1

	repeat
		local v3 = string.sub(value, p - 1, p - 1) == "\r"
		local v4

		if v3 then
			v4 = p - 2
		else
			v4 = p - 1
		end

		v ..= string.sub(value, v2, v4) .. close .. (v3 and "\r\n" or "\n") .. open
		v2 = p + 1
		p = string.find(value, "\n", v2)
	until p == nil

	return v .. string.sub(value, v2)
end

local v = {}

for _, v2 in pairs({
	modifier = {
		reset = { 0, 0 },
		bold = { 1, 22 },
		dim = { 2, 22 },
		italic = { 3, 23 },
		underline = { 4, 24 },
		overline = { 53, 55 },
		inverse = { 7, 27 },
		hidden = { 8, 28 },
		strikethrough = { 9, 29 }
	},
	color = {
		black = { 30, 39 },
		red = { 31, 39 },
		green = { 32, 39 },
		yellow = { 33, 39 },
		blue = { 34, 39 },
		magenta = { 35, 39 },
		cyan = { 36, 39 },
		white = { 37, 39 },
		blackBright = { 90, 39 },
		gray = { 90, 39 },
		grey = { 90, 39 },
		redBright = { 91, 39 },
		greenBright = { 92, 39 },
		yellowBright = { 93, 39 },
		blueBright = { 94, 39 },
		magentaBright = { 95, 39 },
		cyanBright = { 96, 39 },
		whiteBright = { 97, 39 }
	},
	bgColor = {
		bgBlack = { 40, 49 },
		bgRed = { 41, 49 },
		bgGreen = { 42, 49 },
		bgYellow = { 43, 49 },
		bgBlue = { 44, 49 },
		bgMagenta = { 45, 49 },
		bgCyan = { 46, 49 },
		bgWhite = { 47, 49 },
		bgBlackBright = { 100, 49 },
		bgGray = { 100, 49 },
		bgGrey = { 100, 49 },
		bgRedBright = { 101, 49 },
		bgGreenBright = { 102, 49 },
		bgYellowBright = { 103, 49 },
		bgBlueBright = { 104, 49 },
		bgMagentaBright = { 105, 49 },
		bgCyanBright = { 106, 49 },
		bgWhiteBright = { 107, 49 }
	}
}) do
	for k, v3 in pairs(v2) do
		v[k] = {
			open = string.format("%c[%dm", 27, v3[1]),
			close = string.format("%c[%dm", 27, v3[2])
		}
	end
end

local createStyler
local applyStyle

local function compositeStyler(p, p2)
	return createStyler(p.open .. p2.open, p2.close .. p.close)
end

local Chalk = { level = 2 }

if _G.NOCOLOR then
	Chalk.level = 0
end

setmetatable(Chalk, {
	__call = function(_, value)
		if value == nil or type(value) == "string" and #value == 0 then
			return ""
		end

		return (tostring(value))
	end
})

createStyler = function(open, close)
	local styler = { open = open, close = close }

	setmetatable(styler, {
		__call = function(p, p2)
			return applyStyle(p, p2)
		end,
		__concat = function(p, p2)
			return compositeStyler(p, p2)
		end
	})

	return styler
end

applyStyle = function(p, value)
	if value == nil or type(value) == "string" and #value == 0 then
		return ""
	end

	if Chalk.level == 0 then
		return (tostring(value))
	end

	local open = p.open
	local close = p.close

	if string.match(value, "\27") then
		value = stringReplaceAll(value, p.close, p.open)
	end

	local v2 = string.find(value, "\n")

	if v2 ~= nil then
		value = stringEncaseCRLFWithFirstIndex(value, close, open, v2)
	end

	return p.open .. tostring(value) .. p.close
end

local function noStyle()
	return createStyler("", "")
end

local v2 = string.format("%c[%dm", 27, 39)
local v3 = string.format("%c[%dm", 27, 49)
local v4 = string.format("%c[%dm", 27, 0)

for k, v5 in pairs(v) do
	Chalk[k] = createStyler(v5.open, v5.close)
end

Chalk.reset = createStyler(v4, v4)

local function rgbToAnsi256(p, p2, p3)
	if p ~= p2 or p2 ~= p3 then
		return math.round(p / 255 * 5) * 36 + 16 + math.round(p2 / 255 * 5) * 6 + math.round(p3 / 255 * 5)
	end

	if p < 8 then
		return 16
	end

	if p > 248 then
		return 231
	end

	return (math.round((p - 8) / 247 * 24 + 232))
end

function Chalk.rgb(value, value2, value3)
	if
		type(value) ~= "number"
		or type(value2) ~= "number"
		or type(value3) ~= "number"
		or value > 255
		or value < 0
		or value2 > 255
		or value2 < 0
		or value3 > 255
		or value3 < 0
	then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 38, rgbToAnsi256(value, value2, value3))
	return createStyler(v5, v2)
end

function Chalk.bgRgb(value, value2, value3)
	if
		type(value) ~= "number"
		or type(value2) ~= "number"
		or type(value3) ~= "number"
		or value > 255
		or value < 0
		or value2 > 255
		or value2 < 0
		or value3 > 255
		or value3 < 0
	then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 48, rgbToAnsi256(value, value2, value3))
	return createStyler(v5, v3)
end

local function hexToRgb(value) -- 2 equivalent calls inferred from this helper
	return rgbToAnsi256(
		tonumber(string.sub(value, 2, 3), 16),
		tonumber(string.sub(value, 4, 5), 16),
		tonumber(string.sub(value, 6, 7), 16)
	)
end

function Chalk.hex(value)
	if type(value) ~= "string" or string.find(value, "#%X") ~= nil or #value ~= 7 then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 38, hexToRgb(value)) -- inferred equivalent call
	return createStyler(v5, v2)
end

function Chalk.bgHex(value)
	if type(value) ~= "string" or string.find(value, "#%X") ~= nil or #value ~= 7 then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 48, hexToRgb(value)) -- inferred equivalent call
	return createStyler(v5, v3)
end

function Chalk.ansi(value)
	if type(value) ~= "number" or value < 30 or value > 37 and value < 90 or value > 97 then
		return noStyle()
	end

	local v5 = string.format("%c[%dm", 27, value)
	return createStyler(v5, v2)
end

function Chalk.bgAnsi(value)
	if type(value) ~= "number" or value < 40 or value > 47 and value < 100 or value > 107 then
		return noStyle()
	end

	local v5 = string.format("%c[%dm", 27, value)
	return createStyler(v5, v3)
end

function Chalk.ansi256(value)
	if type(value) ~= "number" or value < 0 or value > 255 then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 38, value)
	return createStyler(v5, v2)
end

function Chalk.bgAnsi256(value)
	if type(value) ~= "number" or value < 0 or value > 255 then
		return noStyle()
	end

	local v5 = string.format("%c[%d;5;%dm", 27, 48, value)
	return createStyler(v5, v3)
end

return Chalk