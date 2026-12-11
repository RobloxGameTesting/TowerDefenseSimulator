local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlitchSurface = require(ReplicatedStorage.Client.Modules.VisualEffects.GlitchSurface)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local v = {
	resolution = 128,
	redrawRate = 15,
	idleRate = 6,
	burstRate = 8,
	burstGap = { 3, 7 },
	burstLength = { 0.5, 1 },
	surgeChance = 0.3,
	surgeChargeTime = 0.9,
	surgeLengthScale = 1.8,
	surgeFadeRate = 4,
	restTiles = { 1, 1, 1, 2 },
	burstTiles = { 0.5, 0.75, 1, 1, 2, 2 },
	stretchChance = 0.2,
	stretchTiles = { 2, 4 },
	driftSpeed = { 1, 4 },
	shake = 7,
	blurDivisors = { 2, 4, 8 },
	blurChance = 0.4,
	pixelateChance = 0.5,
	focusGap = { 4, 9 },
	focusLength = { 0.5, 1.1 },
	idleTearChance = 0.45,
	burstTears = { 1, 3 },
	burstBlocks = { 0, 3 },
	burstBars = { 0, 1 },
	burstSplits = { 0, 1 },
	litBarChance = 0.3,
	idleLines = { 1, 3 },
	burstLines = { 3, 6 },
	rollSpeed = 13,
	rollHeight = 5,
	rollShift = 3,
	lookRate = 1.5,
	glowSmoothing = 5,
	breatheSpeed = 1.3,
	breatheDepth = 0.2,
	flicker = { 0.75, 1.3 },
	surgeGlow = 1.6,
	flickerTints = { Color3.new(1, 1, 1), Color3.fromRGB(110, 190, 255) },
	tintChance = 0.35,
	tintAmount = 0.35,
	dimChance = 0.2,
	dimAmount = 0.25
}

local v2 = {}

local function collect(surfaceAppearance)
	if surfaceAppearance:IsA("SurfaceAppearance") then
		return {
			{ surfaceAppearance }
		}
	end

	local v3 = {}

	for _, surfaceAppearance2 in surfaceAppearance:GetDescendants() do
		if not surfaceAppearance2:IsA("SurfaceAppearance") then
			continue
		end

		local formatted = `{surfaceAppearance2.ColorMapContent.Uri}|{surfaceAppearance2.EmissiveMaskContent.Uri}`
		v3[formatted] = v3[formatted] or {}
		table.insert(v3[formatted], surfaceAppearance2)
	end

	local result = {}

	for _, v4 in v3 do
		table.insert(result, v4)
	end

	return result
end

local function findAnchor(surfaceAppearance) -- 1 equivalent call inferred from this helper
	local instance

	if surfaceAppearance:IsA("SurfaceAppearance") then
		instance = surfaceAppearance.Parent
	else
		instance = surfaceAppearance
	end

	if instance and (instance:IsA("BasePart") or instance:IsA("Model")) then
		return instance
	end

	return surfaceAppearance:FindFirstChildWhichIsA("BasePart", true)
end

local function observe(instance)
	local anchor = findAnchor(instance) -- inferred equivalent call

	if not anchor then
		warn(`GlitchSurfaceController: no part to measure distance from for {instance:GetFullName()}`)

		return function() end
	end

	local v3 = false
	local flag = false
	local v4 = nil
	local function sync()
		if flag then
			return
		end

		if v3 and not v4 then
			flag = true
			task.spawn(function()
				local v5 = {}

				for _, v6 in collect(instance) do
					local v7 = GlitchSurface.start(v6, v)

					if v7 then
						table.insert(v5, v7)
					end
				end

				v4 = v5
				flag = false
				sync()
			end)
		elseif not v3 and v4 then
			local v5 = v4
			v4 = nil

			for _, v6 in v5 do
				v6()
			end
		end
	end

	v2[instance] = function(vector3: Vector3)
		if anchor:IsDescendantOf(workspace) then
			local glitchDistance = instance:GetAttribute("GlitchDistance")
			local v5 = typeof(glitchDistance) ~= "number" and 100 or glitchDistance

			if v3 then
				v5 *= 1.15
			end

			v3 = (anchor:GetPivot().Position - vector3).Magnitude <= v5
		else
			v3 = false
		end

		sync()
	end

	return function()
		v2[instance] = nil
		v3 = false
		sync()
	end
end

local function init()
	TagObserver("GodCubeGlitch", observe)

	while true do
		task.wait(0.5)

		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			continue
		end

		local position = currentCamera.CFrame.Position

		for _, v3 in v2 do
			v3(position)
		end
	end
end

task.spawn(init)

return nil