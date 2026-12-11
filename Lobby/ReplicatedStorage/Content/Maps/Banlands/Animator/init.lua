game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

require(script.BlockArea)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Events = script:WaitForChild("Events")
local v = {}
local v2 = nil

local modulesByName = {}

TagReplicator.hook("Banlands", function(_, object)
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
		v3(p)
	end

	for _, moduleScript in Events:GetChildren() do
		local name = moduleScript.Name
		local module = require(moduleScript)
		modulesByName[name] = module
		modulesByName[moduleScript.Name].init(p)
	end

	local flag = false

	object:Mark(GameState.Replicator:GetStateChangedSignal("GameStarted"):Connect(function()
		if flag then
			return
		end

		flag = true

		for _, child in p.Environment.Rifts:GetChildren() do
			child.Active.Open:Play()

			EmitterManager.manualEmit(child.Active)
			TimescaleUtilities.Delay(0.57, function()
				child.Active.Loop:Play()

				for _, descendant in child.PortalActive:GetDescendants() do
					if descendant:IsA("ParticleEmitter") then
						descendant.Enabled = true
					end

					if not descendant:IsA("Light") then
						continue
					end

					local brightness = descendant.Brightness
					descendant.Brightness = 0
					descendant.Enabled = true

					TweenService:Create(
						descendant,
						TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Brightness = brightness }
					):Play()
				end
			end)
			TimescaleUtilities.Wait(0.3)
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