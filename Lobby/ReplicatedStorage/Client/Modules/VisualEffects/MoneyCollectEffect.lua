local RunService = game:GetService("RunService")

local MoneyCollectEffect = {}

local v = {}

local function bezier(p, p2, p3, p4) -- 1 equivalent call inferred from this helper
	return (1 - p4) ^ 2 * p + 2 * (1 - p4) * p4 * p2 + p4 ^ 2 * p3
end

local function updateState(k, state, p: number)
	state.elapsed = math.min(state.elapsed + p, state.duration)

	local v2 = state.elapsed / state.duration
	local v3 = bezier(state.p0, state.p1, state.p2, v2) -- inferred equivalent call

	local cframe = CFrame.new(v3)

	if state.onUpdate then
		cframe *= state.onUpdate(k, v3, v2, p)
	end

	return v3, cframe
end

local function step(dt: number)
	local v2 = {}
	local v3 = {}

	for k, v4 in pairs(v) do
		local v5, v6 = updateState(k, v4, dt)

		if v4.elapsed >= v4.duration then
			v[k] = nil

			if v4.onFinished then
				task.spawn(function()
					v4.onFinished(k, v5)

					if k then
						k:Destroy()
					end
				end)
			else
				k:Destroy()
			end
		else
			table.insert(v2, k)
			table.insert(v3, v6)
		end
	end

	workspace:BulkMoveTo(v2, v3)
end

RunService.RenderStepped:Connect(function(dt)
	if not next(v) then
		return
	end

	step(dt)
end)

function MoneyCollectEffect.createHandler(data)
	local part = data.part

	return {
		play = function(vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3)
			v[part] = {
				elapsed = 0,
				duration = data.duration,
				p0 = vector3,
				p1 = vector3_2,
				p2 = vector3_3,
				onFinished = data.onFinished,
				onUpdate = data.onUpdate
			}

			part.Parent = workspace.Trash
		end,
		cleanup = function()
			if part then
				v[part] = nil
				part:Destroy()
				part = nil
			end
		end
	}
end

return MoneyCollectEffect