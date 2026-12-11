local v = {}
local flag = false
local flag2 = false
local preSimulationConnection = nil

local function snapshot() -- 3 equivalent calls inferred from this helper
	local result = {}

	for k in v do
		table.insert(result, k)
	end

	return result
end

local function bindCameraOutput(object)
	if flag2 then
		return
	end

	flag2 = true
	object:BindToRenderStep("MoonliteV3.CameraOutput", Enum.RenderPriority.Last.Value, function()
		local result = snapshot() -- inferred equivalent call

		for _, v2 in result do
			if v[v2] then
				v2:_FinalizeCamera()
			end
		end
	end)
end

local Scheduler = {}

function Scheduler.Add(p)
	if v[p] then
		return
	end

	local RunService = game:GetService("RunService")
	assert(not RunService:IsRunning() or RunService:IsClient(), "Server playback must use ManualStep")

	v[p] = true

	if p.Options.FinalizeCamera and not flag2 then
		flag2 = true
		RunService:BindToRenderStep("MoonliteV3.CameraOutput", Enum.RenderPriority.Last.Value, function()
			local result = snapshot() -- inferred equivalent call

			for _, v2 in result do
				if v[v2] then
					v2:_FinalizeCamera()
				end
			end
		end)
	end

	if flag then
		return
	end

	flag = true
	RunService:BindToRenderStep("MoonliteV3.Playback", Enum.RenderPriority.Camera.Value - 1, function()
		local result = snapshot() -- inferred equivalent call

		for _, v2 in result do
			if v[v2] then
				v2:_Tick()
			end
		end
	end)
	preSimulationConnection = RunService.PreSimulation:Connect(function()
		for k in v do
			k:_Neutralize()
		end
	end)
end

function Scheduler.Remove(p)
	v[p] = nil

	if flag2 then
		local v2 = false

		for k in v do
			if k.Options.FinalizeCamera then
				v2 = true
				break
			end
		end

		if not v2 then
			local RunService = game:GetService("RunService")
			RunService:UnbindFromRenderStep("MoonliteV3.CameraOutput")
			flag2 = false
		end
	end

	if next(v) ~= nil or not flag then
		return
	end

	local RunService = game:GetService("RunService")
	RunService:UnbindFromRenderStep("MoonliteV3.Playback")

	if preSimulationConnection then
		preSimulationConnection:Disconnect()
		preSimulationConnection = nil
	end

	flag = false
end

function Scheduler.Count()
	local count = 0

	for _ in v do
		count += 1
	end

	return count
end

return Scheduler