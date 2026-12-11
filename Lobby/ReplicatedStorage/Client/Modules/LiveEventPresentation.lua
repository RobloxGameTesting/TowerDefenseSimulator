local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local DialogStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.DialogStore)
local EffectKinds = require(ReplicatedStorage.Shared.Modules.LiveEvents.EffectKinds)

local LiveEventPresentation = {}

local function vector(position) -- 1 equivalent call inferred from this helper
	return (Vector3.new(position.x, position.y, position.z))
end

local function part(parent, name, color, p)
	local part2 = Instance.new("Part")
	part2.Name = name
	part2.Shape = Enum.PartType.Ball
	part2.Anchored = true
	part2.CanCollide = false
	part2.CanTouch = false
	part2.CanQuery = false
	part2.CastShadow = false
	part2.Material = Enum.Material.Neon
	part2.Color = color
	part2.Size = Vector3.new(1, 1, 1) * p
	part2.Parent = parent
	return part2
end

local v = {}

v[EffectKinds.Dialogue] = function(data, callback)
	local id = "LiveEvent_" .. data.id
	callback(function()
		DialogStore.remove(id)
	end)
	local add = DialogStore.add
	local v2 = {
		id = id,
		duration = math.max(0, data.expiresAt - workspace:GetServerTimeNow()),
		OverrideSetting = true,
		dialog = 0
	}

	local dialog = {
		Speaker = data.data.speaker,
		Text = data.data.text,
		Emotion = "Neutral",
		Voice = 0,
		TimeScaled = false
	}
	local voice

	if data.data.soundId and data.data.soundId > 0 then
		voice = data.data.soundId
	end

	dialog.Voice = voice
	v2.dialog = dialog
	add(v2, true)
end

v[EffectKinds.Sticker] = function(p, callback, callback2)
	local StickerController = require(ReplicatedStorage.Client.Controllers.Shared.StickerController)

	for _, userId in p.data.userIds do
		local playerByUserId = Players:GetPlayerByUserId(userId)

		if callback2() then
			break
		end

		if not (playerByUserId and playerByUserId.Character) then
			continue
		end

		local localSticker = StickerController.createLocalSticker(p.data.name, playerByUserId)

		if not localSticker then
			continue
		end

		localSticker:catch(function() end)
		callback(function()
			localSticker:cancel()
		end)

		if callback2() then
			localSticker:cancel()
		end
	end
end

v[EffectKinds.EventTeleportSequence] = function(p, callback)
	if workspace.Type.Value == "Lobby" and table.find(p.data.userIds, Players.LocalPlayer.UserId) then
		local LiveEventEffectsController = require(ReplicatedStorage.Client.Controllers.Lobby.LiveEventEffectsController)
		callback(LiveEventEffectsController.PlaySequence())
	end
end

local v2 = {}

v2[EffectKinds.Blackout] = function(_, callback, parent)
	local v3 = {}
	local v4 = {
		Ambient = Color3.fromRGB(4, 5, 12),
		OutdoorAmbient = Color3.fromRGB(4, 5, 12),
		Brightness = 0,
		ClockTime = 0,
		ExposureCompensation = -0.5,
		FogColor = Color3.new(0, 0, 0)
	}

	callback(function()
		for k, v5 in v3 do
			if Lighting[k] == v4[k] then
				Lighting[k] = v5
			end
		end
	end)

	for k, v5 in v4 do
		v3[k] = Lighting[k]
		Lighting[k] = v5
	end

	local atmosphereSet = {}
	local function hide(atmosphere) -- 1 equivalent call inferred from this helper
		if atmosphere:IsA("Atmosphere") and not atmosphereSet[atmosphere] then
			atmosphereSet[atmosphere] = true
			atmosphere.Parent = nil
		end
	end
	local childAddedConnection = Lighting.ChildAdded:Connect(hide)
	callback(function()
		childAddedConnection:Disconnect()

		for k in atmosphereSet do
			pcall(function()
				k.Parent = Lighting
			end)
		end
	end)

	for _, child in Lighting:GetChildren() do
		hide(child) -- inferred equivalent call
	end

	local v5 = { FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd }
	local v6 = {}
	callback(function()
		for k, v7 in v5 do
			if Lighting[k] == v6[k] then
				Lighting[k] = v7
			end
		end
	end)

	local color = Color3.new(1, 1, 1)
	local playerLight = Instance.new("Part")
	playerLight.Name = "PlayerLight"
	playerLight.Shape = Enum.PartType.Ball
	playerLight.Anchored = true
	playerLight.CanCollide = false
	playerLight.CanTouch = false
	playerLight.CanQuery = false
	playerLight.CastShadow = false
	playerLight.Material = Enum.Material.Neon
	playerLight.Color = color
	playerLight.Size = Vector3.new(0.1, 0.1, 0.1)
	playerLight.Parent = parent

	playerLight.Transparency = 1
	local pointLight = Instance.new("PointLight")
	pointLight.Color = Color3.fromRGB(176, 150, 255)
	pointLight.Range = 22
	pointLight.Brightness = 2
	pointLight.Shadows = true
	pointLight.Parent = playerLight

	local liveEventBlackout = Instance.new("ScreenGui")
	liveEventBlackout.Name = "LiveEventBlackout"
	liveEventBlackout.DisplayOrder = -1001
	liveEventBlackout.IgnoreGuiInset = true
	liveEventBlackout.ResetOnSpawn = false
	liveEventBlackout.ScreenInsets = Enum.ScreenInsets.None
	callback(function()
		liveEventBlackout:Destroy()
	end)
	local v7 = 0
	local v8 = {}

	for i = 1, 16 do
		local v9 = i / 16
		local v10 = v9 * 0.97 * v9 * (3 - v9 * 2)
		local frame = Instance.new("Frame")
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundTransparency = 1
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.5, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		uiStroke.Color = Color3.new(0, 0, 0)
		uiStroke.Thickness = 4096
		uiStroke.Transparency = (1 - v10) / (1 - v7)
		uiStroke.Parent = frame

		frame.Parent = liveEventBlackout
		table.insert(v8, frame)
		v7 = v10
	end

	liveEventBlackout.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")

	return function()
		local character = Players.LocalPlayer.Character
		local primaryPart = character and character.PrimaryPart
		local currentCamera = workspace.CurrentCamera
		pointLight.Enabled = primaryPart ~= nil

		if primaryPart then
			local v9 = currentCamera.CFrame.Position - primaryPart.Position
			local v10 = not (v9.Magnitude > 0) and Vector3.new(0, 0, 0) or v9.Unit
			playerLight.Position = primaryPart.Position + v10 * 4 + Vector3.new(0, 3, 0)
		end

		local v9

		if primaryPart then
			v9 = primaryPart.Position
		else
			v9 = currentCamera.Focus.Position
		end

		local magnitude = (currentCamera.CFrame.Position - v9).Magnitude
		Lighting.FogStart = magnitude + 8
		Lighting.FogEnd = magnitude + 28

		v6.FogStart = Lighting.FogStart
		v6.FogEnd = Lighting.FogEnd
		local viewportSize = currentCamera.ViewportSize
		local v10 = viewportSize / 2
		local v11 = math.min(viewportSize.X, viewportSize.Y) * 0.2

		if primaryPart then
			local worldToViewportPoint = currentCamera:WorldToViewportPoint(primaryPart.Position)

			if worldToViewportPoint.Z > 0 then
				local worldToViewportPoint2 = currentCamera:WorldToViewportPoint(primaryPart.Position + currentCamera.CFrame.RightVector * 18)

				v10 = Vector2.new(worldToViewportPoint.X, worldToViewportPoint.Y)
				v11 = (Vector2.new(worldToViewportPoint2.X, worldToViewportPoint2.Y) - v10).Magnitude
			end
		end

		local v12 = math.min(v11, math.min(viewportSize.X, viewportSize.Y) * 0.45)

		for k, v13 in v8 do
			local v14 = v12 * 2 * (0.55 + 0.44999999999999996 * (k - 1) / 15)
			v13.Position = UDim2.fromOffset(v10.X, v10.Y)
			v13.Size = UDim2.fromOffset(v14, v14)
		end
	end
end

local BlackHole = EffectKinds.BlackHole
local BlackHole2 = require(script.Parent.LiveEventVisuals.BlackHole)
v2[BlackHole] = BlackHole2
local Explosion = EffectKinds.Explosion
local Explosion2 = require(script.Parent.LiveEventVisuals.Explosion)
v2[Explosion] = Explosion2
local Gubby = EffectKinds.Gubby
local Gubby2 = require(script.Parent.LiveEventVisuals.Gubby)
v2[Gubby] = Gubby2

v2[EffectKinds.TowerRain] = function(p, _, parent)
	local v3 = {}

	for _, drop in p.data.drops do
		local color = Color3.fromRGB(255, 176, 72)
		local towerComet = Instance.new("Part")
		towerComet.Name = "TowerComet"
		towerComet.Shape = Enum.PartType.Ball
		towerComet.Anchored = true
		towerComet.CanCollide = false
		towerComet.CanTouch = false
		towerComet.CanQuery = false
		towerComet.CastShadow = false
		towerComet.Material = Enum.Material.Neon
		towerComet.Color = color
		towerComet.Size = Vector3.new(3, 3, 3)
		towerComet.Parent = parent

		local attachment = Instance.new("Attachment")
		attachment.Position = Vector3.new(-1, 0, 0)
		attachment.Parent = towerComet
		local attachment2 = Instance.new("Attachment")
		attachment2.Position = Vector3.new(1, 0, 0)
		attachment2.Parent = towerComet
		local trail = Instance.new("Trail")
		trail.Attachment0 = attachment
		trail.Attachment1 = attachment2
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 240, 177), Color3.fromRGB(255, 97, 43))
		trail.Transparency = NumberSequence.new(0.2, 1)
		trail.Lifetime = 0.45
		trail.FaceCamera = true
		trail.Parent = towerComet
		table.insert(v3, { part = towerComet, trail = trail, data = drop })
	end

	return function(p2)
		for _, v4 in v3 do
			local data = v4.data
			local v5 = math.clamp((p2 - data.delay) / data.duration, 0, 1)
			local enabled

			if data.delay <= p2 then
				enabled = v5 < 1
			else
				enabled = false
			end

			v4.part.Transparency = enabled and 0.35 or 1
			v4.trail.Enabled = enabled
			local v6 = vector(data.position) -- inferred equivalent call
			v4.part.Position = (v6 + Vector3.new(-15, 65, 0)):Lerp(v6, v5 * v5)
		end
	end
end

LiveEventPresentation.Kinds = {}

for k in v do
	LiveEventPresentation.Kinds[k] = true
end

for k in v2 do
	LiveEventPresentation.Kinds[k] = true
end

table.freeze(LiveEventPresentation.Kinds)

local kindSet = {}

function LiveEventPresentation.start(data)
	local v3 = {}
	local flag = false
	local function own(p)
		table.insert(v3, p)
	end
	local function cleanup()
		if flag then
			return
		end

		flag = true

		for i = #v3, 1, -1 do
			local success, result = pcall(v3[i])

			if not success then
				warn(`Live event presentation cleanup failed: {result}`)
			end
		end
	end

	if data.expiresAt and workspace:GetServerTimeNow() >= data.expiresAt then
		return cleanup
	end

	if LiveEventPresentation.Kinds[data.kind] then
		local function mount()
			local v4 = v[data.kind]

			if v4 then
				v4(data, own, function()
					return flag
				end)

				return
			end

			local folder = Instance.new("Folder")
			folder.Name = `LiveEvent_{data.id}`
			folder.Parent = workspace
			table.insert(v3, function()
				folder:Destroy()
			end)

			local v5 = v2[data.kind](data, own, folder)
			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				if flag then
					return
				end

				local serverTimeNow = workspace:GetServerTimeNow()

				if data.expiresAt and data.expiresAt <= serverTimeNow then
					cleanup()
				else
					v5((math.max(0, serverTimeNow - data.startsAt)))
				end
			end)
			table.insert(v3, function()
				renderSteppedConnection:Disconnect()
			end)
			v5((math.max(0, workspace:GetServerTimeNow() - data.startsAt)))
		end
		local success, result = xpcall(mount, debug.traceback)

		if not success then
			cleanup()
			error(result, 0)
		end

		return cleanup
	end

	if not kindSet[data.kind] then
		kindSet[data.kind] = true
		warn(`Live event effect "{data.kind}" has no renderer in LiveEventPresentation.`)
	end

	cleanup()
	return cleanup
end

return LiveEventPresentation