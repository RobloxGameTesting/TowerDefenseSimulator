local v = {
	t = { time = "h:mm A" },
	T = { time = "h:mm:ss A" },
	d = { date = "MM/DD/YYYY" },
	D = { date = "MMMM D, YYYY" },
	f = { date = "MMMM D, YYYY", time = "h:mm A", joiner = " at " },
	F = { date = "dddd, MMMM D, YYYY", time = "h:mm A", joiner = " at " },
	s = { date = "MM/DD/YYYY", time = "h:mm A", joiner = ", " },
	S = { date = "MM/DD/YYYY", time = "h:mm:ss A", joiner = ", " }
}

local Timestamps = {}

local function formatPart(dateTime, p: string, flag: boolean?) -- 2 equivalent calls inferred from this helper
	if flag then
		return (dateTime:FormatUniversalTime(p, "en-us"))
	end

	return (dateTime:FormatLocalTime(p, "en-us"))
end

local function formatAbsolute(p: number, data, flag: boolean?)
	local dateTime = DateTime.fromUnixTimestamp(p)
	local v2 = {}

	if data.date then
		table.insert(v2, formatPart(dateTime, data.date, flag)) -- inferred equivalent call
	end

	if data.time then
		table.insert(v2, formatPart(dateTime, data.time, flag)) -- inferred equivalent call
	end

	return table.concat(v2, data.joiner or "")
end

local function describeDuration(p: number)
	local v2 = math.round(p / 60)
	local v3 = math.round(p / 3600)
	local v4 = math.round(p / 86400)

	if p < 45 then
		return "a few seconds"
	end

	if p < 90 then
		return "a minute"
	end

	if v2 < 45 then
		return `{v2} minutes`
	end

	if v3 <= 1 then
		return "an hour"
	end

	if v3 < 22 then
		return `{v3} hours`
	end

	if v4 <= 1 then
		return "a day"
	end

	if v4 < 26 then
		return `{v4} days`
	end

	if v4 < 46 then
		return "a month"
	end

	if v4 < 320 then
		return `{math.round(v4 / 30.44)} months`
	end

	if v4 < 548 then
		return "a year"
	end

	return `{math.round(v4 / 365)} years`
end

local function formatRelative(p: number, p2: number) -- 1 equivalent call inferred from this helper
	local v2 = describeDuration(math.abs(p - p2))

	if p2 < p then
		return `in {v2}`
	end

	return `{v2} ago`
end

function Timestamps.now()
	return (math.floor((workspace:GetServerTimeNow())))
end

function Timestamps.format(p: number, value: string?, p2: number, flag: boolean?)
	if p < -17987443200 or p > 253402300799 then
		return nil
	end

	if value ~= "R" then
		return formatAbsolute(p, v[value or "f"] or v.f, flag)
	end

	return formatRelative(p, p2) -- inferred equivalent call
end

function Timestamps.resolve(value: string, p: number, flag: boolean?)
	if not string.find(value, "<t:", 1, true) then
		return value, false
	end

	local v2 = false
	return string.gsub(value, "(<t:(%-?%d+)(:?)(%a?)>)", function(p2: string, p3: string, p4: string, p5: string)
		local v3

		if (p4 == "") == (p5 == "") then
			v3 = tonumber(p3)
		end

		local formatted

		if v3 then
			formatted = Timestamps.format(v3, p5, p, flag)
		end

		if formatted and p5 == "R" then
			v2 = true
		end

		return formatted or p2
	end), v2
end

function Timestamps.resolveContent(value, p: number, flag: boolean?)
	if type(value) == "string" then
		return Timestamps.resolve(value, p, flag)
	end

	if type(value) ~= "table" then
		return value, false
	end

	local contents = value
	local v2 = false

	for k, item in value do
		local content, v3 = Timestamps.resolveContent(item, p, flag)
		v2 = v2 or v3

		if content == item then
			continue
		end

		if contents == value then
			contents = table.clone(value)
		end

		contents[k] = content
	end

	return contents, v2
end

return Timestamps