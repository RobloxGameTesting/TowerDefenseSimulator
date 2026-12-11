local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera

local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)

local PathPlacementCursorController = require(ReplicatedStorage.Client.Controllers.Game.PathPlacementCursorController)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local Sounds = require(script.Parent.Sounds)

local VolumeMultiplier = Sounds.VolumeMultiplier

local function saboteurGrenadeStartWorldPosition(model, flag: boolean?)
	if flag then
		local weapon = model:FindFirstChild("Weapon")
		assert(weapon, "Saboteur: Weapon missing")
		local configuration = weapon:FindFirstChildWhichIsA("Configuration", true)
		assert(configuration, "Saboteur: Weapon Configuration missing")
		local throw = configuration:FindFirstChild("Throw")
		assert(
			throw and throw.Value and throw.Value:IsA("Attachment"),
			"Saboteur: Weapon Configuration.Throw missing or invalid"
		)

		return throw.Value.WorldPosition
	else
		local leftArm = model:FindFirstChild("Left Arm")
		assert(leftArm, "Saboteur: Left Arm missing")
		local throw = leftArm:FindFirstChild("Throw")
		assert(throw and throw:IsA("Attachment"), "Saboteur: Left Arm.Throw missing")
		return throw.WorldPosition
	end
end

local Animator = {}
Animator.__index = Animator

local function createRangeIndicator(Workspace, position: Vector3, range: number, y: number)
	local saboteurThrowRangeRing = Instance.new("Part")
	saboteurThrowRangeRing.Name = "SaboteurThrowRangeRing"
	saboteurThrowRangeRing.Anchored = true
	saboteurThrowRangeRing.CanCollide = false
	saboteurThrowRangeRing.CanQuery = false
	saboteurThrowRangeRing.CanTouch = false
	saboteurThrowRangeRing.CastShadow = false
	saboteurThrowRangeRing.Transparency = 1
	saboteurThrowRangeRing.Size = Vector3.new(range * 2, 0.001, range * 2)
	saboteurThrowRangeRing.CFrame = CFrame.new(position.X, y + 0.2, position.Z)

	local rangeGui = Instance.new("SurfaceGui")
	rangeGui.Name = "RangeGui"
	rangeGui.Face = Enum.NormalId.Top
	rangeGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	rangeGui.PixelsPerStud = 32
	rangeGui.AlwaysOnTop = true
	rangeGui.ZOffset = 5
	rangeGui.Adornee = saboteurThrowRangeRing
	rangeGui.Parent = saboteurThrowRangeRing

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 0.9
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BorderSizePixel = 0
	frame.Parent = rangeGui

	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(1, 0)
	uiCorner.Parent = frame

	local uiStroke = Instance.new("UIStroke")
	uiStroke.Thickness = 4
	uiStroke.Color = Color3.new(1, 1, 1)
	uiStroke.Transparency = 0.2
	uiStroke.Parent = frame

	saboteurThrowRangeRing.Parent = Workspace
	return saboteurThrowRangeRing
end

local SaboteurCursor = ReplicatedStorage.Assets.Effects.Client.SaboteurCursor
local Effects = ReplicatedStorage.Assets.Effects

local cframe = CFrame.new()

local function getGrenadeProjectileName(instance)
	local weapon = instance:FindFirstChild("Weapon")

	if not weapon then
		return "SaboteurGrenade"
	end

	local configuration = weapon:FindFirstChildWhichIsA("Configuration", true)

	if not configuration then
		return "SaboteurGrenade"
	end

	local projectileName = configuration:FindFirstChild("ProjectileName")

	if not (projectileName and projectileName:IsA("StringValue")) then
		return "SaboteurGrenade"
	end

	local value = projectileName.Value

	if value == "" then
		return "SaboteurGrenade"
	end

	if Effects.Projectile:FindFirstChild(value) then
		return value
	end

	return "SaboteurGrenade"
end

local function getSaboteurGrenadeTemplate(model) -- 1 equivalent call inferred from this helper
	local grenadeProjectileName = getGrenadeProjectileName(model)
	local child = Effects.Projectile:FindFirstChild(grenadeProjectileName)
	assert(child, `Missing Assets.Effects.Projectile.{grenadeProjectileName}`)
	return child
end

local function placeSaboteurGrenadeCloneAt(clone, position: Vector3)
	if clone:IsA("BasePart") then
		clone.CanCollide = false
		clone.CanTouch = false
		clone.CanQuery = false
	end

	for _, part in clone:GetDescendants() do
		if not part:IsA("BasePart") then
			continue
		end

		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
	end

	if clone:IsA("Model") then
		if not clone.PrimaryPart then
			local handle = clone:FindFirstChild("Handle")

			if handle and handle:IsA("BasePart") then
				clone.PrimaryPart = handle
			end
		end

		assert(clone.PrimaryPart, "SaboteurGrenade Model needs PrimaryPart or Handle (BasePart)")
		clone:PivotTo(CFrame.new(position))
	elseif clone:IsA("BasePart") then
		clone.Position = position
	else
		error("SaboteurGrenade must be a BasePart or Model")
	end

	clone.Parent = workspace
end

local function hideSaboteurGrenadeClone(folder)
	for _, emitter in folder:GetDescendants() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = false
		end
	end

	if folder:IsA("BasePart") then
		folder.Transparency = 1
	elseif folder:IsA("Model") then
		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
		end
	end

	TimescaleUtilities.CleanUp(folder, 0.5)
end

local v = nil
local v2 = nil
local v3 = {}
local v4 = {}
local renderSteppedConnection = nil
local v5 = nil

local function easeOutCubic(value: number) -- 3 equivalent calls inferred from this helper
	local v6 = math.clamp(value, 0, 1)
	return 1 - (1 - v6) * (1 - v6) * (1 - v6)
end

local function easeInQuad(value: number) -- 3 equivalent calls inferred from this helper
	local v6 = math.clamp(value, 0, 1)
	return v6 * v6
end

local function entranceT(p: number, p2: number, p3: number)
	return (math.clamp((p - p2) / p3, 0, 1))
end

local function getCrosshairPivot(model) -- 2 equivalent calls inferred from this helper
	if model:IsA("Model") then
		return model:GetPivot()
	end

	local root = model:FindFirstChild("Root")
	return if root and root:IsA("BasePart") then root.CFrame else nil
end

local function resolveNamedBasePart(instance, childName: string)
	local folder = instance:FindFirstChild(childName, true)

	if not folder then
		return nil
	end

	if folder:IsA("BasePart") then
		return folder
	end

	if folder:IsA("Model") or folder:IsA("Folder") then
		if folder:IsA("Model") and folder.PrimaryPart then
			return folder.PrimaryPart
		end

		for _, part in folder:GetDescendants() do
			if part:IsA("BasePart") then
				return part
			end
		end
	end

	return nil
end

local function prepareBillboardPart(p, folder)
	for _, descendant in folder:GetDescendants() do
		if not ((descendant:IsA("WeldConstraint") or descendant:IsA("Motor6D")) and (descendant.Part0 == p or descendant.Part1 == p)) then
			continue
		end

		descendant:Destroy()
	end

	p.Anchored = true
	p.CanCollide = false
end

local function getTowerSoundPack(p) -- 4 equivalent calls inferred from this helper
	return Sounds[p.Model.Name] or Sounds.Default
end

local function playTowerSound(p, p2: string)
	local id = getTowerSoundPack(p)[p2] -- inferred equivalent call

	if type(id) ~= "number" or id == 0 then
		return
	end

	local primaryPart = p.Model.PrimaryPart

	if not primaryPart then
		return
	end

	local playbackSpeed = p2 ~= "Shoot" and 1 or Random.new():NextNumber(0.9, 1.1)

	EasySound.Play({
		id = id,
		parent = primaryPart,
		audioGroup = "Towers",
		volume = VolumeMultiplier,
		destroyOnEnd = true,
		timeScaled = true,
		playbackSpeed = playbackSpeed
	})
end

local function playTowerSoundFromMarker(p, value: string)
	if type(value) ~= "string" or value == "" or getTowerSoundPack(p)[value] == nil then -- inferred equivalent call
		return
	end

	playTowerSound(p, value)
end

local function playTowerSoundAt(object, p: string, position: Vector3)
	local id = getTowerSoundPack(object)[p] -- inferred equivalent call

	if type(id) ~= "number" or id == 0 then
		return
	end

	EasySound.Play({
		id = id,
		position = position,
		audioGroup = "Towers",
		volume = VolumeMultiplier,
		destroyOnEnd = true,
		timeScaled = true
	})
end

local function finishAbilityCursorExit() -- 1 equivalent call inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v5 then
		v5:Destroy()
		v5 = nil
	end

	table.clear(v3)
	table.clear(v4)
end

local function abortInFlightAbilityExit() -- 1 equivalent call inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v5 then
		v5:Destroy()
		v5 = nil
	end
end

local function cleanUpAbility()
	abortInFlightAbilityExit() -- inferred equivalent call
	RunService:UnbindFromRenderStep("SaboteurAbilityCursorPivot")
	RunService:UnbindFromRenderStep("SaboteurAbilityCursorBillboard")

	PathPlacementCursorController:Stop()

	local v6 = v
	v = nil

	if v2 then
		v2:Destroy()
		v2 = nil
	end

	if not v6 then
		return
	end

	if not (#v3 > 0 or #v4 > 0) then
		v6:Destroy()
		return
	end

	v5 = v6
	local total = 0
	local pivot = v6:GetPivot()

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
		local flag = true
		total += dt * GameState.TimeScale

		for k, v7 in v3 do
			local v8 = (k - 1) * 0.02
			local v9 = math.clamp((total - v8) / 0.35, 0, 1)

			if v9 < 1 then
				flag = false
			end

			local v10 = easeInQuad(v9) -- inferred equivalent call
			local p = v7.p

			if not p.Parent then
				continue
			end

			p.Size = v7.size0 * math.lerp(1, 0.12, v10)
			p.Transparency = math.lerp(v7.trans0, 1, v10)
		end

		for k, v7 in v4 do
			local v8 = (k - 1) * 0.02
			local v9 = math.clamp((total - v8) / 0.35, 0, 1)

			if v9 < 1 then
				flag = false
			end

			local v10 = easeInQuad(v9) -- inferred equivalent call
			local p = v7.p

			if p.Parent then
				p.Transparency = math.lerp(v7.trans0, 1, v10)
			end
		end

		if v6.Parent then
			v6:PivotTo(pivot * CFrame.new(0, easeInQuad(math.clamp(total / 0.35, 0, 1)) * 0.35, 0)) -- inferred equivalent call
		end

		if flag then
			finishAbilityCursorExit() -- inferred equivalent call
		end
	end)
end

function Animator:Initialize()
	self._adsAnim = nil
	self._unholsterAnim = nil
	self._adsTimer = Cooldown.new(0, function()
		if self._adsAnim then
			self._adsAnim:Stop()
			self._adsAnim = nil
		end

		self._unholsterAnim = self:Animate("Unholster")
	end)
	self.Maid:Mark(self._adsTimer)

	self.OnUpgrade:Connect(function()
		if self._adsTimer:isActive() then
			if self._adsAnim then
				self._adsAnim:Stop()
			end

			self._adsAnim = self:Animate("ADS")
		end
	end)

	self.Executables = {
		Fire = function(vector3: Vector3, p, p2)
			self:_fire(vector3, p, p2)
		end,
		GrenadeProjectile = function(data)
			self:Delay(data.throwDelay, function()
				self:Face(data.endPosition, TweenInfo.new(0.3), true)

				local position = saboteurGrenadeStartWorldPosition(self.Model, self.FBXModel ~= nil)

				local clone = getSaboteurGrenadeTemplate(self.Model):Clone() -- inferred equivalent call
				placeSaboteurGrenadeCloneAt(clone, position)

				ItemDrop.Drop(
					position,
					data.endPosition,
					clone,
					data.dtMultiplier,
					data.gravity,
					data.speed,
					function(p, p2, p3)
						return CFrame.new(p3, p2).Rotation * CFrame.Angles(math.rad(p * 150), 0, 0)
					end
				):andThen(function()
					hideSaboteurGrenadeClone(clone)
				end)
			end)
		end,
		GrenadeImpact = function(position: Vector3, p: number)
			playTowerSoundAt(self, "GrenadeExplosion", position)
			EmitterManager.Emit("SaboteurGrenadeExplosion", CFrame.new(position), p, nil, false)
		end
	}

	local function getPlacement() -- 1 equivalent call inferred from this helper
		return TypedPromise.new(function(callback, callback2, callback3)
			local canceledConnection = nil

			local onClickedConnection = PathPlacementCursorController.OnClicked:Once(function(_, _, vector3: Vector3)
				if canceledConnection then
					canceledConnection:Disconnect()
				end

				local position = self.Replicator:Get("Position")

				if typeof(position) ~= "Vector3" then
					position = self.Model.PrimaryPart.Position
				end

				if (vector3 - position).Magnitude > self:GetRange() then
					Notification.Create({
						Text = "Out of range!",
						Color = Color3.fromRGB(236, 0, 0)
					})

					PathPlacementCursorController:Stop()
					callback2("Out of range")
				else
					PathPlacementCursorController:Stop()
					callback(vector3)
				end
			end)

			canceledConnection = PathPlacementCursorController.Canceled:Once(function()
				if onClickedConnection then
					onClickedConnection:Disconnect()
				end

				callback2("Canceled")
			end)

			PathPlacementCursorController:Start({ constrainToPath = true, uiEnabled = false })

			callback3(function()
				if onClickedConnection then
					onClickedConnection:Disconnect()
				end

				if canceledConnection then
					canceledConnection:Disconnect()
				end

				PathPlacementCursorController:Stop()
			end)
		end)
	end

	self.AbilityCallbacks = {
		["Aggressive Toxins"] = function()
			cleanUpAbility()

			table.clear(v3)
			table.clear(v4)

			local clone = SaboteurCursor:Clone()
			v = clone

			local crosshair = clone:FindFirstChild("Crosshair", true)

			local crosshairRoot = crosshair and crosshair:FindFirstChild("Root", true)
			local v6 = {}
			local v7

			if crosshair then
				v7 = getCrosshairPivot(crosshair) -- inferred equivalent call
			else
				v7 = crosshair
			end

			local cframe2

			if crosshairRoot then
				cframe2 = crosshairRoot.CFrame
			else
				cframe2 = v7
			end

			if crosshair then
				if v7 and cframe2 then
					for _, v8 in { "Arrow", "Skull" } do
						local part = resolveNamedBasePart(crosshair, v8) or resolveNamedBasePart(clone, v8)

						if part then
							local objectSpace = cframe2:ToObjectSpace(part.CFrame)
							prepareBillboardPart(part, clone)
							table.insert(v6, { part = part, offsetFromRef = objectSpace })
						else
							warn("[Saboteur] Ability cursor: no BasePart named", v8)
						end
					end
				else
					warn("[Saboteur] Ability cursor: Crosshair has no pivot (Model or Root part)")
				end
			else
				warn("[Saboteur] Ability cursor: no Crosshair under SaboteurCursor")
			end

			local v8 = {}

			if crosshair then
				local partSet = {}

				for _, v9 in v6 do
					partSet[v9.part] = true
				end

				for _, part in crosshair:GetDescendants() do
					if not part:IsA("BasePart") or partSet[part] or part == crosshairRoot then
						continue
					end

					table.insert(v8, { p = part, size0 = part.Size, trans0 = part.Transparency })
					part.Size *= 0.22
					part.Transparency = 1
					part.CanCollide = false
					part.CanQuery = false
					part.CanTouch = false
				end
			end

			local total = 0

			for _, v9 in v8 do
				table.insert(v3, { p = v9.p, size0 = v9.size0, trans0 = v9.trans0 })
			end

			for _, v9 in v6 do
				table.insert(v4, { p = v9.part, trans0 = v9.part.Transparency })
			end

			clone.Parent = workspace.Terrain

			local position = self.Replicator:Get("Position")

			if typeof(position) ~= "Vector3" then
				position = self.Model.PrimaryPart.Position
			end

			v2 = createRangeIndicator(workspace, position, self:GetRange(), self.Model:GetPivot().Position.Y)

			local v9 = 0

			RunService:BindToRenderStep("SaboteurAbilityCursorPivot", Enum.RenderPriority.First.Value, function(p)
				local v10 = p * GameState.TimeScale
				total += v10

				if not (v and CurrentCamera) then
					return
				end

				local v11 = PathPlacementCursorController.CurrentPosition + Vector3.new(0, 0.55, 0)
				v9 = (v9 + v10 * 2) % 6.283185307179586
				local v12 = (1 - easeOutCubic(math.clamp((total - 0) / 0.34, 0, 1))) * 2.8 -- inferred equivalent call

				local v13 = v11 + Vector3.new(0, 1, 0) * (v12 + 0.025)
				local v14 = CFrame.new(v13) * CFrame.Angles(0, v9, 0)
				v:PivotTo(v14)
				local v15 = easeOutCubic(math.clamp((total - 0.04) / 0.2992, 0, 1)) -- inferred equivalent call

				local v16 = v15 * 0.78 + 0.22

				for _, v17 in v8 do
					local p2 = v17.p

					if not p2.Parent then
						continue
					end

					p2.Size = v17.size0 * v16
					p2.Transparency = math.lerp(1, v17.trans0, v15)
				end
			end)

			RunService:BindToRenderStep("SaboteurAbilityCursorBillboard", Enum.RenderPriority.Last.Value, function(p)
				if not (v and crosshair and crosshair.Parent) then
					return
				end

				local v10 = p * GameState.TimeScale
				local currentCamera = workspace.CurrentCamera

				if not (currentCamera and #v6 ~= 0) then
					return
				end

				local v11

				if crosshairRoot and crosshairRoot.Parent then
					v11 = crosshairRoot.CFrame
				else
					v11 = getCrosshairPivot(crosshair) -- inferred equivalent call
				end

				if not v11 then
					return
				end

				local position2 = currentCamera.CFrame.Position

				for k, v12 in v6 do
					local part = v12.part

					if not part.Parent then
						continue
					end

					local v13 = (k - 1) * 0.04
					local v14 = (1 - easeOutCubic(math.clamp((total - v13) / 0.34, 0, 1))) * 6.5 -- inferred equivalent call
					local v15 = (v11 * v12.offsetFromRef).Position + Vector3.new(0, 1, 0) * v14

					local v16 = CFrame.lookAt(v15, position2, Vector3.new(0, 1, 0)) * cframe
					part.CFrame = part.CFrame:Lerp(v16, (math.clamp(v10 * 8, 0, 1)))
				end
			end)

			local v10, position2 = getPlacement():await() -- inferred equivalent call

			cleanUpAbility()

			if not v10 then
				return false
			end

			local animationTrack = self:Animate("Ability")

			if animationTrack and animationTrack:IsA("AnimationTrack") then
				local connection = animationTrack:GetMarkerReachedSignal("Sound"):Connect(function(value: string)
					local v11 = self

					if type(value) == "string" then
						if value == "" then
							return
						end

						if getTowerSoundPack(v11)[value] == nil then -- inferred equivalent call
							return
						end

						playTowerSound(v11, value)
					end
				end)
				animationTrack.Stopped:Once(function()
					connection:Disconnect()
				end)
				animationTrack:Play()
			end

			Notification.Create({ Text = "Toxic grenade armed!", Color = Color3.fromRGB(0, 255, 0) })

			return { position = position2 }
		end
	}
end

function Animator:_face(vector3: Vector3)
	local primaryPart = self.Model.PrimaryPart

	local cframe2 = CFrame.lookAt(primaryPart.Position, (Vector3.new(vector3.X, primaryPart.Position.Y, vector3.Z)))
	primaryPart.CFrame = cframe2
	return cframe2
end

function Animator:_fire(vector3: Vector3, items, items2)
	local weapon = self.Model.Weapon:FindFirstChild("Weapon")
	local configuration = weapon and weapon:FindFirstChildWhichIsA("Configuration")
	local handle = weapon and weapon:FindFirstChild("Handle")
	local start = configuration and configuration:FindFirstChild("Start")
	local v6

	if start and start.Value and start.Value:IsA("Attachment") then
		v6 = start.Value
	else
		v6 = handle and handle:FindFirstChild("Start")
	end

	self:_face(vector3)

	self:Animate("Fire")
	playTowerSound(self, "Shoot")
	EmitterManager.manualEmit(v6)

	if not self._adsTimer:isActive() then
		if self._unholsterAnim then
			self._unholsterAnim:Stop()
		end

		self._adsAnim = self:Animate("ADS")
	end

	self._adsTimer:setTime(3)

	for _, item in items do
		self:Bullet({
			["Start"] = v6.WorldPosition,
			End = item,
			Spread = 0,
			Speed = 90,
			Color = self.Model:GetAttribute("BulletColor") or Color3.fromRGB(0, 255, 0)
		})
	end

	for _, item in items2 do
		local clone = self.Model.PrimaryPart.HitVFX:Clone()
		clone.Parent = workspace.Terrain
		clone.WorldPosition = item
		EmitterManager.manualEmit(clone)
		TimescaleUtilities.CleanUp(clone, 1)
	end
end

return Animator