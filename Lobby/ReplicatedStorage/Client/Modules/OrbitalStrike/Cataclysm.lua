local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Modules.OrbitalStrike.Config)

local Cataclysm = {}
Cataclysm.__index = Cataclysm

local color = Color3.fromRGB(205, 225, 255)
local color2 = Color3.fromRGB(255, 250, 235)
local color3 = Color3.fromRGB(255, 140, 40)
local color4 = Color3.fromRGB(130, 30, 10)
local color5 = Color3.fromRGB(58, 52, 50)
local color6 = Color3.fromRGB(255, 150, 130)
local color7 = Color3.fromRGB(70, 80, 120)
local color8 = Color3.fromRGB(255, 190, 140)

local function easeOut(value: number) -- 4 equivalent calls inferred from this helper
	return 1 - (1 - math.clamp(value, 0, 1)) ^ 3
end

local function part(shape, folder) -- 14 equivalent calls inferred from this helper
	local part2 = Instance.new("Part")
	part2.Shape = shape
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanQuery = false
	part2.CanTouch = false
	part2.CastShadow = false
	part2.Material = Enum.Material.SmoothPlastic
	part2.Parent = folder
	return part2
end

local function explosion(position: Vector3, radius: number, Workspace) -- 2 equivalent calls inferred from this helper
	local explosion2 = Instance.new("Explosion")
	explosion2.Position = position
	explosion2.BlastRadius = radius
	explosion2.BlastPressure = 0
	explosion2.DestroyJointRadiusPercent = 0
	explosion2.ExplosionType = Enum.ExplosionType.NoCraters
	explosion2.Parent = Workspace
end

function Cataclysm.new(parent)
	local orbitalStrikeCataclysm = Instance.new("Folder")
	orbitalStrikeCataclysm.Name = "OrbitalStrikeCataclysm"
	orbitalStrikeCataclysm.Parent = parent

	local orbitalStrikeCorrection = Instance.new("ColorCorrectionEffect")
	orbitalStrikeCorrection.Name = "OrbitalStrikeCorrection"
	orbitalStrikeCorrection:AddTag("DONT_TOUCH")
	orbitalStrikeCorrection.Parent = Lighting
	local orbitalStrikeBlur = Instance.new("BlurEffect")
	orbitalStrikeBlur.Name = "OrbitalStrikeBlur"
	orbitalStrikeBlur.Size = 0
	orbitalStrikeBlur:AddTag("DONT_TOUCH")
	orbitalStrikeBlur.Parent = Lighting
	local orbitalStrikeBloom = Instance.new("BloomEffect")
	orbitalStrikeBloom.Name = "OrbitalStrikeBloom"
	orbitalStrikeBloom.Intensity = 0
	orbitalStrikeBloom.Size = 32
	orbitalStrikeBloom.Threshold = 0.85
	orbitalStrikeBloom:AddTag("DONT_TOUCH")
	orbitalStrikeBloom.Parent = Lighting

	return (setmetatable({
		folder = orbitalStrikeCataclysm,
		correction = orbitalStrikeCorrection,
		blur = orbitalStrikeBlur,
		bloom = orbitalStrikeBloom,
		lastSeconds = -1,
		nextBolt = 4,
		boltFlash = 0,
		rubble = nil,
		debris = nil,
		scorch = nil,
		fireball = nil,
		blast = nil,
		cloud = nil,
		blasts = nil,
		baseFov = nil
	}, Cataclysm))
end

function Cataclysm:destroy()
	local currentCamera = workspace.CurrentCamera

	if self.baseFov and currentCamera then
		currentCamera.FieldOfView = self.baseFov
	end

	self.baseFov = nil
	self.folder:Destroy()
	self.correction:Destroy()
	self.blur:Destroy()
	self.bloom:Destroy()
end

function Cataclysm:strand(vector3: Vector3, vector3_2: Vector3, p: number, p2: number, p3: number, p4: number)
	local v = vector3
	local result = { vector3 }

	for i = 1, p do
		local v2 = i / p
		local v3 = i == p and Vector3.new(0, 0, 0)
			or Vector3.new(math.random() - 0.5, (math.random() - 0.5) * 0.4, math.random() - 0.5) * p3 * (1 - v2 * 0.6)
		local v4 = vector3:Lerp(vector3_2, v2) + v3
		local magnitude = (v4 - v).Magnitude

		if magnitude > 0.01 then
			local cframe = CFrame.lookAt((v + v4) / 2, v4)
			local part2 = part(Enum.PartType.Block, self.folder) -- inferred equivalent call
			part2.Material = Enum.Material.Neon
			part2.Color = color2
			part2.Size = Vector3.new(p2, p2, magnitude)
			part2.CFrame = cframe
			local part3 = part(Enum.PartType.Block, self.folder) -- inferred equivalent call
			part3.Material = Enum.Material.Neon
			part3.Color = color
			part3.Transparency = 0.65
			part3.Size = Vector3.new(p2 * 3.2, p2 * 3.2, magnitude)
			part3.CFrame = cframe
			Debris:AddItem(part2, p4)
			Debris:AddItem(part3, p4)
		end

		table.insert(result, v4)
		v = v4
	end

	return result
end

function Cataclysm:bolt(vector3: Vector3)
	local v = math.random() * 3.141592653589793 * 2
	local v2 = 15 + math.random() * 90
	local position = vector3 + Vector3.new(math.cos(v) * v2, 0, math.sin(v) * v2)

	local v3 = vector3 + Vector3.new(
		(math.random() - 0.5) * 160,
		520 + math.random() * 200,
		(math.random() - 0.5) * 160
	)

	local v4 = 0.8 + math.random() * 1.6
	local v5 = 0.09 + math.random() * 0.12
	local strand = self:strand(v3, position, 16, v4, 50, v5)

	for _ = 1, math.random(1, 3) do
		local v6 = strand[math.random(3, 12)]
		self:strand(
			v6,
			v6:Lerp(position, 0.3 + math.random() * 0.3) + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 140,
			6,
			v4 * 0.5,
			26,
			v5 * 0.8
		)
	end

	local parent = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	parent.Transparency = 1
	parent.Size = Vector3.new(1, 1, 1)
	parent.Position = position + Vector3.new(0, 4, 0)
	local pointLight = Instance.new("PointLight")
	pointLight.Color = color
	pointLight.Brightness = 16
	pointLight.Range = 60
	pointLight.Parent = parent
	Debris:AddItem(parent, 0.2)

	local part2 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	part2.Material = Enum.Material.Neon
	part2.Color = color2
	part2.Size = Vector3.new(1, 1, 1) * (6 + v4 * 4)
	part2.Position = position
	Debris:AddItem(part2, 0.08 + math.random() * 0.06)
	explosion(position, 4, workspace) -- inferred equivalent call
	local currentCamera = workspace.CurrentCamera
	local v6 = not currentCamera and 1000 or (currentCamera.CFrame.Position - position).Magnitude
	self.boltFlash = math.max(self.boltFlash, 0.35)
	return (math.clamp(1.5 / (1 + v6 / 50), 0, 1.2))
end

function Cataclysm:spawnRubble(vector3: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local characters = { self.folder }

	for _, v in Players:GetPlayers() do
		if v.Character then
			table.insert(characters, v.Character)
		end
	end

	raycastParams.FilterDescendantsInstances = characters
	local rubble = {}

	for i = 1, 70 do
		local angle = math.random() * 3.141592653589793 * 2
		local radius = 25 + math.random() * 95
		local v = vector3 + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)

		local raycastResult = workspace:Raycast(v + Vector3.new(0, 40, 0), Vector3.new(0, -100, 0), raycastParams)
		local part2 = part(Enum.PartType.Block, self.folder) -- inferred equivalent call
		local v2 = 1 + math.random() ^ 2 * 6
		part2.Size = Vector3.new(
			v2 * (0.6 + math.random() * 0.8),
			v2 * (0.5 + math.random() * 0.6),
			v2 * (0.6 + math.random() * 0.8)
		)

		if raycastResult then
			local instance = raycastResult.Instance
			part2.Material = raycastResult.Material

			if instance:IsA("Terrain") then
				local success, materialColor = pcall(instance.GetMaterialColor, instance, raycastResult.Material)

				if not success then
					materialColor = color5
				end

				part2.Color = materialColor
			else
				part2.Color = instance.Color
			end
		else
			part2.Material = Enum.Material.Basalt
			part2.Color = color5
		end

		if i % 5 == 0 then
			part2.Material = Enum.Material.Neon
			part2.Color = color3
		end

		local v3

		if raycastResult then
			v3 = raycastResult.Position.Y
		else
			v3 = vector3.Y
		end

		rubble[i] = {
			part = part2,
			angle = angle,
			radius = radius,
			ground = v3 + v2 * 0.5,
			rise = 30 + math.random() * 70,
			spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 6,
			delay = math.random() * 6,
			swirl = 0.2 + math.random() * 0.4,
			fling = Vector3.new(math.cos(angle), 0, (math.sin(angle))) * (120 + math.random() * 220) + Vector3.new(0, 1, 0) * (60 + math.random() * 200)
		}
	end

	self.rubble = rubble
end

local function rubblePosition(data, vector3: Vector3, p: number)
	local v = math.clamp((p - 20 - data.delay) / (15 - data.delay), 0, 1) ^ 1.6
	local v2 = data.angle + data.swirl * (p - 20) * (v * 2 + 0.4)
	local v3 = data.radius * (1 - v * 0.75)
	local v4 = data.ground + v * data.rise + math.sin(p * 3 + data.angle * 5) * v * 2
	return (Vector3.new(vector3.X + math.cos(v2) * v3, v4, vector3.Z + math.sin(v2) * v3))
end

function Cataclysm:updateRubble(vector3: Vector3, p: number)
	local rubble = self.rubble

	if not rubble then
		return
	end

	for _, v in rubble do
		local part2 = v.part

		if not part2.Parent then
			continue
		end

		local v2

		if p < 35 then
			v2 = rubblePosition(v, vector3, p)
		else
			local v3 = p - 35
			v2 = rubblePosition(v, vector3, 35) + v.fling * v3 + Vector3.new(0, v3 * -98 * v3, 0)

			if v3 > 6 then
				part2:Destroy()
				continue
			end
		end

		part2.CFrame = CFrame.new(v2) * CFrame.fromOrientation(v.spin.X * p, v.spin.Y * p, v.spin.Z * p)
	end
end

function Cataclysm:spawnDebris(vector3: Vector3, p: number, p2: number)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = { self.folder }
	local debris = {}

	for i = 1, p do
		local v = math.random() * 3.141592653589793 * 2
		local v2 = math.sqrt((math.random())) * 60
		local vector3_2 = Vector3.new(math.cos(v), 0, (math.sin(v)))
		local v3 = vector3 + vector3_2 * v2

		local raycastResult = workspace:Raycast(v3 + Vector3.new(0, 40, 0), Vector3.new(0, -100, 0), raycastParams)
		local part2 = part(Enum.PartType.Block, self.folder) -- inferred equivalent call
		local v4 = 1.5 + math.random() ^ 2 * 7
		part2.Size = Vector3.new(
			v4 * (0.6 + math.random() * 0.8),
			v4 * (0.5 + math.random() * 0.6),
			v4 * (0.6 + math.random() * 0.8)
		)

		if i % 4 == 0 then
			part2.Material = Enum.Material.Neon
			part2.Color = color3:Lerp(color2, math.random() * 0.4)
		elseif raycastResult then
			local instance = raycastResult.Instance
			part2.Material = raycastResult.Material

			if instance:IsA("Terrain") then
				local success, materialColor = pcall(instance.GetMaterialColor, instance, raycastResult.Material)

				if not success then
					materialColor = color5
				end

				part2.Color = materialColor
			else
				part2.Color = instance.Color
			end
		else
			part2.Material = Enum.Material.Basalt
			part2.Color = color5
		end

		local v5 = p2 * (0.35 + math.random() * 0.9)
		local v6

		if raycastResult then
			v6 = raycastResult.Position.Y
		else
			v6 = vector3.Y
		end

		local floor = v6 + v4 * 0.3
		debris[i] = {
			part = part2,
			origin = Vector3.new(v3.X, floor + v4, v3.Z),
			velocity = vector3_2 * v5 * 0.7 + Vector3.new(0, 1, 0) * v5 * (0.8 + math.random() * 0.8),
			floor = floor,
			spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 12,
			landed = nil
		}
	end

	self.debris = debris
end

function Cataclysm:updateDebris(p: number, p2: number)
	local debris = self.debris

	if not debris then
		return
	end

	local v = p - 35

	for _, v2 in debris do
		local part2 = v2.part

		if not v2.landed then
			local v3 = v2.origin + v2.velocity * v + Vector3.new(0, v * -98 * v, 0)
			local v4 = CFrame.new(v3) * CFrame.fromOrientation(v2.spin.X * v, v2.spin.Y * v, v2.spin.Z * v)

			if v3.Y <= v2.floor and v > 0.2 then
				v4 = CFrame.new(v3.X, v2.floor, v3.Z) * v4.Rotation
				v2.landed = v4
			end

			part2.CFrame = v4
		end

		part2.Transparency = 1 - p2
	end
end

function Cataclysm:spawnScorch(vector3: Vector3)
	local function disc(p: number, color9: Color3, material, p2: number)
		local part2 = part(Enum.PartType.Cylinder, self.folder) -- inferred equivalent call
		part2.Size = Vector3.new(0.2, p * 2, p * 2)
		part2.CFrame = CFrame.new(vector3 + Vector3.new(0, p2, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
		part2.Color = color9
		part2.Material = material
		return part2
	end

	self.scorch = {
		disc(Config.ScorchRadius * Config.StudsPerBlock, Color3.fromRGB(12, 10, 10), Enum.Material.Slate, 0.08),
		disc(Config.ScorchRadius * Config.StudsPerBlock * 0.35, color3, Enum.Material.Neon, 0.12)
	}
end

function Cataclysm:updateScorch(p: number, p2: number)
	local scorch = self.scorch

	if not scorch then
		return
	end

	local v = p - 35
	scorch[1].Transparency = 1 - p2 * 0.9
	scorch[2].Transparency = 1 - p2 * math.clamp(1 - v / 8, 0, 1)
end

function Cataclysm:spawnBlasts(position: Vector3)
	local blasts = {
		{ at = 35, position = position, radius = 40 }
	}

	for i = 1, 10 do
		local v = i + 4
		local v2 = math.random() * 3.141592653589793 * 2

		for j = 1, v do
			local v3 = v2 + j / v * 3.141592653589793 * 2
			local v4 = i * 15
			table.insert(blasts, {
				at = i * 0.07 + 35 + math.random() * 0.04,
				position = position + Vector3.new(math.cos(v3) * v4, 2, math.sin(v3) * v4),
				radius = 10 + math.random() * 10
			})
		end
	end

	for _ = 1, 24 do
		local v = math.random() * 3.141592653589793 * 2
		local v2 = math.random() * 150
		table.insert(blasts, {
			at = 36 + math.random() * 2.5,
			position = position + Vector3.new(math.cos(v) * v2, math.random() * 60, math.sin(v) * v2),
			radius = 8 + math.random() * 16
		})
	end

	self.blasts = blasts
end

function Cataclysm:spawnFireball()
	local parent = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	parent.Material = Enum.Material.Neon
	local part2 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	part2.Material = Enum.Material.Neon
	local part3 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	part3.Material = Enum.Material.ForceField
	part3.Color = color2
	self.fireball = { parent, part2, part3 }
	local pointLight = Instance.new("PointLight")
	pointLight.Range = 60
	pointLight.Brightness = 0
	pointLight.Color = color3
	pointLight.Parent = parent

	local part4 = part(Enum.PartType.Cylinder, self.folder) -- inferred equivalent call
	part4.Material = Enum.Material.Neon
	part4.Color = color2
	part4.Transparency = 1
	self.blast = { part4 }

	local cloud = {}

	for i = 1, 10 do
		local part5 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
		table.insert(cloud, {
			part = part5,
			stem = i / 10,
			phase = math.random() * 6.28
		})
	end

	for i = 1, 16 do
		local part5 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
		table.insert(cloud, {
			part = part5,
			cap = i / 16 * 3.141592653589793 * 2,
			phase = math.random() * 6.28,
			tilt = math.random()
		})
	end

	local part5 = part(Enum.PartType.Ball, self.folder) -- inferred equivalent call
	table.insert(cloud, { part = part5, crown = true, phase = 0 })
	self.cloud = cloud
end

local function fireColor(p: number) -- 3 equivalent calls inferred from this helper
	if p < 0.5 then
		return color2:Lerp(color3, p / 0.5)
	end

	return color3:Lerp(color4, (math.clamp((p - 0.5) / 2.5, 0, 1)))
end

function Cataclysm:updateFireball(position: Vector3, p: number, p2: number)
	local v = p - 35
	local fireball = self.fireball

	if fireball then
		local v2 = fireball[1]
		local v3 = fireball[2]
		local v4 = fireball[3]
		local v5 = easeOut(v / 2.5) * 230 + 30 -- inferred equivalent call
		v2.Size = Vector3.new(1, 1, 1) * v5 * 0.7
		v2.Position = position + Vector3.new(0, v5 * 0.2 + v * 12, 0)
		v2.Color = fireColor(v * 0.7) -- inferred equivalent call
		v2.Transparency = math.clamp((v - 1.5) / 4, 0, 1)
		v3.Size = Vector3.new(1, 1, 1) * v5
		v3.Position = v2.Position
		v3.Color = fireColor(v) -- inferred equivalent call
		v3.Transparency = math.clamp((v - 1) / 4 + 0.25, 0.25, 1)
		v4.Size = Vector3.new(1, 1, 1) * math.min(easeOut(v / 1.6) * 1400 + 20, 2040) -- inferred equivalent call
		v4.Position = position
		v4.Transparency = math.clamp(v / 1.6, 0, 1)

		local pointLight = v2:FindFirstChildOfClass("PointLight")

		if pointLight then
			pointLight.Color = fireColor(v * 0.7) -- inferred equivalent call
			pointLight.Brightness = math.exp(-v * 0.45) * 14 * p2
		end
	end

	local blast = self.blast

	if blast then
		local v2 = math.clamp(v / 2.4, 0, 1)
		local v3 = blast[1]
		local v4 = easeOut(v2) * 900 + 30 -- inferred equivalent call

		v3.Size = Vector3.new(1.5, v4, v4)
		v3.CFrame = CFrame.new(position + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)
		v3.Color = color2:Lerp(color3, v2)
		v3.Transparency = 1 - (1 - math.clamp(v2 * 0.65 + 0.35, 0, 1)) * p2
	end

	local cloud = self.cloud

	if not cloud then
		return
	end

	local v2 = easeOut((v - 0.5) / 9) -- inferred equivalent call
	local v3 = v2 * 380 + 40
	local v4 = v2 * 130 + 40
	local v5 = math.clamp((v - 1) / 6, 0, 1)
	local v6 = 1 - p2

	for _, v7 in cloud do
		local part2 = v7.part
		local v8 = math.sin(p * 0.8 + v7.phase)
		local position2, v9

		if v7.stem then
			position2 = position + Vector3.new(v8 * 6, v3 * v7.stem * 0.92, math.cos(p * 0.7 + v7.phase) * 6)

			v9 = (40 + (1 - v7.stem) * 35) * (v2 * 0.8 + 0.4) + v8 * 4
		elseif v7.crown then
			position2 = position + Vector3.new(0, v3 + v4 * 0.25, 0)
			v9 = v4 * 1.5
		else
			local v10 = v7.cap + p * 0.05

			position2 = position + Vector3.new(math.cos(v10) * v4, v3 + v7.tilt * 30 + v8 * 8, math.sin(v10) * v4)

			v9 = v4 * (0.8 + v7.tilt * 0.4) + v8 * 6
		end

		part2.Size = Vector3.new(1, 1, 1) * math.clamp(v9, 1, 2040)
		part2.Position = position2
		local v10 = math.clamp(1 - (position2.Y - position.Y) / math.max(v3, 1), 0, 1) * (1 - v5)
		part2.Color = color5:Lerp(color3, 1 - v5):Lerp(color4, v10 * 0.5)
		local material

		if v5 < 0.4 then
			material = Enum.Material.Neon
		else
			material = Enum.Material.SmoothPlastic
		end

		part2.Material = material
		part2.Transparency = math.clamp(v < 0.5 and 1 or v6 + 0.05, 0, 1)
	end
end

function Cataclysm:update(data)
	local seconds = data.seconds
	local lastSeconds = self.lastSeconds
	self.lastSeconds = seconds

	if lastSeconds < 0 then
		self.nextBolt = math.max(4, seconds)
	end

	local center = data.center
	local v = center - Vector3.new(0, data.studsPerBlock * 0.5, 0)
	local maxValue = 0

	if seconds >= 4 and seconds < 35 then
		local v2 = (seconds - 4) / 31

		while self.nextBolt <= seconds do
			maxValue = math.max(maxValue, self:bolt(v))
			self.nextBolt += 1 / (v2 * 10 * v2 + 0.4) * (0.5 + math.random())
		end
	end

	if seconds >= 20 and not self.rubble then
		self:spawnRubble(v)
	end

	self:updateRubble(center, seconds)

	if seconds >= 35 and not self.blasts then
		self:spawnBlasts(v)
		self:spawnFireball()
		self:spawnScorch(v)
		self:spawnDebris(v, Config.DebrisCount, Config.DebrisSpeed)
	end

	local blasts = self.blasts

	if blasts then
		for i = #blasts, 1, -1 do
			local blast = blasts[i]

			if not (blast.at <= seconds) then
				continue
			end

			explosion(blast.position, blast.radius, workspace) -- inferred equivalent call
			table.remove(blasts, i)
		end
	end

	if seconds >= 35 then
		self:updateFireball(v, seconds, data.fade)
		self:updateDebris(seconds, data.fade)
		self:updateScorch(seconds, data.fade)
	end

	self.boltFlash = math.max(0, self.boltFlash - data.dt * 4)
	local correction = self.correction

	if seconds < 35 then
		local v2 = math.clamp((seconds - 4) / 31, 0, 1)
		correction.TintColor = Color3.new(1, 1, 1):Lerp(color6, v2):Lerp(color7, data.darkness * 0.6)
		correction.Contrast = v2 * 0.3
		correction.Saturation = v2 * 0.3
		correction.Brightness = math.clamp(self.boltFlash * 1.4 - data.darkness * 0.25, -1, 1)
		self.blur.Size = 0
		self.bloom.Intensity = (v2 * 0.35 + 0.15 + self.boltFlash * 1.2) * data.fade
	else
		local v2 = seconds - 35
		correction.TintColor = color8:Lerp(Color3.new(1, 1, 1), (math.max(math.clamp(v2 / 20, 0, 1), 1 - data.fade))):Lerp(
			color7,
			data.darkness * 0.6
		)
		correction.Contrast = math.exp(-v2 * 0.2) * 0.4 * data.fade
		correction.Saturation = (math.exp(-v2 * 0.2) * 0.5 - math.exp(-v2 * 2) * 0.2) * data.fade
		correction.Brightness = math.clamp(
			math.exp(-v2 * 1.5) * 0.8 + math.exp(-v2 * 1.6) - data.darkness * 0.25,
			-1,
			1
		)
		self.blur.Size = math.exp(-v2 * 1.2) * 40
		self.bloom.Intensity = (math.exp(-v2 * 0.6) * 1.4 + 0.35) * data.fade
	end

	local currentCamera = workspace.CurrentCamera

	if currentCamera and currentCamera.CameraType ~= Enum.CameraType.Scriptable and seconds >= 35 and seconds < 39 then
		if lastSeconds < 35 or not self.baseFov then
			self.baseFov = currentCamera.FieldOfView
		end

		local v2 = seconds - 35
		currentCamera.FieldOfView = math.clamp(self.baseFov + math.exp(-v2 * 2.2) * 35 * math.cos(v2 * 5), 1, 120)
		return maxValue
	end

	if currentCamera and self.baseFov then
		currentCamera.FieldOfView = self.baseFov
		self.baseFov = nil
	end

	return maxValue
end

return Cataclysm