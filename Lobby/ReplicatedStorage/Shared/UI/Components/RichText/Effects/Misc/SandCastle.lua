local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children
local SandCastle = {}
SandCastle.DesiredType = "Word"
SandCastle.Particle = "SandCastle"

function SandCastle:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 143, 221))
	})
end

function SandCastle:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Sand.Attachment0 = adornee["1"]
	adornee["1"].Sand.Attachment1 = adornee["2"]
	adornee["3"].Castle.Attachment0 = adornee["3"]
	adornee["3"].Castle.Attachment1 = adornee["4"]
end

function SandCastle:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	local surfaceGui = parent:FindFirstAncestorWhichIsA("SurfaceGui")

	if surfaceGui then
		surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Color = self:getColor(),
		Offset = Vector2.new(-0.2, 0),
		Rotation = -88,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(136, 9, 199),
		Thickness = 4,
		Parent = parent
	})

	if surfaceGui then
		Create("Frame", {
			Name = "Frame",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Position = UDim2.new(0, -10, -0.1, 0),
			Size = UDim2.new(1, 20, 1.2, 0),
			Parent = parent,
			[Children] = { Create("ImageLabel", {
					Name = "ImageLabel",
					Image = "rbxassetid://104464890093222",
					ResampleMode = Enum.ResamplerMode.Pixelated,
					ScaleType = Enum.ScaleType.Tile,
					TileSize = UDim2.fromOffset(50, 50),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					ZIndex = -1,
					[Children] = { Create("UICorner", { Name = "UICorner" }) }
				}) }
		})
	end

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function SandCastle.cleanUp(p)
	local adornee = p.adornee

	if not adornee then
		return
	end

	for _, attachment in adornee:GetChildren() do
		if attachment:IsA("Attachment") then
			attachment:Destroy()
		end
	end
end

return SandCastle