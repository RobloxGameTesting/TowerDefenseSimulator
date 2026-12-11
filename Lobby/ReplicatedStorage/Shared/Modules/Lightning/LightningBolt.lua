local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)

local clock = os.clock

local cframe = CFrame.new(1000000, 1000000, 1000000)

local v = {}
local LightningStorage = workspace:FindFirstChild("LightningStorage")

if not LightningStorage then
	LightningStorage = Instance.new("Folder")
	LightningStorage.Name = "LightningStorage"
	LightningStorage.Parent = workspace
end

local function buildChain(p: number)
	local result = table.create(p + 1)

	for i = 1, p + 1 do
		local attachment = Instance.new("Attachment")
		attachment.Name = ("LB_Att_%d"):format(i)
		attachment.Parent = LightningStorage

		attachment.CFrame = cframe
		result[i] = attachment
	end

	local result2 = table.create(p)

	for i = 1, p do
		local beam = Instance.new("Beam")
		beam.Name = ("LB_Beam_%d"):format(i)
		beam.Attachment0 = result[i]
		beam.Attachment1 = result[i + 1]
		beam.Segments = 1
		beam.FaceCamera = true
		beam.Brightness = 2
		beam.LightEmission = 1
		beam.Color = ColorSequence.new(Color3.new(1, 1, 1))
		beam.Transparency = NumberSequence.new(1)
		beam.Parent = LightningStorage
		result2[i] = beam
	end

	return result, result2
end

local function poolAcquire(p: number)
	local v2 = v[p]

	if not v2 then
		v2 = { free = {}, inUse = 0 }
		v[p] = v2
	end

	local v3 = table.remove(v2.free)

	if not v3 then
		v2.inUse += 1
		return buildChain(p)
	end

	v2.inUse += 1

	for _, beam in v3.beams do
		beam.Transparency = NumberSequence.new(0)
	end

	return v3.atts, v3.beams
end

local function poolRelease(p: number, __attachments, parts)
	local v2 = v[p]

	if not v2 then
		v2 = { free = {}, inUse = 0 }
		v[p] = v2
	end

	for _, item in parts do
		item.Transparency = NumberSequence.new(1)
	end

	for _, item in __attachments do
		item.CFrame = cframe
	end

	v2.inUse = math.max(0, v2.inUse - 1)
	table.insert(v2.free, { atts = __attachments, beams = parts })
end

local function CubicBezier(p: number, vector3: Vector3, vector3_2: Vector3, vector3_3: Vector3, vector3_4: Vector3)
	return vector3 * (1 - p) ^ 3 + vector3_2 * 3 * p * (1 - p) ^ 2 + vector3_3 * 3 * (1 - p) * p ^ 2 + vector3_4 * p ^ 3
end

local function DiscretePulse(p: number, p2: number, p3: number, p4: number, p5: number, min: number, max: number)
	return (math.clamp(p4 / (p5 * 2) - math.abs((p - p2 * p3 + p4 * 0.5) / p5), min, max))
end

local function ExtrudeCenter(p: number)
	return (math.exp((p - 0.5) ^ 10 * -5000))
end

local function NoiseBetween(p: number, p2: number, p3: number, p4: number, p5: number) -- 3 equivalent calls inferred from this helper
	return p4 + (p5 - p4) * (math.noise(p, p2, p3) + 0.5)
end

local v2 = {}

local LightningBolt = {
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	["__type"] = nil,
	__type = "LightningBolt"
}

LightningBolt.__index = LightningBolt

LightningBolt.DISABLE_TRANSPARENCY = false

function LightningBolt.new(attachment, attachment2, value: number?)
	local self = setmetatable({}, LightningBolt)

	self.Enabled = true
	self.Attachment0 = attachment
	self.Attachment1 = attachment2
	self.CurveSize0 = 0
	self.CurveSize1 = 0
	self.MinRadius = 0
	self.MaxRadius = 2.4
	self.Frequency = 1
	self.AnimationSpeed = 7
	self.Thickness = 1
	self.MinThicknessMultiplier = 0.2
	self.MaxThicknessMultiplier = 1

	self.MinTransparency = 0
	self.MaxTransparency = 1
	self.PulseSpeed = 2
	self.PulseLength = 1000000
	self.FadeLength = 0.2
	self.ContractFrom = 0.5

	self.Color = Color3.new(1, 1, 1)
	self.ColorOffsetSpeed = 3

	self.SpaceCurveFunction = CubicBezier
	self.OpacityProfileFunction = DiscretePulse
	self.RadialProfileFunction = ExtrudeCenter

	local attachments, parts = poolAcquire(value or 30)
	self.__Attachments = attachments
	self._Parts = parts

	self._PartsHidden = false
	self._DisabledTransparency = 1
	self._StartT = clock()
	self._RanNum = math.random() * 100
	self._RefIndex = #v2 + 1
	self._PrevOpacity = {}

	v2[self._RefIndex] = self

	return self
end

function LightningBolt:Destroy()
	v2[self._RefIndex] = nil

	if self._Parts and self.__Attachments and #self._Parts > 0 then
		poolRelease(#self._Parts, self.__Attachments, self._Parts)
	end

	self._Parts = {}
	self.__Attachments = {}
end

local v3 = {}

function LightningBolt:DestroyDissipate(value: number?, value2: number?)
	local v4 = value or 0.2
	local v5 = value2 or 0.5
	local now = clock()

	local minTransparency = self.MinTransparency
	local contractFrom = self.ContractFrom
	local v6 = self.ContractFrom + 1 / (#self._Parts * self.FadeLength)
	local maxRadius = self.MaxRadius
	local minThicknessMultiplier = self.MinThicknessMultiplier
	local function fn()
		local v7 = (clock() - now) * GameState.TimeScale
		self.MinThicknessMultiplier = minThicknessMultiplier + (-2 - minThicknessMultiplier) * v7 / v4

		if v7 < v4 * 0.4 then
			local v8 = v7 / (v4 * 0.4)
			self.MinTransparency = minTransparency + (contractFrom - minTransparency) * v8
		elseif v7 < v4 then
			local v8 = (v7 - v4 * 0.4) / (v4 * 0.6)

			self.MinTransparency = contractFrom + (v6 - contractFrom) * v8
			self.MaxRadius = maxRadius * (1 + v5 * v8)
			self.MinRadius += (self.MaxRadius - self.MinRadius) * v8
		else
			if (clock() - self._StartT) * GameState.TimeScale < (self.PulseLength + 1) / self.PulseSpeed then
				self:Destroy()
			end

			v3[fn] = nil
		end
	end
	v3[fn] = true
end

function LightningBolt:_UpdateGeometry(p, p2: number, p3: number, p4: number, p5: number, position: Vector3, position2: Vector3): nil
	local v4 = 1 - self.MaxTransparency
	local v5 = 1 - self.MinTransparency
	local opacityProfileFunction = self.OpacityProfileFunction(
		p3,
		p4,
		self.PulseSpeed,
		self.PulseLength,
		self.FadeLength,
		v4,
		v5
	)

	local width = self.Thickness * p5 * opacityProfileFunction
	local v6 = width > 0 and opacityProfileFunction or 0
	local v7 = 1 - self.ContractFrom
	local count = #self._Parts

	local v8 = self._PrevOpacity[p2] or 0

	if p2 == 1 then
		self.__Attachments[1].WorldCFrame = CFrame.new(position)
	end

	self.__Attachments[p2 + 1].WorldCFrame = CFrame.new(position2)

	if v7 < v6 then
		if math.abs(v6 - v8) > 0.05 then
			local v9 = LightningBolt.DISABLE_TRANSPARENCY and 0 or 1 - v6
			p.Transparency = NumberSequence.new(v9)
			self._PrevOpacity[p2] = v6
		end

		p.Width0 = width
		p.Width1 = width
	elseif v7 - 1 / (count * self.FadeLength) < v6 then
		local width2 = width * (1 - math.abs((1 - (v6 - (v7 - 1 / (count * self.FadeLength))) * count * self.FadeLength) * (p3 < p4 * self.PulseSpeed - 0.5 * self.PulseLength and 1 or -1)))
		p.Width0 = width2
		p.Width1 = width2

		if math.abs(v6 - v8) > 0.05 then
			local v9 = LightningBolt.DISABLE_TRANSPARENCY and 0 or 1 - v6
			p.Transparency = NumberSequence.new(v9)
			self._PrevOpacity[p2] = v6
		end
	else
		p.Transparency = NumberSequence.new(1)
	end

	return nil
end

function LightningBolt:_UpdateColor(p, p2: number, p3: number)
	if typeof(self.Color) == "Color3" then
		p.Color = ColorSequence.new(self.Color)
		return
	end

	local v4 = (self._RanNum + p2 - p3 * self.ColorOffsetSpeed) % 1
	local keypoints = self.Color.Keypoints

	for i = 1, #keypoints - 1 do
		if keypoints[i].Time < v4 and v4 < keypoints[i + 1].Time then
			local lerped = keypoints[i].Value:lerp(
				keypoints[i + 1].Value,
				(v4 - keypoints[i].Time) / (keypoints[i + 1].Time - keypoints[i].Time)
			)

			p.Color = ColorSequence.new(lerped)
			break
		end
	end
end

function LightningBolt:_Disable()
	self.Enabled = false

	for _, part in ipairs(self._Parts) do
		part.Transparency = NumberSequence.new(self._DisabledTransparency)
	end
end

local count = 0

Scheduler.add("LightningBolt", RunService.Heartbeat, function()
	count += 1

	if count % 2 ~= 0 then
		return
	end

	debug.profilebegin("LightningBolt")

	if not next(v2) then
		debug.profileend()
		return
	end

	for _, v4 in pairs(v2) do
		if v4.Enabled == true then
			v4._PartsHidden = false

			local minRadius = v4.MinRadius
			local maxRadius = v4.MaxRadius
			local parts = v4._Parts
			local count2 = #parts
			local ranNum = v4._RanNum
			local animationSpeed = v4.AnimationSpeed
			local frequency = v4.Frequency

			local minThicknessMultiplier = v4.MinThicknessMultiplier
			local maxThicknessMultiplier = v4.MaxThicknessMultiplier
			local v5 = (clock() - v4._StartT) * GameState.TimeScale

			local spaceCurveFunction = v4.SpaceCurveFunction
			local radialProfileFunction = v4.RadialProfileFunction
			local v6 = (v4.PulseLength + 1) / v4.PulseSpeed

			local attachment0 = v4.Attachment0
			local attachment1 = v4.Attachment1
			local curveSize0 = v4.CurveSize0
			local curveSize1 = v4.CurveSize1

			local worldPosition = attachment0.WorldPosition
			local v7 = attachment0.WorldPosition + attachment0.WorldAxis * curveSize0
			local v8 = attachment1.WorldPosition - attachment1.WorldAxis * curveSize1
			local worldPosition2 = attachment1.WorldPosition

			local v9 = spaceCurveFunction(0, worldPosition, v7, v8, worldPosition2)

			local v10 = animationSpeed * -v5 + ranNum * 4
			local v11 = 5 * (animationSpeed * 0.01 * -v5 / 10) + ranNum * 4

			if v5 < v6 then
				local v12 = v9

				for i = 1, count2 do
					local part = parts[i]
					local v13 = i / count2

					local v14 = v10 + frequency * 10 * v13 - 0.2
					local v15 = v11 + frequency * v13

					local v16 = NoiseBetween(3.4, v15, v14, minRadius, maxRadius) * radialProfileFunction(v13) -- inferred equivalent call
					local noiseBetween = NoiseBetween(2.3, v15, v14, minThicknessMultiplier, maxThicknessMultiplier) -- inferred equivalent call
					local v17 = bit32.band(bit32.bxor(math.floor(ranNum * 1000000) + i, 305419896), 4294967295)
					local function xorShift()
						v17 = bit32.band(bit32.bxor(v17, (bit32.lshift(v17, 13))), 4294967295)
						v17 = bit32.band(bit32.bxor(v17, (bit32.rshift(v17, 17))), 4294967295)
						v17 = bit32.band(bit32.bxor(v17, (bit32.lshift(v17, 5))), 4294967295)
						return v17 % 4294967296 / 4294967296
					end

					local v18 = bit32.lshift(v17, 13)
					v17 = bit32.band(bit32.bxor(v17, v18), 4294967295)
					local v19 = bit32.rshift(v17, 17)
					v17 = bit32.band(bit32.bxor(v17, v19), 4294967295)
					local v20 = bit32.lshift(v17, 5)
					v17 = bit32.band(bit32.bxor(v17, v20), 4294967295)
					local v21 = v17 % 4294967296 / 4294967296 * 0.6283185307179586
					local v22 = bit32.lshift(v17, 13)
					v17 = bit32.band(bit32.bxor(v17, v22), 4294967295)
					local v23 = bit32.rshift(v17, 17)
					v17 = bit32.band(bit32.bxor(v17, v23), 4294967295)
					local v24 = bit32.lshift(v17, 5)
					v17 = bit32.band(bit32.bxor(v17, v24), 4294967295)
					local v25 = v21 + v17 % 4294967296 / 4294967296 * 5.654866776461628

					local v26 = spaceCurveFunction(v13, worldPosition, v7, v8, worldPosition2)
					local v27

					if i == count2 then
						v27 = v26
					else
						v27 = (CFrame.new(v12, v26) * CFrame.Angles(0, 0, v25) * CFrame.Angles(
								math.acos((math.clamp(NoiseBetween(v15, v14, 2.7, 6.123233995736766e-17, 1), -1, 1))), -- inferred equivalent call
								0,
								0
							) * CFrame.new(0, 0, -v16)).Position
							or v26
					end

					v4:_UpdateGeometry(part, i, v13, v5, noiseBetween, v9, v27)

					v4:_UpdateColor(part, v13, v5)
					v12 = v26
					v9 = v27
				end
			else
				v4:Destroy()
			end
		elseif v4._PartsHidden == false then
			v4._PartsHidden = true
			v4:_Disable()
		end
	end

	for k in v3 do
		k()
	end

	debug.profileend()
end)

return LightningBolt