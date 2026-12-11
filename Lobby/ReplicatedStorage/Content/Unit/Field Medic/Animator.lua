local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local v = { Graveyard = "GraveyardShield" }

local Animator = {}
Animator.__index = Animator

local function toggleParticles(folder, enabled: boolean)
	for _, emitter in pairs(folder:GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

local function convert_rgb_to_vertex(beamColor: Color3) -- 1 equivalent call inferred from this helper
	return (Vector3.new(beamColor.R, beamColor.G, beamColor.B))
end

function Animator:Initialize()
	local name = self.Model.Name
	local animations = self.Model:WaitForChild("Animations")
	self.animController = self.Model:WaitForChild("AnimationController")

	self._walkAnim = Animation.new({
		Track = animations.Walk,
		Target = self.animController,
		IgnorePriority = true
	})

	self._walkFiringAnim = Animation.new({
		Track = animations.WalkFiring,
		Target = self.animController,
		IgnorePriority = true
	})

	self._idleAnim = Animation.new({
		Track = animations.Idle,
		Target = self.animController,
		IgnorePriority = true
	})

	self._moving = true
	self._firing = false
	self._firingWeight = 0.0001
	self._beams = {}
	self._beamCount = 0
	self._weaponHandle = self.Model:WaitForChild("Weapon").Handle
	self._beamColor = self.Model:GetAttribute("BeamColor")

	self.Model.Destroying:Connect(function()
		if self._beamLoopPlayer then
			self._beamLoopPlayer:Stop()
			EasySound.Destroy(self._beamLoopPlayer)
			self._beamLoopPlayer = nil
		end
	end)

	self.Executables = {
		ShootState = function(flag: boolean)
			if flag then
				self:_doIdle()
			else
				self:_doWalk()
			end
		end,
		Death = function()
			self.Dead = true

			self._walkAnim:Stop()
			self._walkFiringAnim:Stop()
			self._idleAnim:Stop()

			Animation.new({ Track = animations.Death, Target = self.animController }):Play()

			if self._beamLoopPlayer then
				self._beamLoopPlayer:Stop()
				EasySound.Destroy(self._beamLoopPlayer)
				self._beamLoopPlayer = nil
			end

			local death = self.Model.HumanoidRootPart:FindFirstChild("Death")

			if death and death:IsA("Sound") then
				EasySound.Play({
					id = death.SoundId,
					parent = death.Parent,
					volume = death.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end,
		UpdateTargets = function(p)
			self:_updateTargets(p)

			local start = self.Model.GunRig.Handle.Start

			if self._beamCount < 1 and self._firing then
				self._firing = false
				toggleParticles(start, false)
				self._firingWeight = 0.0001
				self._walkAnim:AdjustWeight(1 - self._firingWeight)
				self._walkFiringAnim:AdjustWeight(self._firingWeight)

				local beamTrigger = self._weaponHandle:FindFirstChild("BeamTrigger")
				local beamLoop = self._weaponHandle:FindFirstChild("BeamLoop")

				if self._beamLoopPlayer then
					self._beamLoopPlayer:Stop()
					EasySound.Destroy(self._beamLoopPlayer)
					self._beamLoopPlayer = nil
				end

				if beamTrigger and beamTrigger:IsA("Sound") then
					beamTrigger:Stop()
				end

				if beamLoop and beamLoop:IsA("Sound") then
					beamLoop:Stop()
				end
			elseif not self._firing then
				self._firing = true
				toggleParticles(start, true)
				self._firingWeight = 0.9999
				self._walkAnim:AdjustWeight(1 - self._firingWeight)
				self._walkFiringAnim:AdjustWeight(self._firingWeight)

				local beamTrigger = self._weaponHandle:FindFirstChild("BeamTrigger")

				if beamTrigger and beamTrigger:IsA("Sound") then
					EasySound.Play({
						id = beamTrigger.SoundId,
						parent = beamTrigger.Parent,
						volume = beamTrigger.Volume,
						destroyOnEnd = true,
						audioGroup = "Towers"
					})
				end

				TimescaleUtilities.ConditionalDelay(0.25, function()
					return self._firing and not self.Dead
				end, function()
					local beamLoop = self._weaponHandle:FindFirstChild("BeamLoop")

					if beamLoop and beamLoop:IsA("Sound") then
						if not self._beamLoopPlayer then
							self._beamLoopPlayer = EasySound.Create({
								id = beamLoop.SoundId,
								parent = beamLoop.Parent,
								volume = beamLoop.Volume,
								looped = true,
								audioGroup = "Towers"
							})
						end

						self._beamLoopPlayer:Play()
					end
				end)
			end
		end,
		Shield = function(model, flag: boolean, flag2: boolean)
			if not model:IsA("Model") then
				return
			end

			local primaryPart = model.PrimaryPart

			if not primaryPart then
				return
			end

			if flag then
				local v2 = v[name]

				local clone = (v2 and ReplicatedStorage.Assets.Effects.Client:FindFirstChild(v2) or ReplicatedStorage.Assets.Effects.Buffs.HexShield):Clone()

				if self._beamColor then
					clone.Part.Mesh.VertexColor = convert_rgb_to_vertex(self._beamColor) -- inferred equivalent call
					local colorSequence = ColorSequence.new(self._beamColor)
					clone.Part.Hex.Color = colorSequence
					clone.Part.ShatterFX.Hex.Color = colorSequence
					clone.Part.ShatterFX.Wave.Color = colorSequence
				end

				clone:PivotTo(model:GetPivot())
				clone.Parent = model

				local weldConstraint = clone:FindFirstChild("WeldConstraint", true)

				if weldConstraint then
					weldConstraint.Part1 = primaryPart
				else
					clone.Part.WeldConstraint.Part1 = primaryPart
				end
			else
				local part = model:FindFirstChild(v[name] or "HexShield")

				if part then
					if flag2 then
						local v2 = part:IsA("BasePart") and part or part.PrimaryPart

						if not v2 then
							part:Destroy()
							return
						end

						local shatterFX = v2:FindFirstChild("ShatterFX")

						if not shatterFX then
							part:Destroy()
							return
						end

						EmitterManager.manualEmit(shatterFX)

						v2.Anchored = true
						v2.Transparency = 1

						local weldConstraint = v2:FindFirstChild("WeldConstraint")

						if weldConstraint then
							weldConstraint:Destroy()
						end

						local sound = v2:FindFirstChild("Sound")

						if sound then
							sound:Play()
						end

						Debris:AddItem(part, 0.65)
					else
						part:Destroy()
					end
				end
			end
		end
	}

	local airdropData = self.Replicator.State.airdropData

	if airdropData then
		self:spawnAnimation(airdropData)
	else
		self:_doWalk()
	end
end

function Animator:spawnAnimation(data)
	local landTime = data.landTime
	local path = self.Path
	local scalar = path:GetScalar(self.PathDistance)
	local scalar2 = path:GetScalar(self.PathDistance - 0.1)
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")
	local parent

	if self.Model.Name == "Frost Legion" then
		parent = false
	else
		parent = self.Model:FindFirstChild("Parachute")
	end

	local v2 = -humanoidRootPart.HeightOffset.Position

	local v3 = CFrame.lookAt(scalar, scalar2) * CFrame.new(v2)
	local position = v3.Position
	local cframe = CFrame.lookAt(data.dropPosition, (Vector3.new(position.X, data.dropPosition.Y, position.Z)))

	self.Model:PivotTo(cframe)

	local v4 = Animation.new({
		Track = self.Model:WaitForChild("Animations"):WaitForChild("Parachute"),
		Target = self.animController
	}):Play()

	if parent then
		parent.Transparency = 0
		local deploy = parent:FindFirstChild("Deploy")

		if deploy and deploy:IsA("Sound") then
			EasySound.Play({
				id = deploy.SoundId,
				parent = parent,
				volume = deploy.Volume,
				destroyOnEnd = true,
				audioGroup = "Towers"
			})
		end
	end

	local magnitude = (cframe.Position - v3.Position).Magnitude
	local function updateTween(p)
		local lerped = cframe:Lerp(v3, p)
		local v5 = math.acos((lerped.LookVector:Dot(v3.LookVector))) * 0.5
		local v6 = v5 ~= v5 and 0 or v5
		self.Model:PivotTo(lerped * CFrame.Angles(0, 0, v6) * CFrame.Angles(math.rad(magnitude * (1 - p) * 0.5), 0, 0))
	end

	local function onFinished()
		if parent then
			parent.Transparency = 1
			local land = parent:FindFirstChild("Land")

			if land and land:IsA("Sound") then
				EasySound.Play({
					id = land.SoundId,
					parent = parent,
					volume = land.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end

		v4:Stop()
	end

	local v5 = workspace:GetServerTimeNow() - data.spawnTime
	local tweenInfo = TweenInfo.new(landTime - v5, Enum.EasingStyle.Quad)
	NewTween(self.Model, tweenInfo, updateTween, onFinished)
end

function Animator:_doWalk()
	local v2 = self.Speed / 3.5

	self._idleAnim:Stop()

	self._walkAnim:Play()
	self._walkAnim:AdjustSpeed(v2)
	self._walkAnim:AdjustWeight(1 - self._firingWeight)

	self._walkFiringAnim:Play()
	self._walkFiringAnim:AdjustSpeed(v2)
	self._walkFiringAnim:AdjustWeight(self._firingWeight)

	self._moving = true
end

function Animator:_doIdle()
	self._walkAnim:Stop()
	self._walkFiringAnim:Stop()
	self._idleAnim:Play()
	self._moving = false
end

function Animator._face(p, vector3: Vector3)
	local humanoidRootPart = p.Model.HumanoidRootPart
	local cframe = CFrame.new(
		humanoidRootPart.CFrame.Position,
		(Vector3.new(vector3.X, humanoidRootPart.Position.Y, vector3.Z))
	)

	NewTween(p.Model.HumanoidRootPart, TweenInfo.new(0.3), function(p2)
		humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(cframe, p2)
	end)
end

function Animator:_createBeam(instance)
	if self._beams[instance] then
		return
	end

	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local beamClone

	if not humanoidRootPart then
		return beamClone
	end

	local handle = self.Model:WaitForChild("GunRig").Handle
	local start = handle.Start
	beamClone = handle.Beam:Clone()
	beamClone.Name = "BeamClone"
	beamClone.Parent = handle
	beamClone.Attachment0 = start
	beamClone.Enabled = true
	beamClone.CurveSize0 = Random.new():NextNumber(-2, 2)
	beamClone.CurveSize1 = Random.new():NextNumber(-2, 2)

	if self._beamColor then
		beamClone.Color = ColorSequence.new(self._beamColor)
	end

	local center = humanoidRootPart:FindFirstChild("Center")

	if center == nil then
		center = Instance.new("Attachment", instance.PrimaryPart)
		center.Name = "Center"
	end

	beamClone.Attachment1 = center

	self._beamCount += 1
	self._beams[instance] = beamClone

	return beamClone
end

function Animator:_removeBeam(p)
	local beam = self._beams[p]

	if beam == nil then
		return
	end

	self._beamCount -= 1
	beam:Destroy()

	self._beams[p] = nil
end

function Animator:_updateTargets(list)
	for k, _ in pairs(self._beams) do
		if not table.find(list, k) then
			self:_removeBeam(k)
		end
	end

	for _, item in ipairs(list) do
		if self._beams[item] then
			continue
		end

		local beam = self:_createBeam(item)
		self._beams[item] = beam
	end
end

return Animator