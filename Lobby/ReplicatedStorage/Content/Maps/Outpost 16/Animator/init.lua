local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Events = script:WaitForChild("Events")

local v = {}
local v2 = nil

local modulesByName = {}

TagReplicator.hook("Outpost16", function(_, object)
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

	task.defer(function()
		update()
	end)
	object:GetStateChangedSignal("States"):Connect(update)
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

	local godCubeCycle = p.Environment:WaitForChild("GodCubeCycle")
	local track = godCubeCycle:WaitForChild("AnimationController"):LoadAnimation(godCubeCycle:WaitForChild("Animation"))

	local idleVFX = godCubeCycle:WaitForChild("IdleVFX")
	local vfx = godCubeCycle:WaitForChild("VFX")

	idleVFX.Parent = nil
	vfx.Parent = nil

	local function update()
		if flag or not (GameState.Replicator:Get("CutScenePlayed") or {}).NullNight1Cutscene1 then
			return
		end

		Lighting.ClockTime = 18.1
		godCubeCycle.Parent = p.Environment
		flag = true

		track:Play(0)

		idleVFX.Parent = godCubeCycle
		vfx.Parent = godCubeCycle

		for _, child in p.Environment.Rifts:GetChildren() do
			EmitterManager.manualEmit(child.Rift.Active)
			TimescaleUtilities.Delay(0.57, function()
				TweenService:Create(child.Path.SurfaceGui.ImageLabel, TweenInfo.new(1), {
					ImageTransparency = 0
				}):Play()

				for _, descendant in child.Rift.PortalActive:GetDescendants() do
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
	end

	object:Mark(GameState.Replicator:GetStateChangedSignal("GameStarted"):Connect(update))
	object:Mark(GameState.Replicator:GetStateChangedSignal("CutScenePlayed"):Connect(update))

	object:Mark(GameState.Replicator:GetStateChangedSignal("Wave"):Connect(function()
		local wave = GameState.Replicator:Get("Wave") or 0

		for _, v3 in modulesByName do
			if v3.waves and v3.waves[wave] then
				v3.waves[wave](p)
			end
		end
	end))

	v2 = p
end