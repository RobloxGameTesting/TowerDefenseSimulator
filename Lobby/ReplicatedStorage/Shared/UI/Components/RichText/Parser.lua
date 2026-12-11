local function merge(p, ...)
	local v = { ... }

	for i = 1, select("#", ...) do
		local v2 = v[i]

		if not v2 then
			continue
		end

		if type(v2) ~= "table" then
			error("Attempt to merge non table")
		end

		for k, v3 in pairs(v2) do
			p[k] = v3
		end
	end

	return p
end

local Parser = {}
function Parser.parseArgs(value)
	local args = {}

	string.gsub(value, "(%w+)=([\"'])(.-)%2", function(p, _, p2)
		args[p] = p2
	end)

	return args
end

function Parser.parseXml(value)
	local v = {}
	local v2 = 1
	local v3 = { v }

	while true do
		local v4, v5, v6, label, v7, v8 = string.find(value, "<(/?)([%w:]+)(.-)(/?)>", v2)

		if not v4 then
			break
		end

		local v9 = string.sub(value, v2, v4 - 1)

		if not string.find(v9, "^%s*$") then
			table.insert(v, v9)
		end

		if v8 == "/" then
			table.insert(v, { label = label, xarg = Parser.parseArgs(v7), empty = 1 })
		elseif v6 == "" then
			v = { label = label, xarg = Parser.parseArgs(v7) }
			table.insert(v3, v)
		else
			local v10 = table.remove(v3)
			v = v3[#v3]

			if #v3 < 1 then
				return error("nothing to close with " .. label)
			end

			if v10.label ~= label then
				return error("trying to close " .. v10.label .. " with " .. label)
			end

			table.insert(v, v10)
		end

		v2 = v5 + 1
	end

	local v4 = string.sub(value, v2)

	if not string.find(v4, "^%s*$") then
		table.insert(v3[#v3], v4)
	end

	if #v3 > 1 then
		error("unclosed " .. v3[#v3].label)
	end

	return v3[1]
end

function Parser.parseTags(p)
	local xml = Parser.parseXml(p)
	local function readTagRecursive(list, options, options2)
		local v = merge({}, options2 or {})
		local tagRecursive = options or {}

		if not list.label then
			return tagRecursive
		end

		local v2 = v[list.label] or {}
		v[list.label] = merge({}, v2, list.xarg)

		for _, item in ipairs(list) do
			if type(item) == "table" then
				readTagRecursive(item, tagRecursive, v)
			else
				for i = 1, #item do
					table.insert(tagRecursive, { char = item:sub(i, i), effects = merge({}, v) })
				end
			end
		end

		return tagRecursive
	end

	local tags = {}

	for _, word in ipairs(xml) do
		if type(word) == "table" then
			for _, v in ipairs((readTagRecursive(word))) do
				table.insert(tags, v)
			end
		else
			table.insert(tags, { word = word, effects = {} })
		end
	end

	return tags
end

local function deepCompare(effects, items): boolean
	if type(effects) ~= "table" or type(items) ~= "table" then
		return effects == items
	end

	for k, item in pairs(effects) do
		if not deepCompare(item, items[k]) then
			return false
		end
	end

	for k, item in pairs(items) do
		if not deepCompare(item, effects[k]) then
			return false
		end
	end

	return true
end

function Parser.parseEffects(p)
	local tags = Parser.parseTags(p)

	local effects = {}
	local effects2 = {}
	local words = {}

	local function pushEffect() -- 2 equivalent calls inferred from this helper
		if #words > 0 then
			table.insert(effects, { word = table.concat(words), effects = effects2 })

			table.clear(words)
		end
	end

	for _, tag in ipairs(tags) do
		if not deepCompare(tag.effects, effects2) then
			pushEffect() -- inferred equivalent call
			words = {}
			effects2 = tag.effects
		end

		local word = tag.word or tag.char
		table.insert(words, word)
	end

	pushEffect() -- inferred equivalent call
	return effects
end

return Parser