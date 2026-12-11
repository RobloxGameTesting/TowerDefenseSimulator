local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local v = {
	FireworkColor1 = { EmitCount = 1 },
	ImageBase = { EmitCount = 1, EmitDelay = 0.1 },
	SoftGlow = { EmitCount = 1, EmitDelay = 0.1 },
	TinySprklesColor1 = { EmitCount = 22, EmitDelay = 0.1 },
	TinySprklesColor2 = { EmitCount = 22, EmitDelay = 0.1 }
}

local function emit(child)
	for _, emitter in child:GetChildren() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local v2 = v[emitter.Name]

		if not v2 then
			continue
		end

		local emitDelay = v2.EmitDelay or 0
		local emitCount = v2.EmitCount or 0
		local emitDuration = v2.EmitDuration or 0

		task.delay(emitDelay, function()
			if emitter:IsA("ParticleEmitter") then
				emitter:Emit(emitCount)
			end

			if emitDuration > 0 then
				task.defer(function()
					emitter.Enabled = true
					task.wait(emitDuration)
					emitter.Enabled = false
				end)
			end
		end)
	end
end

local Firework = {}
Firework.DesiredType = "Word"
Firework.Particle = "Firework"

function Firework:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.1, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.12, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.2, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.22, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.3, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.32, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.599, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.62, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.7, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.72, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(0.811, Color3.fromRGB(0, 255, 21)),
		ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.9, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.92, Color3.fromRGB(4, 211, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 211, 0))
	})
end

function Firework:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.createdAt then
		self.createdAt = tick()
		self.lastFirework = 0
	end

	if not self.created then
		for _, v2 in ipairs(self.labels:Get()) do
			v2.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", { Color = self:getColor(), Rotation = -25, Parent = parent })

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(81, 35, 147),
			Thickness = 4,
			Parent = parent
		})

		self.created = true
	end

	if self.adornee and tick() - self.createdAt > 0.7 then
		self.createdAt = tick()
		local lastFirework

		repeat
			lastFirework = Random.new():NextInteger(1, 7)
		until lastFirework ~= self.lastFirework

		local child = self.adornee:FindFirstChild(`Firework{lastFirework}`)
		self.lastFirework = lastFirework

		emit(child)
	end
end

return Firework