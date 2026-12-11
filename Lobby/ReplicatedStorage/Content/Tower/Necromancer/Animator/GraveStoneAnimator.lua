local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = ReplicatedStorage:WaitForChild("Assets")

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local channel = Network.Channel("Streaming")

local GraveStoneAnimator = {}
GraveStoneAnimator.__index = GraveStoneAnimator

function GraveStoneAnimator:_emitSkinEffect(childName: string): boolean
	local graveEffects = self.tower.Model:FindFirstChild("GraveEffects")

	if not graveEffects then
		return false
	end

	local part = graveEffects:FindFirstChild(childName)
	assert(part and part:IsA("BasePart"), `Missing Necromancer GraveEffects.{childName}`)
	local clone = part:Clone()
	clone.CFrame = self.CFrame
	clone.Parent = workspace.CurrentCamera or workspace
	EmitterManager.manualEmit(clone)
	local maid = self.tower.Maid
	local v = nil
	local function cleanup()
		if v and coroutine.status(v) ~= "dead" then
			task.cancel(v)
		end

		clone:Destroy()
	end
	v = TimescaleUtilities.Delay(10, function()
		clone:Destroy()
		maid:Unmark(cleanup)
	end)
	maid:Mark(cleanup)
	return true
end

function GraveStoneAnimator.new(position: Vector3, level: number, childName: string, p: number, tower)
	channel:FireServer("SelectTower", "Necromancer", childName, true)

	local gravestone = Assets:WaitForChild("Gravestone")

	local self = setmetatable({}, GraveStoneAnimator)

	self.Position = position
	self.Skin = gravestone:FindFirstChild(childName) and childName or "Default"
	self.Level = level
	self.Model = gravestone:FindFirstChild(self.Skin):Clone()
	self.HeightOffset = self.Model.PrimaryPart.HeightOffset.Position.Y

	for _, part in self.Model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end

	self.maid = Maid.new()
	self.tower = tower

	local cframe = CFrame.Angles(
		math.rad((Random.new():NextNumber(-10, 10))),
		Random.new():NextNumber(0, 6.283185307179586),
		0
	)

	self.CFrame = CFrame.new(self.Position + Vector3.new(0, -1 * self.HeightOffset, 0)) * cframe

	self.Model:PivotTo(self.CFrame)
	self:IntroAnimation(p)

	self.Model.Parent = workspace.CurrentCamera

	return self
end

function GraveStoneAnimator:IntroAnimation(duration)
	local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0)

	self.Model.PrimaryPart.CFrame = self.CFrame * CFrame.new(0, self.HeightOffset * 2, 0)

	local cframe = self.Model.PrimaryPart.CFrame

	TweenService:Create(self.Model.PrimaryPart, tweenInfo, function(p)
		if self.Model and self.Model.PrimaryPart and self.CFrame then
			self.Model.PrimaryPart.CFrame = cframe:Lerp(self.CFrame, p)
		end
	end):Play()

	local thread = task.spawn(function()
		if not self:_emitSkinEffect("TombstoneSummon") then
			EmitterManager.manualEmit(self.Model:WaitForChild("Effect"))
		end
	end)

	self.maid:Mark(thread)
end

function GraveStoneAnimator:ReplicateAction(p: string, ...)
	local v = ({
		Hatch = function(p2)
			local hatchEffect = self.Model:FindFirstChild("HatchEffect") or self.Model:FindFirstChild("Effect")

			if not self:_emitSkinEffect("UnitSummon") and hatchEffect then
				EmitterManager.manualEmit(hatchEffect)
			end

			if self.Level >= 3 then
				local v = {}
				local v2 = {}
				v.WorldPosition = self.Model.PrimaryPart.Position + Vector3.new(0, Random.new():NextNumber(15, 20), 0)
				v.WorldAxis = Vector3.new(0, 0, 1)

				v2.WorldPosition = self.CFrame.Position
				v2.WorldAxis = Vector3.new(0, 0, 1)

				local v3 = LightningBolt.new(v, v2, 14)
				v3.Color = self.tower.Model:GetAttribute("LightingColor") or Color3.new(0.25, 1, 0.8)
				v3.PulseSpeed = 20
				v3.Frequency = 2
				v3.AnimationSpeed = 20
				v3.Thickness = 0.15

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
				TimescaleUtilities.Wait(0.1)
				v3:DestroyDissipate()

				if not self:_emitSkinEffect("TombstoneExplosion") then
					EmitterManager.Emit(
						self.tower.Model:GetAttribute("SpawnEffect") or "EnergyExplosion",
						self.CFrame,
						p2
					)
				end
			end
		end,
		SetLevel = function(level)
			self.Level = level

			local children = self.Model:WaitForChild("Levels"):GetChildren()

			for _, model in pairs(children) do
				if not model:IsA("Model") then
					continue
				end

				if tonumber(model.Name) == level then
					for _, descendant in pairs(model:GetDescendants()) do
						if descendant:IsA("ParticleEmitter") then
							descendant.Enabled = true
						end

						if descendant:IsA("BasePart") then
							descendant.Transparency = 0
						end
					end
				else
					for _, descendant in pairs(model:GetDescendants()) do
						if descendant:IsA("ParticleEmitter") then
							descendant.Enabled = false
						end

						if descendant:IsA("BasePart") then
							descendant.Transparency = 1
						end
					end
				end
			end
		end
	})[p]

	if v then
		v(...)
	end
end

function GraveStoneAnimator:Destroy()
	self.maid:Sweep()

	EmitterManager.Emit("GravestoneBreak", CFrame.new(self.Position))
	self.Model:Destroy()
end

return GraveStoneAnimator