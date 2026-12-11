local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local BoneUtil = require(ReplicatedStorage.Shared.Modules.BoneUtil)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local SpotlightTech = ReplicatedStorage.Assets.Effects.Misc.SpotlightTech

local Animator = {}
Animator.__index = Animator

local function makeMotorC0AxisAimer(p, vector3: Vector3, vector3_2: Vector3?)
	local unit = (vector3_2 or Vector3.new(0, 0, 1)).Unit
	local unit2 = vector3.Unit

	local part0 = p.Part0
	assert(part0, "Motor6D has no Part0")

	local c0 = p.C0

	local function projectOntoPlane(vector: Vector3, unit3: Vector3) -- 2 equivalent calls inferred from this helper
		return vector - unit3 * vector:Dot(unit3)
	end

	return function(vector3_3: Vector3)
		local cframe = part0.CFrame * c0

		local vectorToObjectSpace = cframe:VectorToObjectSpace(vector3_3 - cframe.Position)

		if vectorToObjectSpace.Magnitude < 1e-6 then
			return
		end

		local v = projectOntoPlane(vectorToObjectSpace, unit2) -- inferred equivalent call
		local v2 = projectOntoPlane(unit, unit2) -- inferred equivalent call

		if v.Magnitude < 1e-6 or v2.Magnitude < 1e-6 then
			return
		end

		local unit3 = v.Unit
		local unit4 = v2.Unit

		local v3 = math.atan2(unit2:Dot(unit4:Cross(unit3)), (unit4:Dot(unit3)))

		return c0 * CFrame.fromAxisAngle(unit2, v3)
	end
end

local function findAnimation(animations, childName, value)
	local instance = animations:FindFirstChild(childName)

	if not instance then
		return nil
	end

	local v = instance:IsA("Animation") and instance
	local v2 = instance:IsA("Folder") and instance

	if v then
		return v
	end

	if not v2 then
		return nil
	end

	local instance2 = v2:FindFirstChild((tostring(value or 0)))

	if not instance2 then
		return nil
	end

	local v3 = instance2:IsA("Animation") and instance2
	local v4 = instance2:IsA("Folder") and instance2

	if v3 then
		return v3
	end

	if v4 then
		return v4:FindFirstChildOfClass("Animation")
	end

	return nil
end

function Animator:Initialize()
	local clone = SpotlightTech:FindFirstChild("SpotlightFloor"):Clone()
	local attachment = Instance.new("Attachment")
	attachment.Parent = workspace.CurrentCamera

	local sounds = self.Model.Sounds
	local v = {}

	for _, child in sounds:GetChildren() do
		table.insert(v, child.Value)
	end

	EasySound.Preload(v)

	local v2 = EasySound.Create({
		id = sounds.BeamLoop.Value,
		parent = self.Model.PrimaryPart,
		volume = 0.2,
		audioGroup = "Towers",
		looped = true,
		timeScaled = true
	})

	local v3 = Animation.new({
		Track = findAnimation(self.Model.Animations, "Attack", 0),
		Target = self.Model.AnimationController
	})

	self._activated = false

	local function updateSpotlightModel(p, p2)
		if self._currentWeapon ~= self.Model.Weapon then
			self._currentWeapon = self.Model.Weapon
		end

		local base = self.Model.Weapon:FindFirstChild("Base", true)
		local base2 = base and base:FindFirstChild("Base")
		local hinge = base and base:FindFirstChild("Hinge")

		if self._goalPosition then
			local configuration = self.Model.Weapon:FindFirstChild("Configuration", true)

			if base2 or hinge then
				if base2 then
					if p then
						local unit = (-Vector3.new(0, 0, 1)).Unit
						local unit2 = (Vector3.new(1, 0, 0)).Unit

						local part0 = base2.Part0
						assert(part0, "Motor6D has no Part0")

						local c0 = base2.C0

						local function projectOntoPlane(vector: Vector3, unit3: Vector3) -- 2 equivalent calls inferred from this helper
							return vector - unit3 * vector:Dot(unit3)
						end

						base2.C0 = (function(vector3: Vector3)
							local cframe = part0.CFrame * c0

							local vectorToObjectSpace = cframe:VectorToObjectSpace(vector3 - cframe.Position)

							if vectorToObjectSpace.Magnitude < 1e-6 then
								return
							end

							local v4 = projectOntoPlane(vectorToObjectSpace, unit2) -- inferred equivalent call
							local v5 = projectOntoPlane(unit, unit2) -- inferred equivalent call

							if v4.Magnitude < 1e-6 or v5.Magnitude < 1e-6 then
								return
							end

							local unit3 = v4.Unit
							local unit4 = v5.Unit

							local v6 = math.atan2(unit2:Dot(unit4:Cross(unit3)), (unit4:Dot(unit3)))

							return c0 * CFrame.fromAxisAngle(unit2, v6)
						end)(self._goalPosition)
					else
						local c0 = base2.C0
						local unit = (-Vector3.new(0, 0, 1)).Unit
						local unit2 = (Vector3.new(1, 0, 0)).Unit

						local part0 = base2.Part0
						assert(part0, "Motor6D has no Part0")

						local c0_2 = base2.C0

						local function projectOntoPlane(vector: Vector3, unit3: Vector3) -- 2 equivalent calls inferred from this helper
							return vector - unit3 * vector:Dot(unit3)
						end

						base2.C0 = c0:Lerp((function(vector3: Vector3)
							local cframe = part0.CFrame * c0_2

							local vectorToObjectSpace = cframe:VectorToObjectSpace(vector3 - cframe.Position)

							if vectorToObjectSpace.Magnitude < 1e-6 then
								return
							end

							local v4 = projectOntoPlane(vectorToObjectSpace, unit2) -- inferred equivalent call
							local v5 = projectOntoPlane(unit, unit2) -- inferred equivalent call

							if v4.Magnitude < 1e-6 or v5.Magnitude < 1e-6 then
								return
							end

							local unit3 = v4.Unit
							local unit4 = v5.Unit

							local v6 = math.atan2(unit2:Dot(unit4:Cross(unit3)), (unit4:Dot(unit3)))

							return c0_2 * CFrame.fromAxisAngle(unit2, v6)
						end)(self._goalPosition), p2 * 5)
					end
				end

				if hinge then
					if p then
						local unit = (-Vector3.new(0, 0, 1)).Unit
						local unit2 = (Vector3.new(0, 1, 0)).Unit

						local part0 = hinge.Part0
						assert(part0, "Motor6D has no Part0")

						local c0 = hinge.C0

						local function projectOntoPlane(vector: Vector3, unit3: Vector3) -- 2 equivalent calls inferred from this helper
							return vector - unit3 * vector:Dot(unit3)
						end

						hinge.C0 = (function(vector3: Vector3)
							local cframe = part0.CFrame * c0

							local vectorToObjectSpace = cframe:VectorToObjectSpace(vector3 - cframe.Position)

							if vectorToObjectSpace.Magnitude < 1e-6 then
								return
							end

							local v4 = projectOntoPlane(vectorToObjectSpace, unit2) -- inferred equivalent call
							local v5 = projectOntoPlane(unit, unit2) -- inferred equivalent call

							if v4.Magnitude < 1e-6 or v5.Magnitude < 1e-6 then
								return
							end

							local unit3 = v4.Unit
							local unit4 = v5.Unit

							local v6 = math.atan2(unit2:Dot(unit4:Cross(unit3)), (unit4:Dot(unit3)))

							return c0 * CFrame.fromAxisAngle(unit2, v6)
						end)(self._goalPosition)
					else
						local c0 = hinge.C0
						local unit = (-Vector3.new(0, 0, 1)).Unit
						local unit2 = (Vector3.new(0, 1, 0)).Unit

						local part0 = hinge.Part0
						assert(part0, "Motor6D has no Part0")

						local c0_2 = hinge.C0

						local function projectOntoPlane(vector: Vector3, unit3: Vector3) -- 2 equivalent calls inferred from this helper
							return vector - unit3 * vector:Dot(unit3)
						end

						hinge.C0 = c0:Lerp((function(vector3: Vector3)
							local cframe = part0.CFrame * c0_2

							local vectorToObjectSpace = cframe:VectorToObjectSpace(vector3 - cframe.Position)

							if vectorToObjectSpace.Magnitude < 1e-6 then
								return
							end

							local v4 = projectOntoPlane(vectorToObjectSpace, unit2) -- inferred equivalent call
							local v5 = projectOntoPlane(unit, unit2) -- inferred equivalent call

							if v4.Magnitude < 1e-6 or v5.Magnitude < 1e-6 then
								return
							end

							local unit3 = v4.Unit
							local unit4 = v5.Unit

							local v6 = math.atan2(unit2:Dot(unit4:Cross(unit3)), (unit4:Dot(unit3)))

							return c0_2 * CFrame.fromAxisAngle(unit2, v6)
						end)(self._goalPosition), p2 * 5)
					end
				end
			else
				local arms = configuration and configuration:FindFirstChild("Arms")

				if arms then
					for _, objectValue in arms:GetChildren() do
						if not objectValue:IsA("ObjectValue") then
							continue
						end

						local value = objectValue.Value

						if value then
							value.CFrame = BoneUtil.faceWorldPositionLockAxis(
								value,
								self._goalPosition,
								-Vector3.new(1, 0, 0),
								CFrame.Angles(1.5707963267948966, -1.5707963267948966, 0)
							)
						end
					end
				end

				self:Face(self._goalPosition)
			end
		end
	end

	local function isJailed(): boolean -- 2 equivalent calls inferred from this helper
		if self.Model:GetAttribute("Ignore") == true then
			return true
		end

		local statusEffectRenderer = self.StatusEffectRenderer

		if statusEffectRenderer and statusEffectRenderer:has(Enum2.StatusEffect.Jailed) then
			return true
		end

		return false
	end

	local fn
	local preSimulationConnection = RunService.PreSimulation:Connect(function(dt)
		local v4 = dt * GameState.TimeScale

		if isJailed() then -- inferred equivalent call
			if self._activated then
				fn(false)
			end

			self._goalPosition = nil
			self._spotlightTargetPosition = nil
			clone:PivotTo(CFrame.new(0, -5000, 0))
		else
			if not self._activated then
				clone:PivotTo(CFrame.new(0, -5000, 0))
				return
			end

			if self._spotlightTargetPosition then
				local lerped = clone:GetPivot():Lerp(CFrame.new(self._spotlightTargetPosition), v4 * 5)
				attachment.WorldCFrame = lerped
				clone:PivotTo(lerped)
			end

			updateSpotlightModel(false, v4)
		end
	end)

	local v4 = true
	local count = 0
	fn = function(flag: boolean)
		count += 1
		local v5 = count
		local activated = self._activated

		self._activated = flag

		if flag then
			if activated == flag then
				clone:ScaleTo(self.Stats.Attributes.SpotlightRadius * 2)

				if self._spotlightTargetPosition then
					attachment.WorldCFrame = CFrame.new(self._spotlightTargetPosition)
					clone:PivotTo(CFrame.new(self._spotlightTargetPosition))
				end
			else
				v3:Play()
				EasySound.Play({
					id = sounds.Activate.Value,
					parent = self.Model.PrimaryPart,
					audioGroup = "Towers",
					playbackSpeed = 1,
					timeScaled = true,
					destroyOnEnd = true
				})

				self:Delay(0.5, function()
					if v5 ~= count or not self._activated then
						return
					end

					v2:Play()
					clone:ScaleTo(self.Stats.Attributes.SpotlightRadius * 2)

					if self._spotlightTargetPosition then
						attachment.WorldCFrame = CFrame.new(self._spotlightTargetPosition)
						clone:PivotTo(CFrame.new(self._spotlightTargetPosition))
					end
				end)
			end
		else
			if not v4 and flag ~= activated then
				EasySound.Play({
					id = sounds.Deactivate.Value,
					parent = self.Model.PrimaryPart,
					audioGroup = "Towers",
					playbackSpeed = 1,
					timeScaled = true,
					destroyOnEnd = true
				})

				self:Delay(0.2, function()
					v2:Stop()
				end)
			end

			v4 = false

			clone:PivotTo(CFrame.new(0, -5000, 0))
		end

		local configuration = self.Model.Weapon:FindFirstChild("Configuration", true)

		if not configuration then
			return
		end

		local neons = configuration:FindFirstChild("Neons")
		local vfx = configuration:FindFirstChild("VFX")

		if neons then
			for _, objectValue in neons:GetChildren() do
				if not objectValue:IsA("ObjectValue") then
					continue
				end

				local value = objectValue.Value

				if not value then
					continue
				end

				if flag and flag ~= activated then
					self:Delay(0.5, function()
						if v5 ~= count or not self._activated then
							return
						end

						value.Color = Color3.fromRGB(211, 190, 150)
					end)
				elseif flag and flag == activated then
					value.Color = Color3.fromRGB(211, 190, 150)
				else
					value.Color = Color3.new(0.2, 0.2, 0.2)
				end
			end
		end

		if vfx then
			for _, objectValue in vfx:GetChildren() do
				if not objectValue:IsA("ObjectValue") then
					continue
				end

				local value = objectValue.Value

				if not value then
					continue
				end

				local beam = value:FindFirstChildWhichIsA("Beam")

				if beam then
					if flag then
						beam.Width0 = 0.5
						beam.Width1 = self.Stats.Attributes.SpotlightRadius * 2
					end

					local attachment2

					if flag then
						attachment2 = attachment
					end

					beam.Attachment1 = attachment2
					beam.Enabled = flag
				end

				EmitterManager.toggle(value, flag)

				for _, emitter in value:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter:Clear()
					end
				end
			end
		end
	end

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("Position"):Connect(function()
		self._goalPosition = nil
		self._spotlightTargetPosition = nil
		fn(false)
	end))

	self.OnUpgrade:Connect(function(p)
		clone:ScaleTo(self.Stats.Attributes.SpotlightRadius * 2)
		local v5, timePosition, speed

		if v3.Controller then
			v5 = v3.Controller.IsPlaying
			timePosition = v3.Controller.TimePosition
			speed = v3.Controller.Speed
		else
			v5 = false
			timePosition = 0
			speed = 1
		end

		local animation = findAnimation(self.Model.Animations, "Attack", p)

		if animation then
			v3:Stop(0)
			v3 = nil

			v3 = Animation.new({ Track = animation, Target = self.Model.AnimationController })

			if v5 then
				v3:Play()
				v3.Controller.TimePosition = timePosition
				v3.Controller.Speed = speed
			end
		end

		updateSpotlightModel(true)
		fn(self._activated)
	end)

	clone:PivotTo(CFrame.new(0, -5000, 0))
	clone.Parent = workspace.CurrentCamera
	clone:ScaleTo(self.Stats.Attributes.SpotlightRadius * 2)

	self.Maid:Mark(clone)
	self.Maid:Mark(attachment)
	self.Maid:Mark(function()
		EasySound.Destroy(v2)
	end)

	self.Executables = {
		ActivateSpotlight = function()
			fn(true)
		end,
		DeactivateSpotlight = function()
			fn(false)
		end,
		TriggerConfusionSpotlight = function()
			EasySound.Play({
				id = sounds.Confusion.Value,
				parent = self.Model.PrimaryPart,
				audioGroup = "Towers",
				playbackSpeed = 1,
				volume = 0.8,
				timeScaled = true,
				destroyOnEnd = true
			})
		end
	}

	fn(false)

	self:Thread(function()
		if isJailed() then -- inferred equivalent call
			self._goalPosition = nil
			self._spotlightTargetPosition = nil
		else
			local target = self:FindTarget()

			if not target then
				return
			end

			local primaryPart = target.PrimaryPart

			if not primaryPart then
				return
			end

			self._goalPosition = primaryPart.Position
			self._spotlightTargetPosition = target.PrimaryPart.Node.WorldPosition
		end
	end)

	self.Maid:Mark(preSimulationConnection)
end

return Animator