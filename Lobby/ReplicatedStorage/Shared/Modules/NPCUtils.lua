local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local function resumeThread(state, thread: thread) -- 2 equivalent calls inferred from this helper
	local v, v2 = coroutine.resume(thread)

	if not v then
		warn("[NPC] coroutine resume failed for", state.Name, v2)
		state._threadCo = nil
		state._threadDelayRemaining = 0.1
	end
end

local function configureModelBasePart(part) -- 1 equivalent call inferred from this helper
	part.CanCollide = false

	if part.Transparency < 0.99 then
		part.CanQuery = true
	end
end

local function configureModelBaseParts(folder)
	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			configureModelBasePart(part) -- inferred equivalent call
		end
	end
end

local NPCUtils = {}

function NPCUtils.configureModelParts(p)
	configureModelBaseParts(p)

	task.defer(function()
		configureModelBaseParts(p)
	end)
end

function NPCUtils.getExtentsSize(folder, list)
	if not list then
		return folder:GetExtentsSize()
	end

	local pivot = folder:GetPivot()
	local v = Vector3.new(1, 1, 1) * 1e999
	local v2 = -v

	for _, part in folder:GetDescendants() do
		if not part:IsA("BasePart") or table.find(list, part.Name) then
			continue
		end

		local components, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13 = pivot:ToObjectSpace(part.CFrame):GetComponents()
		local halfSize = part.Size / 2
		local vector3 = Vector3.new(
			math.abs(v5) * halfSize.X + math.abs(v6) * halfSize.Y + math.abs(v7) * halfSize.Z,
			math.abs(v8) * halfSize.X + math.abs(v9) * halfSize.Y + math.abs(v10) * halfSize.Z,
			math.abs(v11) * halfSize.X + math.abs(v12) * halfSize.Y + math.abs(v13) * halfSize.Z
		)

		local vector3_2 = Vector3.new(components, v3, v4)

		v = v:Min(vector3_2 - vector3)
		v2 = v2:Max(vector3_2 + vector3)
	end

	return v2 - v
end

function NPCUtils.stepThread(state, p: number)
	if not state.ThreadFunction then
		return
	end

	state._threadDelayRemaining = (state._threadDelayRemaining or 0) - p
	local v = 16
	local flag = false

	while (state._threadDelayRemaining or 0) <= 0 and v > 0 do
		v -= 1

		local threadCo = state._threadCo

		if (threadCo and coroutine.status(threadCo) or "dead") == "suspended" then
			resumeThread(state, threadCo) -- inferred equivalent call
		else
			if flag then
				break
			end

			local thread = coroutine.create(function()
				local success, result = xpcall(state.ThreadFunction, debug.traceback, state)

				if not success then
					warn("[NPC] ThreadFunction error for", state.Name, result)
				end
			end)
			state._threadCo = thread
			TimescaleUtilities._registerNPCThread(thread, state)
			flag = true
			resumeThread(state, thread) -- inferred equivalent call

			if coroutine.status(thread) == "dead" then
				state._threadDelayRemaining = 0
			end
		end
	end

	if state._threadDelayRemaining < -p then
		state._threadDelayRemaining = -p
	end
end

return NPCUtils