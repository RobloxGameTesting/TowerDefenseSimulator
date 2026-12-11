local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Events = require(ReplicatedStorage.Shared.Data.Events)

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

local v = {}
local v2 = {}

local Christmas = {}
Christmas.__index = Christmas

local function intro(p)
	local tweenInfo = TweenInfo.new(2)

	TweenService:Create(p.Model.Lock.Tombstone, tweenInfo, {
		Position = p.Model.Lock.Tombstone.Position - Vector3.new(0, 4, 0)
	}):Play()

	TweenService:Create(p.Model.Lock.Lock, tweenInfo, {
		Position = p.Model.Lock.Lock.Position - Vector3.new(0, 4, 0)
	}):Play()

	p.Model.Lock.Tombstone.Sink:Play()
	p.Model.Lock.Tombstone.Dirt.Enabled = true

	task.wait(tweenInfo.Time)
end

local function unlock(player)
	local v3 = {}
	local v4 = {}
	v3.WorldPosition = player.Model.PrimaryPart.Position + Vector3.new(0, 30, 0)
	v3.WorldAxis = Vector3.new(0, 0, 1)

	v4.WorldPosition = player.Model.PrimaryPart.Position
	v4.WorldAxis = Vector3.new(0, 0, 1)

	local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
	local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
	local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

	local v5 = LightningBolt.new(v3, v4, 14)
	v5.Color = Color3.new(64 / 255, 1, 0.8)
	v5.PulseSpeed = 20
	v5.Frequency = 2
	v5.AnimationSpeed = 20

	Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
	wait(0.2)
	v5:DestroyDissipate()
	EmitterManager.Emit("EnergyExplosion", player.Model.PrimaryPart.CFrame, 5)

	player.Model.Statue.Transparency = 1
	player.Model.Statue.Break:Play()
	player.Model.Statue.StoneParticle:Emit(50)

	player.Model.Lock:Destroy()
	player.Model.SnowGlobe.GlobeLayerInside:Destroy()
	player.Model.SnowGlobe.GlobeLayerOutside:Destroy()

	for _, emitter in pairs(player.Model.GroundDebris:GetDescendants()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount") or 1

		if emitCount then
			emitter:Emit(emitCount)
		end
	end

	player.Character.Parent = player.Model
end

local function countDown(k, p: number)
	local lock = k.Model:FindFirstChild("Lock")
	local counter = lock and lock:FindFirstChild("Counter", true)

	if not counter then
		return
	end

	counter.Text = `Days: {math.floor(p / 86400)}, Hours: {math.floor(p / 3600 % 24)}\nMinutes: {math.floor(p / 60 % 60)}, Seconds: {math.floor(p % 60)}`
end

local function waitUntilInDistance(primaryPart, p: number, _: number?) -- 1 equivalent call inferred from this helper
	return Promise.new(function(callback, _, callback2)
		local heartbeatConnection = nil

		local v3 = LocalPlayer.Character

		local characterAddedConnection = LocalPlayer.CharacterAdded:Connect(function(character)
			v3 = character
		end)

		heartbeatConnection = RunService.Heartbeat:Connect(function()
			if not (v3 and v3.PrimaryPart) then
				return
			end

			if (v3.PrimaryPart.Position - primaryPart.Position).Magnitude <= p then
				characterAddedConnection:Disconnect()
				heartbeatConnection:Disconnect()

				callback()
			end
		end)

		callback2(function()
			characterAddedConnection:Disconnect()
			heartbeatConnection:Disconnect()
		end)
	end)
end

function Christmas.new(instance)
	local mode = instance:GetAttribute("Mode") or ""

	local event = mode == "winter" and "Christmas2023" or mode

	local object = setmetatable({
		Maid = Maid.new(),
		Model = instance,
		Level = 0,
		Character = instance:WaitForChild("Character"),
		Enabled = false,
		Event = event
	}, Christmas)

	if object:init() then
		v2[object] = instance
	end

	return object
end

function Christmas:init()
	local interaction = self.Model:WaitForChild("Interaction")

	self.Interaction = interaction

	interaction.Enabled = false
	interaction:GetPropertyChangedSignal("Enabled"):Connect(function()
		if interaction.Enabled ~= self.Enabled then
			interaction.Enabled = self.Enabled
		end
	end)

	self.Character.Parent = nil
	self.Model.Statue.Transparency = 0
	self.Interaction.Enabled = false

	return self
end

function Christmas:Destroy()
	v2[self] = nil
	v[self] = nil

	self.Maid:Destroy()
end

task.spawn(function()
	while true do
		for k in v2 do
			if v[k] then
				continue
			end

			local event = k.Event
			local event2 = Events.getEvent(event)

			if not event2 then
				continue
			end

			local v3 = event2.starts.UnixTimestamp - workspace:GetServerTimeNow()
			countDown(k, math.max(0, v3))

			if v3 > 0 then
				continue
			end

			local lock = k.Model:FindFirstChild("Lock")
			local countdown = lock and lock:FindFirstChild("Countdown", true)

			if countdown then
				countdown:Destroy()
			end

			if not Events.isActive(k.Event) then
				continue
			end

			v[k] = true

			local primaryPart = k.Model.PrimaryPart
			local _level = k.Level or 0
			local v4 = k
			waitUntilInDistance(primaryPart, 30):andThen(function() -- inferred equivalent call
				intro(v4)
				unlock(v4)

				v4.Enabled = true
				v4.Interaction.Enabled = true
			end)
		end

		RunService.Heartbeat:Wait()
	end
end)

return Christmas