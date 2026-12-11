local RunService = game:GetService("RunService")

local _ = { FADE_IN_PORTION = 0.15, FADE_OUT_PORTION = 0.2 }

local _ = {
	NOISE_SPEED_MIN = 0.25,
	NOISE_SPEED_MAX = 0.6,
	AMP_XZ_MIN = 1,
	AMP_XZ_MAX = 3,
	AMP_Y_MIN = 0.3,
	AMP_Y_MAX = 1,
	SMOOTHING_MIN = 3,
	SMOOTHING_MAX = 7,
	WOBBLE_VERTICAL_AMPLITUDE = 0.25,
	WOBBLE_VERTICAL_SPEED = 0.5,
	ORBIT_RADIUS_MIN = 1,
	ORBIT_RADIUS_MAX = 4,
	ORBIT_SPEED_MIN = 0.15,
	ORBIT_SPEED_MAX = 0.5
}

return function(instance, object)
	local environment = instance:WaitForChild("Environment")
	local fallingNoobs = environment:WaitForChild("FallingNoobs")
	local floatingFragments = environment:WaitForChild("FloatingFragments")
	local v = {}

	local v2 = {}
	local total = 0

	for _, child in fallingNoobs:GetChildren() do
		for _, model in child:GetChildren() do
			if not model:IsA("Model") then
				continue
			end

			local parts = {}

			for _, part in model:GetDescendants() do
				if part:IsA("BasePart") then
					table.insert(parts, part)
				end
			end

			local pivot = model:GetPivot()
			v[model] = {
				start = pivot,
				currentStartY = pivot.Y,
				speed = math.random(21, 45),
				parts = parts
			}

			for _, v3 in parts do
				v3.LocalTransparencyModifier = 1
			end
		end
	end

	for _, child in floatingFragments:GetChildren() do
		if not (child:IsA("BasePart") or child:IsA("Model")) then
			continue
		end

		local pivot = child:GetPivot()
		local cframe = CFrame.Angles(
			math.rad((math.random(0, 360))),
			math.rad((math.random(0, 360))),
			(math.rad((math.random(0, 360))))
		)

		local start = CFrame.new(pivot.Position) * cframe
		child:PivotTo(start)

		v2[child] = {
			start = start,
			speed = math.random(5, 20) / 10,
			direction = math.random(0, 1) == 0 and -1 or 1,
			basePos = start.Position,
			noiseSpeed = math.random(25, 60) / 100,
			amplitude = Vector3.new(math.random() * 2 + 1, math.random() * 0.7 + 0.3, math.random() * 2 + 1),
			smoothing = math.random(3, 7),
			lastOffset = Vector3.new(0, 0, 0),
			seeds = { math.random(), math.random(), math.random() },
			phase = math.random() * 3.141592653589793 * 2,
			orbitRadius = math.random() * 3 + 1,
			orbitSpeed = math.random() * 0.35 + 0.15,
			orbitAngle = math.random() * 3.141592653589793 * 2
		}
	end

	object:Mark(RunService.PostSimulation:Connect(function(dt)
		total += dt

		for k, v3 in v do
			local pivot = k:GetPivot()
			local rotation = pivot.Rotation
			local position = pivot.Position

			if pivot.Y < -100 then
				local v4 = math.max(v3.start.Y, 200)
				local v5 = CFrame.new(v3.start.X, v4, v3.start.Z) * v3.start.Rotation
				k:PivotTo(v5)
				v3.currentStartY = v5.Y

				for _, part in v3.parts do
					part.LocalTransparencyModifier = 1
				end
			else
				k:PivotTo(CFrame.new(position) * CFrame.new(0, -v3.speed * dt, 0) * rotation)
			end

			if not (pivot.Y >= -100) then
				continue
			end

			local v4 = v3.currentStartY - -100
			local v5 = v4 < 1 and 1 or v4

			local v6 = math.clamp((v3.currentStartY - pivot.Y) / v5, 0, 1)
			local v7

			if v6 < 0.15 then
				v7 = v6 / 0.15
			else
				v7 = not (v6 > 0.8) and 1 or (1 - v6) / 0.2
			end

			local localTransparencyModifier = 1 - math.clamp(v7, 0, 1)

			for _, part in v3.parts do
				part.LocalTransparencyModifier = localTransparencyModifier
			end
		end

		for k, v3 in v2 do
			local rotation = k:GetPivot().Rotation

			v3.orbitAngle += v3.orbitSpeed * dt
			local vector3 = Vector3.new(
				math.cos(v3.orbitAngle) * v3.orbitRadius,
				0,
				math.sin(v3.orbitAngle) * v3.orbitRadius
			)

			local v4 = total * v3.noiseSpeed
			local v5 = math.noise(v3.seeds[1], v4, 0)
			local v6 = math.noise(v3.seeds[2], v4, 0)
			local v7 = math.noise(v3.seeds[3], v4, 0)

			local vector3_2 = Vector3.new(v5 * v3.amplitude.X, v6 * v3.amplitude.Y, v7 * v3.amplitude.Z)

			local v8 = math.sin(total * 0.5 + v3.phase) * 0.25

			local v9 = vector3 + vector3_2 + Vector3.new(0, v8, 0)

			local v10 = math.clamp(dt * v3.smoothing, 0, 1)
			local lerped = v3.lastOffset:Lerp(v9, v10)
			v3.lastOffset = lerped

			local v11 = v3.basePos + lerped
			local v12 = v3.direction * v3.speed * dt
			k:PivotTo(CFrame.new(v11) * (CFrame.Angles(0, v12, 0) * rotation))
		end
	end))
end