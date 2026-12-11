local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Face(p, state, p2, p3)
	if p2 == "X" then
		local lookVector = state.Part1.CFrame.lookVector
		local unit = (p.p - state.Part1.Position).Unit

		local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295

		state.C0 *= CFrame.Angles(0, v, 0)
	elseif p2 == "Y" then
		local v = CFrame.new(self.Model.Torso.Position) * p3

		local v2 = -v.ZVector
		local yVector = v.YVector

		local p4 = v:toObjectSpace(p).p

		local dot = p4:Dot(v2)
		local v3 = math.atan2(p4:Dot(yVector), dot)

		state.C0 = p3 * CFrame.Angles(math.clamp(v3, -0.15, 0.35) / 2, 0, 0)
	end
end

function Animator:FireMissile(instance, p, value)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	self:Face(primaryPart.CFrame, self.Model.Waist.Pivot, "X")
	self:Face(primaryPart.CFrame, self.Model.Pivot.Torso, "Y", self.defaultCannon)

	local parent = self.Model.Rockets.Rocket1

	if self.MissileLeft then
		parent = self.Model.Rockets.Rocket2
	end

	self.MissileLeft = not self.MissileLeft

	local clone = parent.Fire:Clone()
	clone.Parent = parent
	clone.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
	clone:Play()
	delay(clone.TimeLength, function()
		clone:Destroy()
	end)

	parent.Start.Flash:Emit(1)
	p.Start = CFrame.new(parent.Start.WorldPosition)
	local calcDuration = Projectile:CalcDuration(p)
	Projectile:Throw(p)
	wait(calcDuration)

	EffectsController.Explosion({
		["Position"] = p.End,
		Radius = value or 6,
		Color = BrickColor.new("Pastel blue-green"),
		Sound = 440145223,
		Material = Enum.Material.Neon,
		Particles = false,
		Visible = true
	})
end

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	self:Face(primaryPart.CFrame, self.Model.Waist.Pivot, "X")
	self:Face(primaryPart.CFrame, self.Model.Pivot.Torso, "Y", self.defaultCannon)

	local v = self.Model.Torso.Start1

	if self.Left then
		v = self.Model.Torso.Start2
	end

	self.Left = not self.Left

	local clone = v.Parent.Fire:Clone()
	clone.Parent = v.Parent
	clone:Play()
	delay(clone.TimeLength, function()
		clone:Destroy()
	end)

	v.Flash:Emit(1)
	v.Spark:Emit(1)

	self:Delay(self.Cooldown)
end

function Animator:Initialize()
	self.defaultCannon = self.Model.Pivot.Torso.C0
	self.lastFire = tick()
	self.slowing = true

	self.Replicator:Set("DisplayName", "Mark III")
	self.Left = false
	self.MissileLeft = false

	local v = self:Animate("Walk", { Priority = Enum.AnimationPriority.Core })
	v:Play()

	self.Connections:Mark(self.Replicator:GetStateChangedSignal("Speed"):Connect(function(p)
		if p == 0 then
			v:Stop()
			return
		end

		v:Play()

		v:AdjustSpeed(p / (v.Length * 3.5))
	end))

	self.Executables = {
		Missile = function(p, p2, p3)
			self:FireMissile(p, p2, p3)
		end,
		Death = function(_, _)
			self.Dead = true
			EffectsController.Explosion({
				["Position"] = self.Model.HumanoidRootPart.Position,
				Radius = self.ExplosionRadius or 6,
				Color = BrickColor.new("Br. yellowish orange"),
				Sound = 4725504496,
				Material = Enum.Material.Neon,
				Particles = true,
				Visible = true
			})

			for _, descendant in pairs(self.Model:GetDescendants()) do
				if descendant:IsA("SpecialMesh") then
					descendant.TextureId = ""
				elseif descendant:IsA("BasePart") then
					descendant.BrickColor = BrickColor.new("Black")
					descendant.Material = Enum.Material.CorrodedMetal
					descendant.CollisionGroupId = 1
					descendant.CanCollide = true

					if descendant:IsA("MeshPart") then
						descendant.TextureID = ""
					end
				end
			end

			local clone = game.ReplicatedStorage.Assets.Effects.Particles.Fire:Clone()
			clone.Parent = self.Model.Torso
			clone.Enabled = true

			self.Model:BreakJoints()
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and self.Dead == false then
			if self.slowing then
				self.slowing = false

				TweenService:Create(
					self.Model.Torso.Barrel1,
					TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
					{ MaxVelocity = 0.3 }
				):Play()

				TweenService:Create(
					self.Model.Torso.Barrel2,
					TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
					{ MaxVelocity = 0.3 }
				):Play()
			end

			self:Fire(target)
		elseif self.Dead == false and self.slowing == false and tick() - self.lastFire >= 0.5 then
			self.slowing = true
			TweenService:Create(
				self.Model.Torso.Barrel1,
				TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ MaxVelocity = 0 }
			):Play()
			TweenService:Create(
				self.Model.Torso.Barrel2,
				TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ MaxVelocity = 0 }
			):Play()
		end
	end)
end

return Animator