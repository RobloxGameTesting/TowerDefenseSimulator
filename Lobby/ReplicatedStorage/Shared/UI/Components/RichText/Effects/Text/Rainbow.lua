local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Rainbow = {}
Rainbow.DesiredType = "Word"

function Rainbow:getColor()
	local speed = self.props.speed or 1
	local v = tick() * speed * 10 % 20 / 20

	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHSV(v, 0.5, 1)),
		ColorSequenceKeypoint.new(0.25, Color3.fromHSV((v + 0.2) % 1, 0.5, 1)),
		ColorSequenceKeypoint.new(0.5, Color3.fromHSV((v + 0.3) % 1, 0.5, 1)),
		ColorSequenceKeypoint.new(0.75, Color3.fromHSV((v + 0.4) % 1, 0.5, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromHSV((v + 0.5) % 1, 0.5, 1))
	})
end

function Rainbow:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.gradient then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		self.gradient = Create("UIGradient", { Parent = parent })
	end

	if not self.stroke then
		self.stroke = Create("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})
	end

	self.gradient.Color = self:getColor()
end

return Rainbow