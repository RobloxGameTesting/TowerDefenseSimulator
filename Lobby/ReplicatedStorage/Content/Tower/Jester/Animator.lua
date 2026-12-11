local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local EmitterManager2 = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local SharedControllerFunctions = require(ReplicatedStorage.Client.Modules.SharedControllerFunctions)

local Animator = {}
Animator.__index = Animator

local v = {
	[Enum2.JesterBomb.Fire] = "Fire",
	[Enum2.JesterBomb.Ice] = "Ice",
	[Enum2.JesterBomb.Poison] = "Poison",
	[Enum2.JesterBomb.Confusion] = "Confusion"
}

local v2 = { ["The Flea"] = true, ["The Beast"] = true }

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
local posionPuddles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("PosionPuddles")

local function getGroundPosition(goal: Vector3)
	local filterDescendantsInstances = {}

	for _, childName in { "Ground", "Cliff", "Boundaries" } do
		local child = workspace:FindFirstChild(childName)

		if child then
			table.insert(filterDescendantsInstances, child)
		end
	end

	local environment = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Environment")

	if environment then
		table.insert(filterDescendantsInstances, environment)
	end

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances

	local raycastResult = workspace:Raycast(goal + Vector3.new(0, 100, 0), -Vector3.new(0, 200, 0), raycastParams)
	return if raycastResult then raycastResult.Position else goal
end

local function getPrimaryPart(model) -- 2 equivalent calls inferred from this helper
	local handle = model:FindFirstChild("Handle")

	if handle and handle:IsA("BasePart") then
		return handle
	end

	return model:FindFirstChildWhichIsA("BasePart", true)
end

local function getCorrectBombModel(model)
	if model:IsA("Model") then
		if not model.PrimaryPart then
			model.PrimaryPart = getPrimaryPart(model) -- inferred equivalent call
		end

		for _, motor6D in model:GetDescendants() do
			if motor6D:IsA("Motor6D") then
				motor6D:Destroy()
			end
		end

		return model
	else
		local model2 = Instance.new("Model")
		model2.Name = model.Name

		for _, child in model:GetChildren() do
			child.Parent = model2
		end

		model2.PrimaryPart = getPrimaryPart(model2) -- inferred equivalent call

		for _, motor6D in model2:GetDescendants() do
			if motor6D:IsA("Motor6D") then
				motor6D:Destroy()
			end
		end

		model2.Parent = model.Parent
		model:Destroy()
		return model2
	end
end

function Animator:GetRigPart(p: string)
	local gunRig = self.Model:FindFirstChild("GunRig")

	if not gunRig then
		return nil
	end

	if p == "Center" then
		return gunRig:FindFirstChild("Bomb")
	elseif p == "Right" then
		return gunRig:FindFirstChild("BombRight") or gunRig:FindFirstChild("RigBombRight")
	elseif p == "Left" then
		return gunRig:FindFirstChild("BombLeft") or gunRig:FindFirstChild("RigBombLeft")
	end

	return nil
end

function Animator:GetHeldBombCFrame(p)
	local configuration = self.Model.Weapon:FindFirstChild("Configuration")
	local bombRotation = configuration and configuration:GetAttribute("BombRotation")
		or CFrame.Angles(0, -1.5707963267948966, 0)
	assert(typeof(bombRotation) == "CFrame", "Jester BombRotation must be a CFrame")
	return p.CFrame * bombRotation
end

function Animator:ToggleModel(part, p)
	if not part then
		return
	end

	if part:IsA("BasePart") then
		part.Transparency = p and 0 or 1
	end

	for _, part2 in part:GetDescendants() do
		if part2:IsA("BasePart") then
			part2.Transparency = p and 0 or 1
		end
	end
end

function Animator:ApplyBombs(bomb, bomb2)
	local level = self:GetLevel()
	local function fn(bomb3, p)
		local clone = self.bombs[bomb3].Model:Clone()
		clone.Parent = self.Model.Weapon
		local v3

		if p == "Center" then
			v3 = "Bomb"
		elseif p == "Right" then
			v3 = "BombRight"
		else
			v3 = p == "Left" and "BombLeft"
		end

		local rigPart = self:GetRigPart(p) or self.Model.GunRig:FindFirstChild(v3)
		assert(rigPart, `Jester Animator: Could not find GunRig part for hand {p}`)

		local heldBombCFrame = self:GetHeldBombCFrame(rigPart)

		local part = clone:IsA("Model") and clone.PrimaryPart

		if not part then
			part = clone:FindFirstChild("Handle")

			if not (part and part:IsA("BasePart")) then
				part = clone:FindFirstChildWhichIsA("BasePart", true)
			end
		end

		if clone:IsA("PVInstance") then
			clone:PivotTo(heldBombCFrame)
		elseif part then
			part.CFrame = heldBombCFrame
		end

		for _, descendant in clone:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.Anchored = false
			elseif descendant:IsA("Motor6D") or descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
				descendant:Destroy()
			end
		end

		if part then
			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Parent = part
			weldConstraint.Part0 = part
			weldConstraint.Part1 = rigPart
		end

		EmitterManager.toggle(clone, true)

		return clone
	end

	if bomb ~= nil then
		if self.bomb1.model ~= nil then
			self.bomb1.model:Destroy()
		end

		self.bomb1.bomb = bomb
		local model = fn(bomb, level >= 4 and "Right" or "Center")
		self.bomb1.model = model
	end

	if bomb2 ~= nil then
		if self.bomb2.model ~= nil then
			self.bomb2.model:Destroy()
		end

		self.bomb2.bomb = bomb2
		local model = fn(bomb2, "Left")
		self.bomb2.model = model
	end

	if self.bomb1.model ~= nil then
		self:ToggleModel(self.bomb1.model, true)
	end

	if self.bomb2.model ~= nil then
		self:ToggleModel(self.bomb2.model, true)
	end

	if self.Model.Name == "Clown" then
		for k, v3 in v do
			self.Model[v3].Transparency = 1

			if bomb == k or bomb2 == k then
				self.Model[v3].Transparency = 0
			end
		end
	end
end

function Animator:UpdatePuddles(items, flag: boolean)
	local serverTimeNow = workspace:GetServerTimeNow()

	for k, puddle in self.Puddles do
		if items[k] then
			continue
		end

		for _, v3 in puddle do
			v3:Destroy()
		end

		self.Puddles[k] = nil
	end

	for k, item in items do
		if self.Puddles[k] then
			continue
		end

		local v3 = math.max(0, item.Ends - serverTimeNow)
		local raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Ground") }
		local clones = {}

		for _, asset in item.Assets do
			local position = asset.CFrame.Position
			local raycastResult = workspace:Raycast(
				position + Vector3.new(0, 100, 0),
				Vector3.new(0, -1000, 0),
				raycastParams
			)

			if raycastResult then
				local clone = posionPuddles:WaitForChild((tostring(asset.Id))):Clone()

				local magnitude = (clone.Size * Vector3.new(1, 0, 1)).Magnitude
				local v4 = item.Radius / magnitude
				local v5 = clone.Size * v4

				clone.Size = Vector3.new(0, 0, 0)
				clone.CFrame = asset.CFrame.Rotation + raycastResult.Position + Vector3.new(0, 0.2, 0)
				clone.Parent = self.PuddlesFolder

				if flag then
					local size = clone.Size

					NewTween(clone, tweenInfo, function(p)
						clone.Size = size:Lerp(v5, p)
					end)

					TimescaleUtilities.Delay(tweenInfo.Time, function()
						if clone:IsDescendantOf(workspace) then
							local v6 = math.max(0, item.Ends - serverTimeNow)

							NewTween(clone, TweenInfo.new(v6), function(p)
								clone.Transparency = 1 * p
							end)
						end
					end)
				else
					clone.Transparency = serverTimeNow / item.Ends

					NewTween(clone, TweenInfo.new(v3), function(p)
						clone.Transparency = 1 * p
					end)
				end

				TimescaleUtilities.Delay(v3, function()
					clone:Destroy()
				end)

				table.insert(clones, clone)
			else
				warn(`Jester: No ground found for poison puddle at {position}`)
			end
		end

		self.Puddles[k] = clones
	end
end

function Animator:Initialize()
	self._repositionToken = 0

	if self.Replicator and self.Replicator.GetStateChangedSignal then
		self.Replicator:GetStateChangedSignal("Position"):Connect(function()
			self._repositionToken += 1
		end)
	end

	self.Puddles = {}
	self.PuddlesFolder = Instance.new("Folder")
	self.PuddlesFolder.Parent = self.Model
	self.PuddlesFolder.Name = "Puddles"

	local gunRig = self.Model:FindFirstChild("GunRig")

	if gunRig then
		local bombRight = gunRig:FindFirstChild("RigBombRight")

		if bombRight and not gunRig:FindFirstChild("BombRight") then
			bombRight.Name = "BombRight"
		end

		local bombLeft = gunRig:FindFirstChild("RigBombLeft")

		if bombLeft and not gunRig:FindFirstChild("BombLeft") then
			bombLeft.Name = "BombLeft"
		end

		for _, motor6D in gunRig:GetDescendants() do
			if not motor6D:IsA("Motor6D") then
				continue
			end

			if motor6D.Name == "RigBombMotor6D" then
				motor6D.Name = "Bomb"
			elseif motor6D.Name == "RigBombRightMotor6D" then
				motor6D.Name = "BombRight"
			elseif motor6D.Name == "RigBombLeftMotor6D" then
				motor6D.Name = "BombLeft"
			end
		end
	end

	local bombs = self.Model:WaitForChild("Bombs")
	local correctBombModel = getCorrectBombModel(self.Model:WaitForChild("Weapon"):WaitForChild("Fire"))
	self.bomb1 = { bomb = Enum2.JesterBomb.Fire, model = correctBombModel }

	self.bomb2 = { bomb = nil, model = nil }

	local rigPart = self:GetRigPart("Center")
	local primaryPart = correctBombModel.PrimaryPart

	if rigPart and primaryPart then
		primaryPart.Anchored = false
		local weldConstraint = primaryPart:FindFirstChildWhichIsA("WeldConstraint")

		if not weldConstraint or weldConstraint.Part1 ~= rigPart then
			if weldConstraint then
				weldConstraint:Destroy()
			end

			correctBombModel:PivotTo(self:GetHeldBombCFrame(rigPart))
			local weldConstraint2 = Instance.new("WeldConstraint")
			weldConstraint2.Part0 = primaryPart
			weldConstraint2.Part1 = rigPart
			weldConstraint2.Parent = primaryPart
		end
	end

	self.bombs = {
		[Enum2.JesterBomb.Fire] = {
			Model = getCorrectBombModel(bombs:WaitForChild("Fire")),
			Emitter = "FireExplosion"
		},
		[Enum2.JesterBomb.Ice] = {
			Model = getCorrectBombModel(bombs:WaitForChild("Ice")),
			Emitter = "IceExplosion"
		},
		[Enum2.JesterBomb.Poison] = {
			Model = getCorrectBombModel(bombs:WaitForChild("Poison")),
			Emitter = "BileExplosion"
		},
		[Enum2.JesterBomb.Confusion] = {
			Model = getCorrectBombModel(bombs:WaitForChild("Confusion")),
			Emitter = "ConfuseExplosion"
		}
	}

	self.right = true

	if self.Model.Name == "Clown" then
		self.Model[v[Enum2.JesterBomb.Fire]].Transparency = 0
	end

	if not (v2[self.Model.Name] or self.FBXModel) then
		local torso = self.Model:FindFirstChild("Torso")
		local primaryPart2 = self.Model.PrimaryPart
		local leftShoulder = torso and torso:FindFirstChild("Left Shoulder")
		local rightShoulder = torso and torso:FindFirstChild("Right Shoulder")
		local bomb = primaryPart2 and primaryPart2:FindFirstChild("Bomb")
		local bombLeft = primaryPart2 and primaryPart2:FindFirstChild("BombLeft")
		local bombRight = primaryPart2 and primaryPart2:FindFirstChild("BombRight")

		if leftShoulder and rightShoulder and bomb and bombLeft and bombRight then
			SharedControllerFunctions.RegisterJoints(self, {
				leftShoulder,
				rightShoulder,
				bomb,
				bombLeft,
				bombRight
			})
		end
	end

	function self.AimAt(p, p2)
		local position = self.Model.PrimaryPart.Position
		local v3 = (position - p).Magnitude / (p2 * 3)

		local v4 = position:lerp(p, 0.5) + Vector3.new(0, -v3, 0)

		self:Face(p)

		if not (v2[self.Model.Name] or self.FBXModel) then
			SharedControllerFunctions.AimArmsAt(self, v4)
			SharedControllerFunctions.AimHeadAt(self, v4)
		end
	end

	self:UpdatePuddles(self.Replicator:Get("PosionPuddles") or {}, false)
	self.Replicator:GetStateChangedSignal("PosionPuddles"):Connect(function(p)
		self:UpdatePuddles(p, true)
	end)

	self.Executables = {
		ThrowBomb = function(p, data, p2, p3)
			local repositionToken = self._repositionToken
			local level = self:GetLevel()
			local bomb1 = p3 and self.bomb1 or self.bomb2
			local v3 = workspace:GetServerTimeNow() - p2

			local v4 = self.State.Cooldown * self.Stats.Attributes.AimTime
			local v5 = level >= 4 and 4 or 0
			local v6 = level < 4 and "Fire" or p3 and "Right" or "Left"
			local v7 = self:Animate(v6)
			local length = v7.Length or 1

			v7:AdjustSpeed(not length and 1 or 1 / (v4 / (length * self.Stats.Attributes.AnimTimes[tostring(v5)][v6])))
			self.AimAt(data.goal, data.gravity)

			task.spawn(function()
				TimescaleUtilities.Wait((math.clamp(v4 - v3, 0, 1e999)))

				if repositionToken ~= self._repositionToken or not self:IsAlive() then
					return
				end

				v7:AdjustSpeed(1 * GameState.TimeScale)

				local clone = self.bombs[p].Model:Clone()
				clone.Parent = workspace.CurrentCamera
				self:ToggleModel(clone, true)
				EmitterManager.toggle(clone, true)

				bomb1.visible = false
				self:ToggleModel(bomb1.model, false)

				local part = bomb1.model

				if part then
					local model = bomb1.model
					part = model:FindFirstChild("Handle")

					if not (part and part:IsA("BasePart")) then
						part = model:FindFirstChildWhichIsA("BasePart", true)
					end
				end

				if part then
					EmitterManager.toggle(part, false)
					local fire = part:FindFirstChild("Fire")

					if fire then
						EasySound.Play({
							id = fire.SoundId,
							parent = part,
							audioGroup = "Towers",
							playbackSpeed = Random.new():NextNumber(fire.PlaybackSpeed * 0.9, fire.PlaybackSpeed * 1.2),
							destroyOnEnd = true,
							volume = fire.Volume or 1
						})
					end
				end

				local number = Random.new():NextNumber()

				ItemDrop.Drop(
					data.start,
					data.goal,
					clone,
					data.dtMultiplier,
					data.gravity,
					data.velocity,
					function(p4, p5, p6)
						local v8 = CFrame.lookAt(p5, p6) * CFrame.Angles(number + p4, 0, 0)
						return v8 - v8.Position
					end
				):andThen(function(_)
					clone:Destroy()
					EmitterManager2.Emit(
						self.bombs[p].Emitter,
						CFrame.new(getGroundPosition(data.goal)),
						data.radius,
						nil,
						true,
						"Towers"
					)
				end)
			end)
		end,
		EquipBomb = function(p, p2)
			local level = self:GetLevel()
			local cooldown = self.State.Cooldown
			local v3 = cooldown * self.Stats.Attributes.EquipTime

			local v4 = v3 * self.Stats.Attributes.AnimTimes[level < 4 and "0" or "4"].Equip

			local v5 = self:Animate("Equip")
			local length = v5.Length or 1

			v5:AdjustSpeed(not length and 1 or 1 / (cooldown / length))
			self:Delay(v4)

			self:ApplyBombs(p, p2)

			self:Delay(v3 - v4)
		end,
		UpdateBombs = function(p, p2)
			self:ApplyBombs(p, p2)
		end
	}
end

return Animator