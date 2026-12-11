local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local TimeDilation = require(ReplicatedStorage.Shared.Modules.TimeDilation)

local isClient = RunService:IsClient()

local TimeField = {}

local v = {}
local v2 = {}
local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local v3 = 0
local heartbeatConnection = nil
local v4 = nil

local function runRefreshers() -- 3 equivalent calls inferred from this helper
	for _, callback in v2 do
		task.spawn(callback)
	end
end

local function syncRefreshLoop()
	if v3 > 0 then
		if heartbeatConnection == nil and isClient and #v2 > 0 then
			local total = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt

				if total >= 0.15 then
					total = 0
					runRefreshers() -- inferred equivalent call
				end
			end)
		end
	elseif heartbeatConnection then
		heartbeatConnection:Disconnect()
		heartbeatConnection = nil
		runRefreshers() -- inferred equivalent call
	end
end

function TimeField.setField(p, p2)
	local v5 = v[p] ~= nil
	v[p] = p2

	if p2 == nil or v5 then
		if p2 == nil and v5 then
			v3 -= 1
			syncRefreshLoop()
		end
	else
		v3 += 1
		syncRefreshLoop()
	end
end

function TimeField.hasFields(): boolean
	return v3 > 0
end

function TimeField.clear()
	table.clear(v)
	v3 = 0
	syncRefreshLoop()
end

function TimeField.onRefresh(callback)
	table.insert(v2, callback)
	syncRefreshLoop()
end

function TimeField.setImmunityCheck(callback)
	v4 = callback
	table.clear(object)
end

function TimeField.setStatusImmunity(p, flag: boolean)
	if (object2[p] == true) == flag then
		return
	end

	object2[p] = flag and true or nil

	if v3 > 0 then
		runRefreshers() -- inferred equivalent call
	end
end

local function immunityOf(model)
	local v5 = v4

	local v6 = "None"

	if not model:IsA("Model") then
		model = model:FindFirstAncestorOfClass("Model")
	end

	while model ~= nil do
		if v5 and (object[model] or v5(model)) then
			object[model] = true
			return "All"
		end

		v6 = object2[model] and "Slow" or v6

		model = model:FindFirstAncestorOfClass("Model")
	end

	return v6
end

local function toCandidate(id, data) -- 3 equivalent calls inferred from this helper
	return {
		level = data.level,
		placedAt = data.placedAt,
		scale = data.scale,
		affectsAbilities = false,
		affectsUnitCooldowns = true,
		id = id
	}
end

function TimeField.scaleAt(vector3: Vector3, flag: boolean?)
	if v3 == 0 then
		return 1
	end

	local v5 = nil
	local v6 = nil
	local v7 = nil

	for k, v8 in v do
		if flag and TimeDilation.slows(v8.scale) then
			continue
		end

		local v9 = vector3.X - v8.position.X
		local v10 = vector3.Z - v8.position.Z

		if not (math.sqrt(v9 * v9 + v10 * v10) <= v8.range) then
			continue
		end

		if not (math.abs(vector3.Y - v8.position.Y) <= v8.height) then
			continue
		end

		if v5 == nil then
			v7 = k
			v5 = v8
		else
			v6 = v6 == nil and { toCandidate(v7, v5) } or v6 -- inferred equivalent call

			table.insert(v6, toCandidate(k, v8)) -- inferred equivalent call
		end
	end

	if v6 == nil then
		if v5 == nil then
			return 1
		end

		return TimeDilation.sanitizeScale(v5.scale)
	else
		local winner = TimeDilation.pickWinner(v6)

		if winner == nil then
			return 1
		end

		return TimeDilation.sanitizeScale(winner.scale)
	end
end

function TimeField.consumableScaleAt(vector3: Vector3)
	if v3 == 0 then
		return 1
	end

	local v5 = nil

	for k, v6 in v do
		if v6.affectsConsumables ~= true then
			continue
		end

		local v7 = vector3.X - v6.position.X
		local v8 = vector3.Z - v6.position.Z

		if not (math.sqrt(v7 * v7 + v8 * v8) <= v6.range) then
			continue
		end

		if not (math.abs(vector3.Y - v6.position.Y) <= v6.height) then
			continue
		end

		v5 = v5 == nil and {} or v5

		table.insert(v5, toCandidate(k, v6)) -- inferred equivalent call
	end

	if v5 == nil then
		return 1
	end

	local winner = TimeDilation.pickWinner(v5)

	if winner == nil then
		return 1
	end

	return TimeDilation.sanitizeScale(winner.scale)
end

function TimeField:shiftCountdown(endTime: number, p: number, p2: number, p3: number)
	if self.endTime ~= endTime then
		self.endTime = endTime
		self.pending = 0
		self.elapsed = 0
	end

	self.pending += p2 * (1 - TimeDilation.sanitizeScale(p3))
	self.elapsed += p2

	local endTime2 = endTime + self.pending

	if endTime2 <= p or self.elapsed < 0.25 or math.abs(self.pending) < 0.05 then
		return endTime2, false
	end

	self.endTime = endTime2
	self.pending = 0
	self.elapsed = 0
	return endTime2, true
end

function TimeField.scaleFor(instance)
	if v3 == 0 or instance == nil then
		return 1
	end

	local v5

	if instance:IsA("BasePart") then
		v5 = instance.Position
	elseif instance:IsA("Attachment") then
		v5 = instance.WorldPosition
	else
		if not instance:IsA("Model") then
			return 1
		end

		local primaryPart = instance.PrimaryPart

		if primaryPart then
			v5 = primaryPart.Position
		else
			v5 = instance:GetPivot().Position
		end
	end

	local scaleAt = TimeField.scaleAt(v5)

	if scaleAt == 1 then
		return 1
	end

	local v6 = immunityOf(instance)

	if v6 == "All" then
		return 1
	end

	if v6 == "Slow" and TimeDilation.slows(scaleAt) then
		return TimeField.scaleAt(v5, true)
	end

	return scaleAt
end

local function sampleCount(p: number, value: number?) -- 2 equivalent calls inferred from this helper
	return (math.clamp(math.max(value or 32, (math.ceil(p / 0.05))), 1, 256))
end

function TimeField.dilatedDuration(p: number, callback, value: number?)
	if v3 == 0 or p ~= p or p <= 0 then
		return p
	end

	local count = sampleCount(p, value) -- inferred equivalent call
	local total = 0

	for i = 1, count do
		total += 1 / TimeField.scaleAt(callback((i - 0.5) / count))
	end

	return p * total / count
end

function TimeField.timeMap(p: number, callback, value: number?)
	if v3 == 0 or p ~= p or p <= 0 then
		return nil
	end

	local count = sampleCount(p, value) -- inferred equivalent call
	local v5 = table.create(count + 1, 0)
	local total = 0
	local v6 = false

	for i = 1, count do
		local scaleAt = TimeField.scaleAt(callback((i - 0.5) / count))
		v6 = scaleAt ~= 1 or v6
		total += 1 / scaleAt
		v5[i + 1] = total
	end

	if not v6 then
		return nil
	end

	local v7 = p / count
	return function(p2: number)
		local v8 = math.clamp(p2 / v7, 0, count)
		local v9 = math.min(math.floor(v8), count - 1)
		local v10 = v5[v9 + 1]
		return v7 * (v10 + (v5[v9 + 2] - v10) * (v8 - v9))
	end
end

return TimeField