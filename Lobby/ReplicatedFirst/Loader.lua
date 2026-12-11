local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if RunService:IsStudio() then
	_G.__PROFILE__ = false
	_G.__DEV__ = false
end

task.spawn(function()
	repeat
		local v = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.EmotesMenu, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		end)

		if not v then
			task.wait(0.1)
		end
	until v
end)

local function preloadSessionAudio(p: number)
	local AudioPreloader = require(ReplicatedStorage.Shared.Modules.AudioPreloader)

	if workspace:WaitForChild("Type").Value == "Game" then
		local SessionAudioPayload = require(ReplicatedStorage.Shared.Modules.SessionAudioPayload)
		local version = nil

		while true do
			local v = SessionAudioPayload.waitForPayload(p, version)

			if not v then
				break
			end

			version = v.Version
			AudioPreloader:preloadAsync(v.Priority, p - os.clock())

			if v.Complete then
				return
			end
		end
	else
		local MusicTracks = require(ReplicatedStorage.Shared.Data.MusicTracks)
		local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)
		local musicTrack = MusicTracks[SharedGameConstants.LOBBY_MUSIC]

		if musicTrack then
			AudioPreloader:preloadAsync({ musicTrack.Intro or musicTrack.Music, musicTrack.Music }, p - os.clock())
		end
	end
end

local function awaitForLoad()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local v = false
	task.spawn(function()
		local success, result = pcall(preloadSessionAudio, os.clock() + 30)

		if not success then
			warn(`[Loader] Session audio preload failed: {result}`)
		end

		v = true
	end)

	local flag = false
	task.spawn(function()
		if not RunService:IsStudio() then
			for _, childName in { "Coins", "Gems", "Level" } do
				LocalPlayer:WaitForChild(childName)
			end

			local InventoryController = require(ReplicatedStorage:WaitForChild("Client"):WaitForChild("Interfaces"):WaitForChild("LegacyInterface"):WaitForChild("Controllers"):WaitForChild("InventoryController"))

			InventoryController:init()
		end

		local v2 = os.clock() + 10
		task.delay(10, function()
			if flag then
				return
			end

			flag = true
		end)

		repeat
			task.wait()
		until LocalPlayer.Character and LocalPlayer.Character:IsDescendantOf(workspace)

		local lastTime = os.clock()

		local v3 = {}

		for _, v4 in { 15644830771 } do
			local imageLabel = Instance.new("ImageLabel")
			imageLabel.Image = "rbxassetid://" .. v4

			table.insert(v3, imageLabel)
		end

		for _, v4 in { 93094029375264, 73756576934153 } do
			local sound = Instance.new("Sound")
			sound.SoundId = "rbxassetid://" .. v4

			table.insert(v3, sound)
		end

		pcall(function()
			ContentProvider:PreloadAsync({ unpack(v3) })
		end)

		while not v and os.clock() < v2 do
			task.wait()
		end

		local v4 = 2 - (os.clock() - lastTime)

		if v4 > 0 then
			task.wait(v4)
		end

		flag = true
	end)

	while not flag do
		task.wait()
	end
end

local function create(className: string, p)
	local instance = Instance.new(className)
	local parent = p.Parent
	p.Parent = nil

	for k, v in pairs(p) do
		if k == "Children" then
			for _, v2 in v do
				v2.Parent = instance
			end
		else
			instance[k] = v
		end
	end

	if parent then
		instance.Parent = parent
	end

	return instance
end

local function createLoadingScreen(value: string?, color: Color3?)
	local loadingScreen = create("ScreenGui", {
		Name = "LoadingScreen",
		DisplayOrder = 100000,
		Enabled = true,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Children = {
			create("Sound", { Name = "Woosh", SoundId = "rbxassetid://71686569644418" }),
			create("Frame", {
				Name = "content",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 1),
				Children = {
					create("Frame", {
						Name = "circle",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(68, 101, 161),
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.4, 0.4),
						SizeConstraint = Enum.SizeConstraint.RelativeXX,
						Visible = false,
						ZIndex = 0,
						Children = { create("UICorner", {
								Name = "UICorner",
								CornerRadius = UDim.new(1, 0)
							}) }
					}),
					create("Frame", {
						Name = "progress",
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.7),
						Size = UDim2.fromScale(0.2, 0.063),
						ZIndex = 2,
						Children = {
							create("UIAspectRatioConstraint", {
								Name = "uIAspectRatioConstraint3",
								AspectRatio = 4.5,
								AspectType = Enum.AspectType.ScaleWithParentSize
							}),
							create("Frame", {
								Name = "squares",
								AnchorPoint = Vector2.new(0.5, 0),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.5, 0.65),
								Size = UDim2.fromScale(0.278, 0.3),
								ZIndex = 2,
								Children = {
									create("UIListLayout", {
										Name = "uIListLayout",
										FillDirection = Enum.FillDirection.Horizontal,
										HorizontalAlignment = Enum.HorizontalAlignment.Center,
										Padding = UDim.new(0.1, 0),
										SortOrder = Enum.SortOrder.LayoutOrder,
										VerticalAlignment = Enum.VerticalAlignment.Center
									}),
									create("Frame", {
										Name = "periodTwo",
										BackgroundTransparency = 1,
										LayoutOrder = 2,
										Size = UDim2.fromScale(0.333, 0.6),
										ZIndex = 3,
										Children = {
											create("UIAspectRatioConstraint", {
												Name = "uIAspectRatioConstraint",
												AspectType = Enum.AspectType.ScaleWithParentSize,
												DominantAxis = Enum.DominantAxis.Height
											}),
											create("Frame", {
												Name = "content",
												AnchorPoint = Vector2.new(0.5, 0.5),
												BackgroundColor3 = Color3.fromRGB(255, 255, 255),
												Position = UDim2.fromScale(0.5, 0.5),
												Size = UDim2.fromScale(1, 1),
												ZIndex = 2,
												Children = {
													create("UIStroke", {
														Name = "uIStroke",
														ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
														Thickness = 3,
														Transparency = 0.5
													}),
													create("UICorner", {
														Name = "UICorner",
														CornerRadius = UDim.new(1, 0)
													})
												}
											})
										}
									}),
									create("Frame", {
										Name = "periodThree",
										BackgroundTransparency = 1,
										LayoutOrder = 3,
										Size = UDim2.fromScale(0.333, 0.6),
										ZIndex = 3,
										Children = {
											create("UIAspectRatioConstraint", {
												Name = "uIAspectRatioConstraint",
												AspectType = Enum.AspectType.ScaleWithParentSize,
												DominantAxis = Enum.DominantAxis.Height
											}),
											create("Frame", {
												Name = "content",
												AnchorPoint = Vector2.new(0.5, 0.5),
												BackgroundColor3 = Color3.fromRGB(255, 255, 255),
												Position = UDim2.fromScale(0.5, 0.5),
												Size = UDim2.fromScale(1, 1),
												ZIndex = 2,
												Children = {
													create("UIStroke", {
														Name = "uIStroke",
														ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
														Thickness = 3,
														Transparency = 0.5
													}),
													create("UICorner", {
														Name = "UICorner",
														CornerRadius = UDim.new(1, 0)
													})
												}
											})
										}
									}),
									create("Frame", {
										Name = "periodOne",
										BackgroundTransparency = 1,
										LayoutOrder = 1,
										Size = UDim2.fromScale(0.333, 0.9),
										ZIndex = 3,
										Children = {
											create("UIAspectRatioConstraint", {
												Name = "uIAspectRatioConstraint",
												AspectType = Enum.AspectType.ScaleWithParentSize,
												DominantAxis = Enum.DominantAxis.Height
											}),
											create("Frame", {
												Name = "content",
												AnchorPoint = Vector2.new(0.5, 0.5),
												BackgroundColor3 = Color3.fromRGB(255, 255, 255),
												Position = UDim2.fromScale(0.5, 0.5),
												Size = UDim2.fromScale(1, 1),
												ZIndex = 2,
												Children = {
													create("UIStroke", {
														Name = "uIStroke",
														ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
														Thickness = 3,
														Transparency = 0.5
													}),
													create("UICorner", {
														Name = "UICorner",
														CornerRadius = UDim.new(1, 0)
													})
												}
											})
										}
									})
								}
							})
						}
					}),
					create("Frame", {
						Name = "center",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.47),
						Size = UDim2.fromScale(0.5, 0.5),
						ZIndex = 2,
						Children = { create("ImageLabel", {
								Name = "characters",
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								Image = "rbxassetid://71165167081128",
								Position = UDim2.fromScale(0.5, 0.5),
								ScaleType = Enum.ScaleType.Fit,
								Size = UDim2.fromScale(1.4, 1.4),
								SizeConstraint = Enum.SizeConstraint.RelativeYY,
								ZIndex = 2
							}) }
					}),
					create("Frame", {
						Name = "hint",
						AnchorPoint = Vector2.new(0.5, 1),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 0.028),
						Visible = false,
						ZIndex = 2,
						Children = {
							create("UIListLayout", {
								Name = "uIListLayout",
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								Padding = UDim.new(0, 16),
								SortOrder = Enum.SortOrder.LayoutOrder,
								VerticalAlignment = Enum.VerticalAlignment.Center
							}),
							create("TextLabel", {
								Name = "text",
								AnchorPoint = Vector2.new(0.5, 1),
								AutomaticSize = Enum.AutomaticSize.X,
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Bold,
									Enum.FontStyle.Normal
								),
								LayoutOrder = 2,
								Position = UDim2.fromScale(0.5, 0.8),
								Size = UDim2.fromScale(0, 1),
								TextColor3 = Color3.fromRGB(255, 255, 255),
								TextScaled = true,
								TextSize = 32,
								TextWrapped = true,
								ZIndex = 2,
								Children = { create("UIStroke", {
										Name = "uIStroke",
										Thickness = 4,
										Transparency = 0.5
									}) }
							}),
							create("TextLabel", {
								Name = "title",
								AnchorPoint = Vector2.new(0.5, 1),
								AutomaticSize = Enum.AutomaticSize.X,
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1,
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Heavy,
									Enum.FontStyle.Normal
								),
								LayoutOrder = 1,
								Position = UDim2.fromScale(0.5, 0.8),
								Size = UDim2.fromScale(0, 1),
								Text = "Hint:",
								TextColor3 = Color3.fromRGB(255, 170, 0),
								TextScaled = true,
								TextSize = 32,
								TextWrapped = true,
								ZIndex = 2,
								Children = { create("UIStroke", {
										Name = "uIStroke",
										Thickness = 4,
										Transparency = 0.5
									}) }
							})
						}
					}),
					create("UICorner", { Name = "UICorner", CornerRadius = UDim.new(1, 0) }),
					create("ImageLabel", {
						Name = "background",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = color or Color3.fromRGB(60, 135, 197),
						BorderSizePixel = 0,
						Image = value or "rbxassetid://87035877017746",
						ImageTransparency = 0.84,
						Position = UDim2.fromScale(0.5, 0.5),
						ScaleType = Enum.ScaleType.Crop,
						Size = UDim2.fromScale(1, 1),
						TileSize = UDim2.fromOffset(250, 250),
						Children = { create("UIGradient", {
								Name = "UIGradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
									ColorSequenceKeypoint.new(0.625, Color3.fromRGB(255, 255, 255)),
									ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
								}),
								Rotation = -90
							}) }
					})
				}
			})
		}
	})

	local background = loadingScreen.content.background
	local imageTransparency = background.ImageTransparency

	loadingScreen.content.circle.BackgroundColor3 = background.BackgroundColor3

	for _, image in background:GetChildren() do
		if not image:IsA("ImageLabel") then
			continue
		end

		local imageTransparency2 = image.ImageTransparency

		background:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
			image.ImageTransparency = math.map(
				background.ImageTransparency,
				1,
				imageTransparency,
				1,
				imageTransparency2
			)
		end)
	end

	return loadingScreen
end

local function animateCameraOut()
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame

	if currentCamera.CameraType == Enum.CameraType.Scriptable then
		return
	end

	currentCamera.CameraType = Enum.CameraType.Scriptable
	currentCamera:SetAttribute("MemorizeCFrame", cframe)

	TweenService:Create(currentCamera, TweenInfo.new(0.4, Enum.EasingStyle.Cubic, Enum.EasingDirection.In), {
		CFrame = cframe * CFrame.new(0, 8, 0) * CFrame.new(0, 0, 8) * CFrame.Angles(1.0471975511965976, 0, 0)
	}):Play()
end

local function animateCameraIn()
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera:GetAttribute("MemorizeCFrame")

	if currentCamera.CameraType ~= Enum.CameraType.Scriptable then
		currentCamera.CameraType = Enum.CameraType.Scriptable
	end

	if not cframe then
		cframe = currentCamera.CFrame
		currentCamera.CFrame = cframe * CFrame.new(0, 8, 0) * CFrame.new(0, 0, 8) * CFrame.Angles(1.0471975511965976, 0, 0)
	end

	TweenService:Create(currentCamera, TweenInfo.new(0.8, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		CFrame = cframe
	}):Play()

	task.delay(0.8, function()
		currentCamera.CameraType = Enum.CameraType.Custom
		currentCamera:SetAttribute("MemorizeCFrame", nil)
	end)
end

local function animateLoadingScreenIn(p)
	p.Woosh:Play()

	local currentCamera = workspace.CurrentCamera
	local content = p.content
	local v = {
		content.progress.squares.periodOne,
		content.progress.squares.periodTwo,
		content.progress.squares.periodThree
	}

	content.background.ImageTransparency = 1
	content.background.BackgroundTransparency = 1

	v[1].content.BackgroundTransparency = 1
	v[1].content.uIStroke.Transparency = 1
	v[2].content.BackgroundTransparency = 1
	v[2].content.uIStroke.Transparency = 1
	v[3].content.BackgroundTransparency = 1
	v[3].content.uIStroke.Transparency = 1

	content.center.characters.ImageTransparency = 1

	content.circle.Size = UDim2.fromScale(0, 0)
	content.circle.BackgroundTransparency = 0
	content.circle.Visible = true

	content.Visible = true
	currentCamera.FieldOfView = 70

	TweenService:Create(currentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		FieldOfView = 100
	}):Play()

	task.delay(0.8, function()
		content.circle.Visible = false
	end)

	TweenService:Create(content.circle, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		Size = UDim2.fromScale(1.2, 1.2)
	}):Play()

	TweenService:Create(
		content.center.characters,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.1),
		{ ImageTransparency = 0 }
	):Play()

	TweenService:Create(
		content.background,
		TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.4),
		{ ImageTransparency = 0.84, BackgroundTransparency = 0 }
	):Play()

	for i = 1, 3 do
		local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, i * 0.05 + 0.3)

		TweenService:Create(v[i].content, tweenInfo, { BackgroundTransparency = 0 }):Play()

		TweenService:Create(v[i].content.uIStroke, tweenInfo, { Transparency = 0.5 }):Play()
	end
end

local function animateLoadingScreenOut(p)
	p.Woosh:Play()

	local currentCamera = workspace.CurrentCamera
	local content = p.content
	local v = {
		content.progress.squares.periodOne,
		content.progress.squares.periodTwo,
		content.progress.squares.periodThree
	}

	content.background.ImageTransparency = 0.84
	content.background.BackgroundTransparency = 0

	v[1].content.BackgroundTransparency = 0
	v[1].content.uIStroke.Transparency = 0.5
	v[2].content.BackgroundTransparency = 0
	v[2].content.uIStroke.Transparency = 0.5
	v[3].content.BackgroundTransparency = 0
	v[3].content.uIStroke.Transparency = 0.5

	content.center.characters.ImageTransparency = 0

	content.circle.Size = UDim2.fromScale(1.2, 1.2)
	content.circle.BackgroundTransparency = 0
	content.circle.Visible = false

	currentCamera.FieldOfView = 100

	task.delay(0.1, function()
		content.circle.Visible = true

		TweenService:Create(content.circle, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
			Size = UDim2.fromScale(0, 0)
		}):Play()

		TweenService:Create(
			content.circle,
			TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.4),
			{ BackgroundTransparency = 1 }
		):Play()
	end)

	TweenService:Create(currentCamera, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
		FieldOfView = 70
	}):Play()

	TweenService:Create(
		content.center.characters,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.4),
		{ ImageTransparency = 1 }
	):Play()

	TweenService:Create(
		content.background,
		TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.1),
		{ ImageTransparency = 1, BackgroundTransparency = 1 }
	):Play()

	for i = 1, 3 do
		local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, i * 0.05 + 0.2)

		TweenService:Create(v[i].content, tweenInfo, { BackgroundTransparency = 1 }):Play()

		TweenService:Create(v[i].content.uIStroke, tweenInfo, { Transparency = 1 }):Play()
	end

	task.delay(0.8, function()
		content.Visible = false
	end)
end

local function animateLoadingScreen(loadingScreen)
	local v = true
	local content = loadingScreen.content
	local v2 = {
		content.progress.squares.periodOne,
		content.progress.squares.periodTwo,
		content.progress.squares.periodThree
	}

	content.Active = true

	return function(active: boolean, _: string)
		local v3 = v == active
		v = active

		content.Active = active

		task.spawn(function()
			if not v then
				return
			end

			while v do
				for i = 1, 3 do
					TweenService:Create(v2[i], TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
						Size = UDim2.fromScale(0.333, 0.9)
					}):Play()
					local v4 = i
					task.delay(0.2, function()
						TweenService:Create(v2[v4], TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
							Size = UDim2.fromScale(0.333, 0.6)
						}):Play()
					end)

					task.wait(0.1)
				end

				task.wait(0.5)
			end
		end)

		if v3 then
			return
		end

		if active then
			animateLoadingScreenIn(loadingScreen)
			animateCameraOut()
		else
			animateLoadingScreenOut(loadingScreen)
			animateCameraIn()
		end
	end
end

local function initalizeLoadingScreen()
	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()

	if localPlayerTeleportData then
		LocalPlayer:SetAttribute("Teleporting", true)
	else
		LocalPlayer:SetAttribute("Loading", true)
	end

	local color, v

	if
		localPlayerTeleportData
		and (localPlayerTeleportData.Mode == "PVP" or localPlayerTeleportData.gameMode == "PVP")
	then
		color = Color3.fromRGB(60, 135, 197)
		v = "rbxassetid://104506051500120"
	end

	local loadingScreen = createLoadingScreen(v, color)
	local v2 = animateLoadingScreen(loadingScreen)
	v2(true)

	loadingScreen.Parent = PlayerGui
	TeleportService:SetTeleportGui(loadingScreen:Clone())

	LocalPlayer:GetAttributeChangedSignal("Teleporting"):Connect(function()
		v2(LocalPlayer:GetAttribute("Teleporting") == true)
	end)

	LocalPlayer:GetAttributeChangedSignal("Loading"):Connect(function()
		v2(LocalPlayer:GetAttribute("Loading") == true)
	end)

	return loadingScreen
end

ReplicatedFirst:RemoveDefaultLoadingScreen()
initalizeLoadingScreen()

task.spawn(function()
	awaitForLoad()

	LocalPlayer:SetAttribute("Loading", false)
	LocalPlayer:SetAttribute("Teleporting", false)
end)