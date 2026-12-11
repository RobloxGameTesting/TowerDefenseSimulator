local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local ClientGameMiddleware = require(ReplicatedStorage.Client.Modules.Replicators.ClientGameMiddleware)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local PizzaBoss = ReplicatedStorage2.Assets.Effects.Mob:WaitForChild("PizzaBoss")

local Cake = PizzaBoss.Cake
local CakeSlice = PizzaBoss.CakeSlice

function Animator:Initialize()
	self.Shooting = false
	local random = Random.new()

	self.Model.Animations.Walk.Name = "walk2"

	local v = Animation.new({
		Track = self.Model.Animations.walk2,
		Target = self.Model.AnimationController,
		IgnorePriority = true,
		IsPersistent = true,
		Speed = 0.2
	})

	v:Play()

	local v2 = {
		self.Model["Limb shell.001"],
		self.Model["Limb shell.002"],
		self.Model["Limb shell.003"],
		self.Model["Limb shell.004"],
		self.Model["Limb shell.005"],
		self.Model["Limb shell.006"],
		self.Model["Limb shell.007"],
		self.Model["Limb shell.008"],
		self.Model["Cylinder.043"],
		self.Model["Cylinder.031"],
		self.Model.Waist,
		self.Model.Chest,
		self.Model["Cube.003"],
		self.Model["Cube.015"],
		self.Model["Cube.001"],
		self.Model["Cube.001"],
		self.Model["Cube.006"]
	}

	local maxHealth = self.MaxHealth
	local v3 = maxHealth / (#v2 + 1)
	local v4 = {}

	for i = 1, #v2 do
		v4[i] = { maxHealth - i * (v3 + 1), v2[i] }
	end

	local v5 = 1

	if ClientGameMiddleware.Replicator:Has(Enum2.GameModifier.Redemption) then
		for _, v6 in v2 do
			v6.Transparency = 1
		end
	else
		self.Replicator:GetStateChangedSignal("Health"):Connect(function(p)
			if v5 > #v4 then
				return
			end

			if p < v4[v5][1] then
				EffectsController.Explosion({
					["Position"] = v4[v5][2].Position,
					Radius = Random.new():NextNumber(1.5, 3.5),
					Color = BrickColor.new(Color3.new(1, 0.666667, 0)),
					Sound = 5264403010,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				v4[v5][2].Transparency = 1
				v5 += 1
			end
		end)
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.DisplayOrder = 99999
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true

	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Size = UDim2.new(1, 0, 1, 0)
	viewportFrame.Position = UDim2.new(0.5, 0, 1, 0)
	viewportFrame.AnchorPoint = Vector2.new(0.5, 0)
	viewportFrame.BackgroundColor3 = Color3.new(0.5, 0.5, 0.5)
	viewportFrame.LightColor = Color3.new(1, 0.435294, 0.294118)
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.ImageTransparency = 1
	viewportFrame.Parent = screenGui

	local imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.new(1, 0, 1, 0)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ImageTransparency = 1
	imageLabel.Image = "rbxassetid://8052577310"
	imageLabel.Parent = screenGui

	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewportFrame

	local clone = self.Model:Clone()
	clone.Parent = worldModel

	local camera = Instance.new("Camera")
	camera.Parent = viewportFrame

	viewportFrame.CurrentCamera = camera

	local frame = Instance.new("Frame")
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(1, 0, 1, 0)
	frame.ZIndex = 2
	frame.BackgroundTransparency = 1
	frame.Parent = screenGui

	local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
	colorCorrectionEffect:AddTag("DONT_TOUCH")
	colorCorrectionEffect.Parent = Lighting

	task.spawn(function()
		local ContentProvider = game:GetService("ContentProvider")
		ContentProvider:PreloadAsync({ clone, clone.Animations.Jumpscare })
	end)

	self.Maid:Mark(screenGui)
	self.Maid:Mark(colorCorrectionEffect)
	self.Maid:Mark(RunService.Heartbeat:Connect(function()
		camera.CFrame = CFrame.lookAt(
			(clone.HumanoidRootPart.CFrame * CFrame.new(0, 6.5, -5)).Position,
			clone["Cube.006"].Position
		)
	end))

	local v6 = Animation.new({
		Track = self.Model.Animations.CakeThrow,
		Target = self.Model.AnimationController
	})

	local v7 = Animation.new({
		Track = self.Model.Animations.Guitar,
		Target = self.Model.AnimationController
	})

	local v8 = Animation.new({
		Track = self.Model.Animations.CoinShoot,
		Target = self.Model.AnimationController
	})

	local v9 = Animation.new({
		Track = self.Model.Animations.Windup,
		Target = self.Model.AnimationController
	})

	local v10 = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController
	})

	local v11 = Animation.new({
		Track = clone.Animations.Jumpscare,
		Target = clone.AnimationController
	})

	screenGui.Parent = Players.LocalPlayer.PlayerGui

	local cube006 = self.Model["Cube.006"]

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.IgnoreList()
		local characters = {
			self.Model,
			workspace.Map.Boundaries,
			workspace.Towers,
			workspace.ClientUnits,
			workspace.CurrentCamera,
			workspace.Replicate
		}

		for _, child in pairs(game.Players:GetChildren()) do
			table.insert(characters, child.Character)
		end

		return characters
	end

	function self.EnabledRageEffect(enabled)
		for _, emitter in pairs(self.Model:GetDescendants()) do
			if emitter.Name == "Rage" and emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	self.Executables = {
		Death = function()
			v:Stop()

			v10:Play()
			v10.Controller:AdjustSpeed(0.4)

			task.defer(function()
				while v10.Controller.Length == 0 do
					self:Delay()
				end

				self:Delay(v10.Controller.Length * 0.98)
				v10.Controller:AdjustSpeed(0)
			end)

			local lastTime = tick()

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)

			while (tick() - lastTime) * GameState.TimeScale < 6 do
				local cframe = CFrame.new(
					Random.new():NextNumber(-4, 4),
					Random.new():NextNumber(-3, 3),
					Random.new():NextNumber(-3, 3)
				)

				local v12 = self.Model.HumanoidRootPart.CFrame * cframe

				EffectsController.Explosion({
					["Position"] = v12.Position,
					Radius = Random.new():NextNumber(1.5, 3.5),
					Color = BrickColor.new(Color3.new(1, 0.666667, 0)),
					Sound = 5264403010,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				self:Delay(Random.new():NextNumber(0.2, 0.4))
			end

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end,
		Cake = function(items)
			local clone2 = Cake:Clone()
			local size = Cake.Size

			v6:Play()
			v6.Looped = false

			TimescaleUtilities.Delay(2.8499999999999996, function()
				v6:Stop()
			end)

			self:Delay(0.375)

			self.Model.Cake.Transparency = 0

			self:Delay(1.2000000000000002)

			self.Model.Cake.Transparency = 1

			local cframe = CFrame.new(self.Model.Cake.Position)
			local position = cframe.Position

			clone2.Size = Vector3.new(0, 0, 0)
			clone2:PivotTo(cframe)
			clone2.Parent = workspace.Trash
			clone2.Whoosh:Play()

			spr.target(clone2, 1, 2, { Size = size })

			ItemDrop.Drop(position, position + Vector3.new(0, 3, 0), clone2, 5, -0.9, 3.7, function(p)
				return CFrame.Angles(p, 0, 0)
			end):andThen(function()
				local v12 = position + Vector3.new(0, 3, 0)
				clone2:Destroy()
				EmitterManager.Emit("CakeBreak", CFrame.lookAt(v12, position))

				for _, item in items do
					local clone3 = CakeSlice:Clone()
					local size2 = clone3.Size

					clone3.Size = Vector3.new(0, 0, 0)
					clone3:PivotTo(CFrame.new(v12))
					clone3.Parent = workspace.Trash
					clone3.Fuse:Play()

					spr.target(clone3, 1, 2, { Size = size2 })

					local number = random:NextNumber()

					ItemDrop.Drop(v12, item, clone3, 5, -0.9, 3.1, function(p)
						local v13 = CFrame.lookAt(v12, position) * CFrame.Angles(number + p, 0, 0)
						return v13 - v13.Position
					end):andThen(function()
						clone3:Destroy()
						EmitterManager.Emit("CakeExplosion", CFrame.new(v12))
						Shaker:Shake({ 0.3, 20.5, 0.1, 0.2 }, 0.5, 0.5)
					end)
					self:Delay(0.05)
				end
			end)
		end,
		Gun = function(_)
			v8:Play()
			self:Delay(3.3)
			v8:Stop()
		end,
		Guitar = function(_)
			v7:Play()
			self:Delay(0.6)
			self.Model.Guitar.Transparency = 0
			self:Delay(2.5)
			self.Model.Guitar.Transparency = 1
			self:Delay(0.5)
			v7:Stop()
		end,
		Scare = function()
			local clone2 = ReplicatedStorage.Assets.Sounds.Static:Clone()
			clone2.Parent = SoundService
			clone2.Volume = 0
			clone2:Play()

			spr.target(workspace.CurrentCamera, 1, 0.5, { FieldOfView = 50 })
			spr.target(imageLabel, 1, 0.5, { ImageTransparency = 0 })
			spr.target(clone2, 1, 0.5, { Volume = 1 })

			v9:Play()
			self:Delay(2.5)
			v9:Stop()
			spr.target(imageLabel, 1, 6, { ImageTransparency = 1 })
			spr.target(workspace.CurrentCamera, 1, 6, { FieldOfView = 70 })
			spr.target(clone2, 1, 6, { Volume = 0 })

			TimescaleUtilities.Delay(5, function()
				clone2:Destroy()
			end)
		end,
		Scream = function(p)
			if
				workspace.CurrentCamera.CFrame.LookVector:Dot(CFrame.lookAt(
					self.Model.HumanoidRootPart.Position,
					workspace.CurrentCamera.CFrame.Position
				).LookVector) < 0.4
				or p
			then
				Shaker:Shake({ 6, 40.5, 0.05, 0.2 }, 0.5, 5)
				SoundService:PlayLocalSound(ReplicatedStorage.Assets.Sounds.Jumpscare)
				v11:Play()
				spr.target(viewportFrame, 1, 12, {
					ImageTransparency = 0,
					Position = UDim2.new(0.5, 0, 0, 0)
				})

				self:Delay(0.5)
				SoundService:PlayLocalSound(ReplicatedStorage.Assets.Sounds.DeepImpact)
				SoundService:PlayLocalSound(ReplicatedStorage.Assets.Sounds.StringImpact)
				spr.target(frame, 1, 12, { BackgroundTransparency = 0 })
				spr.target(colorCorrectionEffect, 1, 12, { Brightness = -0.7, Contrast = 0.5 })
				self:Delay(0.3)
				v11:Stop()
				viewportFrame.Position = UDim2.new(0.5, 0, 1, 0)
				spr.target(viewportFrame, 1, 12, { ImageTransparency = 1 })
				spr.target(frame, 1, 0.5, { BackgroundTransparency = 1 })
				spr.target(colorCorrectionEffect, 1, 0.2, { Brightness = 0, Contrast = 0 })
			end
		end,
		Shoot = function(position, _, duration, _)
			local quadCoingun = self.Model:WaitForChild("Quad Coin gun")

			local face = self.Face(position)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()

			local clone2 = PizzaBoss:WaitForChild("Token"):Clone()
			local v12 = CFrame.new(quadCoingun.Start.WorldPosition, position) - quadCoingun.Start.WorldPosition
			local v13 = CFrame.new(position) * v12

			clone2.CFrame = CFrame.new(quadCoingun.Start.WorldPosition, position)
			clone2.Parent = workspace.Trash

			ItemDrop.Drop(quadCoingun.Start.WorldPosition, v13, clone2, 5, -0.9, 3.7, function(p)
				return CFrame.Angles(p, p, 0)
			end):andThen(function(_)
				clone2:Destroy()
				EmitterManager.Emit("CoinExplosion", v13)
			end)
		end,
		Lightning = function(worldPosition: Vector3)
			local v12 = {}
			local v13 = {}
			v12.WorldPosition = worldPosition + Vector3.new(0, 20, 0)
			v12.WorldAxis = Vector3.new(0, 0, 1)
			v13.WorldPosition = worldPosition
			v13.WorldAxis = Vector3.new(0, 0, 1)

			local v14 = LightningBolt.new(v12, v13, 40)
			EmitterManager.Emit("LightningTouchdown", CFrame.new(worldPosition))
			TimescaleUtilities.Delay(0.6, function()
				v14:DestroyDissipate()
			end)
		end,
		StompEffect = function(duration, p)
			local clone2 = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone2.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone2.Orientation = Vector3.new(90, -90, 0)

			local sound = cube006.Stomp:Clone()
			sound.Name = "Sound"
			sound.Parent = cube006
			sound.PlaybackSpeed = Random.new():NextNumber(0.9, 1.1)
			sound:Play()
			game.Debris:AddItem(sound, sound.TimeLength)

			clone2.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone2,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3 }
			):Play()
			TweenService:Create(
				clone2,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone2:Destroy()
			end)

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
		end
	}
end

return Animator