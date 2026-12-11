local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local solarServant = ReplicatedStorage.Assets.Effects.Mob["Solar Servant"]

local v = {
	Death = 122454242883116,
	WindUp = 133603810724937,
	Slam = 100611491860266,
	PickUp = 83210360680051,
	Explosion = 134560103818041
}

local Animator = {}
Animator.__index = Animator

function Animator:_playSound(p: string, position: Vector3?)
	local play = EasySound.Play
	local v2 = {
		id = v[p],
		parent = 0,
		position = 0,
		destroyOnEnd = true,
		audioGroup = "Enemies"
	}
	local parent

	if not position then
		parent = self.Model.PrimaryPart
	end

	v2.parent = parent
	v2.position = position
	play(v2)
end

function Animator:_explode(position: Vector3)
	local clone = solarServant.HitEffect:Clone()
	clone:PivotTo(CFrame.new(position))
	clone:ScaleTo(self.Stats.AttackRadius)
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	self:_playSound("Explosion", position)

	local beams = {}

	for _, beam in clone:GetDescendants() do
		if beam:IsA("Beam") then
			table.insert(beams, beam)
		end
	end

	local function setTransparency(p: number) -- 2 equivalent calls inferred from this helper
		local numberSequence = NumberSequence.new(p)

		for _, v2 in beams do
			v2.Transparency = numberSequence
		end
	end

	setTransparency(0) -- inferred equivalent call
	NewTween(clone, TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), function(p)
		setTransparency(p) -- inferred equivalent call
	end)

	TimescaleUtilities.CleanUp(clone, 4)
end

function Animator:_flashHammer()
	local hammerSurface = self._hammerSurface

	if not hammerSurface then
		return
	end

	local hammerTint = self._hammerTint
	local hammerStrength = self._hammerStrength
	local color = Color3.fromRGB(255, 130, 15)

	hammerSurface.EmissiveTint = color
	hammerSurface.EmissiveStrength = 20
	NewTween(hammerSurface, TweenInfo.new(1.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), function(p)
		hammerSurface.EmissiveTint = color:Lerp(hammerTint, p)
		hammerSurface.EmissiveStrength = math.lerp(20, hammerStrength, p)
	end)
end

function Animator:_attack(p)
	self:_playSound("WindUp")
	TimescaleUtilities.Wait(1.1)
	self:_playSound("Slam")
	TimescaleUtilities.Wait(0.4)
	self:_explode(p)
	self:_flashHammer()
	TimescaleUtilities.Wait(0.6)
	self:_playSound("PickUp")
end

function Animator:Initialize()
	local solar_Knight_Axe = self.Model:FindFirstChild("Solar_Knight_Axe")
	local surfaceAppearance = solar_Knight_Axe and solar_Knight_Axe:FindFirstChildOfClass("SurfaceAppearance")

	if surfaceAppearance then
		self._hammerSurface = surfaceAppearance
		self._hammerTint = surfaceAppearance.EmissiveTint
		self._hammerStrength = 1.5
		surfaceAppearance.EmissiveStrength = 1.5
	end

	local v2 = {}

	for _, v3 in v do
		table.insert(v2, v3)
	end

	EasySound.Preload(v2)

	self.Executables = {
		HitEffect = function(p)
			self:_explode(p)
		end,
		Attack = function(p)
			self:PlayAnimation("Attack")
			self:Face(p, TweenInfo.new(0.85), true)
			self._throwTask = task.spawn(function()
				self:_attack(p)
			end)
		end,
		Death = function()
			if self._throwTask then
				task.cancel(self._throwTask)
			end

			self:StopAnimation("Attack")
			self:PlayAnimation("Death")
			self:_playSound("Death")
		end
	}

	self:LoadAnimations()
end

return Animator