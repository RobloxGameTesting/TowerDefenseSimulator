local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ArcPath = require(ReplicatedStorage.Shared.Modules.ArcPath)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

local function safeUnit(p, p2) -- 2 equivalent calls inferred from this helper
	local magnitude = p.Magnitude

	if magnitude == magnitude and not (magnitude <= 1e-6) and magnitude ~= 1e999 then
		return p / magnitude
	end

	return p2 or Vector3.new(0, 0, 0)
end

local function getDirection(p, p2, throwDirection) -- 1 equivalent call inferred from this helper
	return safeUnit(p2 - p, throwDirection) -- inferred equivalent call
end

local function getThrowDirection(p, p2) -- 1 equivalent call inferred from this helper
	local v = p2 - p
	local magnitude = v.Magnitude

	local v2 = (magnitude ~= magnitude or magnitude <= 1e-6 or magnitude == 1e999) and Vector3.new(0, 0, 1)
		or v / magnitude

	return safeUnit(v2 + Vector3.new(0, 1, 0), v2) -- inferred equivalent call
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {}

	for _, child in animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true,
			IgnorePriority = true,
			Entity = { TimeScaled = true }
		})
	end

	self.sounds = {}

	for k, sound in self.Stats.Sounds do
		local sound2 = Instance.new("Sound")
		sound2.Name = k
		sound2.SoundId = "rbxassetid://" .. sound.id
		sound2.RollOffMaxDistance = self.Stats.SoundEmitter.RollOffMaxDistance
		sound2.RollOffMinDistance = self.Stats.SoundEmitter.RollOffMinDistance
		sound2.RollOffMode = self.Stats.SoundEmitter.RollOffMode
		sound2.Parent = self.Model.PrimaryPart
		sound2.Looped = sound.looped or false
		sound2.Volume = sound.volume or self.Stats.SoundEmitter.Volume or 0.5

		self.sounds[k] = sound2
	end

	function self:_playSound(p: string, flag: boolean)
		if flag then
			local clone = self.sounds[p]:Clone()
			clone.Parent = self.Model.PrimaryPart
			clone:Play()
			TimescaleUtilities.Delay(clone.TimeLength + 1, function()
				clone:Destroy()
			end)
		end

		local sound = self.sounds[p]

		if sound then
			sound:Play()
		end

		return sound
	end

	function self._stopSound(p, p2: string)
		local sound = p.sounds[p2]

		if sound then
			sound:Stop()
		end
	end

	self.Executables = {
		Intro = function(p)
			self:_playSound("throw")

			self:Face(p, TweenInfo.new(0.5), true)
			self._animations.Throw:Play()
			self:Delay(0.1, function()
				if self:IsAlive() then
					self._animations.ThrowLoop:Play()
				end
			end)
		end,
		Hammer = function(p, list, p2)
			local clone = self.sounds.throw_loop:Clone()

			local clone2 = self.Model.HammerThrow:Clone()
			clone2.Highlight.Enabled = true
			clone2.Parent = workspace

			clone2.Transparency = 0
			EmitterManager.toggle(clone2, true)

			clone.Parent = clone2
			clone.Volume = 0.45
			clone:Play()

			local function hammerCleanup() -- 1 equivalent call inferred from this helper
				EmitterManager.toggle(clone2, false)
				clone2.Transparency = 1
				TimescaleUtilities.CleanUp(clone2, 2)
			end

			local throwDirection = getThrowDirection(list[1], list[2]) -- inferred equivalent call
			local v = getDirection(list[#list - 1], list[#list], throwDirection) + Vector3.new(0, 0.5, 0) -- inferred equivalent call

			local v2 = ArcPath.new(list, throwDirection, v, { Resolution = 200, ArcAngleStep = 0.1 })

			local steppedConnection = nil

			local v3 = math.max(v2.Length, 1e-6)
			local v4 = (v3 - 20) / v3
			local v5 = (v3 - 15) / v3
			local v6 = (v3 - 40) / v3

			local total = 0
			local v7 = v2.Length / self.Stats.HammerTravelTime
			local v8 = 0

			local set = {}
			local v9 = false

			local function onUpdate(p3)
				local v10 = total / v3

				if self._dead and clone.IsPlaying then
					clone:Stop()
				end

				if v10 >= 0.7 and not (v9 or self._dead) then
					clone:Stop()
					self:_playSound("catch")

					v9 = true
					self._animations.ThrowLoop:Stop()
					self._animations.Recive:Play()
				end

				if v3 <= total then
					steppedConnection:Disconnect()
					hammerCleanup() -- inferred equivalent call
				else
					local v11 = 1 - TweenService:GetValue(
						math.clamp(math.map(v10, v4, v5, 0, 1), 0, 1),
						Enum.EasingStyle.Linear,
						Enum.EasingDirection.InOut
					)

					local v12 = v7 * (1 + TweenService:GetValue(
						math.clamp(math.map(v10, v6, 1, 0, 1), 0, 1),
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.In
					) * 8)
					total += v12 * p3
					v8 = (v8 + 360 * v12 / 20 * (p3 * v11)) % 360

					local v13 = math.sin(total * 0.3) * 0.45
					local v14 = math.cos(total * 0.1) * 1.45

					local v15 = Vector3.new(0, 1, 0) * v13 + Vector3.new(1, 0, 0) * v14

					local v16 = v2:getCFrame(total / v3) + v15 * v11
					local direction = v2:getDirection(total / v3)
					local v17 = v16.Position + direction

					local cframe = CFrame.Angles(math.rad((1 - v11) * 90), 0, 0)

					clone2.CFrame = CFrame.new(v16.Position, v17) * cframe * CFrame.Angles(0, 0, (math.rad(v8)))

					clone.PlaybackSpeed = v12 / 24

					for i = 1, p2 do
						local item = list[i + 1]

						local waypointT = v2:getWaypointT(i + 1)

						if not waypointT or not (waypointT <= v10) or set[i] then
							continue
						end

						TweenService:Create(clone2.Highlight, TweenInfo.new(0.05), {
							FillTransparency = 0.2
						}):Play()
						TimescaleUtilities.Delay(0.05, function()
							TweenService:Create(
								clone2.Highlight,
								TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
								{ FillTransparency = 1 }
							):Play()
						end)

						local clone3 = self.sounds.hit:Clone()
						clone3.Parent = clone2
						clone3:Play()

						local clone4 = self.Model.HitVFX:Clone()
						clone4:PivotTo(CFrame.new(item))
						clone4.Parent = workspace
						clone4:ScaleTo(2)
						EmitterManager.manualEmit(clone4)
						TimescaleUtilities.CleanUp(clone4, 2)
						set[i] = true
					end
				end
			end

			local v10 = ServerTicks.getTime() - p
			local total2 = 0

			while total2 < v10 do
				total2 += 1 / 60
				onUpdate(1 / 60)
			end

			steppedConnection = RunService.Stepped:Connect(function(_, dt)
				onUpdate(dt * GameState.TimeScale)
			end)
		end,
		Shield = function()
			self._animations.ShieldBreak:Play()
			EmitterManager.toggle(self.Model.VFX, false)
			TweenService:Create(self.Model.Shield, TweenInfo.new(0.45), { Transparency = 1 }):Play()
		end,
		Death = function()
			self._dead = true
			self._animations.ThrowLoop:Stop()
			self._animations.Recive:Stop()
			self._animations.Death:Play()
		end
	}
end

return Animator