local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("SoundService")

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
require(ReplicatedStorage.Shared.Modules.ItemDrop)
require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local VoidTitan = ReplicatedStorage.Assets.Effects.Mob.VoidTitan

local Animator = {}
Animator.__index = Animator

function Animator:_attack(position)
	TimescaleUtilities.Wait(1.46)
	local clone = VoidTitan.VoidTitainExplosion:Clone()
	clone:PivotTo(CFrame.new(position))
	clone:ScaleTo(self.Stats.AttackRadius)
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)
	TimescaleUtilities.CleanUp(clone, 3)
end

function Animator._area(object, p: number, radius: number, cframe: CFrame, lifeTime: number, p2)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = p > 0 and "normal" or "full",
		radius = radius,
		initialAngle = p > 0 and 0 or false,
		desiredAngle = p > 0 and p,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = p > 0 and cframe,
		position = p == 0 and cframe.Position,
		tweenInfo = p2 or TweenInfo.new(0.25),
		lifeTime = lifeTime
	})

	object:Delay(lifeTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

function Animator:Initialize()
	self.Executables = {
		HitEffect = function(position)
			local clone = VoidTitan.VoidTitainExplosion:Clone()
			clone:PivotTo(CFrame.new(position))
			clone:ScaleTo(self.Stats.AttackRadius)
			clone.Parent = workspace.Trash
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 3)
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
		end
	}

	self:LoadAnimations()
end

return Animator