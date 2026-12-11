local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)

local modulesByName = {}
local v = {}
local v2 = nil

for _, moduleScript in script:WaitForChild("Events"):GetChildren() do
	local name = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name] = module
end

TagReplicator.hook("Blind Faith", function(_, object)
	local function update()
		for k, v3 in object:WaitForState("States") do
			if v3 then
				if modulesByName[k].run then
					if not v[k] then
						modulesByName[k].run(v2)
						v[k] = modulesByName[k].cleanup
					end
				else
					v[k] = modulesByName[k].cleanup
				end
			elseif v[k] then
				v[k](v2)
				v[k] = nil
			end
		end
	end

	object:GetStateChangedSignal("States"):Connect(update)
	task.defer(update)
end)

return function(p, object)
	for _, v3 in v do
		v3(p, object)
	end

	for _, v3 in modulesByName do
		v3.init(p, object)
	end

	object:Mark(RunService.Heartbeat:Connect(function(dt)
		local v3 = dt * GameState.TimeScale

		if Lighting:FindFirstChild("Sky") then
			local sky = Lighting:WaitForChild("Sky")
			sky.SkyboxOrientation += Vector3.new(0, v3 * 5, 0)
		end
	end))

	object:Mark(GameState.Replicator:GetStateChangedSignal("Wave"):Connect(function()
		local wave = GameState.Replicator:Get("Wave") or 0

		for _, v3 in modulesByName do
			if v3.onWave then
				v3.onWave(p, wave)
			end

			if v3.waves and v3.waves[wave] then
				v3.waves[wave](p)
			end
		end
	end))

	v2 = p
end