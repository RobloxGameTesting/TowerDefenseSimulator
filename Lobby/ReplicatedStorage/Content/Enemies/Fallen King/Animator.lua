local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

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
				soundGroupName = "Enemies",
				destroyOnEnd = true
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

			for _, v2 in pairs(v) do
				v2.Dirt:Emit(10)
			end

			self:Delay(0.5)
			self.Model.Weapon.Summon.Wither.Enabled = true
			self:Delay(1)
			self.Model.Weapon.Summon.Wither.Enabled = false
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.67)

			playOneShot(self.Model.Head:FindFirstChild("Stomp"))
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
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
			playOneShot(self.Model.Head:FindFirstChild("SwordLunge"))
			self.Model.Sword.Trail.Enabled = true
			self:Delay(1.5)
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
		Lightning = function(self)
			Laser:Lightning({
				Color = Color3.fromRGB(0, 170, 255),
				Start = self.Start,
				End = self.Position,
				Lifetime = 1,
				Offset = Random.new():NextNumber(0.25, 0.75),
				minWidth = 0.1,
				maxWidth = 0.4,
				Bursts = 3
			})

			playOneShot(self.Head:FindFirstChild("Lightning"))

			if not (self.Head and self.Head:FindFirstChild("Lightning")) then
				EasySound.Play({
					id = 821439273,
					volume = 1,
					parent = self.Head,
					soundGroupName = "Enemies",
					destroyOnEnd = true
				})
			end
		end,
		Rage = function()
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()
			playOneShot(self.Model.Head:FindFirstChild("Scream"))
			TweenService:Create(
				self.Model.Head.Eye1,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 0 }
			):Play()
			TweenService:Create(
				self.Model.Head.Eye2,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 0 }
			):Play()
			self.Model.HumanoidRootPart.PointLight.Enabled = true
		end
	}
end

return Animator