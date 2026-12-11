game:GetService("RunService")

local Colllector = require(script.Colllector)
local Particle = require(script.Particle)
require(script.Types)

local UIParticle = {}
UIParticle.__index = UIParticle

function UIParticle.fromEmitter3D(hook, instance, value: number?)
	local self = setmetatable({}, UIParticle)

	self._elapsed = 0
	self._dead = false
	self._particles = {}
	self._elementPool = {}

	self.Hook = hook
	self.Enabled = false
	self.LayerCollector = Colllector(hook)
	self.LayerCollector.Name = `{instance.Name}Particles`
	self.LayerCollector.ZIndex += instance.ZOffset
	self.UnitMultiplier = value or 1
	self.MaxParticles = instance:GetAttribute("MaxParticles") or 150

	local particle = Instance.new("ImageLabel")
	particle.Name = "Particle"
	particle.Size = UDim2.fromOffset(1, 1)
	particle.Image = instance.Texture
	particle.BackgroundTransparency = 1
	particle.Visible = false
	self.Element = particle
	self._ownsElement = true

	self.Rate = instance.Rate
	self.Drag = instance.Drag
	self.Color = instance.Color
	self.Squash = instance.Squash
	self.Size = { X = instance.Size, Y = instance.Size }
	self.Transparency = instance.Transparency
	self.ZOffset = instance.ZOffset
	self.xSpeed = NumberRange.new(0, 0)
	self.ySpeed = NumberRange.new(instance.Speed.Min, instance.Speed.Max)
	self.SpreadAngle = NumberRange.new(-math.abs(instance.SpreadAngle.X), (math.abs(instance.SpreadAngle.X)))
	self.RotSpeed = instance.RotSpeed
	self.Lifetime = instance.Lifetime
	self.Acceleration = Vector2.new(instance.Acceleration.X, instance.Acceleration.Y)
	self.LockedToGui = instance.LockedToPart
	self.Rotation = instance.Rotation

	self.FlipbookSize = instance:GetAttribute("FlipbookSize") or 1024
	self.FlipbookMode = instance.FlipbookLayout.Name
	self.FlipbookFramerate = instance.FlipbookFramerate.Max

	self.EmitterMode = instance.ShapeStyle == Enum.ParticleEmitterShapeStyle.Volume and "Fill" or "Point"

	self:Step(0)
	return self
end

function UIParticle.new(hook, element, value: number?)
	local self = setmetatable({}, UIParticle)

	self._elapsed = 0
	self._dead = false
	self._particles = {}
	self._elementPool = {}

	self.Hook = hook
	self.Enabled = false
	self.LayerCollector = Colllector(hook)
	self.Element = element
	self._ownsElement = false

	self.EmitterMode = "Point"
	self.FlipbookMode = "None"
	self.LockedToGui = false
	self.UnitMultiplier = value or 1
	self.MaxParticles = 150

	self.Rate = 20
	self.Drag = 0
	self.Color = ColorSequence.new(Color3.new(1, 1, 1))
	self.Size = { X = NumberSequence.new(1), Y = NumberSequence.new(1) }
	self.Transparency = NumberSequence.new(0)
	self.Squash = NumberSequence.new(0)
	self.SpreadAngle = NumberRange.new(-15, 15)
	self.Acceleration = Vector2.new(0, -500)
	self.Lifetime = NumberRange.new(5, 10)
	self.RotSpeed = NumberRange.new(0)
	self.Rotation = NumberRange.new(0)
	self.ZOffset = 0

	self.xSpeed = NumberRange.new(0, 0)
	self.ySpeed = NumberRange.new(150, 500)

	self:Step(0)
	return self
end

function UIParticle:_acquireElement()
	local v = table.remove(self._elementPool)

	if v then
		return v
	end

	return self.Element:Clone()
end

function UIParticle:_releaseElement(instance)
	instance.Visible = false
	instance.Parent = nil

	if self._dead or #self._elementPool >= self.MaxParticles then
		instance:Destroy()
	else
		table.insert(self._elementPool, instance)
	end
end

function UIParticle:_insertParticle(instance)
	if self.MaxParticles <= 0 then
		instance:Destroy()
		return
	end

	while #self._particles >= self.MaxParticles do
		local v = table.remove(self._particles, 1)

		if v then
			v:Destroy()
		end
	end

	table.insert(self._particles, instance)
end

function UIParticle:Clear()
	for _, particle in ipairs(self._particles) do
		particle:Destroy()
	end

	self._particles = {}
end

function UIParticle:Step(p: number)
	self._elapsed += p

	for i = #self._particles, 1, -1 do
		local particle = self._particles[i]

		if not particle or particle:Update(p) then
			continue
		end

		particle:Destroy()
		table.remove(self._particles, i)
	end

	if not (self.Rate > 0) or self._dead or not self.Enabled then
		return
	end

	local elapsed = self._elapsed

	while self._elapsed >= 1 / self.Rate do
		local v = elapsed - self._elapsed
		self._elapsed -= 1 / self.Rate

		if self.Lifetime.Max <= v then
			continue
		end

		local v2 = Particle.new(self)

		if v2:Update(v) then
			self:_insertParticle(v2)
		else
			v2:Destroy()
		end
	end
end

function UIParticle:Emit(p: number)
	for _ = 1, math.max(math.floor(p), 0) do
		self:_insertParticle(Particle.new(self))
	end
end

function UIParticle:Destroy()
	if self._dead then
		error("Cannot destroy dead particle emitter.")
		return
	end

	self._dead = true

	for _, particle in ipairs(self._particles) do
		if particle then
			particle:Destroy()
		end
	end

	self._particles = {}

	for _, v in ipairs(self._elementPool) do
		v:Destroy()
	end

	self._elementPool = {}

	if self.LayerCollector then
		self.LayerCollector:Destroy()
		self.LayerCollector = nil
	end

	if self._ownsElement and self.Element then
		self.Element:Destroy()
	end
end

return UIParticle