local Lighting = game:GetService("Lighting")

local v = {
	Color3.fromRGB(255, 85, 170),
	Color3.fromRGB(255, 200, 60),
	Color3.fromRGB(90, 230, 120),
	Color3.fromRGB(70, 190, 255),
	Color3.fromRGB(170, 110, 255)
}

local function colorAt(k: number, p: number) -- 2 equivalent calls inferred from this helper
	return v[(math.floor(p * 1.5) + k) % #v + 1]
end

local function pulse(p: number, p2: number) -- 2 equivalent calls inferred from this helper
	return math.max(0, (math.cos((p * 1.5 + p2) * 3.141592653589793 * 2))) ^ 2
end

local function ball(parent, name, p, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = material
	part.Size = Vector3.new(1, 1, 1) * p
	part.Parent = parent
	return part
end

local function fixture(parent)
	local neon = Enum.Material.Neon
	local gubbyLight = Instance.new("Part")
	gubbyLight.Name = "GubbyLight"
	gubbyLight.Shape = Enum.PartType.Ball
	gubbyLight.Anchored = true
	gubbyLight.CanCollide = false
	gubbyLight.CanTouch = false
	gubbyLight.CanQuery = false
	gubbyLight.CastShadow = false
	gubbyLight.Material = neon
	gubbyLight.Size = Vector3.new(1.6, 1.6, 1.6)
	gubbyLight.Parent = parent

	local forceField = Enum.Material.ForceField
	local gubbyLightShell = Instance.new("Part")
	gubbyLightShell.Name = "GubbyLightShell"
	gubbyLightShell.Shape = Enum.PartType.Ball
	gubbyLightShell.Anchored = true
	gubbyLightShell.CanCollide = false
	gubbyLightShell.CanTouch = false
	gubbyLightShell.CanQuery = false
	gubbyLightShell.CastShadow = false
	gubbyLightShell.Material = forceField
	gubbyLightShell.Size = Vector3.new(3.2, 3.2, 3.2)
	gubbyLightShell.Parent = parent

	local smoothPlastic = Enum.Material.SmoothPlastic
	local gubbyLightTarget = Instance.new("Part")
	gubbyLightTarget.Name = "GubbyLightTarget"
	gubbyLightTarget.Shape = Enum.PartType.Ball
	gubbyLightTarget.Anchored = true
	gubbyLightTarget.CanCollide = false
	gubbyLightTarget.CanTouch = false
	gubbyLightTarget.CanQuery = false
	gubbyLightTarget.CastShadow = false
	gubbyLightTarget.Material = smoothPlastic
	gubbyLightTarget.Size = Vector3.new(0.1, 0.1, 0.1)
	gubbyLightTarget.Parent = parent

	gubbyLightTarget.Transparency = 1

	local spotLight = Instance.new("SpotLight")
	spotLight.Face = Enum.NormalId.Front
	spotLight.Range = 60
	spotLight.Angle = 45
	spotLight.Parent = gubbyLight

	local attachment = Instance.new("Attachment")
	attachment.Parent = gubbyLight
	local attachment2 = Instance.new("Attachment")
	attachment2.Parent = gubbyLightTarget
	local beam = Instance.new("Beam")
	beam.Attachment0 = attachment
	beam.Attachment1 = attachment2
	beam.Width0 = 1.5
	beam.Width1 = 14
	beam.FaceCamera = true
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Segments = 1
	beam.Parent = gubbyLight

	local particleEmitter = Instance.new("ParticleEmitter")
	particleEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	particleEmitter.Rate = 6
	particleEmitter.Lifetime = NumberRange.new(0.6, 1.2)
	particleEmitter.Speed = NumberRange.new(2, 5)
	particleEmitter.SpreadAngle = Vector2.new(180, 180)
	particleEmitter.Size = NumberSequence.new(0.8, 0)
	particleEmitter.LightEmission = 1
	particleEmitter.Parent = gubbyLight

	return {
		core = gubbyLight,
		shell = gubbyLightShell,
		target = gubbyLightTarget,
		spot = spotLight,
		beam = beam,
		sparkles = particleEmitter
	}
end

return function(p, callback, parent)
	local data = p.data or {}
	local v2

	if data.center then
		v2 = Vector3.new(data.center.x, data.center.y, data.center.z)
	else
		v2 = workspace.CurrentCamera.Focus.Position
	end

	local radius = data.radius or 40

	local v3 = {}

	for _ = 1, 12 do
		table.insert(v3, fixture(parent))
	end

	local liveEventGubby = Instance.new("ColorCorrectionEffect")
	liveEventGubby.Name = "LiveEventGubby"
	liveEventGubby.Parent = Lighting
	callback(function()
		liveEventGubby:Destroy()
	end)

	return function(p2)
		local v4 = p2 * 0.5
		local v5 = -p2 * 0.8

		for k, v6 in v3 do
			local v7 = (k - 1) / 12 * 3.141592653589793 * 2
			local v8 = v4 + v7

			local position = v2 + Vector3.new(math.cos(v8) * radius, 24, math.sin(v8) * radius)
			local v9 = v5 + v7 * 2

			local position2 = v2 + Vector3.new(math.cos(v9) * radius * 0.6, 0, math.sin(v9) * radius * 0.6)

			local v10 = pulse(p2, k % 2 == 0 and 0.5 or 0) -- inferred equivalent call
			local color = colorAt(k, p2) -- inferred equivalent call
			v6.core.CFrame = CFrame.lookAt(position, position2)
			v6.shell.Position = position
			v6.target.Position = position2
			v6.core.Color = color
			v6.core.Transparency = 0.4 - v10 * 0.4
			v6.shell.Color = color
			v6.spot.Color = color
			v6.spot.Brightness = v10 * 6
			v6.beam.Color = ColorSequence.new(color)
			v6.beam.Transparency = NumberSequence.new(0.85 - v10 * 0.55, 1)
			v6.sparkles.Color = ColorSequence.new(color)
		end

		local v6 = colorAt(0, p2) -- inferred equivalent call
		liveEventGubby.TintColor = Color3.new(1, 1, 1):Lerp(v6, pulse(p2, 0) * 0.12) -- inferred equivalent call
	end
end