local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local random = Random.new()
return {
	DesiredType = "Letter",
	Particle = "Glitchy",
	render = function(self)
		local stroke = self.stroke
		local v = self.labels:Get()
		local v2 = 30 * (self.container:Get().AbsoluteSize.Y / 37)

		for _, parent in ipairs(v) do
			local color = Color3.new(1, 1, 1)

			local basePosition = parent:GetAttribute("BasePosition")
			local integer = random:NextInteger(-2, 2)
			local integer2 = random:NextInteger(-2, 2)
			local position = basePosition + UDim2.fromOffset(integer, integer2)

			if random:NextNumber() < 0.2 then
				color = BrickColor.Random().Color
				parent.Rotation = random:NextInteger(-v2, v2)
			end

			parent.Position = position
			parent.TextColor3 = color

			if not stroke then
				Create("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 4,
					Transparency = 0.5,
					Parent = parent
				})
			end
		end

		self.stroke = true
	end
}