local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Team = {}
Team.DesiredType = "Word"
Team.Particle = "PVPTag"

function Team:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 55)),
		ColorSequenceKeypoint.new(0.449, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.551, Color3.fromRGB(0, 76, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 195, 255))
	})
end

function Team:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local _1 = adornee:WaitForChild("Display"):FindFirstChild("1", true)
	local v = { size = 1.25, squash = -1.75 }

	local v2 = { size = 0.7, squash = -0.5 }

	if _1 and _1:IsA("TextLabel") then
		local v3 = string.len(_1.Text)

		if v3 <= 6 then
			v.size = 0.75
			v.squash = -0.75
			v2.size = 0.6
			v2.squash = -0.4
		elseif v3 > 6 and v3 <= 10 then
			v.size = 1.1
			v.squash = -1.1
			v2.size = 0.8
			v2.squash = -0.5
		elseif v3 > 10 and v3 <= 14 then
			v.size = 1
			v.squash = -1.5
			v2.size = 0.6
			v2.squash = -0.5
		end
	end

	for _, emitter in adornee:GetDescendants() do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		if emitter.Name == "Base" then
			emitter.Size = NumberSequence.new(v.size)
			emitter.Squash = NumberSequence.new(v.squash)
		elseif emitter.Name == "Lightning" then
			emitter.Size = NumberSequence.new(v2.size)
			emitter.Squash = NumberSequence.new(v2.squash)
		end
	end
end

function Team:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 33, Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(65, 65, 65), Thickness = 3, Parent = parent })

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end

	return true
end

function Team.cleanUp(p)
	local attachment = p.adornee and p.adornee:FindFirstChildWhichIsA("Attachment")

	if attachment then
		attachment:Destroy()
	end
end

return Team