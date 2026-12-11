local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CloneTemplate = require(script.CloneTemplate)
require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local UIParticle = require(ReplicatedStorage.Shared.UI.Components.UIParticle)

local modulesByName = {}

for _, moduleScript in ipairs(script:WaitForChild("Effects"):GetDescendants()) do
	if not moduleScript:IsA("ModuleScript") then
		continue
	end

	local name = moduleScript.Name:lower()
	local module = require(moduleScript)
	modulesByName[name] = module
end

local class = {}
class.__index = class

function class.new(instance, effect: string, flag: boolean?, value: number?)
	local is2D = false

	if instance:IsA("Model") and instance.PrimaryPart then
		instance = instance.PrimaryPart
	elseif instance:IsA("GuiObject") then
		is2D = true
	elseif not instance:IsA("BasePart") then
		assert(false, "Adornee must be a BasePart or Model!")
	end

	local object = setmetatable({
		_is2D = is2D,
		_emitters = {},
		_roots = {},
		_animate2D = flag == true,
		_scale = value or 1,
		effect = effect,
		adornee = instance,
		enabled = true
	}, class)

	object:init()

	return object
end

function class:Destroy()
	if self._sizeConnection then
		self._sizeConnection:Disconnect()
		self._sizeConnection = nil
	end

	self:Disable()

	for k in self._emitters do
		k:Destroy()
	end

	for _, root in self._roots do
		root:Destroy()
	end

	table.clear(self._emitters)
	setmetatable(self, nil)
end

function class:init()
	local effect = self.effect

	local descendants = assert(modulesByName[effect:lower()], "Particle effect " .. effect .. " does not exist!")
	local v = typeof(descendants) == "Instance"

	if self._is2D then
		local animate2D = self._animate2D

		if v then
			descendants = descendants:GetDescendants()
		end

		for _, emitter in descendants do
			if not emitter:IsA("ParticleEmitter") then
				continue
			end

			local v2 = UIParticle.fromEmitter3D(self.adornee, emitter, self._scale, animate2D)
			v2.Enabled = animate2D

			if not animate2D then
				v2.Enabled = false
				v2:Step(2)
			end

			self._emitters[v2] = true
		end
	else
		for _, child in ipairs(self.adornee:GetChildren()) do
			if CollectionService:HasTag(child, "RICHTEXT_PARTICLE") then
				child:Destroy()
			end
		end

		if v then
			local roots, emitters, sizeConnection = CloneTemplate(descendants, self.adornee)
			self._roots = roots
			self._emitters = emitters
			self._sizeConnection = sizeConnection
		else
			for _, descendant in ipairs(descendants) do
				local clone = descendant:Clone()
				CollectionService:AddTag(clone, "RICHTEXT_PARTICLE")
				clone.Parent = self.adornee
			end
		end
	end
end

function class:Update(p: number)
	if not self._is2D then
		return
	end

	for k in self._emitters do
		if k.Enabled then
			k:Step(p)
		else
			k:Clear()
			k:Step(2)
		end
	end
end

function class:Enable()
	if self.enabled then
		return
	end

	self.enabled = true

	if self._is2D then
		if not self._animate2D then
			return
		end

		for k in self._emitters do
			k.Enabled = true
		end
	elseif #self._roots > 0 then
		for k, emitter in self._emitters do
			k.Enabled = emitter
		end
	else
		for _, emitter in ipairs(self.adornee:GetChildren()) do
			if CollectionService:HasTag(emitter, "RICHTEXT_PARTICLE") and emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end
	end
end

function class:Disable()
	if not self.enabled then
		return
	end

	self.enabled = false

	if self._is2D then
		if not self._animate2D then
			return
		end

		for k in self._emitters do
			k.Enabled = false
		end
	elseif #self._roots > 0 then
		for k in self._emitters do
			k.Enabled = false
		end
	else
		for _, emitter in ipairs(self.adornee:GetChildren()) do
			if CollectionService:HasTag(emitter, "RICHTEXT_PARTICLE") and emitter:IsA("ParticleEmitter") then
				emitter.Enabled = false
			end
		end
	end
end

function class:Clear()
	for emitter in self._emitters do
		if self._is2D or emitter:IsA("ParticleEmitter") then
			emitter:Clear()
		end
	end
end

return (setmetatable({}, {
	__call = function(_, ...)
		return class.new(...)
	end
}))