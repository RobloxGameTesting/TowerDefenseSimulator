local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local LiveEventPresentation = require(ReplicatedStorage.Client.Modules.LiveEventPresentation)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local function finite(value): boolean -- 2 equivalent calls inferred from this helper
	return type(value) == "number" and value == value and math.abs(value) < 1e999
end

local function isDescriptor(value, data)
	local v

	if type(data) == "table" and type(value) == "string" and data.id == value and type(data.kind) == "string" then
		v = finite(data.startsAt) -- inferred equivalent call

		if v then
			v = finite(data.expiresAt) -- inferred equivalent call

			if v then
				if data.expiresAt > data.startsAt then
					return type(data.data) == "table"
				end

				return false
			end
		end
	else
		return false
	end

	return v
end

TagReplicator.hook("LiveEventEffects", function(_, object)
	local v = { Maid = Maid.new() }
	local v2 = {}
	local set = {}

	local function remove(k) -- 3 equivalent calls inferred from this helper
		local v3 = v2[k]

		if v3 then
			v2[k] = nil
			local success, result = pcall(v3.cleanup)

			if not success then
				warn(`Live event cleanup failed: {result}`)
			end
		end
	end

	function v:Destroy()
		if not self.Maid then
			return
		end

		for k in v2 do
			remove(k) -- inferred equivalent call
		end

		self.Maid:Sweep()
		self.Maid = nil
	end

	local function reconcile(effects)
		local v3 = type(effects) ~= "table" and {} or effects
		local serverTimeNow = workspace:GetServerTimeNow()

		for k, v4 in v2 do
			local v5 = v3[k]

			if not (not isDescriptor(k, v5) or v5.startsAt ~= v4.descriptor.startsAt or v5.kind ~= v4.descriptor.kind or v5.expiresAt ~= v4.descriptor.expiresAt or v5.expiresAt <= serverTimeNow) then
				continue
			end

			remove(k) -- inferred equivalent call
		end

		for k, descriptor in v3 do
			if v2[k] then
				continue
			end

			if isDescriptor(k, descriptor) then
				if not (descriptor.expiresAt <= serverTimeNow) then
					local success, result = pcall(LiveEventPresentation.start, descriptor)

					if success then
						v2[k] = { descriptor = descriptor, cleanup = result }
					else
						warn(`Live event presentation failed ({descriptor.kind}): {result}`)
					end
				end
			elseif not set[k] then
				set[k] = true
				warn(`Live event effect {tostring(k)} was ignored: its descriptor is malformed.`)
			end
		end
	end

	v.Maid:Mark(object:GetStateChangedSignal("Effects"):Connect(reconcile))
	v.Maid:Mark(RunService.Heartbeat:Connect(function()
		local serverTimeNow = workspace:GetServerTimeNow()

		for k, v3 in v2 do
			if v3.descriptor.expiresAt <= serverTimeNow then
				remove(k) -- inferred equivalent call
			end
		end
	end))

	reconcile(object:Get("Effects"))
	return v
end)

return {}