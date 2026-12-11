local RunService = game:GetService("RunService")

local BodyEffects = {}
BodyEffects.__index = BodyEffects

function BodyEffects.fastColorFor(color: Color3)
	local hsv, v, v2 = color:ToHSV()
	local v3 = math.clamp((hsv - 0.5) / 0.25, 0, 1)
	return Color3.fromHSV(0.11 - v3 * 0.07, v, v2)
end

function BodyEffects.fastSequence(sequence, p)
	if typeof(p) == "ColorSequence" then
		return p
	end

	local colorSequenceKeypoints = {}

	for _, keypoint in sequence.Keypoints do
		local v

		if typeof(p) == "Color3" then
			v = p
		else
			v = BodyEffects.fastColorFor(keypoint.Value)
		end

		table.insert(colorSequenceKeypoints, ColorSequenceKeypoint.new(keypoint.Time, v))
	end

	return ColorSequence.new(colorSequenceKeypoints)
end

local function mixSequence(slow, fast, fastMix: number)
	if fastMix <= 0 then
		return slow
	end

	if fastMix >= 1 then
		return fast
	end

	local keypoints = slow.Keypoints
	local keypoints2 = fast.Keypoints

	if #keypoints == #keypoints2 then
		local colorSequenceKeypoints = {}

		for k, keypoint in keypoints do
			if math.abs(keypoint.Time - keypoints2[k].Time) > 0.0001 then
				return if fastMix < 0.5 then slow else fast
			end

			table.insert(
				colorSequenceKeypoints,
				ColorSequenceKeypoint.new(keypoint.Time, keypoint.Value:Lerp(keypoints2[k].Value, fastMix))
			)
		end

		return ColorSequence.new(colorSequenceKeypoints)
	else
		return if fastMix < 0.5 then slow else fast
	end
end

local function isEffect(effect) -- 1 equivalent call inferred from this helper
	return effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")
end

function BodyEffects.resolve(instance)
	local configs = instance:FindFirstChild("Configs")
	local body = configs and configs:GetAttribute("Body")
	local folder

	if typeof(body) == "InstanceHandle" then
		folder = body:Get()
	end

	if folder == nil then
		return nil
	end

	local effects = {}

	for _, descendant in folder:GetDescendants() do
		if isEffect(descendant) then -- inferred equivalent call
			table.insert(effects, {
				inst = descendant,
				slow = descendant.Color,
				fast = BodyEffects.fastSequence(descendant.Color, descendant:GetAttribute("FastColor")),
				transparency = descendant.Transparency
			})
		end
	end

	local position

	if folder:IsA("Attachment") then
		position = folder.Position
	end

	return (setmetatable({
		attachment = folder,
		position = position,
		effects = effects,
		fastMix = 0,
		blend = nil,
		connection = nil
	}, BodyEffects))
end

function BodyEffects.SetVisible(p, enabled: boolean)
	for _, effect in p.effects do
		local inst = effect.inst
		local transparency

		if enabled then
			transparency = effect.transparency
		else
			transparency = NumberSequence.new(1)
		end

		inst.Transparency = transparency
		inst.Enabled = enabled

		if enabled or not effect.inst:IsA("ParticleEmitter") then
			continue
		end

		inst:Clear()
	end
end

function BodyEffects:_applyColors()
	for _, effect in self.effects do
		effect.inst.Color = mixSequence(effect.slow, effect.fast, self.fastMix)
	end
end

function BodyEffects:SetMode(p: string, flag: boolean?)
	local v = p == "Fast" and 1 or 0

	if flag then
		self:_stopBlend()
		self.fastMix = v
		self:_applyColors()
	else
		if v == self.fastMix and self.blend == nil then
			return
		end

		self.blend = { from = self.fastMix, to = v, elapsed = 0 }

		if self.connection == nil then
			self.connection = RunService.Heartbeat:Connect(function(dt)
				self:Step(dt)
			end)
		end
	end
end

function BodyEffects:Step(p: number)
	local blend = self.blend

	if blend == nil then
		return
	end

	blend.elapsed = math.min(blend.elapsed + p, 0.55)
	local v = blend.elapsed / 0.55
	self.fastMix = math.lerp(blend.from, blend.to, v * v * (3 - 2 * v))
	self:_applyColors()

	if blend.elapsed >= 0.55 then
		self:_stopBlend()
	end
end

function BodyEffects:_stopBlend()
	self.blend = nil

	if self.connection then
		self.connection:Disconnect()
		self.connection = nil
	end
end

function BodyEffects:PositionAt(p: number)
	if self.position == nil then
		return nil
	end

	local v = self.position
	local v2 = -1

	for k, v3 in self.attachment:GetAttributes() do
		local v4 = tonumber(string.match(k, "^Level(%d+)Position$"))

		if not (v4 and v4 <= p and v2 < v4 and typeof(v3) == "Vector3") then
			continue
		end

		v = v3
		v2 = v4
	end

	return v
end

function BodyEffects:PlaceAt(p: number)
	local positionAt = self:PositionAt(p)

	if positionAt then
		self.attachment.Position = positionAt
	end
end

function BodyEffects:Destroy()
	self:_stopBlend()
end

return BodyEffects