local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")

ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Scenes")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local LightingController = require(ReplicatedStorage.Client.Controllers.Shared.LightingController)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local LocalPortalController = {}

LocalPortalController._objects = {}

function LocalPortalController.PlayEffect()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local create = Create("Sound", {
		SoundId = "rbxassetid://114497121113501",
		PlayOnRemove = true,
		Volume = 1
	})

	local create2 = Create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.4,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 1
	})

	local create3 = Create("ScreenGui", {
		DisplayOrder = 9000000000,
		IgnoreGuiInset = true,
		Parent = playerGui,
		create2,
		create
	})

	create:Destroy()
	TweenService:Create(create2, TweenInfo.new(1), { BackgroundTransparency = 1 }):Play()

	task.delay(1, function()
		create3:Destroy()
	end)
end

function LocalPortalController.Teleport(_: CFrame, cframe: CFrame, options)
	local v = options or {}

	local currentCamera = workspace.CurrentCamera
	local character = Players.LocalPlayer.Character

	if not (currentCamera and character) then
		return
	end

	if v.UseEffects ~= false then
		LocalPortalController.PlayEffect()
		Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
	end

	if workspace.StreamingEnabled then
		local localPlayer = Players.LocalPlayer
		pcall(localPlayer.RequestStreamAroundAsync, localPlayer, cframe.Position, 4)
		character = localPlayer.Character

		if not character then
			return
		end
	end

	if v.ApplyRotation == false then
		character:PivotTo(cframe)

		return
	end

	local inverse = currentCamera.CFrame:ToObjectSpace(character:GetPivot()):Inverse()

	character:PivotTo(cframe)

	currentCamera.CFrame = character:GetPivot() * inverse
end

function LocalPortalController.Create(instance)
	local v = Maid.new()

	local lighting = instance:GetAttribute("Lighting")
	local music = instance:GetAttribute("Music")

	local linked = instance:WaitForChild("Linked")
	assert(linked, `Portal "{instance:GetFullName()}" is not linked to anything!`)

	local v2 = {}

	v:Mark(instance.TouchEnded:Connect(function(otherPart)
		local parent = otherPart.Parent

		if
			linked:GetAttribute("Disabled")
			or (Players:GetPlayerFromCharacter(parent) ~= Players.LocalPlayer or v2[parent])
		then
			return
		end

		v2[parent] = true

		if lighting then
			LightingController.ApplyProfile(lighting)
		end

		if music then
			workspace.Music.Value = music
		end

		local value = linked.Value
		assert(linked, `Portal "{instance:GetFullName()}" is not linked to anything!`)

		LocalPortalController.Teleport(instance.CFrame, value.CFrame, instance:GetAttributes())

		task.wait(2)
		v2[parent] = false
	end))

	return v
end

function LocalPortalController.init()
	TagObserver("LOCAL_PORTAL", function(p)
		local v = LocalPortalController.Create(p)
		LocalPortalController._objects[p] = v

		return function()
			LocalPortalController._objects[p] = nil
			v:Sweep()
		end
	end)
end

task.spawn(LocalPortalController.init)

return LocalPortalController