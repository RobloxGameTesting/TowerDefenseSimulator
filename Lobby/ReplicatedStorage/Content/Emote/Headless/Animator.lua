local Animator = {}
Animator.__index = Animator

local _ = { intro = "rbxassetid://102431168230962", loop = "rbxassetid://133860416444465" }

function Animator.Initialize(object)
	object:PreloadTrack("rbxassetid://133860416444465")
	object:OnTrackPlayed("rbxassetid://102431168230962", function(object2)
		task.wait(0.8)
		object2:Stop()
		object:PlayTrack("rbxassetid://133860416444465")
	end)
end

return Animator