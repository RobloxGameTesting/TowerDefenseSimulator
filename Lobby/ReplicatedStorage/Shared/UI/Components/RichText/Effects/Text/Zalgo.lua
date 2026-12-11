local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local ZalgoText = require(ReplicatedStorage.Shared.Modules.ZalgoText)

local random = Random.new()
return {
	DesiredType = "Letter",
	render = function(data)
		local _props = data.props

		local v = data.labels:Get()
		local v2 = 2 * (data.container:Get().AbsoluteSize.Y / 37)

		for _, v3 in ipairs(v) do
			local color = Color3.fromRGB(255, 0, 0)

			local basePosition = v3:GetAttribute("BasePosition")
			local number = random:NextNumber(-2, 2)
			local number2 = random:NextNumber(-2, 2)
			local position = basePosition + UDim2.fromOffset(number, number2)

			if random:NextNumber() < 0.1 then
				v3.Rotation = random:NextInteger(-v2, v2)
			end

			v3.Position = position
			v3.TextColor3 = color
			v3.Text = ZalgoText.GenerateRandom(v3:GetAttribute("BaseText"), 5)
		end
	end
}