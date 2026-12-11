local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)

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

function Animator:Fire(instance)
	local primaryPart = instance.PrimaryPart

	if not primaryPart then
		return
	end

	local parent = self.Model.Weapon.Gun1
	local gun2 = self.Model.Weapon.Gun2
	parent = self.Left and gun2 or parent
	local start = parent.Start
	local fire = parent.Fire

	self:Face(primaryPart.CFrame, self.Model.Waist.Pivot, "X")
	self:Face(primaryPart.CFrame, self.Model.Pivot.Torso, "Y", self.defaultCannon)

	EasySound.Play({
		id = fire.SoundId,
		parent = parent,
		volume = fire.Volume,
		destroyOnEnd = true,
		audioGroup = "Towers"
	})

	start.Flash:Emit(1)
	start.Spark:Emit(1)

	self.Left = not self.Left

	self:Delay(self.Cooldown)
end

function Animator:Initialize()
	self.defaultCannon = self.Model.Pivot.Torso.C0
	self.Replicator:Set("DisplayName", "Mark I")
	self.Left = false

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

			local assets = game.ReplicatedStorage:FindFirstChild("Assets")

			local particles = assets and assets:FindFirstChild("Effects") and assets.Effects:FindFirstChild("Particles")
			local fire = particles and particles:FindFirstChild("Fire")
			local clone = fire and fire:Clone()

			if clone then
				clone.Parent = self.Model.Torso
				clone.Enabled = true
			end

			clone.Parent = self.Model.Torso
			clone.Enabled = true

			self.Model:BreakJoints()
		end
	}

	self:Thread(function()
		local target = self:FindTarget()

		if target and self.Dead == false then
			self:Fire(target)
		end
	end)
end

return Animator