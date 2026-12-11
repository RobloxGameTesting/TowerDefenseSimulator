local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")
	local handle = self.Model.Handle
	local start = self.Model.PrimaryPart.ROOT.DEF_GUN.Start

	local v = Animation.new({
		Target = animationController,
		Track = animations.Fire,
		Preload = true
	})

	local v2 = EasySound.Create({
		id = 120555463780737,
		volume = 0.5,
		soundGroupName = "Enemies",
		parent = self.Model.PrimaryPart
	})

	self.Executables = {
		FireAt = function(instance)
			local primaryPart = instance.PrimaryPart
			self:Face(primaryPart.Position, TweenInfo.new(0.5))
			v:Play()
			v2:Play()

			self:Wait(0.6)

			handle.Transparency = self.StatusEffectRenderer:has(Enum2.StatusEffect.Hidden) and 0.5 or 0

			self:Wait(0.6)

			if not self:IsAlive() then
				return
			end

			Laser:Cast({
				["Start"] = start.WorldPosition,
				Pos = primaryPart.Position,
				Color = BrickColor.new("Cork").Color,
				Transparency = 0.1,
				Size = 0.04,
				Fade = 90,
				Type = "Bullet",
				Bullet = "Normal"
			})

			self:Wait(1)

			handle.Transparency = 1
		end,
		Death = function()
			Animation.new({ Target = animationController, Track = animations.Death }):Play()
		end
	}
end

return Animator