local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local GroundEffects = {
	oldBrightness = {},
	oldColors = {},
	oldTransparencies = {},
	oldSizes = {},
	oldCFs = {}
}

function GroundEffects.init(p)
	for _, descendant in p.Environment.EnvDamage:GetDescendants() do
		if descendant:IsA("Light") then
			GroundEffects.oldBrightness[descendant] = descendant.Brightness
			descendant.Brightness = 0
		end

		if not descendant:IsA("BasePart") then
			continue
		end

		GroundEffects.oldSizes[descendant] = descendant.Size
		GroundEffects.oldCFs[descendant] = descendant.CFrame
		descendant.Size *= 0.1
		descendant.CFrame *= CFrame.new(0, -0.1, 0)

		if descendant.Material == Enum.Material.Neon then
			GroundEffects.oldColors[descendant] = descendant.Color
			descendant.Color = Color3.fromRGB(0, 0, 0)
		else
			GroundEffects.oldTransparencies[descendant] = descendant.Transparency
			descendant.Transparency = 0
		end
	end
end

function GroundEffects.run(p)
	local tweens = {}

	GroundEffects.tweens = tweens
	GroundEffects.thread = task.spawn(function()
		for _, descendant in p.Environment.EnvDamage:GetDescendants() do
			if descendant:IsA("Light") and GroundEffects.oldBrightness[descendant] then
				local tween = TweenService:Create(
					descendant,
					TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = GroundEffects.oldBrightness[descendant] }
				)

				tween:Play()
				table.insert(tweens, tween)
			end

			if
				descendant:IsA("BasePart")
				and GroundEffects.oldSizes[descendant]
				and GroundEffects.oldCFs[descendant]
			then
				local tween = TweenService:Create(
					descendant,
					TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{
						Size = GroundEffects.oldSizes[descendant],
						CFrame = GroundEffects.oldCFs[descendant]
					}
				)

				tween:Play()
				table.insert(tweens, tween)

				if descendant.Material == Enum.Material.Neon and GroundEffects.oldColors[descendant] then
					local tween2 = TweenService:Create(
						descendant,
						TweenInfo.new(5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Color = GroundEffects.oldColors[descendant] }
					)

					tween2:Play()
					table.insert(tweens, tween2)
				elseif GroundEffects.oldTransparencies[descendant] then
					local tween2 = TweenService:Create(
						descendant,
						TweenInfo.new(1.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Transparency = GroundEffects.oldTransparencies[descendant] }
					)

					tween2:Play()
					table.insert(tweens, tween2)
				end
			end

			TimescaleUtilities.Wait(Random.new():NextNumber(0.03, 0.1))
		end
	end)
end

function GroundEffects.cleanup(p)
	if GroundEffects.thread then
		task.cancel(GroundEffects.thread)
		GroundEffects.thread = nil

		task.defer(function()
			GroundEffects.init(p)
		end)
	end

	if GroundEffects.tweens then
		for _, tween in GroundEffects.tweens do
			tween:Cancel()
		end

		GroundEffects.tweens = nil
	end
end

return GroundEffects