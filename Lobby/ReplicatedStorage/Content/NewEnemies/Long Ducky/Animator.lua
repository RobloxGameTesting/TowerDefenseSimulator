local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator
local LongDucky = ReplicatedStorage.Assets.Effects.Mob.LongDucky

function Animator:Initialize()
	local v = nil

	local v2 = EasySound.Create({
		id = 97784252057860,
		destroyOnEnd = true,
		parent = self.Model.RootPart,
		soundGroupName = "Enemies"
	})

	local v3 = EasySound.Create({
		id = 112711095105742,
		destroyOnEnd = false,
		parent = self.Model.RootPart,
		soundGroupName = "Enemies"
	})

	local v4 = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local v5 = Animation.new({
		Track = self.Model.Animations.Attack,
		Target = self.Model.AnimationController,
		Preload = true
	})

	v5.Controller:GetMarkerReachedSignal("Hit"):Connect(function()
		if v and v:IsDescendantOf(workspace) then
			local clone = LongDucky.Hit:Clone()
			clone.Position = v.PrimaryPart.Position
			clone.Parent = workspace.CurrentCamera
			EmitterManager.manualEmit(clone)
			Debris:AddItem(clone, 3)
		end
	end)

	self.Executables = {
		Attack = function(instance)
			if instance then
				v = instance
				self:Face(instance.PrimaryPart.Position)
			end

			v5:Play()
			v3:Play()
		end,
		Death = function()
			v4:Play()
			v2:Play()
		end
	}
end

return Animator