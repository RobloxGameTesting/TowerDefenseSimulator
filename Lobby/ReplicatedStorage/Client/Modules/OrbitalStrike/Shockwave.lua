local Players = game:GetService("Players")

local StrikeField = require(script.Parent.StrikeField)

local Shockwave = {}
Shockwave.__index = Shockwave

local color = Color3.new(0.62, 0.93, 0.93)

local START_TIME = StrikeField.START_TIME
local EXPANSION_TIME = StrikeField.EXPANSION_TIME
local END_TIME = StrikeField.END_TIME

local function localTimeOf(strikeSeconds: number) -- 1 equivalent call inferred from this helper
	return strikeSeconds - (not (START_TIME <= strikeSeconds) and 0 or START_TIME) - (not (END_TIME <= strikeSeconds) and 0 or EXPANSION_TIME)
end

local function smoothstep(p: number, p2: number, p3: number) -- 1 equivalent call inferred from this helper
	local v = math.clamp((p3 - p) / (p2 - p), 0, 1)
	return v * v * (3 - v * 2)
end

local function circle(parent, name: string, color2: Color3, thickness: number)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BackgroundTransparency = 1
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0.5, 0)
	uiCorner.Parent = frame
	local uiStroke = Instance.new("UIStroke")
	uiStroke.Color = color2
	uiStroke.Thickness = thickness
	uiStroke.Parent = frame
	frame.Parent = parent
	return frame
end

local function bar(parent, name: string, color2: Color3) -- 2 equivalent calls inferred from this helper
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundColor3 = color2
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function flatPart(name: string, orbitalStrikeShockwave) -- 2 equivalent calls inferred from this helper
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 0.05, 1)
	part.Parent = orbitalStrikeShockwave
	return part
end

local function markerGui(p, name: string)
	local surfaceGui = Instance.new("SurfaceGui")
	surfaceGui.Name = name
	surfaceGui.Face = Enum.NormalId.Top
	surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surfaceGui.PixelsPerStud = 12
	surfaceGui.LightInfluence = 0
	surfaceGui.Brightness = 3
	surfaceGui.ZOffset = 1
	surfaceGui.Adornee = p
	surfaceGui.Parent = p
	local rotor = Instance.new("Frame")
	rotor.Name = "Rotor"
	rotor.AnchorPoint = Vector2.new(0.5, 0.5)
	rotor.Position = UDim2.fromScale(0.5, 0.5)
	rotor.Size = UDim2.fromScale(1, 1)
	rotor.BackgroundTransparency = 1
	rotor.Parent = surfaceGui
	return surfaceGui, rotor
end

function Shockwave.new(parent)
	local orbitalStrikeShockwave = Instance.new("Folder")
	orbitalStrikeShockwave.Name = "OrbitalStrikeShockwave"
	orbitalStrikeShockwave.Parent = parent

	local orbitalStrikeBlackout = Instance.new("ScreenGui")
	orbitalStrikeBlackout.Name = "OrbitalStrikeBlackout"
	orbitalStrikeBlackout.IgnoreGuiInset = true
	orbitalStrikeBlackout.ScreenInsets = Enum.ScreenInsets.None
	orbitalStrikeBlackout.ResetOnSpawn = false
	orbitalStrikeBlackout.DisplayOrder = -999
	orbitalStrikeBlackout.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

	local blackout = Instance.new("Frame")
	blackout.Name = "Blackout"
	blackout.Size = UDim2.fromScale(1, 1)
	blackout.BackgroundColor3 = Color3.new(0, 0, 0)
	blackout.BorderSizePixel = 0
	blackout.BackgroundTransparency = 1
	blackout.Parent = orbitalStrikeBlackout
	local strikePart = flatPart("StrikeMarker", orbitalStrikeShockwave) -- inferred equivalent call
	local strikeGui, strikeRotor = markerGui(strikePart, "Marker")
	local strikeOuter = circle(strikeRotor, "Outer", color, 4)
	local strikeInner = circle(strikeRotor, "Inner", color, 4)
	local strikeCrossA = bar(strikeRotor, "CrossA", color) -- inferred equivalent call
	local strikeCrossB = bar(strikeRotor, "CrossB", color) -- inferred equivalent call
	local rings = {}

	for i = 1, 12 do
		local v = {}

		for j = 1, 48 do
			local part = Instance.new("Part")
			part.Name = `Ring{i}_{j}`
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Color = color
			part.Transparency = 1
			part.Size = Vector3.new(1, 0.1, 1)
			part.Parent = orbitalStrikeShockwave
			v[j] = part
		end

		rings[i] = v
	end

	local v = flatPart("GlowLights", orbitalStrikeShockwave) -- inferred equivalent call
	local lights = {}

	for i = 1, 8 do
		local attachment = Instance.new("Attachment")
		attachment.Parent = v
		local pointLight = Instance.new("PointLight")
		pointLight.Color = color
		pointLight.Range = 60
		pointLight.Shadows = false
		pointLight.Enabled = false
		pointLight.Parent = attachment
		lights[i] = { attachment = attachment, light = pointLight }
	end

	return (setmetatable({
		folder = orbitalStrikeShockwave,
		screen = orbitalStrikeBlackout,
		blackout = blackout,
		strikePart = strikePart,
		strikeGui = strikeGui,
		strikeRotor = strikeRotor,
		strikeOuter = strikeOuter,
		strikeInner = strikeInner,
		strikeCrossA = strikeCrossA,
		strikeCrossB = strikeCrossB,
		rings = rings,
		lightHolder = v,
		lights = lights,
		usedRings = 0
	}, Shockwave))
end

function Shockwave.destroy(p)
	p.folder:Destroy()
	p.screen:Destroy()
end

local function placeRing(items, vector3: Vector3, p: number, p2: number, color2: Color3, transparency: number, list, cframes)
	local v = 6.283185307179586 * p / 48 * 1.08

	for k, item in items do
		local v2 = (k - 0.5) / 48 * 2 * 3.141592653589793
		local v3 = vector3 + Vector3.new(math.cos(v2) * p, 0, math.sin(v2) * p)
		item.Size = Vector3.new(p2, 0.1, (math.max(v, 0.05)))
		item.Color = color2
		item.Transparency = transparency
		table.insert(list, item)
		table.insert(cframes, CFrame.lookAt(v3, v3 + Vector3.new(-math.sin(v2), 0, (math.cos(v2)))))
	end
end

function Shockwave:update(data)
	local studsPerBlock = data.studsPerBlock
	local currentCamera = workspace.CurrentCamera
	local strikeSeconds = data.strikeSeconds
	local v = localTimeOf(strikeSeconds) -- inferred equivalent call
	local v2 = data.strikeBlock * studsPerBlock
	local vector3 = Vector3.new(v2.X, (data.strikeBlock.Y - 0.5) * studsPerBlock + 0.06, v2.Z)

	self.strikeGui.Enabled = strikeSeconds < START_TIME
	local v3

	if strikeSeconds < START_TIME then
		local radius = data.radius
		local v4 = (radius + 2) * 2 * studsPerBlock
		self.strikePart.Size = Vector3.new(v4, 0.05, v4)
		self.strikePart.CFrame = CFrame.new(vector3)
		local v5 = v / 2
		self.strikeRotor.Rotation = math.deg(v5 * v5 * v5 * v5)
		local v6 = radius * 2 * studsPerBlock / v4
		self.strikeOuter.Size = UDim2.fromScale(v6, v6)
		local v7 = radius * 0.5 * (v - 1.7)
		local v8 = math.max(v7, 0) * 2 * studsPerBlock / v4
		self.strikeInner.Size = UDim2.fromScale(v8, v8)
		self.strikeInner.Visible = v7 > 0
		local v9 = studsPerBlock * 0.2 / v4
		self.strikeCrossA.Size = UDim2.fromScale(v6, v9)
		self.strikeCrossA.Position = UDim2.fromScale(0.5, 0.5)
		self.strikeCrossB.Size = UDim2.fromScale(v9, v6)
		self.strikeCrossB.Position = UDim2.fromScale(0.5, 0.5)
		local transparency = radius <= v * 20 and 0 or 1

		for _, v10 in { self.strikeOuter, self.strikeInner } do
			local uiStroke = v10:FindFirstChildOfClass("UIStroke")
			uiStroke.Transparency = transparency
		end

		local v10 = math.max(v - 3, 0)
		v3 = v10 * v10
	else
		v3 = 0
	end

	self.blackout.BackgroundTransparency = 1 - math.clamp(v3, 0, 1)

	local v4 = {}
	local v5 = {}
	local count = 0

	local v6 = nil
	local v7 = 0
	local v8

	if START_TIME <= strikeSeconds then
		local geometry = data.geometry

		if strikeSeconds < END_TIME then
			local outerRadius = geometry and geometry.outerRadius or 0
			local v9 = v / EXPANSION_TIME
			local v10 = math.min(5, 1 - v9 * v9)
			local v11 = v * v10 * EXPANSION_TIME / 2
			local v12 = -2
			v8 = 1

			while count < 12 do
				local v13 = (v12 + 0.5) * 16 + v * 16 * v10

				if v13 < 0 then
					break
				end

				local v14 = smoothstep(v13 + 4, v13 + 14, v11) -- inferred equivalent call

				if v14 > 0 then
					count += 1
					placeRing(
						self.rings[count],
						vector3,
						(outerRadius + v13) * studsPerBlock,
						studsPerBlock * 0.6,
						color,
						1 - v14 * 0.85 * data.fade,
						v4,
						v5
					)
				end

				v12 -= 1
			end

			if outerRadius > 0 then
				v6 = outerRadius + 2
				v7 = 4
			end
		else
			local column = geometry and geometry.column or 0
			local v9 = math.clamp(5 / v - 0.25, 0, 1)
			local v10 = (v - 2.5) * 80
			v8 = Vector3.new(currentCamera.CFrame.Position.X - v2.X, 0, currentCamera.CFrame.Position.Z - v2.Z).Magnitude / studsPerBlock - column < v10
				and 0
				or v9
			local color2 = Color3.new(1, 1, 1)
			local lerped = color:Lerp(color2, (math.clamp(strikeSeconds / END_TIME - 1, 0, 1)))

			for _, v11 in {
				{ 50, 0.75 },
				{ 25, 0.4 }
			} do
				local v12 = v11[1] * (v - 0.5)

				if not (v12 > 0 and v9 > 0 and count < 12) then
					continue
				end

				count += 1
				placeRing(
					self.rings[count],
					vector3,
					(column + v12) * studsPerBlock,
					studsPerBlock * 0.8,
					lerped,
					1 - v11[2] * v9 * data.fade,
					v4,
					v5
				)
			end

			if v10 > 0 and count < 12 then
				count += 1
				placeRing(
					self.rings[count],
					vector3,
					(column + v10) * studsPerBlock,
					studsPerBlock * 2,
					color2,
					1 - data.fade * 0.7,
					v4,
					v5
				)
			end

			if column > 0 then
				v6 = column + 1
				v7 = v9 * 4
			end
		end
	else
		v8 = 0
	end

	for i = count + 1, self.usedRings do
		for _, v9 in self.rings[i] do
			v9.Transparency = 1
		end
	end

	self.usedRings = count

	if #v4 > 0 then
		workspace:BulkMoveTo(v4, v5, Enum.BulkMoveMode.FireCFrameChanged)
	end

	self.lightHolder.CFrame = CFrame.new(vector3)

	for k, light in self.lights do
		if v6 and v7 * data.fade > 0 then
			local v9 = (k - 1) / 8 * 2 * 3.141592653589793
			light.attachment.Position = Vector3.new(
				math.cos(v9) * v6 * studsPerBlock,
				studsPerBlock * 2,
				math.sin(v9) * v6 * studsPerBlock
			)

			light.light.Brightness = v7 * data.fade
			light.light.Enabled = true
		else
			light.light.Enabled = false
		end
	end

	return v8 * data.fade
end

return Shockwave