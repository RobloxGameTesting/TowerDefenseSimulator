local v = {}

local function getQueue(p: string, p2: string)
	if not v[p] then
		v[p] = {}
	end

	local queue = v[p][p2]

	if not queue then
		queue = { items = {}, head = 1, tail = 0 }

		v[p][p2] = queue
	end

	return queue
end

local NetworkUtil = {}

function NetworkUtil.batch(p: string, p2: string, ...)
	local queue = getQueue(p, p2)

	queue.tail += 1
	queue.items[queue.tail] = { ... }
end

function NetworkUtil.count(p: string, p2: string)
	local v2 = v[p] and v[p][p2]

	if not v2 then
		return 0
	end

	local v3 = v2.tail - v2.head + 1
	return if v3 > 0 then v3 else 0
end

function NetworkUtil.flush(p: string, p2: string, p3: number?)
	local v2 = v[p] and v[p][p2]

	if not v2 then
		return
	end

	local v3 = v2.tail - v2.head + 1

	if v3 <= 0 then
		return
	end

	if p3 then
		v3 = math.min(p3, v3)
	end

	local v4 = v2.head + v3 - 1
	local result = {}

	for i = v2.head, v4 do
		result[i - v2.head + 1] = v2.items[i]
		v2.items[i] = nil
	end

	if v2.tail <= v4 then
		v[p][p2] = nil
		return result
	end

	v2.head = v4 + 1

	return result
end

return NetworkUtil