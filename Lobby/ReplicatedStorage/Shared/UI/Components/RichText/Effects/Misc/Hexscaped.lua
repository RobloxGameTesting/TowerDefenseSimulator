local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children
local Hexscaped = {}
Hexscaped.DesiredType = "Word"
Hexscaped.Particle = "Hexscaped"

function Hexscaped:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 251, 255)),
		ColorSequenceKeypoint.new(0.445, Color3.fromRGB(176, 10, 255)),
		ColorSequenceKeypoint.new(0.488, Color3.fromRGB(255, 0, 221)),
		ColorSequenceKeypoint.new(0.531, Color3.fromRGB(169, 20, 251)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 204))
	})
end

function Hexscaped:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local halfSize = adornee.Size / 2
	local _3 = adornee:FindFirstChild("3")
	local _4 = adornee:FindFirstChild("4")

	for _, beam in _3:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = _3
		beam.Attachment1 = _4
	end

	_3.CFrame = CFrame.new(halfSize.X + 0.5, 0, 0)
	_4.CFrame = CFrame.new(-halfSize.X - 0.5, 0, 0)
end

function Hexscaped:render()
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	local root = self.root
	local basePart = root and root:FindFirstAncestorWhichIsA("BasePart")

	for _, parent in ipairs(v) do
		if not stroke then
			parent.TextColor3 = Color3.new(1, 1, 1)

			Create("UIGradient", {
				Color = self:getColor(),
				Offset = Vector2.new(0, 0.05),
				Rotation = 90,
				Parent = parent
			})

			Create("UIStroke", {
				Name = "UIStroke",
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 4,
				Transparency = 0.5,
				Parent = parent
			})
		end

		if self.frame or not basePart then
			continue
		end

		self.frame = Create("ImageLabel", {
			Name = "ImageLabel",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://83012799868338",
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1.3, 0, 0, 200),
			Parent = parent,
			[Children] = Create("UISizeConstraint", { MinSize = Vector2.new(300, 0) })
		})
	end

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)
	end

	self.frame = true
	self.stroke = true
	self.created = true
end

return Hexscaped