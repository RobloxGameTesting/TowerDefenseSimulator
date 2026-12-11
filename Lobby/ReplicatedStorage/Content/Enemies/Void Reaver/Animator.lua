local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

function createBeam(position, p)
	local clone = game.ReplicatedStorage.Assets.Effects.Mob.VoidBall:Clone()
	clone:SetPrimaryPartCFrame(CFrame.new(position))

	clone.Tail.Transparency = 1
	clone.Tail.Mesh.Scale = Vector3.new(0, 0, 0)
	clone.Area.Mesh.Scale = Vector3.new(0, 0, 0)
	clone.Area.Transparency = 1
	clone.Void.Size = Vector3.new(0, 0, 0)
	clone.Void.Transparency = 1
	clone.Parent = workspace.CurrentCamera
	clone.Void.Death:Play()

	TweenService:Create(
		clone.Area.Mesh,
		TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
		{ Scale = Vector3.new(p, p, p) }
	):Play()

	TweenService:Create(clone.Area, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
		Transparency = 0.3
	}):Play()

	TweenService:Create(clone.Void, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
		Size = Vector3.new(p, p, p),
		Transparency = 0
	}):Play()

	TweenService:Create(
		clone.Tail.Mesh,
		TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
		{ Scale = Vector3.new(p, 0.5, 0.5) }
	):Play()

	TweenService:Create(
		clone.Tail.Mesh,
		TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0),
		{ Scale = Vector3.new(p, 0.5, 0.5) }
	):Play()
	TweenService:Create(clone.Tail, TweenInfo.new(0.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
		Transparency = 0.3
	}):Play()

	TimescaleUtilities.Delay(0.5, function()
		TweenService:Create(
			clone.Area.Mesh,
			TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
			{ Scale = Vector3.new(0, 0, 0) }
		):Play()

		TweenService:Create(
			clone.Area.Mesh,
			TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
			{ Scale = Vector3.new(0, 0, 0) }
		):Play()
		TweenService:Create(
			clone.Area,
			TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
			{
				CFrame = clone.Area.CFrame * CFrame.Angles(0, 12.566370614359172, 0)
			}
		):Play()

		TweenService:Create(
			clone.Void,
			TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
			{ Size = Vector3.new(0, 0, 0), Transparency = 1 }
		):Play()

		TweenService:Create(
			clone.Tail.Mesh,
			TweenInfo.new(1.5, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
			{
				Scale = Vector3.new(p * 3, 0, 0)
			}
		):Play()

		TimescaleUtilities.Delay(1.5, function()
			clone:Destroy()
		end)
	end)
end

function Animator:Initialize()
	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	function self.Spike(position, p, p2)
		local clone = ReplicatedStorage.Assets.Effects.Mob.VoidSpike:Clone()

		clone.CFrame = CFrame.new(position)
		clone.Transparency = 1
		clone.Size = Vector3.new(0, 0, 0)

		local vector3 = Vector3.new(p, p * 2, p)

		clone.Parent = workspace.Trash
		TweenService:Create(clone, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out, 0, false, 0), {
			Size = vector3,
			Transparency = 0,
			CFrame = CFrame.new(position + Vector3.new(0, p2, 0))
		}):Play()

		clone.Exp:Play()

		TimescaleUtilities.Delay(0.2, function()
			TweenService:Create(
				clone,
				TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{
					Transparency = 1,
					CFrame = CFrame.new(position),
					Size = Vector3.new(p / 2, p / 4, p / 2)
				}
			):Play()
			TimescaleUtilities.Delay(0.4, function()
				clone:Destroy()
			end)
		end)
	end

	local v = Animation.new({
		Track = self.Model.Animations.Hold,
		Target = self.Model.AnimationController
	}):Play()
	v:AdjustSpeed(0.17)

	self.Executables = {
		Face = function(p)
			self.Face(p)
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)
			clone.BrickColor = BrickColor.new("Black")

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.31)
			self.Model.Head.Hit:Play()
			self.Model.Head.Stomp:Play()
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
		DeathBeam = function(p, items)
			for _, item in pairs(items) do
				if item ~= nil then
					createBeam(item, p)
				end
			end
		end,
		Portal = function()
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Hoard:Play()
		end,
		Slash = function(p, items, p2)
			Animation.new({
				Track = self.Model.Animations.Slash,
				Target = self.Model.AnimationController
			}):Play()

			self.Model.Head.Slash:Play()
			self:Delay(0.7)
			self.Model.Weapon.Sword.Blade.Trail.Enabled = true
			self:Delay(0.1)
			coroutine.wrap(function(object)
				for _, item in pairs(items) do
					if item ~= nil then
						object.Spike(item, p, 0.5)
					end

					object:Delay(p2)
				end
			end)(self)
			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 0.7, 0.5)
			self:Delay(0.65)
			self.Model.Weapon.Sword.Blade.Trail.Enabled = false
		end,
		Sprinting = function()
			Animation.new({
				Track = self.Model.Animations.Sprint,
				Target = self.Model.AnimationController
			}):Play():AdjustSpeed(self.Speed / 3.5)
		end,
		Rage = function(duration, p, duration2)
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()
			v:Stop()

			self:Delay(0.4875)
			local clone = self.Model.Weapon.Sword:Clone()
			clone.PrimaryPart.Anchored = true

			local count = #workspace.Map.Paths["1"]:GetChildren()

			local v2 = CFrame.new(
				self.Model.Weapon.Sword.PrimaryPart.Position,
				workspace.Map.Paths["1"][count].Position + Vector3.new(0, 3, 0)
			) * CFrame.Angles(0, 3.141592653589793, 0) - self.Model.Weapon.Sword.PrimaryPart.Position
			clone:SetPrimaryPartCFrame(CFrame.new(
				self.Model.Weapon.Sword.PrimaryPart.Position,
				workspace.Map.Paths["1"][count].Position + Vector3.new(0, 3, 0)
			) * CFrame.Angles(0, 3.141592653589793, 1.5707963267948966))

			clone.Parent = workspace.CurrentCamera
			TweenService:Create(
				clone.PrimaryPart,
				TweenInfo.new(duration2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{
					CFrame = CFrame.new(workspace.Map.Paths["1"][count].Position + Vector3.new(0, 3, 0)) * v2 * CFrame.new(0, 0, -7)
				}
			):Play()
			self.Model.Weapon.Sword:Destroy()
			self.Model.Head.Throw:Play()
			TimescaleUtilities.Delay(duration2, function()
				EffectsController.Explosion({
					["Position"] = workspace.Map.Paths["1"][count].Position,
					Radius = 15,
					Color = BrickColor.new("Royal purple"),
					Sound = 440145223,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})
			end)
			self:Delay(1.1)

			local clone2 = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone2.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone2.Orientation = Vector3.new(90, -90, 0)
			clone2.BrickColor = BrickColor.new("Black")

			Animation.new({
				Track = self.Model.Animations.Stomp,
				Target = self.Model.AnimationController
			}):Play()
			TimescaleUtilities.Delay(0.31, function()
				self.Model.Head.Hit:Play()
				self.Model.Head.Stomp:Play()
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
				game.Debris:AddItem(clone2, duration)
				Shaker:Shake({ 2, 4, 0.5, 1 }, 2, 0.5)
			end)
			self:Delay(0.25)

			self.Model.Folder.Helmet.Transparency = 1
			self.Model.Folder.Mask.Transparency = 1
			self.Model.Folder.Glow.HelmetGlow.Transparency = 1
			self.Model.Folder.Glow.FinalHair.Transparency = 0
			self.Model.Folder.Helmet.Emitter:Emit(60)
			self.Model.Folder.Helmet.Break:Play()
			local v3 = {
				self.Model.Folder.Glow.FinalHair,
				self.Model.Folder.Glow.Spike1,
				self.Model.Folder.Glow.Spike2,
				self.Model.Folder.Glow.ChestGlow,
				self.Model.Folder.Glow.SleeveGlow1,
				self.Model.Folder.Glow.SleeveGlow2,
				self.Model["Right Arm"]
			}

			for _, instance in pairs(v3) do
				local color = instance.Color
				instance.Color = Color3.fromRGB(10, 10, 10)
				instance.Material = Enum.Material.Neon

				TweenService:Create(
					instance,
					TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
					{ Transparency = 0, Color = color }
				):Play()
			end

			self:Delay(1)
			self.Model.Head.Scream:Play()
			self.Model.Weapon.LeftEnergy.Rage.Enabled = true
			self.Model.Weapon.RightEnergy.Rage.Enabled = true
			self.Model.Folder.Boot1.Rage.Enabled = true
			self.Model.Folder.Boot2.Rage.Enabled = true
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play():AdjustSpeed(0.5)

			local v2 = {
				self.Model["Left Arm"],
				self.Model["Left Leg"],
				self.Model["Right Arm"],
				self.Model["Right Leg"],
				self.Model.Torso,
				self.Model.Head
			}

			self.Model.Weapon.LeftEnergy.Rage.Enabled = false
			self.Model.Weapon.RightEnergy.Rage.Enabled = false
			self.Model.Folder.Boot1.Rage.Enabled = false
			self.Model.Folder.Boot2.Rage.Enabled = false
			self.Model.Torso.Emitter1.Enabled = false
			self.Model.Torso.Emitter2.Enabled = false
			self.Model.Torso.Emitter3.Enabled = false
			self.Model.Head.Fall:Play()
			self:Delay(8)

			for _, v3 in pairs(v2) do
				v3.DeathEmitter.Enabled = true
			end

			for _, part in pairs(self.Model:GetDescendants()) do
				if part:IsA("BasePart") then
					TweenService:Create(
						part,
						TweenInfo.new(16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{ Transparency = 1 }
					):Play()
				end
			end

			self:Delay(8)
			self.Model.Head.Dead:Play()
			self:Delay(8)

			for _, v3 in pairs(v2) do
				v3.DeathEmitter.Enabled = false
			end
		end
	}
end

return Animator