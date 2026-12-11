local HttpService = game:GetService("HttpService")

require(script.Parent.Types)
local Promise = require(script.Parent.Promise)
local Tables = require(script.Parent.Tables)
local dataStoreRetry = require(script.Parent.dataStoreRetry)

local function splitString(value: string, maxShardSize: number)
	local result = {}

	for i = 1, math.ceil(#value / maxShardSize) do
		local v = (i - 1) * maxShardSize + 1
		table.insert(result, (string.sub(value, v, v + maxShardSize - 1)))
	end

	return result
end

local Files = {}

function Files.isLargeFile(p): boolean
	return p.shard ~= nil
end

function Files.write(data)
	local jsonEncode = HttpService:JSONEncode(data.data)

	if #jsonEncode <= data.maxShardSize then
		return Promise.resolve({ data = data.data })
	end

	local v = splitString(HttpService:JSONEncode(buffer.fromstring(jsonEncode)), data.maxShardSize)

	local guid = HttpService:GenerateGUID(false)
	local file = {
		shard = guid,
		count = #v
	}

	local mapped = Tables.map(v, function(p, p2)
		local formatted = `{guid}-{p2}`
		return dataStoreRetry(function()
			return data.store:SetAsync(formatted, p, data.userIds)
		end)
	end)

	return Promise.all(mapped):andThenReturn(file):catch(function(p)
		return Promise.reject({ error = `Failed to write file: {p}`, file = file })
	end)
end

function Files.read(p)
	if p.file.shard == nil then
		return Promise.resolve(p.file.data)
	end

	local shard = p.file.shard
	assert(shard, "Shard ID missing from large file object")
	local count = p.file.count
	assert(count, "Shard count missing from large file object")

	local v = {}

	for i = 1, count do
		local formatted = `{shard}-{i}`
		table.insert(v, dataStoreRetry(function()
			return p.store:GetAsync(formatted)
		end))
	end

	return Promise.all(v):andThen(function(list)
		for i = 1, count do
			if list[i] == nil then
				return Promise.reject(`Missing shard {i} for file (shardId: {shard})`)
			end
		end

		local success, result = pcall(function()
			return HttpService:JSONDecode(table.concat(list))
		end)

		if not success then
			return Promise.reject(`Error decoding compressed file data (shardId: {shard}): {result}`)
		end

		if typeof(result) ~= "buffer" then
			return Promise.reject(`Expected buffer after first decode, got {typeof(result)} (shardId: {shard})`)
		end

		local success2, result2 = pcall(function()
			return HttpService:JSONDecode(buffer.tostring(result))
		end)

		if success2 then
			return result2
		end

		return Promise.reject(`Error decoding original file data (shardId: {shard}): {result2}`)
	end)
end

return Files