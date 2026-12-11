local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Santabot = ReplicatedStorage2.Assets.Effects.Mob:WaitForChild("Santabot")

function Animator:Initialize()
	local flag = false
	self.Shooting = false
	local random = Random.new()

	local model = self.Model

	local v = Animation.new({
		Track = self.Model.Animations.ThrowGift,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.RPG,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local v3 = Animation.new({
		Track = self.Model.Animations.Minigun,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local v4 = Animation.new({
		Track = self.Model.Animations.Cookie,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local present = self.Model.Present
	local rocketLauncher = self.Model.RocketLauncher
	local presentRocket = self.Model.PresentRocket
	local bigCookie = self.Model.BigCookie
	local minigunBarrels = self.Model.MinigunBarrels
	local minigunBase = self.Model.MinigunBase

	present.Transparency = 1
	rocketLauncher.Transparency = 1
	presentRocket.Transparency = 1
	bigCookie.Transparency = 1
	minigunBarrels.Transparency = 1
	minigunBase.Transparency = 1

	local v5 = false

	function self.Face(p)
		local rootPart = self.Model.RootPart

		return CFrame.new(rootPart.CFrame.Position, (Vector3.new(p.X, rootPart.Position.Y, p.Z)))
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
			flag = true
			Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			}):Play()

			present.Transparency = 1
			rocketLauncher.Transparency = 1
			presentRocket.Transparency = 1
			bigCookie.Transparency = 1
			minigunBarrels.Transparency = 1
			minigunBase.Transparency = 1

			local lastTime = tick()

			for _, emitter in pairs(self.Model.UpperTorso.DeathParticle:GetChildren()) do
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

				local v6 = self.Model.HumanoidRootPart.CFrame * cframe

				EffectsController.Explosion({
					["Position"] = v6.Position,
					Radius = Random.new():NextNumber(1.5, 3.5),
					Color = BrickColor.new(Color3.new(1, 0.666667, 0)),
					Sound = 5264403010,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				self:Delay(Random.new():NextNumber(0.2, 0.4))
			end

			for _, emitter in pairs(self.Model.UpperTorso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end,
		Gift = function(items)
			v:Play()

			v.Controller:GetMarkerReachedSignal("Action"):Connect(function(p)
				if p == "GiftShow" then
					present.Transparency = 0
				else
					present.Transparency = 1
				end
			end)

			self:Delay(2.2)

			local clone = present:Clone()
			clone:FindFirstChildWhichIsA("Motor6D"):Destroy()
			clone.PivotOffset = CFrame.identity
			local size = present.Size

			local cframe = CFrame.new(present.Position)
			local position = cframe.Position

			clone.Size = Vector3.new(0, 0, 0)
			clone:PivotTo(cframe)
			clone.Parent = workspace.Trash
			clone.Whoosh:Play()

			spr.target(clone, 1, 2, { Size = size })

			ItemDrop.Drop(position, position + Vector3.new(0, 3, 0), clone, 5, -0.9, 3.7, function(p)
				return CFrame.Angles(p, 0, 0)
			end):andThen(function(_)
				local v6 = position + Vector3.new(0, 3, 0)
				clone:Destroy()
				EmitterManager.Emit("GiftRPGExplosion", CFrame.lookAt(v6, position))
				EmitterManager.Emit("CakeBreak", CFrame.lookAt(v6, position))

				for _, position2 in items do
					local clone2 = Santabot.GiftBomb:Clone()
					local size2 = clone2.Size

					clone2.Size = Vector3.new(0, 0, 0)
					clone2:PivotTo(CFrame.new(v6))
					clone2.Parent = workspace.Trash
					clone2.Fuse:Play()

					spr.target(clone2, 1, 2, { Size = size2 })

					local number = random:NextNumber()

					ItemDrop.Drop(v6, position2, clone2, 5, -0.9, 3.1, function(p)
						local _ = CFrame.lookAt(v6, position) * CFrame.Angles(number + p, 0, 0)
						local v7 = CFrame.lookAt(v6, position) * CFrame.Angles(number + p, 0, 0)
						return v7 - v7.Position
					end):andThen(function()
						clone2:Destroy()
						EmitterManager.Emit("CakeExplosion", CFrame.new(position2))
						Shaker:Shake({ 0.3, 20.5, 0.1, 0.2 }, 0.5, 0.5)
					end)
					self:Delay(0.05)
				end
			end)
		end,
		Gun = function()
			v5 = true
			v3:Play()

			model.MinigunAttachment.Start.Start:Play()

			local endedConnection = model.MinigunAttachment.Start.Start.Ended:Connect(function()
				model.MinigunAttachment.Start.Spin:Play()
			end)

			v3.Controller:GetMarkerReachedSignal("Action"):Connect(function(p)
				if p == "Loop" and v5 then
					v3.Controller.TimePosition = 3
				elseif not v5 then
					endedConnection:Disconnect()
					model.MinigunAttachment.Start.Spin:Stop()
					model.MinigunAttachment.Start.Start:Stop()
					model.MinigunAttachment.Start.Slow:Play()
				end
			end)

			self:Delay(0.83333333333)

			TweenService:Create(
				minigunBase,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0 }
			):Play()
			TweenService:Create(
				minigunBarrels,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0 }
			):Play()
		end,
		GunStop = function()
			v5 = false

			self:Delay(0.5)

			TweenService:Create(
				minigunBase,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			TweenService:Create(
				minigunBarrels,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
		end,
		Cookie = function()
			v4:Play()
			self:Delay(1)
			bigCookie.Transparency = 0
			self:Delay(2.23333333333)
			EmitterManager.Emit("CookieCrunch", model.CookieAttachment.Start.WorldCFrame)
			bigCookie.Transparency = 1
		end,
		RPG = function(position)
			v2:Play()

			task.delay(1, function()
				local face = self.Face(position)

				TweenService:Create(
					self.Model.RootPart,
					TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
					{ CFrame = face }
				):Play()
			end)

			TweenService:Create(
				presentRocket,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0 }
			):Play()
			TweenService:Create(
				rocketLauncher,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 0 }
			):Play()

			self:Delay(3.13333333333)
			presentRocket.Transparency = 1
			local clone = presentRocket:Clone()
			clone.Transparency = 0
			clone:FindFirstChildWhichIsA("Motor6D"):Destroy()
			clone.Parent = workspace.Trash

			for _, emitter in pairs(clone.Fuse:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			local worldPosition = model.RocketAttachment.Start.WorldPosition
			model.RocketAttachment.Start.Fire:Play()

			EmitterManager.Emit("GiftRPGExplosion", CFrame.new(worldPosition))

			ItemDrop.Drop(worldPosition, position, clone, 2, -0.9, 5, function(p, p2, p3)
				local _ = CFrame.lookAt(p2, p3) * CFrame.Angles(1.5707963267948966, p, 3.141592653589793)
				local v6 = CFrame.lookAt(p2, p3) * CFrame.Angles(1.5707963267948966, p, 3.141592653589793)
				return v6 - v6.Position
			end):andThen(function()
				clone:Destroy()
				EmitterManager.Emit("GiftRPGExplosionBig", CFrame.new(position))
				Shaker:Shake({ 6.3, 20.5, 0.1, 1 }, 0.5, 2)
			end)

			self:Delay(0.96666666666)

			TweenService:Create(
				presentRocket,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			TweenService:Create(
				rocketLauncher,
				TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ Transparency = 1 }
			):Play()
		end,
		Shoot = function(position, _, duration, _)
			local start = self.Model.MinigunAttachment.Start
			local worldPosition = start.WorldPosition

			EmitterManager.Emit("SnowMinigunFire", start.WorldCFrame)

			local face = self.Face(position)

			TweenService:Create(
				self.Model.RootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = face }
			):Play()

			local clone = Santabot:WaitForChild("Snowball"):Clone()
			local v6 = CFrame.new(worldPosition, position) - worldPosition
			local v7 = CFrame.new(position) * v6

			clone.CFrame = CFrame.new(worldPosition, position)
			clone.Parent = workspace.Trash

			ItemDrop.Drop(worldPosition, v7, clone, 5, -0.9, 3.7, function(p)
				return CFrame.Angles(p, p, 0)
			end):andThen(function(_)
				clone:Destroy()
				EmitterManager.Emit("SnowExplosionSmall", v7)
			end)
		end
	}

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.MaxParts = 1
	overlapParams.FilterDescendantsInstances = { workspace.Map:FindFirstChild("Destructibles", true) }

	local destructibleParticles = game.ReplicatedStorage.Assets.Effects.Particles.DestructibleParticles

	self.PositionOffset += Vector3.new(0, 1.2, 0)

	function self.OnStepFunction(_)
		if flag then
			return
		end

		local partBoundsInRadius = workspace:GetPartBoundsInRadius(self.Model.PrimaryPart.Position, 4, overlapParams)

		if partBoundsInRadius and partBoundsInRadius[1] then
			local child = destructibleParticles:FindFirstChild(partBoundsInRadius[1].Parent.Name)

			if child then
				local clone = child:Clone()
				clone.Size = Vector3.new()
				clone:PivotTo(partBoundsInRadius[1].Parent:GetModelCFrame())
				clone.Parent = workspace.Trash

				for _, child2 in ipairs(clone:GetChildren()) do
					if child2:IsA("ParticleEmitter") then
						child2:Emit(child2:GetAttribute("EmitCount"))
					elseif child2:IsA("Sound") then
						child2:Play()
					end
				end

				partBoundsInRadius[1].Parent:Destroy()

				TimescaleUtilities.Delay(10, function()
					clone:Destroy()
				end)
			else
				warn(string.format("Unknown particle for destructible %s", partBoundsInRadius[1].Parent.Name))
				partBoundsInRadius[1].Parent:Destroy()
			end
		end
	end
end

return Animator