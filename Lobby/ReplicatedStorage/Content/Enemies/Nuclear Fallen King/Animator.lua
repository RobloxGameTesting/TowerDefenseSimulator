local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function createBeam(position, p)
	local part = Instance.new("Part")
	part.Shape = "Cylinder"
	part.Size = Vector3.new(0, 1, 1)
	part.Anchored = true
	part.CanCollide = false
	part.Material = "Neon"
	part.Color = Color3.fromRGB(77, 165, 99)
	part.Transparency = 0
	part.CFrame = CFrame.new(position) * CFrame.new(0, -2, 0) * CFrame.Angles(0, 0, 1.5707963267948966)

	local part2 = Instance.new("Part")
	part2.Shape = "Cylinder"
	part2.Size = Vector3.new(0.3, 0, 0)
	part2.Anchored = true
	part2.CanCollide = false
	part2.Material = "Neon"
	part2.Color = Color3.fromRGB(77, 165, 99)
	part2.Transparency = 0
	part2.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, 1.5707963267948966)

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://164826470"
	sound.Parent = part2

	part.Parent = workspace.CurrentCamera
	part2.Parent = workspace.CurrentCamera
	sound:Play()
	TweenService:Create(part, TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
		Size = Vector3.new(10, 1, 1),
		Transparency = 1
	}):Play()
	TweenService:Create(part2, TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
		Size = Vector3.new(0.3, p, p),
		Transparency = 1
	}):Play()

	TimescaleUtilities.Delay(1.5, function()
		part:Destroy()
		part2:Destroy()
	end)
end

function Animator:Initialize()
	local v = {
		self.Model.HumanoidRootPart.MobSpawn1,
		self.Model.HumanoidRootPart.MobSpawn2,
		self.Model.HumanoidRootPart.MobSpawn3,
		self.Model.HumanoidRootPart.MobSpawn4,
		self.Model.HumanoidRootPart.MobSpawn5,
		self.Model.HumanoidRootPart.MobSpawn6,
		self.Model.HumanoidRootPart.MobSpawn7,
		self.Model.HumanoidRootPart.MobSpawn8,
		self.Model.HumanoidRootPart.MobSpawn9,
		self.Model.HumanoidRootPart.MobSpawn10
	}

	local function playOneShot(sound)
		if sound and sound:IsA("Sound") then
			EasySound.Play({
				id = sound.SoundId,
				volume = sound.Volume,
				playbackSpeed = sound.PlaybackSpeed,
				parent = sound.Parent,
				destroyOnEnd = true,
				soundGroupName = "Enemies"
			})
		end
	end

	self.Executables = {
		SpawnTroops = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Call,
				Target = self.Model.AnimationController
			}):Play()
			playOneShot(self.Model.Head:FindFirstChild("Scream"))
			self:Delay(0.3)

			for _, v2 in pairs(v) do
				v2.Dirt:Emit(10)
			end
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Effects.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			self.Model.HumanoidRootPart.Portal.BlackHole.Enabled = true
			self.Model.HumanoidRootPart.Portal.Wither.Enabled = true

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(1.12)
			self.Model.HumanoidRootPart.Portal.BlackHole.Enabled = false
			self.Model.HumanoidRootPart.Portal.Wither.Enabled = false

			TimescaleUtilities.Delay(0.1, function()
				EffectsController.Explosion({
					["Position"] = clone.Position,
					Radius = 18,
					Color = BrickColor.new("Royal purple"),
					Sound = 2011915907,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				self:Delay(0.05)
				self.Model.HumanoidRootPart.Node.Dirt:Emit(45)
			end)

			playOneShot(self.Model.Head:FindFirstChild("Stomp"))
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3 }
			):Play()
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)
		end,
		Block = function(p)
			local v2 = Animation.new({
				Track = self.Model.Animations.Block,
				Target = self.Model.AnimationController
			}):Play()
			v2:AdjustWeight(1, 0.3)
			self.Model.HumanoidRootPart.Immune.Enabled = true
			self:Delay(p)
			self.Model.HumanoidRootPart.Immune.Enabled = false
			v2:Stop()
		end,
		Shield = function(p, text)
			local size = self.Model.HumanoidRootPart.Size
			local effects = ReplicatedStorage:FindFirstChild("Effects")
			local shield = effects and effects:FindFirstChild("Shield")
			local clone = shield and shield:Clone()

			if not clone then
				return
			end

			clone:SetPrimaryPartCFrame(self.Model.HumanoidRootPart.CFrame)
			clone.Effect.Size = Vector3.new(size.X * 2.5, size.Y * 1.5, size.X * 2.5)

			clone.Effect.Damage1.Display.Text = text
			clone.Effect.Damage2.Display.Text = text
			clone.Effect.Damage3.Display.Text = text
			clone.Effect.Damage4.Display.Text = text

			clone.Parent = self.Model
			clone.PrimaryPart.Weld.Part1 = self.Model.HumanoidRootPart

			TimescaleUtilities.Delay(p, function()
				clone:Destroy()
			end)
		end,
		Spin = function()
			Animation.new({
				Track = self.Model.Animations.Spin,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.82)
			playOneShot(self.Model.Head:FindFirstChild("SwordLunge"))
			self.Model.Sword.Trail.Enabled = true
			self:Delay(0.6)
			self.Model.Sword.Trail.Enabled = false
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			playOneShot(self.Model.Head:FindFirstChild("Dead"))
		end,
		Charge = function(p)
			Animation.new({
				Track = self.Model.Animations.Charge,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Sword.Shock.Enabled = true
			self:Delay(p)
			self.Model.Sword.Shock.Enabled = false
		end,
		DeathBeam = function(p, items)
			for _, item in pairs(items) do
				if item ~= nil then
					createBeam(item, p)
				end
			end
		end,
		Lightning = function(data)
			Laser:Bolt({
				["Start"] = data.Start,
				Pos = data.Position,
				Color = BrickColor.new("Bright green"),
				Transparency = 0.1,
				Size = 0.3,
				Fade = 2,
				Type = "Fade"
			})

			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://821439273"
			sound.Parent = data.Head
			sound.PlaybackSpeed = 1 * GameState.TimeScale
			sound.Volume = 1
			sound:Play()

			TimescaleUtilities.Delay(sound.TimeLength, function()
				sound:Destroy()
			end)
		end,
		Rage = function()
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()
			playOneShot(self.Model.Head:FindFirstChild("Scream"))
			self.Model.Head.Eye1.Transparency = 0
			self.Model.Head.Eye2.Transparency = 0
			self.Model.HumanoidRootPart.PointLight.Enabled = true
			self:Delay(3)
		end
	}
end

return Animator