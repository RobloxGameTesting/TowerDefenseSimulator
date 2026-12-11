game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
game:GetService("TweenService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Map")
local v = nil
local modulesByName = {}

local function runEvent(p, ...)
	local v2 = modulesByName[p]

	if v2 then
		v2:start(...)
	end
end

local function cancelEvents()
	for _, v2 in modulesByName do
		v2:rewind()
	end
end

local v2 = {
	Easy = {
		{
			wave = 2,
			run = function()
				runEvent("TreeCorruption", 1)
				runEvent("SpreadCorruption", 5)
			end
		},
		{
			wave = 3,
			run = function()
				runEvent("TreeCorruption", 3)
				runEvent("SpreadCorruption", 15)
			end
		},
		{
			wave = 4,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 25)
			end
		},
		{
			wave = 5,
			run = function()
				runEvent("BeamSworm")
				runEvent("SpreadCorruption", 35)
				runEvent("TreeCorruption", 2)
			end
		},
		{
			wave = 6,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 50)
			end
		},
		{
			wave = 7,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 80)
			end
		},
		{
			wave = 8,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 90)
				runEvent("Time")
			end
		},
		{
			wave = 9,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 110)
				modulesByName.SpreadCorruption:spinModel(v.Car)
				runEvent("SphereGlobe")
			end
		},
		{
			wave = 10,
			run = function()
				modulesByName.SpreadCorruption:spinModel(v.Environment.BridgeMain)
				modulesByName.SpreadCorruption:spinModel(v.Environment.LightHouse)
				modulesByName.SpreadCorruption:corruptModel(v.House)
				runEvent("HouseCorruption")
				runEvent("TreeCorruption", #v.Trees:GetChildren())
				runEvent("SpreadCorruption", 200)
				runEvent("ThunderStorm")
			end
		}
	},
	Hard = {
		{
			wave = 2,
			run = function()
				runEvent("TreeCorruption", 1)
				runEvent("SpreadCorruption", 5)
			end
		},
		{
			wave = 3,
			run = function()
				runEvent("TreeCorruption", 3)
				runEvent("SpreadCorruption", 15)
			end
		},
		{
			wave = 4,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 20)
			end
		},
		{
			wave = 5,
			run = function()
				runEvent("BeamSworm")
				runEvent("SpreadCorruption", 35)
				runEvent("TreeCorruption", 2)
			end
		},
		{
			wave = 6,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 40)
			end
		},
		{
			wave = 7,
			run = function()
				runEvent("TreeCorruption", 1)
				runEvent("SpreadCorruption", 55)
			end
		},
		{
			wave = 8,
			run = function()
				runEvent("TreeCorruption", 3)
				runEvent("SpreadCorruption", 62)
			end
		},
		{
			wave = 9,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 70)
			end
		},
		{
			wave = 10,
			run = function()
				runEvent("BeamSworm")
				runEvent("SpreadCorruption", 78)
				runEvent("TreeCorruption", 2)
			end
		},
		{
			wave = 11,
			run = function()
				runEvent("SpreadCorruption", 80)
				runEvent("TreeCorruption", 3)
			end
		},
		{
			wave = 12,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 90)
			end
		},
		{
			wave = 13,
			run = function()
				runEvent("TreeCorruption", 4)
				runEvent("SpreadCorruption", 98)
				runEvent("Time")
			end
		},
		{
			wave = 14,
			run = function()
				runEvent("TreeCorruption", 2)
				runEvent("SpreadCorruption", 110)
				modulesByName.SpreadCorruption:spinModel(v.Car)
				runEvent("SphereGlobe")
			end
		},
		{
			wave = 15,
			run = function()
				modulesByName.SpreadCorruption:spinModel(v.Environment.BridgeMain)
				modulesByName.SpreadCorruption:spinModel(v.Environment.LightHouse)
				modulesByName.SpreadCorruption:corruptModel(v.House)
				runEvent("HouseCorruption")
				runEvent("TreeCorruption", #v.Trees:GetChildren())
				runEvent("SpreadCorruption", 200)
				runEvent("ThunderStorm")
			end
		}
	}
}

local function onWaveChange(p, p2) -- 1 equivalent call inferred from this helper
	local difficulty = GameState.Difficulty or "Easy"

	for _, v3 in v2[difficulty] do
		if p ~= v3.wave then
			continue
		end

		task.spawn(v3.run)

		if not p2 then
			break
		end
	end
end

return function(map, maid)
	v = map

	for _, moduleScript in script.Events:GetChildren() do
		local module = require(moduleScript)
		module.map = map
		module.maid = maid

		if module.init then
			module:init()
		end

		modulesByName[moduleScript.Name] = module
	end

	maid:Mark(channel:On("TransitionScene", onWaveChange))
	maid:Mark(channel:On("ResetMap", cancelEvents))
	maid:Mark(channel:On("DestroyMap", function()
		local v3 = GameState.Difficulty == "Easy" and 10 or 15

		modulesByName.SpreadCorruption:spinModel(v.Car)
		runEvent("SphereGlobe")
		modulesByName.SpreadCorruption:corruptEverything()
		onWaveChange(v3)
		modulesByName.SpreadCorruption.started = false
	end))

	local wave = GameState.Wave

	if wave and wave > 0 then
		for i = 1, wave do
			onWaveChange(i, true) -- inferred equivalent call
		end
	end
end