local StoryModeSerialization = {}
local function copyDeep(items)
	if typeof(items) ~= "table" then
		return items
	end

	local clone = table.clone(items)

	for k, item in items do
		clone[k] = copyDeep(item)
	end

	return clone
end

local function serializeChapterKey(value)
	if typeof(value) == "number" then
		return (tostring(value))
	end

	return value
end

local function deserializeChapterKey(value)
	if typeof(value) ~= "string" then
		return value
	end

	local v = tonumber(value)
	return if v == nil or v % 1 ~= 0 then value else v
end

local function transformChapterKeys(p, p2: string, callback)
	if typeof(p) ~= "table" then
		return p
	end

	local v = copyDeep(p)
	local v2 = p[p2]

	if typeof(v2) ~= "table" then
		return v
	end

	local v3 = {}

	for k, v4 in v2 do
		v3[callback(k)] = copyDeep(v4)
	end

	v[p2] = v3
	return v
end

function StoryModeSerialization.serialize(p)
	return transformChapterKeys(p, "Chapters", serializeChapterKey)
end

function StoryModeSerialization.deserialize(p)
	return transformChapterKeys(p, "Chapters", deserializeChapterKey)
end

function StoryModeSerialization.serializePartyAvailability(p)
	return transformChapterKeys(p, "chapters", serializeChapterKey)
end

function StoryModeSerialization.deserializePartyAvailability(p)
	return transformChapterKeys(p, "chapters", deserializeChapterKey)
end

return StoryModeSerialization