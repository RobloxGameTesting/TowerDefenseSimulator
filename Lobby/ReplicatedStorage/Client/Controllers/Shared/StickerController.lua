local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Promise = require(ReplicatedStorage.Packages.Promise)
local Stickers = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.Stickers)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local random = Random.new()
local channel = NewNetwork.Channel("Sticker")
local v = {}

local function request(fn)
	return Promise.new(function(callback, callback2)
		local v2, v3 = fn()

		if v2 then
			callback(v3)
		else
			callback2(v3)
		end
	end)
end

local function await(object) -- 5 equivalent calls inferred from this helper
	if object then
		object:await()
	end
end

local function getOrCreateStickerContainer(primaryPart)
	local stickerContainer = primaryPart:FindFirstChild("StickerContainer")

	if stickerContainer then
		return stickerContainer
	end

	return Create("BillboardGui", {
		Name = "StickerContainer",
		ClipsDescendants = false,
		Size = UDim2.fromScale(3, 5),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		StudsOffsetWorldSpace = Vector3.new(0, 3.8, 0),
		Parent = primaryPart
	})
end

local function createStickerIcon(icon)
	icon = typeof(icon) == "number" and `rbxassetid://{icon}` or icon
	return Create("ImageLabel", {
		Image = icon,
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		(Create("UIAspectRatioConstraint"))
	})
end

local function animateSticker(stickerIcon, flag: boolean?, flag2: boolean?)
	if flag then
		stickerIcon.Position = UDim2.fromScale(0.5, 0.9)
		stickerIcon.Size = UDim2.fromScale(0.2, 0.2)
		stickerIcon.ImageTransparency = 1

		if flag2 ~= false and stickerIcon:GetAttribute("Idle") ~= true then
			stickerIcon:SetAttribute("Idle", true)

			local v2 = tick() + random:NextInteger(1, 10) * 60
			local heartbeatConnection = nil

			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				if not (stickerIcon:IsDescendantOf(workspace) and stickerIcon:GetAttribute("Idle")) then
					heartbeatConnection:Disconnect()
					return
				end

				v2 += dt

				stickerIcon.Rotation = math.sin(v2 * 5) * 8
				stickerIcon.Position = UDim2.new(0.5, 0, 0.23, math.cos(v2 * 3) * 10 + -30)
			end)
		end

		spr.target(stickerIcon, 0.3, 1, { Size = UDim2.fromScale(0.8, 0.8) })

		TweenService:Create(stickerIcon, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
			Position = UDim2.new(0.5, 0, 0.23, -30),
			ImageTransparency = 0
		}):Play()
	else
		stickerIcon:SetAttribute("Idle", nil)

		TweenService:Create(stickerIcon, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
			ImageTransparency = 1,
			Size = UDim2.fromScale(0.2, 0.2),
			Position = UDim2.fromScale(0.5, 0.9)
		}):Play()
	end

	return Promise.delay(0.4)
end

local function getPlayerZIndex(player) -- 1 equivalent call inferred from this helper
	if not v[player] then
		v[player] = 0
		return 0
	end

	local v2 = v[player] + 1
	v[player] = v2
	return v2
end

local function createLocalSticker(p: string, player)
	local stickers = Stickers(p)

	if not stickers then
		return Promise.reject(`Sticker "{p}" does not exist`)
	end

	local character = player.Character
	local primaryPart = character and character.PrimaryPart
	local head = character and character:FindFirstChild("Head")

	if primaryPart and head then
		local animator = stickers.Animator

		return Promise.new(function(_, _, callback)
			local soundId = stickers.Sound

			if typeof(soundId) == "table" then
				soundId = soundId[random:NextInteger(1, #soundId)]
			end

			local stickerContainer = getOrCreateStickerContainer(primaryPart)
			local stickerIcon = createStickerIcon(stickers.Icon)
			stickerIcon.ZIndex = getPlayerZIndex(player) -- inferred equivalent call
			stickerIcon.Parent = stickerContainer

			callback(function()
				if stickerIcon.Parent then
					stickerIcon:Destroy()
				end

				if not primaryPart:FindFirstChild("StickerAttachment") then
					v[player] = nil
				end
			end)

			local onAnimate = animator and animator.OnAnimate
			local v2 = { player = player, character = character, sticker = stickerIcon }

			if stickers.Sound then
				soundId = typeof(soundId) == "number" and `rbxassetid://{soundId}` or soundId
				local sound = Create("Sound", {
					Name = "StickerSound",
					SoundId = soundId,
					SoundGroup = SoundService:WaitForChild("Stickers", 5),
					Parent = primaryPart
				})

				sound.Looped = stickers.SoundLooped or false
				sound:Play()

				stickerIcon.Destroying:Once(function()
					if sound.Parent then
						sound:Destroy()
					end
				end)

				v2.sound = sound
			end

			await(animator and animator.OnCreate and animator.OnCreate(v2)) -- inferred equivalent call

			if onAnimate then
				await(animator.OnAnimate(v2)) -- inferred equivalent call
			else
				await(animateSticker(stickerIcon, true)) -- inferred equivalent call
			end

			Promise.delay(stickers.Duration or 3):await()

			if not onAnimate then
				stickerIcon:SetAttribute("Idle", nil)

				TweenService:Create(stickerIcon, TweenInfo.new(0.4, Enum.EasingStyle.Sine), {
					ImageTransparency = 1,
					Size = UDim2.fromScale(0.2, 0.2),
					Position = UDim2.fromScale(0.5, 0.9)
				}):Play()

				await(Promise.delay(0.4)) -- inferred equivalent call
			end

			await(animator and animator.OnDestroy and animator.OnDestroy(v2)) -- inferred equivalent call

			stickerIcon:Destroy()

			if not primaryPart:FindFirstChild("StickerAttachment") then
				v[player] = nil
			end
		end)
	end

	return Promise.reject("Player does not have a valid character")
end

channel:onUnreliableEvent("Show", function(p: string, p2, flag: boolean?)
	if p2 ~= Players.LocalPlayer or flag ~= true then
		createLocalSticker(p, p2)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	v[player] = nil
end)
local StickerController = {}
StickerController.createLocalSticker = createLocalSticker

function StickerController.createSticker(p: string)
	createLocalSticker(p, Players.LocalPlayer)
	channel:fireUnreliableServer("Show", p)
end

function StickerController.equipSticker(p: string, p2: number?)
	return request(function(_)
		return channel:invokeServer("Equip", p, p2)
	end)
end

function StickerController.unequipSticker(p: string)
	return request(function(_)
		return channel:invokeServer("Unequip", p)
	end)
end

return StickerController