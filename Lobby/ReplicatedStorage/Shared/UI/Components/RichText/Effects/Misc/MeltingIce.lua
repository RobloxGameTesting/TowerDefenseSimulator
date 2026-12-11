local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children
local MeltingIce = {}
MeltingIce.DesiredType = "Word"
MeltingIce.Particle = "MeltingIce"

function MeltingIce:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 213, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(198, 246, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 213, 255))
	})
end

function MeltingIce:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Rotation = 90, Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(112, 147, 200), Thickness = 4, Parent = parent })

	Create("ImageLabel", {
		Name = "ImageLabel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Image = "rbxassetid://9039076279",
		ImageColor3 = Color3.fromRGB(230, 235, 255),
		ImageTransparency = 0.68,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0, 270, 0.8, 0),
		ZIndex = -1,
		Parent = parent,
		[Children] = { Create("UICorner", { Name = "UICorner" }) }
	})

	return true
end

return MeltingIce