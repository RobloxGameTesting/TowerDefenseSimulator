local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local v = {}
local v2 = nil
local count = 0
local v3 = 0

local function snap(p: number) -- 1 equivalent call inferred from this helper
	local v4 = math.min(p, 1) - 1
	return v4 * 1.9 * v4 * v4 + 1 + v4 * 0.9 * v4
end

local function elapsed() -- 1 equivalent call inferred from this helper
	local v4 = v2

	if not (v4 and v4.IsPlaying) then
		return workspace:GetServerTimeNow()
	end

	local timePosition = v4.TimePosition

	if timePosition < v3 - 1 then
		count += 1
	end

	v3 = timePosition

	return count * v4.TimeLength + timePosition
end

local function advance(p: number) -- 1 equivalent call inferred from this helper
	local v4 = math.floor(p / 0.5)
	return v4 + snap((p - v4 * 0.5) / 0.18) -- inferred equivalent call
end

local function meshes(state, p): boolean
	if math.abs((state.axis:Dot(p.axis))) < 0.9 then
		return false
	end

	local vector = p.part.Position - state.part.Position
	local dot = vector:Dot(state.axis)

	if math.abs(dot) > (state.part.Size.Y + p.part.Size.Y) * 1.5 then
		return false
	end

	local midpointX = (state.part.Size.X + p.part.Size.X) / 2
	return math.abs((vector - state.axis * dot).Magnitude / midpointX - 1) < 0.2
end

local function paint(state, seed: number, axis: Vector3, p)
	p[state] = true

	local v4 = state.axis:Dot(axis) < 0 and -1 or 1
	state.step = 5 / (state.part.Size.X / 2) * 0.5 * seed * v4

	for _, v5 in v do
		if p[v5] or not meshes(state, v5) then
			continue
		end

		paint(v5, -seed, axis, p)
	end
end

local function rebuild()
	local v4 = {}

	for _, v5 in v do
		if not v4[v5] then
			paint(v5, v5.seed, v5.axis, v4)
		end
	end
end

if GameType:IsA("Lobby") then
	task.spawn(function()
		local cogSoundPart = workspace:WaitForChild("Lobby"):WaitForChild("CogSoundPart", 60)
		local v4

		if cogSoundPart then
			v4 = cogSoundPart:WaitForChild("Sound", 60)
		end

		v2 = v4
	end)
end

RunService.Heartbeat:Connect(function()
	if next(v) == nil then
		return
	end

	local v4 = advance(elapsed()) -- inferred equivalent call

	for _, v5 in v do
		local v6 = (v4 * v5.step + v5.offset) % 6.283185307179586
		v5.part.CFrame = v5.base * CFrame.Angles(0, v6, 0)
	end
end)

TagObserver("CogGear", function(part)
	if not part:IsA("BasePart") then
		return function() end
	end

	local v4 = math.floor(part.Position.X * 7 + part.Position.Y * 13 + part.Position.Z * 29)

	v[part] = {
		part = part,
		base = part.CFrame,
		axis = part.CFrame.UpVector,
		seed = v4 % 2 == 0 and 1 or -1,
		offset = v4 % 360 / 360 * 6.283185307179586,
		step = 0
	}

	rebuild()

	return function()
		v[part] = nil
		rebuild()
	end
end, { workspace })

return nil