local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()

function Animator:Initialize()
	self._random = random:NextNumber()
	local root = self.Model.HumanoidRootPart.root
	local torso = root.torso
	local _cframe = root.CFrame
	local position = torso.Position
	local v = torso.CFrame - torso.CFrame.Position
	local v2 = nil
	local v3 = false
	local flag = false
	local v4 = Vector3.new(0, 1.8, 0)
	local duck = torso.duck
	local cframe = duck.CFrame
	local humanoidRootPart = self.Model.HumanoidRootPart

	humanoidRootPart.Move:Play()
	humanoidRootPart.Move2:Play()

	local v5 = v

	torso.Position = position - Vector3.new(0, 1.8, 0)

	local flak_L = self.Model.Flak_L
	local flak_R = self.Model.Flak_R
	local missile_L = self.Model.Missile_L
	local missile_R = self.Model.Missile_R

	local v6 = { flak_L.Fire1, flak_L.Fire2, flak_R.Fire1, flak_R.Fire2 }
	local v7 = {
		missile_L.Fire1,
		missile_L.Fire2,
		missile_L.Fire3,
		missile_L.Fire4,
		missile_R.Fire1,
		missile_R.Fire2,
		missile_R.Fire3,
		missile_R.Fire4
	}

	local v8 = nil

	function self.Face(p)
		Vector3.new(p.X, torso.TransformedWorldCFrame.Position.Y, p.Z)

		local vector3 = Vector3.new(p.X, torso.TransformedWorldCFrame.Position.Y, p.Z)

		v5 = torso.Parent.TransformedWorldCFrame:Inverse() * CFrame.lookAt(
			torso.TransformedWorldCFrame.Position,
			vector3
		)
	end

	local v9 = { humanoidRootPart.Quack1, humanoidRootPart.Quack2, humanoidRootPart.Quack3 }

	function self.Quack()
		v9[random:NextInteger(1, #v9)]:Play()
		Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
	end

	local total = 0
	local v10 = random:NextNumber(2, 4)

	local overlapParams = OverlapParams.new()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	overlapParams.MaxParts = 1
	overlapParams.FilterDescendantsInstances = { workspace.Map:FindFirstChild("Destructibles", true) }

	local destructibleParticles = game.ReplicatedStorage.Assets.Effects.Particles.DestructibleParticles

	function self.OnStepFunction(p)
		if flag then
			return
		end

		total += p * 2 * self.Speed * GameState.TimeScale
		local cframe2 = CFrame.Angles(p * (self.Speed * 2), 0, 0)
		self.Model.BackWheels.BackWheelsMotor6D.C1 *= cframe2
		self.Model.FrontWheels.FrontWheelsMotor6D.C1 *= cframe2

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
				game.Debris:AddItem(clone, 10)
			end
		end

		v10 -= p

		if v10 <= 0 then
			v10 = random:NextNumber(25, 36)
			self.Quack()
		end

		if v2 then
			self.Face(v2)
		else
			v5 = v
		end

		local v11 = v3 and position or position - v4

		local v12 = tick() * 3

		local v13 = v5 - v5.Position + v11
		torso.CFrame = torso.CFrame:Lerp(v13, p * 5) * CFrame.new(
			0,
			math.abs((math.noise(total + self._random, total * 0.5))) * 0.07,
			0
		) * CFrame.Angles(
			math.noise(total + self._random, total * 0.3) * 0.01,
			0,
			math.noise(total + self._random, total * 0.5) * 0.01
		)

		duck.CFrame = cframe * CFrame.new(0, math.cos(v12) * 0.1, 0) * CFrame.Angles(math.sin(v12) * 0.3, 0, 0)
	end

	local v11 = true
	local v12 = 1

	self.Executables = {
		DamageBase = function()
			game.ReplicatedStorage.Assets.Effects.Particles.CropParticles:FindFirstChild("Wheat"):Clone()
			local clone = game.ReplicatedStorage.Assets.Effects.Particles.CropParticles:FindFirstChild("Wheat"):Clone()
			clone.Transparency = 1
			clone.CanCollide = false
			clone.CanQuery = false
			clone.Anchored = true
			clone:PivotTo(self.Model:GetModelCFrame())
			clone.Parent = workspace

			for _, descendant in pairs(clone:GetDescendants()) do
				if descendant:IsA("ParticleEmitter") then
					descendant:Emit(descendant:GetAttribute("EmitCount"))
				elseif descendant:IsA("Sound") then
					descendant:Play()
				end
			end

			TimescaleUtilities.Delay(15, function()
				clone:Destroy()
			end)
		end,
		ChainsawStart = function(p)
			local v13 = v4

			v4 = Vector3.new()

			v2 = Vector3.new(0.058, 5.976, 0.51)

			v8 = Animation.new({
				Track = self.Model.Animations.Chainsaw,
				Target = self.Model.AnimationController
			}):Play()

			local flag2 = false

			humanoidRootPart.ChainsawStart:Play()
			humanoidRootPart.ChainsawLoop:Play()

			v8:GetMarkerReachedSignal("Pause"):Connect(function()
				if flag2 then
					return
				end

				flag2 = true
				v8:AdjustSpeed(0.005)
			end)

			self:Delay(p)

			v2 = nil

			v4 = v13
		end,
		ChainsawEnd = function(p)
			local v13 = v4

			v4 = Vector3.new()
			humanoidRootPart.ChainsawLoop:Stop()
			humanoidRootPart.ChainsawEnd:Play()

			v8:AdjustSpeed(-1)

			self:Delay(p)

			v4 = v13
		end,
		Rage = function(_)
			v3 = true
		end,
		Fire = function(p, p2, p3)
			v2 = p
			local v13 = p3 * 0.5

			self:Delay(p2 * 0.5)

			humanoidRootPart.root.torso.Position += Vector3.new(0, 0, 0.5)

			self.Model.Wings.Fire:Play()

			for _, v14 in pairs(v6) do
				v14.Flash:Emit(1)
				v14.Spark:Emit(1)

				for _ = 1, 3 do
					Laser:Cast({
						["Start"] = v14.WorldPosition,
						Pos = p + Vector3.new(
							random:NextNumber(-v13, v13),
							random:NextNumber(-v13, v13),
							random:NextNumber(-v13, v13)
						),
						Color = BrickColor.new("Cork"),
						Transparency = 0.1,
						Size = 0.04,
						Fade = 90,
						Type = "Bullet",
						Bullet = "Normal"
					})
				end
			end

			self:Delay(p2 * 0.5)
			v2 = nil
		end,
		Death = function()
			flag = true
			local v13 = Animation.new({
				Track = self.Model.Animations.Die,
				Target = self.Model.AnimationController
			}):Play()

			local flag2 = false

			v13:GetMarkerReachedSignal("SmallDuck"):Connect(function()
				if flag2 then
					return
				end

				flag2 = true
				v13:AdjustSpeed(0.01)

				local clone = self.Effect:Clone()
				clone.Parent = self.Effect.Parent

				self.Model.SmallDuck.Transparency = 1
				self.Model.SmallDuckGlasses.Transparency = 1
				clone:PivotTo(humanoidRootPart.root.torso.duck.TransformedWorldCFrame)

				for _, particle in pairs(self.Particles) do
					particle.Color = ColorSequence.new(Color3.new(245, 205, 48))
					particle:Emit(7)
				end
			end)
		end,
		Missiles = function(p, radius, list)
			v2 = list[1]
			local v13 = Animation.new({
				Track = self.Model.Animations.Missile,
				Target = self.Model.AnimationController
			}):Play()

			local flag2 = false

			v13:GetMarkerReachedSignal("Pause"):Connect(function()
				if flag2 then
					return
				end

				flag2 = true
				v13:AdjustSpeed(0.01)
			end)

			local function launchMissile(worldCFrame, item, p2, p3, value)
				local p4 = worldCFrame.p
				local v14 = worldCFrame.LookVector * (value or 50)

				local v15 = item - p4
				local v16 = worldCFrame.p - worldCFrame.lookVector
				local v17 = v16

				local total2 = 0

				local clone = game.ReplicatedStorage.Assets.Effects.Projectile.DuckMissile:Clone()
				clone.Parent = workspace.Trash
				clone.Loop:Play()
				clone.Fire:Play()
				local heartbeatConnection = nil
				local RunService = game:GetService("RunService")
				heartbeatConnection = RunService.Heartbeat:connect(function(p5)
					total2 += p5
					local v18 = (total2 / p2) ^ 1.5

					if v18 >= 1 then
						heartbeatConnection:disconnect()
						clone:Destroy()

						return EffectsController.Explosion({
							["Position"] = item,
							Radius = radius,
							Color = BrickColor.new("Br. yellowish orange"),
							Sound = 4725504496,
							Material = Enum.Material.Neon,
							Particles = true,
							Visible = true
						})
					else
						worldCFrame = worldCFrame:Lerp(CFrame.lookAt(Vector3.new(), Vector3.new(0, 1, 0)), p5 * 0.5)

						worldCFrame = worldCFrame:Lerp(CFrame.lookAt(Vector3.new(), Vector3.new(0, 1, 0)), p5 * 0.5)

						v14 = worldCFrame.LookVector * (value or 50)

						local v19 = math.sin(v18 * 3.141592653589793)
						local v20 = math.cos(v18 * 1.8707963267948966 - 0.3)
						local v21 = p4 + v15 * v18 + v14 * v19
						local cframe2 = CFrame.new(v16, v21)
						local _position = (cframe2 * CFrame.Angles(0, 0, 3.141592653589793 * v18 * p3) * CFrame.new(v19 * v20 * 10, 0, 0)).Position
						local position2 = (cframe2 * CFrame.Angles(0, 0, 3.141592653589793 * v18 * p3) * CFrame.new(v19 * v20 * 10, 0, 0)).Position
						clone.CFrame = CFrame.new(v17, position2)

						v16 = v21
						v17 = position2
					end
				end)
			end

			self:Delay(p * 0.5)

			task.spawn(function()
				for i, item in ipairs(list) do
					launchMissile(v7[i].WorldCFrame, item, 2, 1, 15)
					self:Delay(0.1)
				end
			end)

			self:Delay(p * 0.5)

			v13:AdjustSpeed(-1)
			v2 = nil
		end,
		Bullet = function(pos)
			v11 = not v11
			v12 += 1

			if v12 > 4 then
				v12 = 1
			end

			local child = self.Model:FindFirstChild("Minigun_" .. (v11 and "L" or "R")):FindFirstChild("Fire" .. v12)

			v2 = pos

			child.Flash:Emit(1)
			child.Smoke:Emit(1)

			Laser:Cast({
				["Start"] = child.WorldPosition,
				Pos = pos,
				Color = BrickColor.new("Cork"),
				Transparency = 0.1,
				Size = 0.04,
				Fade = 90,
				Type = "Bullet",
				Bullet = "Normal"
			})
		end,
		Minigun = function(p, p2)
			v2 = p2.Position
			local v13 = Animation.new({
				Track = self.Model.Animations.Missile,
				Target = self.Model.AnimationController
			}):Play()

			local flag2 = false

			v13:GetMarkerReachedSignal("Pause"):Connect(function()
				if flag2 then
					return
				end

				flag2 = true
				v13:AdjustSpeed(0.01)
			end)

			self:Delay(p * 0.5)
			self.Model.HumanoidRootPart.MinigunFire:Play()

			self:Delay(p * 0.5)
			self.Model.HumanoidRootPart.MinigunFire:Stop()
			self.Model.HumanoidRootPart.MinigunEnded:Play()

			v13:AdjustSpeed(-1)
			v2 = nil
		end,
		Quack = self.Quack
	}
end

return Animator