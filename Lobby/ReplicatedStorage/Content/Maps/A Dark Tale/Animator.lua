game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local DialogController = require(ReplicatedStorage.Client.Controllers.Shared.DialogController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local channel = Network.Channel("Map")

local map = nil
local v = {}

local v2 = 8

function animateObject(folder, p)
	local v3 = p > 0
	local v4 = folder:IsA("BasePart") and folder.Size.Y or folder:IsA("Model") and folder:GetExtentsSize().Y
	local y = folder:IsA("Model") and folder.WorldPivot.Position.Y or folder:IsA("BasePart") and folder.Position.Y

	local v5 = (v2 + y / 20) * Random.new():NextNumber(0.8, 1)

	local tweenInfo = TweenInfo.new(v5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0)

	v4 = p < 0 and v4 * 1.5 or v4

	if folder:IsA("BasePart") then
		if v3 then
			folder.CFrame += Vector3.new(0, v4 * -1, 0)
			print("repositioned", folder.Name)
		end

		TweenService:Create(folder, tweenInfo, {
			CFrame = folder.CFrame + Vector3.new(0, v4 * p, 0)
		}):Play()
	elseif folder:IsA("Model") then
		if v3 then
			folder:PivotTo(folder.WorldPivot + Vector3.new(0, v4 * -1, 0))
		end

		for _, part in pairs(folder:GetDescendants()) do
			if part:IsA("BasePart") then
				TweenService:Create(part, tweenInfo, {
					CFrame = part.CFrame + Vector3.new(0, v4 * p, 0)
				}):Play()
			end
		end
	end
end

function fadeObject(folder, p)
	local v3 = v2 * Random.new():NextNumber(0.8, 1.5)

	local tweenInfo = TweenInfo.new(v3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0)

	if folder:IsA("BasePart") then
		local transparency = p > 0 and folder.Transparency or 1

		if p > 0 then
			folder.Transparency = 1
		end

		TweenService:Create(folder, tweenInfo, { Transparency = transparency }):Play()
	elseif folder:IsA("Model") then
		for _, part in pairs(folder:GetDescendants()) do
			if not part:IsA("BasePart") then
				continue
			end

			local transparency = p > 0 and part.Transparency or 1

			if p > 0 then
				part.Transparency = 1
			end

			TweenService:Create(part, tweenInfo, { Transparency = transparency }):Play()
		end
	end
end

function IntroDialog()
	if RunService:IsStudio() then
		return
	end

	task.wait(1)

	for _, v3 in pairs({
		{
			Speaker = "Narrator",
			Emotion = "Neutral",
			Text = "You! Welcome to our show! Bear witness to a recollection of a tale almost lost to time! Become immersed with themes of desperation, conquest, and nostalgia. Without further to do, let me take you to the very beginning, where the story first began!",
			Voice = 15193808536
		}
	}) do
		DialogController.Queue(v3)
	end
end

function animateScene(p, p2)
	local map2 = v[p].map
	local moveable = map2:WaitForChild("Moveable")
	local fade = map2:WaitForChild("Fade")

	Shaker:Shake({ 1.5, 25, 0.1, 1 }, v2, 2)
	local children = {}
	local children2 = {}

	for _, child in pairs(moveable:GetChildren()) do
		if child:IsA("Model") or child:IsA("BasePart") then
			table.insert(children, child)
		elseif child:IsA("Folder") then
			for _, child2 in pairs(child:GetChildren()) do
				if child2:IsA("Model") or child2:IsA("BasePart") then
					table.insert(children, child2)
				end
			end
		end
	end

	for _, child in pairs(fade:GetChildren()) do
		if child:IsA("Model") or child:IsA("BasePart") then
			table.insert(children2, child)
		elseif child:IsA("Folder") then
			for _, child2 in pairs(child:GetChildren()) do
				if child2:IsA("Model") or child2:IsA("BasePart") then
					table.insert(children2, child2)
				end
			end
		end
	end

	for _, v3 in pairs(children2) do
		fadeObject(v3, p2)
	end

	for _, v3 in pairs(children) do
		animateObject(v3, p2)
	end
end

return function(_, object)
	map = workspace:WaitForChild("Map")
	local environment = map:WaitForChild("Environment")
	local spins = {}

	v = {
		{
			map = environment:WaitForChild("Scene1"),
			desiredCFrame = CFrame.new(0.25, 20.74, -2.26)
		},
		{
			map = environment:WaitForChild("Scene2"),
			desiredCFrame = CFrame.new(0, 0, 0)
		}
	}

	local v3 = {
		{
			Text = "Dying right before the turning point?.. NO NO NO, I've got to play the audience booing sound effect because you deserve it!",
			Voice = 15193809081
		},
		{ Text = "Dying right before the turning point?.. You're no fun!", Voice = 15193809201 }
	}

	GameState.State:GetStateChangedSignal("GameOver"):Connect(function(_)
		if GameState.Health <= 0 then
			local v4 = v3[Random.new():NextInteger(1, #v3)]
			local v5 = {
				{ Speaker = "Narrator", Emotion = "Neutral", Text = v4.Text, Voice = v4.Voice }
			}

			for _, v6 in pairs(v5) do
				DialogController.Queue(v6)
			end
		end
	end)

	local v4 = {
		transitionScene = function(p, p2, p3)
			v2 = p3
			animateScene(p, p2)
		end
	}

	for k, v5 in pairs(v4) do
		channel:On(k, v5)
	end

	for _, child in pairs(environment:WaitForChild("Chandeliers"):GetChildren()) do
		table.insert(spins, child.Spin)
	end

	object:Mark(RunService.RenderStepped:Connect(function(dt)
		for _, v5 in pairs(spins) do
			v5:SetPrimaryPartCFrame(v5.PrimaryPart.CFrame * CFrame.Angles(0, 0.5 * dt, 0))
		end
	end))

	local umbra = environment:FindFirstChild("Umbra")

	if umbra then
		umbra:WaitForChild("AnimationController"):LoadAnimation((umbra:WaitForChild("Animation"))):Play()
	end

	local penumbras = environment:FindFirstChild("Penumbras")

	if penumbras then
		penumbras:WaitForChild("AnimationController"):LoadAnimation((penumbras:WaitForChild("Animation"))):Play()
	end

	IntroDialog()
end