local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

function Animator:Initialize()
	self.Executables = {
		Normal = function()
			self.Model.Folder.Beehive.Transparency = 1
			self.Model.Folder.Honey.Transparency = 1
			self.Model.Folder.Bees.Transparency = 1
			self.Model.Head.face.Texture = "rbxassetid://1580311808"

			Animation.new({
				Track = self.Model.Animations.NormalWalk,
				Target = self.Model.AnimationController
			}):Play()
		end
	}
end

return Animator