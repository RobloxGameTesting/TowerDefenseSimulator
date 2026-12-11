local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

return {
	displayName = "Fog",
	description = "All tower ranges reduced by 35%",
	icon = 84744520127830,
	rewardMultiplier = 0.2,
	canToggle = true,
	onEnableServer = function(_, object, _)
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "Atmosphere"
		atmosphere.Color = Color3.fromRGB(159, 159, 159)
		atmosphere.Decay = Color3.fromRGB(62, 69, 75)
		atmosphere.Density = 0.9
		atmosphere.Glare = 10
		atmosphere.Haze = 2
		atmosphere.Offset = 0.25
		atmosphere.Parent = Lighting

		object:Mark(function()
			atmosphere:Destroy()
		end)
	end
}