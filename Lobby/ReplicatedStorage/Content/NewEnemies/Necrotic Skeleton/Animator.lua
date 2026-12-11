local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local fallenBlood = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("FallenBlood")

local Animator = {}
Animator.__index = Animator

function Animator:_puddles(items)
	for _, item in items do
		local clone = fallenBlood[math.random(1, #fallenBlood:GetChildren())]:Clone()

		table.insert(self._currentPuddles, clone)

		clone.CFrame = CFrame.new(item.position + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0)

		clone.Parent = workspace.Terrain

		for _, emitter in clone:GetChildren() do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			emitter.Enabled = false
			local v = emitter
			TimescaleUtilities.Delay(0.5, function()
				v.Enabled = true
			end)
		end

		local size = clone.Size
		clone.Size = Vector3.new(0, 0, 0)
		TweenService:Create(clone, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			Size = size
		}):Play()

		TimescaleUtilities.Delay(0.7, function()
			local v = self._puddleTimer:Get("EndTime") - workspace:GetServerTimeNow()
			local tween = TweenService:Create(clone, TweenInfo.new(v), {
				Size = size * 0.5,
				Transparency = 1
			})

			tween:Play()
			tween.Completed:Connect(function()
				clone:Destroy()
			end)
		end)
	end
end

function Animator:Initialize()
	self._currentPuddles = {}
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Replicator:GetStateChangedSignal("PuddleTimer"):Connect(function(p)
		self._puddleTimer = TagReplicator.getReplicatorEntityFromFolder(p)
	end)

	self.Executables = {
		RemovePuddles = function()
			for _, currentPuddle in self._currentPuddles do
				currentPuddle:Destroy()
			end

			self._currentPuddles = {}
		end,
		Puddles = function(p)
			self:_puddles(p)
		end,
		Death = function(p: number)
			EffectsController.StunRaidus(self.Model.PrimaryPart.Node.WorldCFrame, p)
			EmitterManager.Emit("EnergyExplosion", CFrame.new(self.Model.PrimaryPart.Position), 2)
			v:Play()
		end
	}
end

return Animator