--!native
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Assets = ReplicatedStorage.Assets

local Charm = require(ReplicatedStorage.Packages.Charm)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local FastSignal = require(ReplicatedStorage.Shared.Modules.FastSignal)
local HexCoordinate = require(script.HexCoordinate)
local HexTileInfo = require(ReplicatedStorage.Client.Interfaces.Game.Components.HexTileInfo)
local Promise = require(ReplicatedStorage.Packages.Promise)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Skills = require(ReplicatedStorage.Shared.Data.Skills)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local BhristtSpring = require(ReplicatedStorage.Shared.Modules.BhristtSpring)

local WorldCursor = require(ReplicatedStorage.Client.Controllers.Lobby.SkillTreeController.WorldCursor)

local atom = Charm.atom
local subscribe = Charm.subscribe
local untracked = Charm.untracked

local Hexagon = Assets.Effects.Client.Hexagon

local HexTile = {}
HexTile.__index = HexTile
HexTile.__class = "HexTile"

local color = Color3.fromRGB(70, 70, 70)
local color2 = Color3.fromRGB(35, 35, 35)
local color3 = Color3.fromRGB(150, 150, 150)
local color4 = Color3.fromRGB(200, 200, 200)

local color5 = Color3.fromRGB(255, 246, 127)

local v = {
	[Enum2.SkillTreeCategory.Offense] = "rbxassetid://130451134553128",
	[Enum2.SkillTreeCategory.Defense] = "rbxassetid://99378605710102",
	[Enum2.SkillTreeCategory.Strategy] = "rbxassetid://71617560524485",
	[Enum2.SkillTreeCategory.Economy] = "rbxassetid://108342143613858",
	[-1] = "rbxassetid://140238974525975"
}

function HexTile.new(p: number, p2: number, p3: number, flag: boolean, skillEnum, p4)
	local coordinate = HexCoordinate.new(p2, p3)
	local skillData = p4 or Skills.nodes[skillEnum] or {}
	local self = setmetatable({
		Coordinate = coordinate,
		Index = p,
		Mesh = Hexagon:Clone(),
		SkillEnum = skillEnum,
		SkillData = skillData,
		Atoms = {
			Visible = atom(false),
			IsHovering = atom(false),
			IsAnimating = atom(false),
			IsHeldDown = atom(false),
			IsLocked = atom(false),
			IsRoot = atom(flag),
			IsSelected = atom(false),
			IsMaxedOut = atom(false),
			TileState = atom(Enum2.SkillTileState.Locked),
			Level = atom(0),
			Price = atom(0),
			SkillCap = atom(0),
			SelectionCount = atom(0),
			LevelsNeeded = atom(0),
			SkillPointCost = atom(0),
			SkillPriceNumber = atom(0)
		},
		Promises = {},
		Events = { PlayUnlockAnimation = FastSignal.new() },
		Constants = {
			BasePosition = coordinate:ToWorldPosition_PointyTopped()
		},
		VisualData = { TileColor = color3 },
		TiltSpring = BhristtSpring.fromFrequency(1, 5, 1, 0, 0, 0),
		BounceSpring = BhristtSpring.fromFrequency(1, 50, 1, 0, 0, 0),
		_tiltAxis = Vector3.new(0, 0, 0)
	}, HexTile)

	self:_initializeVisuals()
	self:_initializeSubscriptions()

	return self
end

function HexTile:Render(_: number)
	local offset = self.TiltSpring.Offset
	local offset2 = self.BounceSpring.Offset
	local tiltAxis = self._tiltAxis or Vector3.new(1, 0, 0)
	local cframe = CFrame.fromAxisAngle(tiltAxis, (math.rad(offset)))
	local vector3 = Vector3.new(0, offset2, 0)

	self.Mesh.CFrame = CFrame.new(self.Constants.BasePosition + vector3) * cframe
end

function HexTile.SetSkillPointCost(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.SkillPointCost(p2)
end

function HexTile.SetSkillPriceNumber(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.SkillPriceNumber(p2)
end

function HexTile.SetLevelsNeeded(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.LevelsNeeded(p2)
end

function HexTile:Select()
	local v2 = untracked(self.Atoms.SelectionCount) + 1

	self.Atoms.SelectionCount(v2)
	local v3 = false

	if v2 == 1 then
		self:SetSelected(true)
		return false
	end

	if v2 >= 2 then
		self:SetSelected(false)
		self.Atoms.SelectionCount(0)
		return true
	end

	return v3
end

function HexTile.SetState(p, p2)
	p.Atoms.TileState(p2)
end

function HexTile.SetLevel(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.Level(p2)
end

function HexTile.SetPrice(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.Price(p2)
end

function HexTile.SetSkillcap(p, p2: number)
	if p2 < 0 then
		return
	end

	p.Atoms.SkillCap(p2)
end

function HexTile.SetHovering(p, flag: boolean)
	if
		not untracked(p.Atoms.Visible)
		or untracked(p.Atoms.TileState) == Enum2.SkillTileState.Locked and p.SkillData.mode ~= "Research"
	then
		return
	end

	p.Atoms.IsHovering(flag)
end

function HexTile.SetHeldDown(p, flag: boolean)
	if
		not untracked(p.Atoms.Visible)
		or untracked(p.Atoms.TileState) == Enum2.SkillTileState.Locked and p.SkillData.mode ~= "Research"
	then
		return
	end

	p.Atoms.IsHeldDown(flag)
end

function HexTile.PlayUnlockAnimation(p, flag: boolean?)
	if flag or not untracked(p.Atoms.IsLocked) then
		p.Events.PlayUnlockAnimation:Fire()
	end
end

function HexTile:SetSelected(flag: boolean)
	if not untracked(self.Atoms.Visible) then
		return
	end

	self.Atoms.IsSelected(flag)
end

function HexTile:SetAnimating(flag: boolean)
	if not untracked(self.Atoms.Visible) then
		return
	end

	self.Atoms.IsAnimating(flag)
end

function HexTile.IsHeldDown(p)
	return untracked(p.Atoms.IsHeldDown)
end

function HexTile.IsHovering(p)
	return untracked(p.Atoms.IsHovering)
end

function HexTile:IsVisible()
	return untracked(self.Atoms.Visible)
end

function HexTile:_initializeVisuals()
	self.Mesh.Position = self.Coordinate:ToWorldPosition_PointyTopped()
	self.Mesh.Parent = workspace
	self.Mesh.Color = color3
	self.Mesh.Size = Vector3.new(0, 0, 0)
	self.Mesh.Name = tostring(self.SkillEnum)

	WorldCursor:AddWorldObject(self.Mesh)

	local tileSurfaceGui = Instance.new("SurfaceGui")
	tileSurfaceGui.Name = "TileSurfaceGui"
	tileSurfaceGui.Face = Enum.NormalId.Top
	tileSurfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	tileSurfaceGui.CanvasSize = Vector2.new(1000, 860)
	tileSurfaceGui.Adornee = self.Mesh
	tileSurfaceGui.AlwaysOnTop = false
	tileSurfaceGui.LightInfluence = 0
	tileSurfaceGui.ResetOnSpawn = false
	tileSurfaceGui.Parent = self.Mesh

	local root = ReactRoblox.createRoot(tileSurfaceGui)
	root:render((React.createElement(HexTileInfo, {
		Text = self.SkillData.displayName,
		Background = v[self.SkillData.category] or v[-1],
		Adornee = self.Mesh,
		SkillEnum = self.SkillEnum,
		SkillData = self.SkillData,
		Mode = self.SkillData.mode,
		RequiredTowerLevel = self.SkillData.requiredTowerLevel,
		Level = self.Atoms.Level,
		IsHovering = self.Atoms.IsHovering,
		Price = self.Atoms.Price,
		IsLocked = self.Atoms.IsLocked,
		SkillCap = self.Atoms.SkillCap,
		LevelsNeeded = self.Atoms.LevelsNeeded,
		IsMaxedOut = self.Atoms.IsMaxedOut,
		SkillPointCost = self.Atoms.SkillPointCost,
		SkillPriceNumber = self.Atoms.SkillPriceNumber
	})))

	self._surfaceGui = tileSurfaceGui
	self._surfaceGuiRoot = root
end

function HexTile:_initializeSubscriptions()
	self.Events.PlayUnlockAnimation:Connect(function()
		self:_playUnlockAnimation()
	end)

	subscribe(self.Atoms.Visible, function(p, _)
		if p then
			self:_setVisible()
		else
			self:_setHidden()
		end
	end)

	subscribe(self.Atoms.IsLocked, function(p, p2)
		if p then
			self:_setLocked()
		else
			self:_setUnlocked(p2 == true)
		end
	end)

	subscribe(self.Atoms.IsHovering, function(p, _)
		if p then
			self:_setHovering()
		else
			self:_setNotHovering()
		end
	end)

	subscribe(self.Atoms.IsHeldDown, function(p, _)
		if p then
			self:_setHeldDown()
		else
			self:_setNotHeldDown()
		end
	end)

	subscribe(self.Atoms.IsAnimating, function(p, _)
		if p then
			self:_setAnimating()
		else
			self:_setNotAnimating()
		end
	end)

	local v2 = untracked(self.Atoms.LevelsNeeded)
	subscribe(self.Atoms.LevelsNeeded, function(p, _)
		if v2 < p then
			self:_animateLevelsNeeded()
		end

		v2 = p
	end)

	local v3 = untracked(self.Atoms.Level)
	subscribe(self.Atoms.Level, function(p, _)
		if v3 < p and p > 0 then
			self:_animateLevelUp()
		end

		if p == 0 then
			self:_setDefaultVisuals()
		end

		self.Atoms.IsMaxedOut(untracked(self.Atoms.SkillCap) <= p)

		v3 = p
	end)

	subscribe(self.Atoms.IsSelected, function(p, _)
		if p then
			self:_setSelected()
		else
			self:_setUnselected()
		end
	end)

	subscribe(self.Atoms.IsMaxedOut, function(p, _)
		if p then
			self:_setMaxedOut()
		else
			self:_setNotMaxedOut()
		end
	end)

	local function onStateChange(p, _) -- 1 equivalent call inferred from this helper
		local v4 = p == Enum2.SkillTileState.Locked

		self.Atoms.IsLocked(v4)
	end

	subscribe(self.Atoms.TileState, onStateChange)

	onStateChange(untracked(self.Atoms.TileState)) -- inferred equivalent call
end

function HexTile:_setVisible()
	TweenService:Create(self.Mesh, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Transparency = 0,
		Size = Vector3.new(3.632, 0.1, 4.194)
	}):Play()

	self:_syncLoopingEffects()
end

function HexTile:_setHidden()
	TweenService:Create(self.Mesh, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Transparency = 1,
		Size = Vector3.new(0, 0, 0)
	}):Play()

	self.Atoms.IsHovering(false)
	self.Atoms.IsHeldDown(false)
	self:_clearParticleEmitters()
end

function HexTile:_setDefaultVisuals()
	self.VisualData.TileColor = color3
	self.Mesh.Color = color3
end

function HexTile:_setLocked()
	local visualData = self.VisualData
	local tileColor

	if self.SkillData.mode == "Research" then
		tileColor = color2
	else
		tileColor = color
	end

	visualData.TileColor = tileColor

	self.Mesh.Color = self.VisualData.TileColor
	self:_syncLoopingEffects()
end

function HexTile:_setUnlocked(flag: boolean?)
	self.VisualData.TileColor = color3
	self.Mesh.Color = color3
	self:_syncLoopingEffects()

	if flag and self.SkillData.mode ~= "Research" then
		self:_emitUnlock()
	end
end

function HexTile:_setHeldDown()
	TweenService:Create(self.Mesh, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Size = Vector3.new(2.724, 0.075, 3.1454997)
	}):Play()
end

function HexTile:_setNotHeldDown()
	if not self:IsVisible() then
		self.BounceSpring:SetGoal(0, true)
		return
	end

	TweenService:Create(self.Mesh, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Size = untracked(self.Atoms.IsHovering) and Vector3.new(4.1768, 0.115, 4.8230996) or Vector3.new(3.632, 0.1, 4.194)
	}):Play()

	self.BounceSpring:SetGoal(0, true)
end

function HexTile:_setHovering()
	if not self:IsVisible() then
		return
	end

	TweenService:Create(self.Mesh, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Color = color4,
		Size = Vector3.new(4.1768, 0.115, 4.8230996)
	}):Play()

	Sound("Skill Tree Cursor Hover"):Play(true, { math.random(80, 100) / 100, math.random(100, 120) / 100 })

	self.BounceSpring:SetGoal(5)
	self:_emitHover()
end

function HexTile:_setNotHovering()
	if not self:IsVisible() then
		self.BounceSpring:SetGoal(0, true)
		return
	end

	TweenService:Create(self.Mesh, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Color = self.VisualData.TileColor,
		Size = Vector3.new(3.632, 0.1, 4.194)
	}):Play()

	self.BounceSpring:SetGoal(0, true)
end

function HexTile:_setSelected()
	if not self:IsVisible() then
		return
	end

	Sound("Skill Tree Select"):Play()
	self:_syncLoopingEffects()
end

function HexTile:_setUnselected()
	self.Atoms.SelectionCount(0)
	self:_syncLoopingEffects()
end

function HexTile:_setAnimating()
	TweenService:Create(self.Mesh, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Color = self.VisualData.TileColor,
		Size = Vector3.new(0, 0, 0)
	}):Play()

	self.TiltSpring:SetFrequency(1, 5, 1, 0, 0, 0)
	self.BounceSpring:SetFrequency(1, 1, 1, 0, 0, 0)
end

function HexTile:_setNotAnimating()
	TweenService:Create(self.Mesh, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Color = self.VisualData.TileColor,
		Size = Vector3.new(3.632, 0.1, 4.194)
	}):Play()

	self.TiltSpring:SetFrequency(1, 5, 1, 0, 0, 0)
	self.BounceSpring:SetFrequency(1, 50, 1, 0, 0, 0)
end

function HexTile:_setMaxedOut()
	self.VisualData.TileColor = color5
	self.Mesh.Color = self.VisualData.TileColor
	self:_syncLoopingEffects()

	if not self:IsVisible() then
		return
	end

	Sound("Skill Tree Maximum Upgrade"):Play()
end

function HexTile:_setNotMaxedOut()
	self.Mesh.Color = self.VisualData.TileColor
	self:_syncLoopingEffects()
end

function HexTile:_syncLoopingEffects()
	local v2 = untracked(self.Atoms.Visible)

	self:_setDirectParticleEmitters("Linger", v2 and not untracked(self.Atoms.IsLocked))
	self:_setDirectParticleEmitters("SelectedVFX", v2 and untracked(self.Atoms.IsSelected))
	self:_setDirectParticleEmitters("MaxedVFX", false)
end

function HexTile:_setDirectParticleEmitters(childName: string, enabled: boolean)
	local child = self.Mesh:FindFirstChild(childName)

	if not child then
		return
	end

	for _, emitter in child:GetChildren() do
		if emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

function HexTile:_clearParticleEmitters()
	for _, emitter in self.Mesh:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		emitter.Enabled = false
		emitter:Clear()
	end
end

function HexTile:_animateLevelsNeeded()
	if self.Promises.LevelsNeededAnimation then
		self.Promises.LevelsNeededAnimation:cancel()
	end

	self.Promises.LevelsNeededAnimation = Promise.new(function(callback, _, callback2)
		self:SetAnimating(true)

		self.TiltSpring:AddVelocity(10)
		self.TiltSpring:SetGoal(5)
		self:_emitLevelsNeeded()

		TweenService:Create(self.Mesh, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Color = Color3.fromRGB(255, 255, 255)
		}):Play()

		task.wait(0.1)

		TweenService:Create(self.Mesh, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Color = self.VisualData.TileColor
		}):Play()

		self.TiltSpring:SetGoal(0)
		self.BounceSpring:SetGoal(0)

		callback2(function()
			self:SetAnimating(false)
		end)

		callback()
	end):andThen(function()
		self:SetAnimating(false)
	end)
end

function HexTile:_playUnlockAnimation()
	if self.Promises.UnlockAnimation then
		self.Promises.UnlockAnimation:cancel()
	end

	self.Promises.UnlockAnimation = Promise.new(function(callback, _, callback2)
		self:SetAnimating(true)

		self.TiltSpring:AddVelocity(1000)
		self.TiltSpring:SetGoal(90)
		self.BounceSpring:SetGoal(-20)

		task.wait(0.1)

		self.Mesh.Color = self.VisualData.TileColor
		self.TiltSpring:SetGoal(0)
		self.BounceSpring:SetGoal(0)

		callback2(function()
			self:SetAnimating(false)
		end)

		callback()
	end):andThen(function()
		self:SetAnimating(false)
	end)
end

function HexTile:_emitParticles(instance)
	if not self:IsVisible() then
		return
	end

	for _, emitter in instance:GetChildren() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount")
		local emitDelay = emitter:GetAttribute("EmitDelay")
		local function fn() -- 1 equivalent call inferred from this helper
			if not self:IsVisible() then
				return
			end

			emitter:Emit(emitCount)
		end

		if emitDelay then
			task.delay(emitDelay, fn)
		else
			fn() -- inferred equivalent call
		end
	end
end

function HexTile:_emitUpgrade()
	if not self:IsVisible() then
		return
	end

	self:_emitParticles(self.Mesh.UpgradeVFX)
	Sound("Skill Tree Upgrade"):Play(true, { math.random(80, 100) / 100, math.random(100, 120) / 100 })
end

function HexTile:_emitUnlock()
	if not self:IsVisible() then
		return
	end

	self:_emitParticles(self.Mesh.UnlockVFX)
	Sound("Skill Tree Unlock"):Play()
end

function HexTile:_emitHover()
	self:_emitParticles(self.Mesh.Linger.EmitOnce)
end

function HexTile:_emitReveal()
	self:_emitParticles(self.Mesh.RevealVFX)
end

function HexTile:_emitLevelsNeeded()
	self:_emitParticles(self.Mesh.LevelsNeededVFX)
end

function HexTile:_animateFirstTimeUnlock()
	self:_emitUnlock()
end

function HexTile:_animateLevelUp()
	self:_emitUpgrade()
end

return HexTile