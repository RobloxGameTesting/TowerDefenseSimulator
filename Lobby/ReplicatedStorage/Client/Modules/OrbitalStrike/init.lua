local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Cataclysm = require(script.Cataclysm)
local Config = require(ReplicatedStorage.Shared.Modules.OrbitalStrike.Config)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Shared.Modules.OrbitalStrike.Message)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local Shockwave = require(script.Shockwave)
local Sounds = require(ReplicatedStorage.Shared.Data.Sounds)
local StrikeField = require(script.StrikeField)
local StrikeGeometry = require(script.StrikeGeometry)

local StudsPerBlock = Config.StudsPerBlock

local OrbitalStrike = {}
OrbitalStrike.__index = OrbitalStrike

local function shakeAmount(frontPassedAt: number, magnitude: number, p: number, object)
	local v = 0

	if frontPassedAt < 4 then
		local v2 = frontPassedAt / 4
		v = v2 * 0.4 * v2
	elseif frontPassedAt < 36 then
		local v2 = (frontPassedAt - 4) / 32
		v = v2 * 2 * v2 * v2 + 0.3
	end

	if Config.DetonateSeconds <= frontPassedAt then
		v += math.exp(-(frontPassedAt - Config.DetonateSeconds) * 0.7) * 10
	end

	if frontPassedAt >= 36 then
		local v2 = (frontPassedAt - 36 - 2.5) * 80

		if not object.frontPassedAt and magnitude - p <= v2 then
			object.frontPassedAt = frontPassedAt
		end

		if object.frontPassedAt then
			v += math.exp(-(frontPassedAt - object.frontPassedAt) * 1.6) * 5
		end
	end

	return v * math.clamp(1.2 / (magnitude / 60 + 1), 0, 1)
end

local function playShootSound(object, position: Vector3, p: number)
	local sound = Sounds[Config.ShootSound]

	if not sound then
		return nil
	end

	local attachment = Instance.new("Attachment")
	attachment.Position = position
	attachment.Parent = workspace.Terrain
	object:Mark(attachment)

	local sound2 = Instance.new("Sound")
	sound2.SoundId = `rbxassetid://{sound.Properties.SoundId}`
	sound2.Volume = sound.Properties.Volume or 1
	sound2.RollOffMode = Enum.RollOffMode.InverseTapered
	sound2.RollOffMinDistance = Config.ShootSoundMinDistance
	sound2.RollOffMaxDistance = Config.ShootSoundMaxDistance
	sound2.SoundGroup = SoundService:FindFirstChild("Towers")
	sound2.Parent = attachment
	sound2.TimePosition = math.max(p, 0)
	sound2:Play()
	return sound2
end

function OrbitalStrike.new(play, onFinished)
	local maid = Maid.new()
	local currentCamera = workspace.CurrentCamera
	local object = setmetatable({
		maid = maid,
		play = play,
		origin = Vector3.new(
			play.position.X / StudsPerBlock,
			play.position.Y / StudsPerBlock + 0.5,
			play.position.Z / StudsPerBlock
		),
		isTarget = play.userId == Players.LocalPlayer.UserId,
		abducting = false,
		frontPassedAt = nil,
		finished = false,
		onFinished = onFinished,
		geometry = StrikeGeometry.new(currentCamera),
		shockwave = Shockwave.new(currentCamera),
		cataclysm = Cataclysm.new(currentCamera),
		shaker = Shaker:Shake({
			1,
			18,
			0.01,
			Vector3.new(0.6, 0.6, 0.3),
			Vector3.new(0.8, 0.8, 1.2)
		})
	}, OrbitalStrike)

	maid:Mark(function()
		object.geometry:destroy()
		object.shockwave:destroy()
		object.cataclysm:destroy()
		object.shaker:Stop(0.3)
		object:releaseCharacter()
	end)

	object.sound = playShootSound(maid, play.position, object:seconds())

	local formatted = `OrbitalStrike{play.userId}`
	RunService:BindToRenderStep(formatted, Enum.RenderPriority.Camera.Value + 1, function(p)
		object:render(p)
	end)
	maid:Mark(function()
		RunService:UnbindFromRenderStep(formatted)
	end)

	if object.isTarget then
		maid:Mark(RunService.Heartbeat:Connect(function()
			object:abduct()
		end))
	end

	return object
end

function OrbitalStrike:seconds()
	return workspace:GetServerTimeNow() - self.play.startTime
end

function OrbitalStrike:releaseCharacter()
	if not self.abducting then
		return
	end

	self.abducting = false
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid and humanoid.Health > 0 then
		humanoid.PlatformStand = false
	end
end

function OrbitalStrike:abduct()
	local seconds = self:seconds()

	if seconds < Config.AbductSeconds or Config.DetonateSeconds <= seconds then
		self:releaseCharacter()
		return
	end

	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not humanoidRootPart or humanoid.Health <= 0 then
		return
	end

	self.abducting = true
	humanoid.PlatformStand = true
	local assemblyLinearVelocity = (self.play.position + Vector3.new(
		0,
		Config.AbductHeight + math.sin(os.clock() * 2) * 3,
		0
	) - humanoidRootPart.Position) * 2.5

	if assemblyLinearVelocity.Magnitude > Config.AbductSpeed then
		assemblyLinearVelocity = assemblyLinearVelocity.Unit * Config.AbductSpeed
	end

	humanoidRootPart.AssemblyLinearVelocity = assemblyLinearVelocity
	humanoidRootPart.AssemblyAngularVelocity = Vector3.new(3, 9, 4)
end

function OrbitalStrike:render(dt: number)
	local seconds = self:seconds()

	if Config.LifetimeSeconds <= seconds then
		self:destroy()
		return
	end

	if seconds < 0 then
		return
	end

	local fade = 1 - math.clamp((seconds - (Config.LifetimeSeconds - Config.OutroSeconds)) / Config.OutroSeconds, 0, 1)

	if self.sound then
		self.sound.Volume = (Sounds[Config.ShootSound].Properties.Volume or 1) * fade
	end

	local solve = StrikeField.solve(seconds, Config.StrikeRadius)
	self.geometry:update(solve, self.origin, StudsPerBlock, Config.FarPlane, fade)
	local shockwave = self.shockwave
	local v = {
		strikeSeconds = seconds,
		strikeBlock = self.origin,
		radius = Config.StrikeRadius,
		studsPerBlock = StudsPerBlock,
		geometry = 0,
		fade = 0
	}
	local geometry

	if solve.visible then
		geometry = solve
	end

	v.geometry = geometry
	v.fade = fade
	local darkness = shockwave:update(v)

	local v2 = self.cataclysm:update({
		seconds = seconds,
		center = self.origin * StudsPerBlock,
		studsPerBlock = StudsPerBlock,
		dt = dt,
		fade = fade,
		darkness = darkness
	})

	local shakeInstance = self.shaker.ShakeInstance
	local currentCamera = workspace.CurrentCamera

	if shakeInstance and currentCamera then
		local v3 = currentCamera.CFrame.Position / StudsPerBlock

		shakeInstance:SetScaleMagnitude((shakeAmount(
			seconds,
			Vector3.new(v3.X - self.origin.X, 0, v3.Z - self.origin.Z).Magnitude,
			not (solve.visible and solve.column) and 0 or solve.column,
			self
		) + v2) * Config.ShakeStrength)
	end
end

function OrbitalStrike:destroy()
	if self.finished then
		return
	end

	self.finished = true
	self.maid:Sweep()
	self.onFinished()
end

return OrbitalStrike