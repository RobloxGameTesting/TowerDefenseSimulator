local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage2.Shared.Modules.Standalone.Create)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()

local v = { Color3.fromRGB(183, 0, 255), Color3.fromRGB(255, 0, 255), Color3.fromRGB(255, 255, 255) }
return {
	DesiredType = "Letter",
	["Particle"] = nil,
	render = function(self, p)
		local stroke = self.stroke
		local v2 = self.labels:Get()
		local v3 = self.container:Get()

		if not self.update then
			self.update = 0
		end

		self.update += p

		if not self.animate then
			self.animate = true

			self.animating = true

			for k, parent in v2 do
				if not parent:FindFirstChild("UIScale") then
					Create("UIScale", { Scale = 0, Parent = parent })
				end

				local basePosition = parent:GetAttribute("BasePosition")

				local udim = UDim2.fromOffset(basePosition.X.Offset, 100)

				task.defer(function()
					parent.Position = udim

					task.wait(0.1 * k / 6)
					spr.target(parent, 0.3, 2, { Position = basePosition })
					spr.target(parent.UIScale, 0.3, 2, { Scale = 1 })
				end)
			end
		end

		for _, parent in ipairs(v2) do
			local textColor = Color3.new(1, 1, 1)

			local basePosition = parent:GetAttribute("BasePosition")
			local integer = random:NextInteger(-2, 2)
			local integer2 = random:NextInteger(-2, 2)
			local position = basePosition + UDim2.fromOffset(integer, integer2)

			if random:NextNumber() < 0.6 then
				textColor = v[random:NextInteger(1, #v)]
			end

			if not self.animating then
				parent.Position = position
			end

			parent.TextColor3 = textColor

			if not stroke then
				Create("UIStroke", {
					Color = Color3.fromRGB(0, 0, 0),
					Thickness = 4,
					Transparency = 0.5,
					Parent = parent
				})
			end
		end

		local v4 = v3.AbsoluteSize.Y / 4

		for i, parent in ipairs(v2) do
			local baseTextSize = parent:GetAttribute("BaseTextSize")

			local v5 = math.sin(tick() * 1 * 4 + i * 2)
			local v6 = math.cos(tick() * 1 * 4 + i * 2)

			parent.TextXAlignment = Enum.TextXAlignment.Center
			parent.TextYAlignment = Enum.TextYAlignment.Center
			parent.TextSize = baseTextSize + v5 * v4
			parent.Rotation = v6 * 4

			if stroke then
				continue
			end

			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIStroke", { Thickness = 4, Transparency = 0.5, Parent = parent })
		end

		self.stroke = true
	end
}