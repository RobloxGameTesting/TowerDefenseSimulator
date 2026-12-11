local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)

local random = Random.new()

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Executables = {
		Death = function(list)
			self._animations.Death:Play()
			local deathVFX = self.Model:FindFirstChild("DeathVFX")

			if deathVFX then
				EmitterManager.manualEmit(deathVFX)
			end

			if #list <= 0 then
				return
			end

			local item = list[1]
			local primaryPart = item and item.PrimaryPart

			if not (item or primaryPart) then
				return
			end

			local color = Color3.fromRGB(132, 0, 255)
			local number = random:NextNumber(0.25, 1)
			local start = self.Model.ShockVFX.Start

			if start and primaryPart then
				local v = {
					Color = color,
					Start = start.WorldPosition,
					End = primaryPart.Position,
					Lifetime = number,
					Offset = random:NextNumber(0.25, 0.5),
					minWidth = 0.1,
					maxWidth = 0.2,
					Bursts = 2
				}

				Laser:Lightning(v)
				local primaryPart2 = #list > 1 and list[#list].PrimaryPart

				if primaryPart2 then
					v.Start = primaryPart.Position
					v.End = primaryPart2.Position
					Laser:Lightning(v)
				end
			end

			self:Delay(2)
		end
	}
end

return Animator