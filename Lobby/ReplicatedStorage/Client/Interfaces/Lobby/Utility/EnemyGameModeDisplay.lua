local EnemyGameModeDisplay = {}

local v = {
	Easy = Color3.fromRGB(0, 204, 7),
	Casual = Color3.fromRGB(255, 0, 153),
	Intermediate = Color3.fromRGB(17, 255, 108),
	Molten = Color3.fromRGB(255, 128, 0),
	Fallen = Color3.fromRGB(204, 0, 255),
	Frost = Color3.fromRGB(60, 152, 250),
	Trial = Color3.fromRGB(255, 255, 255),
	Hardcore = Color3.fromRGB(183, 0, 255),
	Voidcore = Color3.fromRGB(183, 0, 255),
	PVP = Color3.fromRGB(255, 84, 84),
	Badlands = Color3.fromRGB(255, 191, 90),
	["Pizza Party"] = Color3.fromRGB(255, 95, 95),
	["Polluted Wasteland"] = Color3.fromRGB(84, 255, 140),
	["The Classic"] = Color3.fromRGB(50, 145, 255),
	["Egg Hunt 2024"] = Color3.fromRGB(255, 212, 91),
	["Halloween 2023"] = Color3.fromRGB(255, 118, 38),
	Winter = Color3.fromRGB(130, 225, 255),
	["Halloween 2024"] = Color3.fromRGB(199, 84, 255),
	["Duck Event"] = Color3.fromRGB(255, 207, 40),
	["Frost Invasion"] = Color3.fromRGB(75, 210, 255),
	["Hunt 2025"] = Color3.fromRGB(103, 255, 174),
	["Pls Donate"] = Color3.fromRGB(255, 251, 31),
	["Halloween 2025"] = Color3.fromRGB(255, 76, 161),
	["Null Zone"] = Color3.fromRGB(190, 64, 255),
	["Christmas 2025"] = Color3.fromRGB(75, 235, 155),
	["Backyard Legends"] = Color3.fromRGB(92, 182, 255),
	["Solar Requiem"] = Color3.fromRGB(255, 140, 45)
}

local v2 = {
	Easy = 1,
	Casual = 2,
	Intermediate = 3,
	Molten = 4,
	Fallen = 5,
	Frost = 6,
	Trial = 7,
	Hardcore = 20,
	Voidcore = 21,
	PVP = 30,
	Badlands = 40,
	["Pizza Party"] = 41,
	["Polluted Wasteland"] = 42,
	["The Classic"] = 50,
	["Egg Hunt 2024"] = 51,
	["Halloween 2023"] = 52,
	Winter = 53,
	["Halloween 2024"] = 54,
	["Duck Event"] = 55,
	["Frost Invasion"] = 56,
	["Hunt 2025"] = 57,
	["Pls Donate"] = 58,
	["Halloween 2025"] = 59,
	["Null Zone"] = 60,
	["Christmas 2025"] = 61,
	["Backyard Legends"] = 62
}

function EnemyGameModeDisplay.sortModeNames(p: string, p2: string): boolean
	local v3 = v2[p] or 1e999
	local v4 = v2[p2] or 1e999

	if v3 == v4 then
		return p < p2
	end

	return v3 < v4
end

function EnemyGameModeDisplay.getRichText(p: string)
	local v3 = v[p] or Color3.fromRGB(255, 255, 255)
	return `<font color="rgb({math.round(v3.R * 255)},{math.round(v3.G * 255)},{math.round(v3.B * 255)})">{p}</font>`
end

function EnemyGameModeDisplay.formatAppearsInText(list, list2, p: number, value: string?)
	local v3 = "Appears in: "
	local v4 = value or "all modes"

	if #list == p then
		list2 = { v4 }
		v3 = "Appears in "
	elseif #list2 < #list then
		v3 = `Appears in {v4} except: `
	else
		list2 = list
	end

	local v5 = {}

	for _, item in list2 do
		if item ~= v4 then
			item = EnemyGameModeDisplay.getRichText(item)
		end

		table.insert(v5, item)
	end

	local v6 = table.concat(v5, ", ")

	if v6 == "" then
		v3 = ""
		v6 = "<font color=\"rgb(255,0,100)\">Exclusive Enemy</font>"
	end

	return `{v3}{v6}`
end

return EnemyGameModeDisplay