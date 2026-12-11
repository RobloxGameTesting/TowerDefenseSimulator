local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Children = Create.Children
local TextService = game:GetService("TextService")

local PVPIconBeams = require(ReplicatedStorage.Shared.UI.Components.RichText.Effects.Misc.PVPIconBeams)

local function computeStudSize(textSize: Vector2, pixelsPerStud: number) -- 1 equivalent call inferred from this helper
	local x = textSize.X
	local y = textSize.Y

	if x == 0 and y == 0 then
		return Vector3.new(10, 0.7, 0.4)
	end

	return (Vector3.new(x / pixelsPerStud, y / pixelsPerStud, 0.4))
end

local Woodland = {}
Woodland.DesiredType = "Word"

function Woodland:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(187, 255, 195)),
		ColorSequenceKeypoint.new(0.283, Color3.fromRGB(185, 248, 189)),
		ColorSequenceKeypoint.new(0.661, Color3.fromRGB(128, 84, 56)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(127, 80, 53))
	})
end

function Woodland:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local function checkRankIcon()
		local rankAttachment = PVPIconBeams(Players.LocalPlayer, adornee)

		if not rankAttachment then
			return
		end

		rankAttachment.Parent = adornee
		self.rankAttachment = rankAttachment

		local beam = rankAttachment.Beam
		local up = rankAttachment.Up

		for _, beam2 in ipairs(adornee:GetDescendants()) do
			if not beam2:IsA("Beam") then
				continue
			end

			beam2.Attachment0 = beam
			beam2.Attachment1 = up
		end

		local _1 = adornee:FindFirstChild("1", true)

		if rankAttachment and _1 and _1:IsA("TextLabel") then
			local studSize = computeStudSize( -- inferred equivalent call
				TextService:GetTextSize(adornee.Name, _1.TextSize, _1.Font, _1.AbsoluteSize),
				adornee.Display.PixelsPerStud
			)

			for _, attachment in ipairs(rankAttachment:GetChildren()) do
				if attachment:IsA("Attachment") then
					attachment.CFrame = CFrame.new((Vector3.new(0, attachment.Position.Y, attachment.Position.Z)))
				end
			end

			rankAttachment.CFrame = CFrame.new((Vector3.new(
				-(studSize.X / 2) - 0.7,
				rankAttachment.Position.Y,
				rankAttachment.Position.Z
			)))
		end
	end
	local rank = Players.LocalPlayer:FindFirstChild("Rank")

	if rank and rank:IsA("IntValue") then
		self.rankChangedConnection = rank:GetPropertyChangedSignal("Value"):Connect(function()
			checkRankIcon()
		end)
	end

	checkRankIcon()
end

function Woodland:cleanUp()
	if self.rankChangedConnection then
		self.rankChangedConnection:Disconnect()
		self.rankChangedConnection = nil
	end

	if self.rankAttachment then
		self.rankAttachment:Destroy()
		self.rankAttachment = nil
	end
end

function Woodland:render(): boolean
	local parent = self.container:Get()
	local surfaceGui = parent:FindFirstAncestorWhichIsA("SurfaceGui")

	if surfaceGui then
		surfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	end

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Color = self:getColor(),
		Rotation = 90,
		Offset = Vector2.new(0, 0.2),
		Parent = parent
	})

	Create("UIStroke", { Thickness = 3, Parent = parent })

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
					Image = "rbxassetid://134568184541787",
					ResampleMode = Enum.ResamplerMode.Pixelated,
					ScaleType = Enum.ScaleType.Tile,
					TileSize = UDim2.fromOffset(250, 250),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(-0.145, -0.145),
					Size = UDim2.fromScale(4, 4),
					ZIndex = -1
				}) }
		})

		Create("ImageLabel", {
			Name = "ImageLabel",
			Image = "rbxassetid://121637261527255",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromOffset(-10, -10),
			Size = UDim2.new(1, 20, 1, 20),
			ZIndex = 0,
			Parent = parent
		})
	end

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end

	return true
end

return Woodland