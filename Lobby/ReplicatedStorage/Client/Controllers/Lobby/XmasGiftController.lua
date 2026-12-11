local CollectionService = game:GetService("CollectionService")
game:GetService("ContentProvider")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
game:GetService("UserInputService")

local xmasGifts = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("XmasGifts")

local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local XmasGifts = require(ReplicatedStorage.Shared.Data.XmasGifts)
local Cache = require(ReplicatedStorage.Client.Modules.Cache)

local InstanceButton = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Components.InstanceButton)
local DialogStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.DialogStore)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local channel = Network.Channel("XmasGifts")
local LightingController = require(ReplicatedStorage.Client.Controllers.Shared.LightingController)
local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)

local XmasGiftController = {}

XmasGiftController.Unclaimed = {}
XmasGiftController.Claimed = {}

XmasGiftController.Assets = {}
XmasGiftController.Rendered = {}
XmasGiftController.Gifts = {}

XmasGiftController.ClickDetectors = {}
XmasGiftController.DisplayScreenGui = nil
local flag = false

local function addGiftInteraction(childName: string, giftItem, flag2: boolean?)
	local xmasGift = XmasGifts[childName]

	if xmasGift == nil then
		return
	end

	local create = Create("BillboardGui", {
		Name = "BillboardGui",
		Active = true,
		AlwaysOnTop = true,
		Enabled = false,
		LightInfluence = 1,
		Size = UDim2.fromOffset(128, 128),
		StudsOffsetWorldSpace = Vector3.new(0, 3, 0),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Create("ImageLabel", {
			Name = "Arrow",
			Image = "rbxassetid://15571970522",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8)
		}),
		Create("TextLabel", {
			Name = "Description",
			FontFace = Font.new(
				"rbxasset://fonts/families/JosefinSans.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = "Open Gift",
			TextColor3 = Color3.fromRGB(218, 234, 248),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0, 28),
			Size = UDim2.new(1, 0, 0, 18),
			Visible = flag2 == true,
			(Create("UIStroke", { Name = "UIStroke", Thickness = 3 }))
		}),
		(Create("Frame", {
			Name = "Title",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(2, 0, 0, 20),
			Position = flag2 == true and UDim2.fromScale(0.5, 0) or UDim2.new(0.5, 0, 0, 28),
			[1] = Create("TextLabel", {
				Name = "TextLabel",
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = `Gift of {xmasGift.title}`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 1.5),
				Create("UIGradient", {
					Name = "UIGradient",
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 233, 189)),
						ColorSequenceKeypoint.new(0.491, Color3.fromRGB(255, 199, 58)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 64, 26))
					}),
					Rotation = 90
				}),
				(Create("UIStroke", {
					Name = "UIStroke",
					Color = Color3.fromRGB(91, 33, 4),
					Thickness = 4
				}))
			}),
			[4] = Create("UIGradient", {
				Name = "UIGradient",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}))
	})

	create.Parent = giftItem

	local flag3 = false
	local create2 = Create("Highlight", {
		FillTransparency = 1,
		OutlineTransparency = 0,
		OutlineColor = Color3.new(1, 1, 1),
		Parent = giftItem,
		Enabled = false
	})

	local create3 = Create("ClickDetector", {
		Name = "Interact",
		MaxActivationDistance = 1e999,
		CursorIcon = "rbxasset://textures/Cursors/KeyboardMouse/ArrowCursor.png",
		Parent = giftItem
	})

	XmasGiftController.ClickDetectors[giftItem] = create3

	create3.MouseHoverEnter:Connect(function(p)
		if p == LocalPlayer then
			create2.Enabled = true
			create.Enabled = true

			flag3 = true

			task.spawn(function()
				while flag3 do
					create.Arrow.Position = UDim2.new(0.5, 0, 0.5, math.sin(tick() * 4) * 5 + 10)
					RunService.RenderStepped:Wait()
				end
			end)
		end
	end)

	create3.MouseHoverLeave:Connect(function(p)
		if p == LocalPlayer then
			create2.Enabled = false
			create.Enabled = false
			flag3 = false
		end
	end)

	create3.MouseClick:Connect(function(p)
		if flag then
			return
		end

		if p == LocalPlayer then
			if not flag2 then
				channel:InvokeServer("Purchase", childName)
				return
			end

			for _, clickDetector in XmasGiftController.ClickDetectors do
				clickDetector.MaxActivationDistance = 0
			end

			XmasGiftController.OpenGift(childName):await()

			for _, clickDetector in XmasGiftController.ClickDetectors do
				clickDetector.MaxActivationDistance = 1e999
			end
		end
	end)
end

local function transition()
	local currentCamera = workspace.CurrentCamera
	local create = Create("UIScale", { Scale = 0 })

	local create2 = Create("ScreenGui", {
		Name = "Transition",
		ResetOnSpawn = false,
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		DisplayOrder = 9999999,
		(Create("Frame", {
			Size = UDim2.fromScale(2, 2),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BackgroundColor3 = Color3.new(),
			Create("UICorner", { CornerRadius = UDim.new(1, 0) }),
			create
		}))
	})

	TweenService:Create(currentCamera, TweenInfo.new(1, Enum.EasingStyle.Sine), { FieldOfView = 50 }):Play()

	TweenService:Create(create, TweenInfo.new(1, Enum.EasingStyle.Sine), { Scale = 1 }):Play()

	Sound("XmasTransition"):Play()
	task.wait(1)

	return function()
		TweenService:Create(create, TweenInfo.new(0.5, Enum.EasingStyle.Sine), { Scale = 0 }):Play()

		TweenService:Create(currentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Sine), {
			FieldOfView = 70
		}):Play()

		task.wait(0.5)
		create2:Destroy()
	end
end

function XmasGiftController.OpenGift(p: string)
	assert(XmasGiftController.Unclaimed[p] == true, `Gift "{p}" is not unclaimed`)

	local xmasGift = XmasGifts[p]
	local asset = XmasGiftController.Assets[p]
	local v = XmasGiftController.Rendered[p]

	if not xmasGift then
		Notification.Create({
			Text = `Gift "{p}" does not contain any data`,
			Color = Color3.fromRGB(255, 0, 0)
		})

		return Promise.resolve()
	end

	if not (asset and v) then
		Notification.Create({
			Text = `Gift "{p}" is not rendered`,
			Color = Color3.fromRGB(255, 0, 0)
		})

		return Promise.resolve()
	end

	local cframe = v.Center.CFrame
	local v2, v3 = channel:InvokeServer("Unbox", p)

	if not v2 then
		Notification.Create({
			Text = v3 or "Error occured while trying to open gift!",
			Color = Color3.fromRGB(255, 0, 0)
		})

		return Promise.resolve()
	end

	local create = Create("Attachment", {
		Name = "Particles",
		Parent = workspace.Terrain,
		(ReplicatedStorage.Assets.Effects.Particles.Poof:Clone())
	})

	create.WorldCFrame = cframe
	create.Poof:Emit(20)

	task.delay(3, function()
		create:Destroy()
	end)

	return Promise.new(function(callback)
		flag = true

		local reward = xmasGift.reward
		local metadataForReward, v4 = UnboxingController.GetMetadataForReward(
			reward.type,
			reward.tower or reward.name,
			reward.skin
		)

		if xmasGift.reward.type == "Crate" and xmasGift.reward.count > 1 then
			v4.name = `x{xmasGift.reward.count} {v4.name}`
		end

		v4.crateScale = 0.25
		v4.cratePosition = CFrame.new(0, 0, -2)

		if XmasGiftController.DisplayScreenGui then
			XmasGiftController.DisplayScreenGui.Enabled = false
		end

		local finished = v4.finished
		function v4.finished()
			if XmasGiftController.DisplayScreenGui then
				XmasGiftController.DisplayScreenGui.Enabled = true
			end

			flag = false
			callback()

			if finished then
				finished()
			end
		end

		UnboxingController.Unbox(asset, metadataForReward, v4)
	end)
end

function XmasGiftController.RenderGifts()
	local random = Random.new(Players.LocalPlayer.UserId)

	table.clear(XmasGiftController.ClickDetectors)
	table.clear(XmasGiftController.Rendered)

	for _, childName in { "gift-1", "gift-2", "gift-3", "gift-4", "gift-5" } do
		local gift = XmasGiftController.Gifts[childName]

		local v = XmasGiftController.Claimed[childName] == true
		local v2 = XmasGiftController.Unclaimed[childName] == true

		local children = xmasGifts:WaitForChild(childName):GetChildren()
		local child = children[random:NextInteger(1, #children)]

		XmasGiftController.Assets[childName] = child

		if gift:FindFirstChild("GiftItem") then
			gift.GiftItem:Destroy()
		end

		local giftItem = child:Clone()
		giftItem.Name = "GiftItem"
		giftItem.PrimaryPart = giftItem.Root
		giftItem:PivotTo(gift:GetPivot())
		giftItem.Parent = gift
		XmasGiftController.Rendered[childName] = giftItem

		addGiftInteraction(childName, giftItem, v2)

		if v then
			giftItem.Top.CFrame = giftItem.Center.CFrame * CFrame.new(0, 0.5, -(giftItem.Bottom.Size.Z / 2) - 0.5) * CFrame.Angles(859.4366926962348, 0, 0)
		elseif not v2 then
			for _, part in giftItem:GetDescendants() do
				if not part:IsA("BasePart") then
					continue
				end

				part.Material = Enum.Material.Glass
				part.Transparency = 0.5
			end

			Create("Highlight", {
				DepthMode = Enum.HighlightDepthMode.Occluded,
				FillColor = Color3.fromRGB(0, 0, 0),
				FillTransparency = 0.1,
				OutlineTransparency = 0.3,
				Parent = giftItem
			})
		end
	end
end

function XmasGiftController.ViewGiftArea()
	local giftArea = workspace:WaitForChild("GiftArea")

	local cameraLookPart = giftArea:WaitForChild("CameraLookPart")
	local v = SpringClass.new(Vector3.new(0, 0, 0), 1, 20)

	local v2 = true
	local displayScreenGui = nil

	local v3 = transition()

	local serializeProfile = LightingController.SerializeProfile(giftArea:WaitForChild("Lighting"))
	LightingController.Apply("XmasGiftArea", serializeProfile)
	ViewController:setView("Crate")

	flag = false

	RunService:BindToRenderStep("UPDATE_CAMERA_XMAS_AREA", Enum.RenderPriority.Camera.Value + 1, function(_: number)
		local currentCamera = workspace.CurrentCamera

		if not currentCamera then
			return
		end

		local v4 = Vector3.new(mouse.ViewSizeX, mouse.ViewSizeY) / 2 - Vector3.new(mouse.X, mouse.Y)
		local p = v.p
		v.t = v4

		currentCamera.CFrame = cameraLookPart.CFrame * CFrame.Angles(p.Y / 2000, p.X / 2000, 0)
	end)

	displayScreenGui = Create("ScreenGui", {
		Name = "GiftOpening",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		(InstanceButton({
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 40, 1, -80),
			Size = UDim2.fromOffset(200, 45),
			Color = Color3.fromRGB(150, 150, 150),
			Text = "BACK",
			Clicked = function()
				if not v2 or flag then
					return
				end

				v2 = false

				displayScreenGui:Destroy()
				XmasGiftController.DisplayScreenGui = nil

				local v4 = transition()

				ViewController:setView("Hotbar")
				RunService:UnbindFromRenderStep("UPDATE_CAMERA_XMAS_AREA")
				LightingController.ApplyProfile("Default")

				task.wait(1)
				v4()
			end
		}))
	})

	XmasGiftController.DisplayScreenGui = displayScreenGui

	task.wait(1)
	v3()
end

function XmasGiftController.TriggerDialog()
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstAncestorOfClass("Humanoid")
	LocalPlayer:SetAttribute("SprintEnabled", false)

	if humanoid then
		humanoid.WalkSpeed = 0
	end

	ViewController:setView("Crate")
	local flag2 = false

	for _, v in {
		{
			Speaker = "Santa",
			Emotion = "Neutral",
			Text = "Ho ho ho! I'm too busy delivering, but you can complete some quests for me for extra presents!"
		}
	} do
		if not Promise.new(function(callback, callback2)
			local guid = HttpService:GenerateGUID(false)
			local function fn() -- 2 equivalent calls inferred from this helper
				DialogStore.remove(guid)

				task.wait(0.2)
			end

			DialogStore.add({
				id = guid,
				OverrideSetting = true,
				dialog = {
					Text = v.Text,
					Speaker = v.Speaker,
					Emotion = v.Emotion,
					Hidden = v.Hidden,
					Flip = v.Flip,
					RichText = v.RichText,
					Voice = v.Voice,
					Actions = {
						ok = {
							Text = "Sure Santa!",
							Color = Color3.fromRGB(109, 243, 72),
							Clicked = function()
								fn() -- inferred equivalent call
								callback()
							end
						},
						nope = {
							Text = "Nah..",
							Color = Color3.fromRGB(255, 79, 79),
							Clicked = function()
								flag2 = true
								fn() -- inferred equivalent call
								callback2()
							end
						}
					}
				}
			})
		end):await() then
			break
		end
	end

	if flag2 then
		ViewController:setView("Hotbar")
	else
		ViewController:setView("XmasQuests")
	end

	LocalPlayer:SetAttribute("SprintEnabled", true)
end

function XmasGiftController.init()
	local interact = workspace:WaitForChild("XmasPresentsInteract"):WaitForChild("XmasPresents"):WaitForChild("Interact")

	local interact2 = workspace:WaitForChild("Npcs"):WaitForChild("SantaNPC"):WaitForChild("HumanoidRootPart"):WaitForChild("Interact")

	interact.Triggered:Connect(function(player)
		if player == LocalPlayer then
			XmasGiftController.ViewGiftArea()
		end
	end)

	interact2.Triggered:Connect(function(player)
		if player == player then
			interact2.Enabled = false
			XmasGiftController.TriggerDialog()
			interact2.Enabled = true
		end
	end)

	CollectionService:GetInstanceAddedSignal("XMAS_GIFT"):Connect(function(instance)
		XmasGiftController.Gifts[instance:GetAttribute("GiftId")] = instance
		instance.PrimaryPart.Transparency = 1
	end)

	for _, v in CollectionService:GetTagged("XMAS_GIFT") do
		XmasGiftController.Gifts[v:GetAttribute("GiftId")] = v
		v.PrimaryPart.Transparency = 1
	end

	local cache = Cache("XmasGifts")
	cache.Updated:Connect(function(options)
		for k, v in options or {} do
			if v == true then
				XmasGiftController.Claimed[k] = true
			else
				XmasGiftController.Unclaimed[k] = true
			end
		end

		XmasGiftController.RenderGifts()
	end)

	cache:Get()
	XmasGiftController.RenderGifts()
end

task.spawn(XmasGiftController.init)
return XmasGiftController