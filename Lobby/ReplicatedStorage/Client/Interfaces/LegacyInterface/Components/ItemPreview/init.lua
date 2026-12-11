local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Shared = ReplicatedStorage.Shared
local ui = Shared.UI
local components = ui.Components
local parent = script.Parent

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Emotes = Assets:WaitForChild("Emotes")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Fusion = require(Shared.UI.Fusion)
local Source = require(parent.Parent:FindFirstChild("Source"))
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local Computed = Fusion.Computed
local Cleanup = Fusion.Cleanup
local value = Fusion.Value
local New = Fusion.New

local channel = Network.Channel("Streaming")

local PlayerCharacter2 = require(script.Parent.PlayerCharacter)
PlayerCharacter = PlayerCharacter2
local RichText2 = require(script.Parent.RichText)
RichText = RichText2
local AnimationInstance = require(components.AnimationInstance)
Animation = AnimationInstance
local Binder2 = require(components.Binder)
Binder = Binder2
local Viewport2 = require(parent.Viewport)
Viewport = Viewport2
local ItemPresentations = require(ui.ItemPresentations)
Presentations = ItemPresentations

local itemPreview = Source.ItemPreview
local v = {}

local color = Color3.fromRGB(30, 30, 30)

local function attachAccessory(humanoid, clone)
	local handle = clone:FindFirstChild("Handle")

	local attachment = handle and handle:FindFirstChildOfClass("Attachment")

	if not attachment then
		return
	end

	local attachment2 = humanoid.Parent:FindFirstChild(attachment.Name, true)

	if not (attachment2 and attachment2:IsA("Attachment")) then
		return
	end

	local accessoryWeld = Instance.new("Weld")
	accessoryWeld.Name = "AccessoryWeld"
	accessoryWeld.Part0 = handle
	accessoryWeld.Part1 = attachment2.Parent
	accessoryWeld.C0 = attachment.CFrame
	accessoryWeld.C1 = attachment2.CFrame
	accessoryWeld.Parent = handle
end

local v2 = {
	Towers = function(_, instance)
		local animations = instance and instance:FindFirstChild("Animations")
		local idle = animations and animations:FindFirstChild("Idle")

		if idle then
			return idle:FindFirstChild("0") or idle:GetChildren()[1]
		end
	end,
	Crates = function(_, instance, p)
		if not instance then
			return
		end

		local key = instance:FindFirstChild("Key")

		if key and key:IsA("BasePart") then
			key:Destroy()
		end

		local animation = Instance.new("Animation")
		animation.AnimationId = `rbxassetid://{p.Animation}`
		animation:SetAttribute("Time", p.Time or 0)

		return animation
	end,
	Emotes = function(childName, parent2)
		local child = Emotes:FindFirstChild(childName)

		if not child then
			return
		end

		local accessories = child:FindFirstChild("Accessories")

		if accessories then
			for _, child2 in ipairs(accessories:GetChildren()) do
				local clone = child2:Clone()
				clone.Parent = parent2
				attachAccessory(parent2.Humanoid, clone)
			end
		end

		return child:Clone()
	end
}

local v3 = {
	Towers = function(_, p, _, _, p2, p3)
		local cframe

		if p3 then
			cframe = CFrame.new(0, 2, 25)
		else
			cframe = CFrame.new(0, 0, 4.5)
		end

		p.FieldOfView = p3 and 10 or 58
		p.CFrame = p2 * cframe * CFrame.Angles(-0.08726646259971647, 0, 0)
	end,
	Crates = function(object, p, instance, p2, _, p3)
		local z = (p2.CameraOffset or CFrame.new()).Z or 1
		local crateRotation = p2.CrateRotation or CFrame.new()
		local v3 = object:GetFitDistance() + 1 - z
		local vector3 = Vector3.new(p3 and 40 or -3, p3 and 20 or 3, v3 * (p3 and 18 or 1))

		p.FieldOfView = p3 and 10 or 58
		p.CFrame = CFrame.new(vector3, Vector3.new(0, 0, 0)) * CFrame.new(0, p3 and 0.5 or 0, 0)

		instance:PivotTo(CFrame.Angles(0, 3.141592653589793, 0) * crateRotation)
	end,
	Emotes = function(_, p, _, _, p2)
		p.FieldOfView = 58
		p.CFrame = p2 * CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(Vector3.new(2, 0, 10), Vector3.new(0, 0, 0))
	end,
	Charms = function(_, p, instance, _, p2, p3)
		local cframe

		if p3 then
			cframe = CFrame.new(0, 3, 25)
		else
			cframe = CFrame.new(0, 2, 8.5)
		end

		p.FieldOfView = p3 and 10 or 58
		p.CFrame = p2 * cframe * CFrame.Angles(-0.08726646259971647, 0, 0)

		if p3 then
			instance:PivotTo(CFrame.Angles(0, -0.4363323129985824, 0))

			return
		end

		instance:PivotTo(CFrame.new(0, 0.8, 3))
		v[instance] = true

		local ancestryChangedConnection = nil
		ancestryChangedConnection = instance.AncestryChanged:Connect(function(_, parent2)
			if parent2 then
				return
			end

			ancestryChangedConnection:Disconnect()
			v[instance] = nil
		end)
	end,
	Tags = function(_, p, _, _, p2, p3)
		p.FieldOfView = p3 and 10 or 58
		p.CFrame = p2 * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.new(
			p3 and 0 or 0.6,
			p3 and -3 or -0.6,
			p3 and 70 or 10.5
		)
	end
}

RunService:UnbindFromRenderStep("UPDATE_MODEL_ROTATION")
RunService:BindToRenderStep("UPDATE_MODEL_ROTATION", Enum.RenderPriority.First.Value, function(p: number)
	for k in v do
		k:PivotTo(k:GetPivot() * CFrame.Angles(0, p / 4, 0))
	end
end)

local function ItemGetter(p, p2, ...)
	local v4 = p2 and p[p2]

	if v4 then
		return v4(...)
	end
end

local function getSkin(kind: string, item: string, skin: string?)
	skin = skin or "Default"

	if not item then
		return nil
	end

	local v4 = nil
	local v5 = nil
	local child = Assets:FindFirstChild(kind == "Towers" and "Troops" or kind == "Charms" and "Totems" or kind)

	if kind == "Towers" then
		channel:FireServer("SelectTower", item, skin)
	end

	local child2 = child and child:WaitForChild(item, 30)

	if child2 then
		if kind == "Towers" then
			local asset = Asset("Troops", item)
			v5 = Asset("TroopsModel", item, skin)
			local preview = asset.Properties.Preview
			v4 = { Offset = preview.TowerOffset, Rotation = preview.TowerRotation }
		elseif kind == "Crates" then
			local asset = Asset("NewCrates", item)
			assert(asset, "Crate '" .. item .. "' does not exist")

			v5 = asset.Model
			v4 = asset.Preview
			v4.Animation = asset.Animation
			v4.IsAnimated = asset.Animated
		elseif kind == "Emotes" then
			v5 = PlayerCharacter.getCharacter()

			v4 = Asset("NewEmotes", item)
		elseif kind == "Charms" then
			v4 = Asset("NewTotems", item)
			v5 = child2
		end
	elseif kind == "Tags" then
		v5 = PlayerCharacter.getCharacter()
	end

	if v5 then
		v5 = v5:Clone()
		v5:PivotTo(CFrame.new())
	end

	return v5, v4
end

local function getAnimation(kind: string, item: string, data, folder, pauseAnimation: boolean?, dynamic: boolean?)
	if not folder then
		return nil
	end

	local currentCamera = workspace.CurrentCamera
	local parent2 = folder.Parent

	if not folder:IsDescendantOf(workspace) then
		folder.Parent = currentCamera
	end

	local v4 = nil
	local v5 = nil

	if item then
		local v6 = Presentations(kind, item)

		if v6 and v6.Animation then
			v4 = v6.Animation(folder)
		end
	end

	local track = v4 or ItemGetter(v2, kind, item, folder, data)

	if track then
		local animationController = folder:FindFirstChild("AnimationController")
			or folder:FindFirstChildOfClass("Humanoid")

		if animationController then
			pauseAnimation = kind == "Crates" or pauseAnimation

			v5 = Animation({
				Track = track,
				TimePosition = track:GetAttribute("Time"),
				Paused = pauseAnimation,
				Dynamic = dynamic,
				Target = animationController
			})
		end
	end

	if pauseAnimation == true then
		for _, motor6D in ipairs(folder:GetDescendants()) do
			if motor6D:IsA("Motor6D") then
				motor6D.MaxVelocity = 0
			end
		end
	end

	if folder.Parent == currentCamera then
		folder.Parent = parent2
	end

	return v5
end

return function(props)
	local v4 = {}

	local clone = itemPreview:Clone()

	local viewport = nil
	local v5 = nil
	local v6 = nil
	local v7 = nil
	local v8 = nil

	local v9 = {}
	local v10

	if props.Flat == nil then
		v10 = false
	else
		v10 = props.Flat
	end

	local preview = props.Preview or value({})
	local dynamic = props.Dynamic
	local isPreview = props.IsPreview or value(false)
	local pauseAnimation = props.PauseAnimation == true
	local visible = props.Visible or value(true)
	local cameraOffset = props.CameraOffset or value(CFrame.new())

	local previewColor = props.PreviewColor or value(color)

	local v11 = value(CFrame.new())
	local cframe2 = value(CFrame.new())
	local v12 = value(1)

	local v13 = Signal.new()

	local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local tweenInfo2 = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local position2

	if props.Position then
		if type(props.Position) == "table" and props.Position.get then
			position2 = props.Position
		else
			position2 = value(props.Position)
		end
	else
		position2 = value(clone.Position)
	end

	local shadow = clone.Shadow

	if props.IgnoreShadow then
		shadow:Destroy()
		shadow = nil
	end

	local parent2 = Hydrate(clone)({
		Size = props.Size,
		AnchorPoint = props.AnchorPoint,
		ImageTransparency = props.ImageTransparency,
		ZIndex = props.ZIndex,
		Visible = props.Visible,
		Active = props.Active,
		Position = position2,
		LightColor = Computed(function()
			if isPreview:get() then
				return previewColor:get()
			end

			return Color3.fromRGB(140, 140, 140)
		end),
		Ambient = Computed(function()
			if isPreview:get() then
				return previewColor:get()
			end

			return Color3.fromRGB(200, 200, 200)
		end),
		[Cleanup] = { function()
				if v6 then
					v6:Destroy()
					v6 = nil
				end

				if v5 then
					v5:Destroy()
					v6 = nil
				end

				v13:Destroy()
				viewport:Destroy()
				viewport = nil

				for _, v14 in ipairs(v4) do
					v14()
				end
			end },
		[Children] = {
			Hydrate(clone.Preview)({
				Active = props.Active,
				Visible = not props.HidePreviewText and (props.IsPreview or false),
				Text = props.PreviewText or "PREVIEW"
			}) or nil,
			shadow and Hydrate(shadow)({
				Size = Computed(function()
					return Vector3.new(1, 0, 1) * (v12:get() * 2)
				end),
				CFrame = cframe2,
				[Children] = { Hydrate(shadow.Decal)({
						Transparency = Computed(function(): number
							local v14 = props.Shadow
							local v15 = preview:get()

							if not (v15 and v15.Type) then
								return 1
							end

							if v15.Type == "Charms" then
								return 0.25
							end

							v14 = typeof(v14) == "table" and v14:get() or v14
							return if v14 then 1 else 0
						end)
					}) }
			}),
			props[Children]
		}
	})

	local function stepCamera(model, kind, _, cframe, p) -- 1 equivalent call inferred from this helper
		local v14 = v3[kind]

		if v14 and viewport then
			local v15 = cframe * p
			v14(viewport, viewport:GetCamera(), model, v9, v15, v10)
		end
	end

	viewport = Viewport.new(parent2, pauseAnimation)
	local now = tick()

	tbl.insert(v4, Binder(preview, function(data)
		if v7 and data and v7.Type == data.Type and v7.Item == data.Item and v7.Skin == data.Skin then
			return
		end

		v7 = data

		if v5 then
			v5:Destroy()
			v5 = nil
		end

		if v6 then
			v6:Destroy()
			v6 = nil
		end

		if v8 then
			v8:Destroy()
			v8 = nil
		end

		if not data then
			return
		end

		local kind = data.Type
		local item = data.Item
		local skin = data.Skin
		local preview2 = data.Preview or {}

		if not (kind and item) then
			return
		end

		v9 = preview2

		local v14 = CFrame.new()
		local v15 = CFrame.new()

		now = tick()
		local v16 = now

		Promise.new(function(callback)
			callback(getSkin(kind, item, skin))
		end):andThen(function(model, data2)
			if v16 == now then
				if model then
					local v17 = Presentations(kind, item)

					if v17 and v17.Init then
						local v18, v19 = Promise.new(function(callback)
							callback(v17.Init(model, data2, v10))
						end):timeout(2, "Timeout"):await()

						if v18 then
							if v19 then
								model = v19
							end
						else
							model:Destroy()
							model = nil
							warn("Failed to init renderer for " .. kind .. " " .. item, v19)
						end
					end
				end

				if model and kind == "Tags" then
					local displayName = Players.LocalPlayer.DisplayName
					local text

					if data.Text then
						text = data.Text
					else
						text = `@{displayName}`
					end

					local position = data.Position
						or props.Flat and UDim2.fromScale(0.5, 0)
						or UDim2.fromScale(0.5, 0.17)

					if props.Seasons then
						position += UDim2.fromScale(0, 0.4)
					end

					if data.Flair then
						local asset = Asset("Flairs", data.Preview.Name)
						assert(asset, `Flair "{data.Preview.Name}" not found`)

						local strokeColor = asset.strokeColor
						local strokeColorRotation = asset.strokeColorRotation
						local strokeTransparency = asset.strokeTransparency
						local strokeWidth = asset.strokeWidth or 0

						local new = New("TextLabel")
						local v17 = {
							["Position"] = nil,
							Position = position,
							Size = data.Size or UDim2.fromScale(1, 0.05),
							AnchorPoint = props.Flat and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5),
							Text = text,
							TextColor3 = Color3.new(1, 1, 1),
							TextScaled = true,
							Font = Enum.Font.GothamBold,
							BackgroundTransparency = 1
						}

						local v18 = New("UIGradient")({
							Color = asset.color,
							Rotation = asset.colorRotation or 90
						})
						local v19

						if strokeWidth <= 0 then
							v19 = New("UIStroke")({
								Color = Color3.new(),
								Transparency = 0.5,
								Thickness = 3
							})
						else
							v19 = New("UIStroke")({
								Color = Color3.new(1, 1, 1),
								Thickness = 3,
								[Children] = New("UIGradient")({
									Transparency = strokeTransparency or NumberSequence.new(0),
									Color = strokeColor or ColorSequence.new(Color3.new(0, 0, 0)),
									Rotation = strokeColorRotation or 90
								})
							})
						end

						v17[Children] = { v18, v19 }
						v8 = new(v17)

						v8.Parent = parent2
					else
						local text2

						if props.IsPreview and props.IsPreview:get() then
							text2 = string.format("<default>%s</default>", text)
						else
							text2 = string.format("<%s>%s</%s>", item:lower(), text, item:lower())
						end

						v8 = RichText({
							Position = position,
							Size = data.Size or UDim2.fromScale(1, 0.05),
							AnchorPoint = props.Flat and Vector2.new(0.5, 0) or Vector2.new(0.5, 0.5),
							Animated = false,
							Text = text2
						})

						v8.Parent = parent2
					end
				end

				local cframe = CFrame.new()

				if model then
					local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")

					if humanoidRootPart then
						cframe = humanoidRootPart.CFrame
					end
				end

				v11:set(cframe)

				if data2 then
					local v17 = kind == "Towers" and 1 or 2

					if data2.ShadowRadius then
						v17 = data2.ShadowRadius
					end

					v12:set(v17)
					v14 = CFrame.new(data2.Offset or Vector3.new(0, 0, 0)) * (data2.Rotation or CFrame.new(0, 0, 0))
				end

				if model then
					local heightOffset = model:FindFirstChild("HeightOffset", true)

					if heightOffset then
						v15 = heightOffset.WorldCFrame
					elseif model:IsA("Model") then
						local primaryPart = model.PrimaryPart
						local humanoid = model:FindFirstChildOfClass("Humanoid")

						if kind == "Crates" and primaryPart then
							v15 = CFrame.new(0, -primaryPart.Size.Y / 2, 0)
						elseif humanoid and primaryPart then
							local v17 = 0.5 * primaryPart.Size.Y + humanoid.HipHeight

							v15 = CFrame.new(primaryPart and primaryPart.Position or Vector3.new(0, 0, 0)) * CFrame.new(0, -v17, 0)
						end
					end
				end

				v5 = model

				v9 = preview2
				cframe2:set(v15)

				if viewport then
					if model and visible:get() then
						viewport:SetModel(model, v14)
					else
						viewport:SetOffset(v14)
					end
				end

				stepCamera(model, kind, nil, cframe, cameraOffset:get(false)) -- inferred equivalent call

				if data2 and (item ~= "Pursuit" or not pauseAnimation or dynamic) then
					v6 = getAnimation(kind, item, data2, model, pauseAnimation, dynamic)
				end

				if model then
					v13:Fire()
				end
			elseif model then
				model:Destroy()
			end
		end):catch(warn)
	end))

	tbl.insert(v4, Binder(visible, function(p)
		if not v5 then
			return
		end

		if p then
			viewport:SetModel(v5)
		else
			viewport:SetModel()
		end
	end))

	v13:Connect(function()
		if isPlaying or props.IgnoreAnimation then
			return
		end

		isPlaying = true
		local position = position2:get() or UDim2.fromScale(0, 0)
		clone.Position = UDim2.new(position.X.Scale, position.X.Offset, position.Y.Scale, position.Y.Offset + 50)
		clone.ImageTransparency = 1

		TweenService:Create(clone, tweenInfo2, { ImageTransparency = 0 }):Play()

		TweenService:Create(clone, tweenInfo, { Position = position }):Play()

		task.delay(0.3, function()
			isPlaying = false
		end)
	end)

	return parent2
end