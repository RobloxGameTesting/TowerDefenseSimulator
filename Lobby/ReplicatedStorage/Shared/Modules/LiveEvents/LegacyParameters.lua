local HttpService = game:GetService("HttpService")
local LegacyParameters = {}
LegacyParameters.EndlessMaxLength = 500

local function finite(value, p, p2): boolean -- 3 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and p <= value and value <= p2
end

function LegacyParameters.loadout(value)
	if type(value) ~= "string" or #value > 720 then
		return nil
	end

	local set = {}
	local result = {}

	for _, v in string.split(value, ",") do
		local v2 = string.match(v, "^%s*(.-)%s*$")

		if not v2 or v2 == "" or #v2 > 80 or set[v2] then
			return nil
		end

		set[v2] = true
		table.insert(result, v2)
	end

	return if #result >= 1 and #result <= 9 then result else nil
end

local v = {
	Interval = { 0.3, 120 },
	StartInterval = { 0, 120 },
	IntervalScaleCoefficient = { 0, 10 },
	IntervalScaling = { -10, 10 },
	MinInterval = { 0.3, 120 },
	MaxInterval = { 0.3, 120 },
	HealthScaleCoefficient = { 0, 10 },
	HealthScaling = { -1000000, 1000000 },
	MinHealth = { 1, 10000000 },
	MaxHealth = { 1, 10000000 },
	Weight = { 0, 100 },
	GlobalDelay = { 0, 120 }
}

local function paths(list)
	if type(list) ~= "table" or #list == 0 or #list > 8 then
		return nil
	end

	local result = {}
	local count = 0

	for k, item in list do
		if
			type(k) ~= "number"
			or k % 1 ~= 0
			or k < 1
			or #list < k
			or type(item) ~= "string"
			or #item == 0
			or #item > 80
			or result[item]
		then
			return nil
		end

		result[item] = true
		count += 1
	end

	return if count == #list then result else nil
end

function LegacyParameters.endless(value)
	if type(value) ~= "string" or #value > LegacyParameters.EndlessMaxLength then
		return nil, "Enemy pools must be JSON of at most " .. LegacyParameters.EndlessMaxLength .. " characters."
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, value)

	if not success or type(result) ~= "table" then
		return nil, "Enemy pools must be a JSON object keyed by starting second."
	end

	local result2 = {}
	local count = 0

	for k, v2 in result do
		local v3 = tonumber(k)

		if not finite(v3, 0, 120) or v3 % 1 ~= 0 or result2[v3] or type(v2) ~= "table" then -- inferred equivalent call
			return nil, "Pool times must be unique whole seconds from 0 to 120."
		end

		count += 1

		if count > 8 then
			return nil, "Use at most eight enemy pools."
		end

		local v4 = { SpawnDelay = 1, Enemies = {} }

		for k2, v5 in v2 do
			if k2 == "SpawnDelay" and finite(v5, 0.3, 120) then -- inferred equivalent call
				v4.SpawnDelay = v5
				continue
			end

			if k2 == "Paths" and paths(v5) then
				v4.Paths = paths(v5)
			elseif k2 == "AllPaths" and type(v5) == "boolean" then
				v4.AllPaths = v5
			elseif k2 ~= "Enemies" then
				return nil, "An enemy pool contains an unsupported setting."
			end
		end

		if type(v2.Enemies) ~= "table" then
			return nil, "Each pool needs an Enemies object."
		end

		local count2 = 0

		for k2, enemy in v2.Enemies do
			if type(k2) ~= "string" or #k2 == 0 or #k2 > 80 or type(enemy) ~= "table" then
				return nil, "Each enemy needs a content name and spawn settings."
			end

			count2 += 1

			if count2 > 12 then
				return nil, "Use at most twelve enemies per pool."
			end

			local v5 = { Interval = 2, MinInterval = 0.3, MaxHealth = 10000000 }

			for k3, v6 in enemy do
				local v7 = v[k3]

				if v7 and finite(v6, v7[1], v7[2]) then -- inferred equivalent call
					v5[k3] = v6
					continue
				end

				if k3 ~= "Paths" or not paths(v6) then
					return nil, "An enemy has an unsupported or out-of-range setting."
				end

				v5.Paths = paths(v6)
			end

			if (v5.MinInterval or 0.3) > (v5.MaxInterval or 120) or (v5.MinHealth or 1) > v5.MaxHealth then
				return nil, "Enemy minimums must not exceed maximums."
			end

			v4.Enemies[k2] = v5
		end

		if count2 == 0 then
			return nil, "An enemy pool cannot be empty."
		end

		result2[v3] = v4
	end

	if count == 0 or not result2[0] then
		return nil, "Enemy pools need an entry starting at second zero."
	end

	return result2, nil
end

function LegacyParameters.validate(p, data)
	if p == "force-loadout" and not LegacyParameters.loadout(data.loadout) then
		return "Choose one to nine distinct tower names separated by commas."
	end

	if p == "add-endless-mode" then
		local _, v2 = LegacyParameters.endless(data.endlessData)
		return v2
	end

	if p == "add-game-modifier" and data.name == "EndlessMode" then
		return "Use Start Endless Spawning to configure an enemy pool."
	end

	return nil
end

return LegacyParameters