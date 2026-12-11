local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local channel = Network.Channel("Map")

local modulesByName = { SpreadCorruption = nil, Time = nil, ThunderStorm = nil, Rain = nil }

local function runEvent(p, ...)
	local v = modulesByName[p]

	if v then
		v:start(...)
	end
end

local function cancelEvents()
	for _, v in modulesByName do
		v:rewind()
	end
end

local v = {
	{
		wave = 2,
		run = function()
			runEvent("Explosion")
			runEvent("SpreadCorruption", 5)
		end
	},
	{
		wave = 3,
		run = function()
			runEvent("SpreadCorruption", 15)
		end
	},
	{
		wave = 4,
		run = function()
			runEvent("Explosion")
			runEvent("SpreadCorruption", 25)
		end
	},
	{
		wave = 5,
		run = function()
			runEvent("Explosion")
			runEvent("SpreadCorruption", 35)
		end
	},
	{
		wave = 6,
		run = function()
			runEvent("Explosion")
			runEvent("SpreadCorruption", 50)
			runEvent("Rain")
		end
	},
	{
		wave = 7,
		run = function()
			runEvent("BeamSworm")
			runEvent("Explosion")
			runEvent("SpreadCorruption", 80)
			runEvent("ThunderStorm")
		end
	},
	{
		wave = 8,
		run = function()
			runEvent("SphereGlobe")
			runEvent("SpreadCorruption", 90)
			runEvent("Time")
		end
	},
	{
		wave = 9,
		run = function()
			runEvent("Explosion")
			TimescaleUtilities.Wait(1)
			runEvent("Explosion")
			TimescaleUtilities.Wait(1)

			runEvent("SpreadCorruption", 110)
		end
	},
	{
		wave = 10,
		run = function()
			for _ = 1, 5 do
				runEvent("Explosion")
				TimescaleUtilities.Wait(0.03)
			end

			runEvent("SpreadCorruption", 200)
		end
	}
}

local function onWaveChange(p, p2) -- 1 equivalent call inferred from this helper
	for _, v2 in v do
		if p ~= v2.wave then
			continue
		end

		task.spawn(v2.run)

		if not p2 then
			break
		end
	end
end

return function(map, maid)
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
		modulesByName.SpreadCorruption:corruptEverything()
		onWaveChange(10)
		modulesByName.SpreadCorruption.started = false
	end))

	local wave = GameState.Wave

	if wave and wave > 0 then
		for i = 1, wave do
			onWaveChange(i, true) -- inferred equivalent call
		end
	end
end