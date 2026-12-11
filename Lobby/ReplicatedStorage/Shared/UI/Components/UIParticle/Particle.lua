require(script.Parent.Types)

local Helpers = require(script.Parent.Helpers)
local Rotate = Helpers.Rotate
local Normalize = Helpers.Normalize
local EvaluateSequence = Helpers.EvaluateSequence
local EvaluateNumberRange = Helpers.EvaluateNumberRange

local random = Random.new()

local Particle = {}
Particle.__index = Particle

local v = { Grid2x2 = 2, Grid4x4 = 4, Grid8x8 = 8 }

function Particle.new(emitter)
	local object = setmetatable({}, Particle)
	local v2 = emitter.Hook.AbsoluteSize.Y * 3.333 * emitter.UnitMultiplier

	object.FlipbookMode = emitter.FlipbookMode
	object.FlipbookFramerate = emitter.FlipbookFramerate
	object.FlipbookSize = emitter.FlipbookSize

	object.Color = emitter.Color
	object.Drag = emitter.Drag
	object.Transparency = emitter.Transparency
	object.Size = emitter.Size
	object.Squash = emitter.Squash

	object.SpreadAngle = EvaluateNumberRange(emitter.SpreadAngle)
	object.Acceleration = Rotate(emitter.Acceleration * v2, -object.SpreadAngle)
	object.Speed = Vector2.new(EvaluateNumberRange(emitter.xSpeed), EvaluateNumberRange(emitter.ySpeed)) * v2

	object.RotSpeed = EvaluateNumberRange(emitter.RotSpeed)
	object.Rotation = EvaluateNumberRange(emitter.Rotation)
	object.Transparency = emitter.Transparency

	object._elapsed = 0
	object._lifetime = EvaluateNumberRange(emitter.Lifetime)
	object._dead = false

	local absolutePosition = emitter.Hook.AbsolutePosition
	local vector2

	if emitter.EmitterMode == "Point" then
		local absoluteSize = emitter.Hook.AbsoluteSize
		vector2 = Vector2.new(absolutePosition.X + absoluteSize.X / 2, absolutePosition.Y + absoluteSize.Y / 2)
	else
		local absoluteSize = emitter.Hook.AbsoluteSize
		vector2 = Vector2.new(
			absolutePosition.X + random:NextNumber(0, absoluteSize.X),
			absolutePosition.Y + random:NextNumber(0, absoluteSize.Y)
		)
	end

	local element = emitter:_acquireElement()
	element.Size = UDim2.fromOffset(v2, v2)
	element.AnchorPoint = Vector2.new(0.5, 0.5)
	element.ZIndex = emitter.Hook.ZIndex + emitter.ZOffset
	element.ImageTransparency = EvaluateSequence(object.Transparency, 0)
	element.ImageColor3 = EvaluateSequence(object.Color, 0)
	element.Visible = true
	element.Position = UDim2.fromOffset(vector2.X, vector2.Y)
	element.Parent = emitter.LayerCollector

	if object.FlipbookMode ~= "None" then
		local flipbookGridSize = v[object.FlipbookMode]
		assert(flipbookGridSize, "Invalid flipbook size")
		object.FlipbookGridSize = flipbookGridSize

		element.ImageRectSize = Vector2.new(
			object.FlipbookSize / flipbookGridSize,
			object.FlipbookSize / flipbookGridSize
		)
		element.ImageRectOffset = Vector2.zero
	end

	object.Element = element
	object._emitter = emitter
	object.StartSize = element.AbsoluteSize

	object.Position = vector2

	if emitter.LockedToGui then
		local hook = emitter.Hook
		local v3 = hook.AbsolutePosition

		object.LockedToGuiUpdate = hook:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
			local absolutePosition2 = hook.AbsolutePosition
			local v4 = absolutePosition2 - v3

			object.Position += v4
			object.Element.Position = UDim2.fromOffset(object.Position.X, object.Position.Y)

			v3 = absolutePosition2
		end)
	end

	return object
end

function Particle:StepPhysics(p: number)
	local v2 = Rotate(self.Speed, self.SpreadAngle) * Vector2.new(1, -1)
	self.Speed = self.Speed * (1 - p * self.Drag) + self.Acceleration * p
	self.Position += v2 * p
	self.Rotation += self.RotSpeed * p
end

function Particle:Update(p: number): boolean
	self._elapsed += p

	if self._elapsed >= self._lifetime or self._dead then
		return false
	end

	local normalized = Normalize(0, self._lifetime, self._elapsed)

	local evaluateSequence = EvaluateSequence(self.Size.X, normalized)
	local evaluateSequence2 = EvaluateSequence(self.Size.Y, normalized)
	local evaluateSequence3 = EvaluateSequence(self.Squash, normalized)
	local v2 = math.abs(evaluateSequence3)

	if evaluateSequence3 < 0 then
		evaluateSequence *= v2 + 1
	else
		evaluateSequence2 *= v2 + 1
	end

	if evaluateSequence and evaluateSequence2 then
		self.Element.Size = UDim2.fromOffset(self.StartSize.X * evaluateSequence, self.StartSize.Y * evaluateSequence2)
	end

	local imageColor = EvaluateSequence(self.Color, normalized)

	if imageColor and imageColor ~= self.Element.ImageColor3 then
		self.Element.ImageColor3 = imageColor
	end

	self.Element.ImageTransparency = EvaluateSequence(self.Transparency, normalized)

	if p > 0.1 then
		while p > 0 do
			self:StepPhysics(0.01)
			p -= 0.01
		end
	else
		self:StepPhysics(p)
	end

	self.Element.Rotation = self.Rotation
	self.Element.Position = UDim2.fromOffset(self.Position.X, self.Position.Y)

	local flipbookGridSize = self.FlipbookGridSize

	if flipbookGridSize == nil then
		return true
	end

	local v3 = self.FlipbookSize / self.FlipbookGridSize
	local v4 = math.floor(self._elapsed * self.FlipbookFramerate) % self.FlipbookGridSize ^ 2
	local v5 = v4 % flipbookGridSize
	local v6 = math.floor(v4 / flipbookGridSize)

	self.Element.ImageRectOffset = Vector2.new(v3 * v5, v3 * v6)

	return true
end

function Particle:Destroy()
	if self.LockedToGuiUpdate then
		self.LockedToGuiUpdate:Disconnect()
		self.LockedToGuiUpdate = nil
	end

	local element = self.Element
	self.Element = nil
	self._dead = true

	if self._emitter and self._emitter._releaseElement and element then
		self._emitter:_releaseElement(element)
	elseif element then
		element:Destroy()
	end
end

return Particle