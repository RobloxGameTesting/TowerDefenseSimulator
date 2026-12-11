local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local speedyFast = ReplicatedStorage:WaitForChild("Assets").Effects.Particles:FindFirstChild("SpeedyFast")

local function getVfxPart(speedBoostVFX) -- 1 equivalent call inferred from this helper
	if speedBoostVFX:IsA("BasePart") then
		return speedBoostVFX
	end

	if speedBoostVFX:IsA("Model") then
		return speedBoostVFX.PrimaryPart or speedBoostVFX:FindFirstChildWhichIsA("BasePart", true)
	end

	return nil
end

local function scaleVfx(speedBoostVFX, height: number) -- 1 equivalent call inferred from this helper
	if speedBoostVFX:IsA("Model") then
		speedBoostVFX:ScaleTo(height)
	elseif speedBoostVFX:IsA("BasePart") then
		speedBoostVFX.Size *= height
	end
end

local SpeedBoostVisuals = {}

function SpeedBoostVisuals.onAdded(data, _)
	if not speedyFast then
		return nil
	end

	local model = data.Model

	if not (model and model.PrimaryPart) then
		return nil
	end

	local speedBoostVFX = speedyFast:Clone()
	local vfxPart = getVfxPart(speedBoostVFX) -- inferred equivalent call

	if not vfxPart then
		speedBoostVFX:Destroy()
		return nil
	end

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = model.PrimaryPart
	weldConstraint.Part1 = vfxPart
	weldConstraint.Parent = vfxPart

	vfxPart.CFrame = model.PrimaryPart.CFrame * CFrame.Angles(0, 0, -1.5707963267948966)
	vfxPart.Anchored = false

	local height = data.Height or 2
	speedBoostVFX.Name = "SpeedBoostVFX"
	scaleVfx(speedBoostVFX, height) -- inferred equivalent call
	speedBoostVFX.Parent = workspace.CurrentCamera

	local v = (data.BaseSpeed or 6) / 6

	for _, emitter in speedBoostVFX:GetDescendants() do
		if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Glow" then
			emitter.Speed = NumberRange.new(emitter.Speed.Min * v, emitter.Speed.Max * v)
		end
	end

	EmitterManager.toggle(speedBoostVFX, true)

	return { vfxModel = speedBoostVFX }
end

function SpeedBoostVisuals.onRemoved(_, _, p)
	if p and p.vfxModel then
		EmitterManager.toggle(p.vfxModel, false)
		Debris:AddItem(p.vfxModel, 4)
	end
end

return SpeedBoostVisuals