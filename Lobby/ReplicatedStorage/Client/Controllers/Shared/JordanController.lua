local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TweenService = game:GetService("TweenService")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local v = {
	100457703011972,
	106376811496122,
	118971755772020,
	87853938151417,
	function(): string
		local number = Random.new():NextNumber()

		if number > 0.7 then
			return "rbxthumb://type=Avatar&id=143766181&w=420&h=420"
		end

		if number > 0.4 then
			return "rbxthumb://type=AvatarBust&id=143766181&w=420&h=420"
		end

		return "rbxthumb://type=AvatarHeadShot&id=143766181&w=420&h=420"
	end
}

local function playEffect()
	local image = v[math.random(1, #v)]

	if typeof(image) == "function" then
		image = image()
	end

	local effect = Instance.new("ScreenGui")
	effect.Name = "Effect"
	effect.DisplayOrder = 90000000000
	effect.Parent = Players.LocalPlayer.PlayerGui

	local imageLabel = Instance.new("ImageLabel")

	if typeof(image) == "number" then
		image = `rbxassetid://{image}`
	end

	imageLabel.Image = image
	imageLabel.Size = UDim2.fromScale(1.5, 1.5)
	imageLabel.Position = UDim2.fromScale(0.5, 0.5)
	imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	imageLabel.BackgroundTransparency = 1
	imageLabel.ScaleType = Enum.ScaleType.Stretch
	imageLabel.Parent = effect

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://6308606116"
	sound.TimePosition = 0.2
	sound.Volume = 2
	sound.Parent = imageLabel

	sound:Play()

	local random = Random.new()
	task.spawn(function()
		while task.wait() and effect.Parent do
			imageLabel.Rotation = random:NextNumber(-5, 5)
			imageLabel.Size = UDim2.fromScale(random:NextNumber(0.95, 1.1), random:NextNumber(0.95, 1.1))
		end
	end)

	task.wait(1)

	TweenService:Create(imageLabel, TweenInfo.new(2, Enum.EasingStyle.Cubic), {
		ImageTransparency = 1
	}):Play()

	TweenService:Create(sound, TweenInfo.new(2), { Volume = 0 }):Play()

	task.delay(2, function()
		effect:Destroy()
	end)
end

NewNetwork.Channel("JordanEffect"):onEvent("Play", function()
	playEffect()
end)

return { playEffect = playEffect }