local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage2.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.spr)

local Children = Create.Children

local random = Random.new()
local StaticGlitch = {}
StaticGlitch.DesiredType = "Letter"
StaticGlitch.Particle = nil

function StaticGlitch:render()
	local lastUpdate = self.lastUpdate or 0

	if not self.stroke then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
			v.Text = string.upper(v.Text)
		end

		self.stroke = true
	end

	if not self.static then
		self.images = {
			Create("ImageLabel", {
				Image = "rbxassetid://236777652",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				Position = UDim2.fromScale(0.919, 0.656),
				Size = UDim2.fromScale(2, 2),
				SizeConstraint = Enum.SizeConstraint.RelativeXX
			}),
			Create("ImageLabel", {
				Image = "rbxassetid://2318786350",
				ImageColor3 = Color3.fromRGB(8, 0, 255),
				ImageTransparency = 0.5,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.583, 0.353),
				Size = UDim2.fromScale(2, 2),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				ZIndex = 2
			}),
			Create("ImageLabel", {
				Image = "rbxassetid://2318786350",
				ImageColor3 = Color3.fromRGB(255, 0, 0),
				ImageTransparency = 0.5,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.305, 0.687),
				Size = UDim2.fromScale(2, 2),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				ZIndex = 3
			}),
			Create("ImageLabel", {
				Image = "rbxassetid://2318786350",
				ImageColor3 = Color3.fromRGB(0, 255, 51),
				ImageTransparency = 0.7,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.433, 0.996),
				Size = UDim2.fromScale(2, 2),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				ZIndex = 4
			})
		}

		self.static = Create("CanvasGroup", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, 40, 1, 20),
			Parent = self.container:Get(),
			ZIndex = -1,
			[Children] = {
				Create("CanvasGroup", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 1),
					[Children] = {
						self.images,
						Create("UIGradient", {
							Name = "UIGradient",
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 1),
								NumberSequenceKeypoint.new(0.2, 0),
								NumberSequenceKeypoint.new(0.8, 0),
								NumberSequenceKeypoint.new(1, 1)
							})
						})
					}
				}),
				Create("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.3, 0),
						NumberSequenceKeypoint.new(0.7, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}
		})
	end

	if tick() - lastUpdate > 1 / 30 then
		self.lastUpdate = tick()

		for _, v in pairs(self.labels:Get()) do
			local number = random:NextNumber(0.4, 0.6)

			local basePosition = v:GetAttribute("BasePosition")
			local baseTextSize = v:GetAttribute("BaseTextSize")

			local number2 = random:NextNumber(-1, 1)
			local number3 = random:NextNumber(-1, 1)
			local v2 = math.floor(random:NextNumber(-1, 1) * (baseTextSize * 0.1))

			v.TextTransparency = number
			v.TextSize = baseTextSize + v2
			v.Position = basePosition + UDim2.fromOffset(number2 * 5, -v2 + number3 * 5)
		end

		for _, image in pairs(self.images) do
			image.Position = UDim2.fromScale(random:NextNumber(), random:NextNumber())
		end
	end
end

function StaticGlitch:cleanUp()
	self.static:Destroy()
	self.static = nil
end

return StaticGlitch