local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local UpgradesStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.UpgradesStore)

local modules = {
	Spike = require(script:WaitForChild("SpikeAnimator", 1)),
	Landmine = require(script:WaitForChild("LandmineAnimator", 1)),
	BearTrap = require(script:WaitForChild("BearTrapAnimator", 1))
}

local Animator = {}
Animator.__index = Animator

local function setModelTransparency(folder, transparency: number)
	local enabled = transparency < 1

	for _, descendant in pairs(folder:GetDescendants()) do
		if descendant:FindFirstAncestor("VFX") then
			continue
		end

		if descendant:IsA("BasePart") then
			if descendant:GetAttribute("AlwaysInvisible") then
				descendant.Transparency = 1
			else
				descendant.Transparency = transparency
			end
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Enabled = enabled
		end
	end
end

local function trapNameToModelName(p: string, p2: number)
	if p == "Spike" then
		return if p2 < 2 then "SingleSpike" else "QuadSpike"
	elseif p == "Landmine" then
		return if p2 == 4 then "C4" else "Landmine"
	elseif p == "BearTrap" then
		return "BearTrap"
	end
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")

	self._traps = {}
	local handAttachment

	if self.FBXModel then
		handAttachment = self.Model.PrimaryPart:FindFirstChild("HandAttachment", true)
	else
		handAttachment = self.Model.GunRig.Handle
	end

	self._handAttachment = handAttachment

	self._throwAnim = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Fire")["0"].Fire,
		Preload = true,
		IgnorePriority = true
	})

	self._throwAnim.Controller.Ended:Connect(function()
		self:_equipTrap(self.Replicator:Get("CurrentTrap") or "Spike", self:GetLevel())
	end)
	self._equipAnim = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Fire")["0"].Equip,
		IgnorePriority = true
	})

	self.Executables = {
		EquipTrap = function(p: string)
			self:_equipTrap(p, self:GetLevel())
		end,
		TriggerTrap = function(p: string, ...)
			local v = { ... }
			local trap = self._traps[p]

			if trap and trap.onTriggered then
				trap:onTriggered(unpack(v))
			end
		end,
		DetonateLandmine = function(p: string, vector3: Vector3, p2: number, p3: number)
			local v = self._traps and self._traps[p]

			if v then
				v:onTriggered(p2)
			else
				modules.Landmine.explodeFromTower(self.Model, self.FBXModel ~= nil, p3, vector3, p2)
			end
		end
	}

	self:_updateTraps(self.Replicator:Get("Traps") or {})
	self.Replicator:GetStateChangedSignal("Traps"):Connect(function(options)
		self:_updateTraps(options or {})
	end)

	local v = self:GetLevel()
	self.Replicator:GetStateChangedSignal("Upgrade"):Connect(function(p: number)
		local currentTrap = self.Replicator:Get("CurrentTrap")
		local v2 = v
		local v3

		if currentTrap == "Spike" then
			v3 = v2 < 2 and "SingleSpike" or "QuadSpike"
		elseif currentTrap == "Landmine" then
			v3 = v2 == 4 and "C4" or "Landmine"
		else
			v3 = currentTrap == "BearTrap" and "BearTrap" or nil
		end

		local v4

		if currentTrap == "Spike" then
			v4 = p < 2 and "SingleSpike" or "QuadSpike"
		elseif currentTrap == "Landmine" then
			v4 = p == 4 and "C4" or "Landmine"
		else
			v4 = currentTrap == "BearTrap" and "BearTrap" or nil
		end

		if v3 ~= v4 then
			self:_equipTrap(currentTrap, p)
		end

		v = p
	end)

	self.Replicator:GetStateChangedSignal("Range"):Connect(function()
		if UpgradesStore.getState().model == self.Model then
			UpgradesStore.updateZone({ range = self:GetRange() })
		end
	end)

	self.OnDestroy:Connect(function()
		for _, trap in pairs(self._traps) do
			trap:Destroy()
		end

		self._traps = nil
	end)
end

function Animator:_updateTraps(items)
	for k, trap in self._traps do
		if items[k] ~= nil then
			continue
		end

		trap:Destroy()
		self._traps[k] = nil
	end

	for k, item in pairs(items) do
		local trap = self._traps[k]

		if trap then
			local v = item.lifespan / item.maxLifespan
			local decayTime = trap.root.DecayTime
			decayTime.Enabled = true
			TweenService:Create(decayTime.Progress.Bar, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {
				Size = UDim2.fromScale(v, 1),
				BackgroundColor3 = Color3.fromRGB(255, 136, 17):Lerp(Color3.fromRGB(117, 0, 0), 1 - v)
			}):Play()
		else
			self:_placeTrap(item.name, k, item.position, item.velocity, item.stats, item.explosionRadiusMultiplier)
		end
	end
end

function Animator:_placeTrap(p: string, p2: string, vector3: Vector3, p3: number, p4, p5: number?)
	local position = self.Model.PrimaryPart.Position
	local length = self._throwAnim.Length or 1

	local throwTime = self.Replicator:Get("ThrowTime") or self.Stats.Attributes.ThrowTime

	local trap = self:_createTrap(p, p2, vector3, p4, p5)
	self._traps[p2] = trap

	self:_face(vector3)

	self._throwAnim:Play()

	local v = not length and 1 or 1 / (throwTime * 2.25 / length)

	self._throwAnim:AdjustSpeed(v)

	self:Delay(throwTime, function()
		if not (self.Model.Parent ~= nil and self._traps[p2]) then
			return
		end

		trap:enableModel()

		local weapon = self.Model.Weapon
		local name = trap.trapData.name
		local level = trap.trapData.level
		local v2

		if name == "Spike" then
			v2 = level < 2 and "SingleSpike" or "QuadSpike"
		elseif name == "Landmine" then
			v2 = level == 4 and "C4" or "Landmine"
		else
			v2 = name == "BearTrap" and "BearTrap" or nil
		end

		setModelTransparency(weapon[v2], 1)
		local v3

		if self.FBXModel then
			v3 = self._handAttachment.WorldPosition
		else
			v3 = self._handAttachment.Position
		end

		local drop = ItemDrop.Drop

		local position2 = trap:getFinalCFrame().Position
		local v4 = if self.FBXModel then trap.root else trap.model
		drop(v3, position2, v4, 6, -1.5, p3 / 10, function(_, p6, _)
			local cframe = CFrame.lookAt(p6, (Vector3.new(position.X, p6.Y, position.Z)))
			return (cframe - cframe.Position) * trap:getRotationMod()
		end):andThen(function()
			local main = trap.model:FindFirstChild("Main")

			if main then
				main.CFrame = trap:getFinalCFrame()
				trap:landEffect()
			end
		end)
	end)
end

function Animator:_equipTrap(p: string, p2: number)
	local v

	if p == "Spike" then
		v = p2 < 2 and "SingleSpike" or "QuadSpike"
	elseif p == "Landmine" then
		v = p2 == 4 and "C4" or "Landmine"
	else
		v = p == "BearTrap" and "BearTrap" or nil
	end

	if self._throwAnim.IsPlaying then
		self._throwAnim:Stop()
	end

	local v2 = self.Model.Weapon[v]
	setModelTransparency(v2, 0)

	for _, child in pairs(self.Model.Weapon:GetChildren()) do
		if not ((child:IsA("Folder") or child:IsA("Model")) and child ~= v2) then
			continue
		end

		setModelTransparency(child, 1)
	end

	self._equipAnim:Play()
	local v3 = self.Stats.Attributes.ThrowTime / self.Replicator:Get("ThrowTime")
	self._equipAnim:AdjustSpeed(v3)
end

function Animator:_createTrap(name: string, p: string, position: Vector3, trapStats, explosionRadiusMultiplier: number?)
	local v = {
		name = name,
		position = position,
		level = self:GetLevel(),
		towerModel = self.Model,
		fbxModel = self.FBXModel ~= nil,
		trapStats = trapStats,
		explosionRadiusMultiplier = explosionRadiusMultiplier
	}

	local trap = modules[name].new(v)
	self._traps[p] = trap

	return trap
end

function Animator:_face(vector3: Vector3)
	local primaryPart = self.Model.PrimaryPart
	primaryPart.CFrame = CFrame.new(
		primaryPart.CFrame.Position,
		(Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z))
	)
end

return Animator