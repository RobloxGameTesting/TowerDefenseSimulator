local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")

local class = {}
class.__index = class

function class.getAssetDigits(value)
	local v = nil

	if type(value) == "number" then
		if value <= 0 or value % 1 ~= 0 then
			return nil
		end

		v = string.format("%d", value)
	elseif type(value) == "string" then
		v = string.match(value, "^%s*(%d+)%s*$")
			or string.match(value, "^rbxassetid://(%d+)$")
			or string.match(value, "^https?://www%.roblox%.com/asset/%?id=(%d+)$")
			or string.match(value, "^https?://assetdelivery%.roblox%.com/v1/asset/%?id=(%d+)$")
	end

	return if v and not string.match(v, "^0+$") then v else nil
end

function class.normalizeId(p)
	local assetDigits = class.getAssetDigits(p)

	if assetDigits then
		return `rbxassetid://{assetDigits}`
	end

	return nil
end

function class.collectSoundIds(folder)
	local ids = {}
	local idSet = {}

	local function add(p) -- 2 equivalent calls inferred from this helper
		local id = class.normalizeId(p)

		if id and not idSet[id] then
			idSet[id] = true
			table.insert(ids, id)
		end
	end

	local function inspect(instance) -- 2 equivalent calls inferred from this helper
		if instance:IsA("Sound") then
			add(instance.SoundId) -- inferred equivalent call
		elseif instance:IsA("AudioPlayer") then
			add(instance.Asset) -- inferred equivalent call
		end
	end

	inspect(folder) -- inferred equivalent call

	for _, descendant in folder:GetDescendants() do
		inspect(descendant) -- inferred equivalent call
	end

	return ids
end

function class.new(preload)
	return (setmetatable({ _preload = preload, _state = {}, _queue = {}, _workerScheduled = false }, class))
end

function class:_run(list)
	local success, result = pcall(self._preload, list)

	if not success then
		warn(`[AudioPreloader] Preloading {#list} sounds failed: {result}`)
	end

	for _, item in list do
		self._state[item] = "done"
	end
end

function class:_scheduleWorker()
	if self._workerScheduled or #self._queue == 0 then
		return
	end

	self._workerScheduled = true

	task.defer(function()
		while #self._queue > 0 do
			local v = {}

			while #v < 8 and #self._queue > 0 do
				local v2 = table.remove(self._queue, 1)

				if self._state[v2] ~= "queued" then
					continue
				end

				self._state[v2] = "loading"
				table.insert(v, v2)
			end

			if #v > 0 then
				self:_run(v)
			end
		end

		self._workerScheduled = false
	end)
end

function class:queue(items)
	for _, item in items do
		local id = class.normalizeId(item)

		if not id or self._state[id] then
			continue
		end

		self._state[id] = "queued"
		table.insert(self._queue, id)
	end

	self:_scheduleWorker()
end

function class:isFinished(p): boolean
	local id = class.normalizeId(p)
	return id ~= nil and self._state[id] == "done"
end

function class:preloadAsync(items, p: number)
	local idSet = {}
	local ids = {}

	for _, item in items do
		local id = class.normalizeId(item)

		if not id or idSet[id] then
			continue
		end

		idSet[id] = true

		local v = self._state[id]

		if not (v == nil or v == "queued") then
			continue
		end

		self._state[id] = "loading"
		table.insert(ids, id)
	end

	for i = 1, #ids, 8 do
		local v = table.move(ids, i, math.min(i + 8 - 1, #ids), 1, {})
		task.spawn(self._run, self, v)
	end

	local v = os.clock() + math.max(p, 0)

	while true do
		local v2 = false

		for k in idSet do
			if self._state[k] ~= "done" then
				v2 = true
				break
			end
		end

		if not v2 then
			return true
		end

		if v <= os.clock() then
			return false
		end

		task.wait(0.05)
	end
end

local function preloadSounds(list)
	local v = table.create(#list)

	for _, item in list do
		local sound = Instance.new("Sound")
		sound.SoundId = item
		table.insert(v, sound)
	end

	local success, result = pcall(function()
		ContentProvider:PreloadAsync(v, function(p: string, p2)
			if p2 ~= Enum.AssetFetchStatus.Success and RunService:IsStudio() then
				warn(`[AudioPreloader] {p} did not load ({p2.Name})`)
			end
		end)
	end)

	for _, v2 in v do
		v2:Destroy()
	end

	if not success then
		error(result, 0)
	end
end

local function ignore(_) end

local new = class.new

if not RunService:IsClient() then
	preloadSounds = ignore
end

return new(preloadSounds)