game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components
local ui = ReplicatedStorage.Shared.UI
local Modules = ReplicatedStorage.Shared.Modules

local isRunning = RunService:IsRunning()
RunService:IsStudio()

local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local Towers = Icons.Towers
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(Modules.Network)
local React = require(ui.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Troops = require(Modules.Asset.Handlers.Troops)
local TroopsModel = require(Modules.Asset.Handlers.TroopsModel)
local ItemPresentations = require(ui.ItemPresentations)
local Upgrades = require(Modules.Upgrades)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local useReactBindings = require(Hooks.useReactBindings)

local createElement = React.createElement
local useBinding = React.useBinding
local useState = React.useState
local useEffect = React.useEffect
local joinBindings = React.joinBindings
local useRef = React.useRef
local useMemo = React.useMemo
local memo = React.memo

local Fragment = React.Fragment

local ImageLabel = require(Components.ImageLabel)
local Loader = require(Components.Loader)

local v = {}
local color = Color3.fromRGB(30, 30, 30)

local function useTowerModel(data)
	local flat = data.flat
	local tower = data.tower
	local skin = data.skin
	local level = data.level
	local path = data.path
	local ref = data.ref

	local v2 = useRef()
	local v3 = useRef()
	local v4 = useRef(CFrame.new())

	local state, setState = useState()
	local state2, setState2 = useState(true)

	useEffect(function()
		if RunService:IsRunning() then
			Network.Channel("Streaming"):FireServer("SelectTower", tower, skin)
		end
	end, { tower, skin })

	useEffect(function()
		setState2(true)

		if not ref.current then
			return
		end

		local lastTime = tick()
		local model = nil

		v2.current = lastTime
		v4.current = CFrame.new()

		local thread = task.spawn(function()
			if not v[tower] then
				v[tower] = {}
			end

			local v5 = v[tower][skin] ~= nil
			v[tower][skin] = true

			local troops = Troops(tower)
			local troopsModel = TroopsModel(tower, skin)

			local v6 = tick() - lastTime

			if not v5 and v6 < 0.5 then
				task.wait(0.5 - v6)
			end

			if v2.current ~= lastTime then
				return
			end

			if not (troops and troopsModel) then
				setState2(false)
				return
			end

			local itemPresentations = ItemPresentations("Towers", tower)
			local v7 = {
				Offset = troops.Properties.Preview.TowerOffset or Vector3.new(0, 0, 0),
				Rotation = troops.Properties.Preview.TowerRotation or CFrame.new()
			}

			model = troopsModel:Clone()
			model:SetAttribute("Preview", true)

			if data.inventory then
				model:SetAttribute("Preview", nil)
			end

			model:SetAttribute("Level", 0)
			model.Parent = ref.current

			if level then
				local v8 = {
					Name = tower,
					Path = path or 1,
					Model = model,
					_jointData = {},
					FireAnim = {
						IsPlaying = true,
						Play = function() end,
						Stop = function() end
					},
					CreateProjectile = function() end,
					CreateVisualizer = function() end
				}

				for i = 1, level do
					if model:FindFirstChild("UpgradesModule") then
						Upgrades.upgrade(v8, i, "tower")
					elseif troops.Upgrades then
						local upgrade = troops.Upgrades[i]

						if upgrade then
							upgrade(model, model.Upgrades:FindFirstChild(i), v8)
						end
					end
				end

				model:SetAttribute("Level", level)
			end

			if itemPresentations and itemPresentations.Init then
				local success, result = pcall(function()
					local v8 = itemPresentations.Init(model, v7, flat, path)

					if v8 then
						v8.Parent = ref.current
						model = v8
					end
				end)

				if not success then
					warn(`Error Applying init Presentation for "{tower}" "{skin}":\n\n{result}`)
				end
			end

			model:SetAttribute("BaseOffset", CFrame.new(v7.Offset) * v7.Rotation)
			model:PivotTo(model:GetAttribute("BaseOffset"))

			v4.current = CFrame.new(v7.Offset) * v7.Rotation

			local current = nil
			local heightOffset = model:FindFirstChild("HeightOffset", true)

			if heightOffset then
				current = heightOffset.WorldCFrame
			elseif model:IsA("Model") then
				local primaryPart = model.PrimaryPart
				local humanoid = model:FindFirstChildOfClass("Humanoid")

				if humanoid and primaryPart then
					current = CFrame.new(primaryPart and primaryPart.Position or Vector3.new(0, 0, 0)) * CFrame.new(
						0,
						-(0.5 * primaryPart.Size.Y) + humanoid.HipHeight,
						0
					)
				end
			end

			v3.current = current

			setState(model)
			setState2(false)
		end)

		return function()
			v2.current = nil
			v3.current = nil

			if thread then
				task.cancel(thread)
				thread = nil
			end

			if model then
				model:Destroy()
				model = nil
			end

			setState(nil)
		end
	end, { tower, skin, level, path, ref })

	return state2, state, v3, v4
end

local v2 = memo(function(props)
	local tower = props.tower
	local skin = props.skin or "Default"
	local level = props.level or 0
	local path = props.path

	local pause = props.pause == true
	local preview = props.preview == true
	local shadow = props.shadow ~= false
	local shadowRadius = props.shadowRadius or 1
	local worldModel = props.worldModel ~= false
	local animate = props.animate ~= false
	local animationName = props.animationName or "Idle"

	local flat = props.flat == true
	local cameraOffset = props.cameraOffset or CFrame.new()
	local modelTransformBinding = props.modelTransformBinding or useBinding(CFrame.new())

	local v2 = useRef()

	local v3 = useMemo(function()
		return Instance.new("CFrameValue")
	end, {})

	local v4 = React.useCallback(function(p)
		spr.target(v3, 0.6, 5, { Value = CFrame.Angles(0, p.target, 0) })
	end, {})

	local v5, v6 = ReactFlow.useSpring({ target = 1, start = 1, speed = 35, damper = 0.6 })

	local ref = useRef()
	local ref2 = useRef()

	local v7 = useMemo(function()
		return tick()
	end, {})

	local v8, v9, cframe, v10 = useTowerModel({
		flat = flat,
		tower = tower,
		skin = skin,
		level = level,
		path = path,
		shadow = shadow,
		ref = worldModel and ref2 or ref,
		inventory = props.inventory or false
	})

	useEffect(function()
		return function()
			v3:Destroy()
		end
	end, {})

	useEffect(function()
		local function update(value)
			if v2.current and v10.current then
				v2.current.CFrame = value.Rotation * cameraOffset * (flat and CFrame.new(0, 2, 25) or CFrame.new(0, 0, 4.5)) * CFrame.Angles(-0.08726646259971647, 0, 0)
			end
		end

		local changedConnection = v3.Changed:Connect(update)
		update(v3.Value)

		return function()
			changedConnection:Disconnect()
		end
	end, { v2, v10 })

	useEffect(function()
		if not ((worldModel and ref2 or ref).current and (v9 and worldModel and animate)) then
			return
		end

		local animation = nil

		local animations = v9:FindFirstChild("Animations")
		local animation2 = animations and animations:FindFirstChild(animationName)
		local animationController = v9:FindFirstChild("AnimationController") or v9:FindFirstChildOfClass("Humanoid")

		local success, result = pcall(function()
			local itemPresentations = ItemPresentations("Towers", tower)

			if itemPresentations and itemPresentations.Animation then
				animation = itemPresentations.Animation(v9)
			end
		end)

		if not success then
			warn(`Error Applying animation Presentation for "{tower}" "{skin}":\n\n{result}`)
		end

		local v11

		if props.path and props.path > 0 then
			v11 = string.char(96 + props.path)
		end

		if not animation and animation2 and animationController then
			if animation2:IsA("Animation") then
				animation = animation2
			else
				for i = 0, level do
					local child = v11 and animation2:FindFirstChild(`{i}{v11}`)
					local child2 = animation2:FindFirstChild((tostring(i)))
					animation = child or child2 or animation
				end

				if not animation then
					animation = animation2:GetChildren()[1]
				end

				if animation and not animation:IsA("Animation") then
					animation = animation:GetChildren()[1]
				end
			end
		end

		if animationController and animation then
			local animator = animationController:FindFirstChildOfClass("Animator")

			if not animator then
				animator = Instance.new("Animator")
				animator.Name = "Animator"
				animator.Parent = animationController
			end

			for _, v12 in animator:GetPlayingAnimationTracks() do
				v12:Stop()
			end

			pcall(function()
				local track = animator:LoadAnimation(animation)
				track.Looped = true
				track:Play(0)
				track.TimePosition = (tick() - v7) % track.Length

				if pause then
					track:AdjustSpeed(0)
				end
			end)

			if not isRunning and v9:IsDescendantOf(game) then
				local guid = HttpService:GenerateGUID()

				RunService:BindToRenderStep(guid, 1, function(p)
					animator:StepAnimations(p)
				end)

				return function()
					RunService:UnbindFromRenderStep(guid)
				end
			end
		end
	end, {
		ref,
		ref2,
		worldModel,
		v9,
		level,
		animate,
		pause,
		props.path,
		animationName
	})

	useReactBindings(function(p)
		if v9 and v9:GetAttribute("BaseOffset") then
			v9:PivotTo(v9:GetAttribute("BaseOffset") * p)
		end
	end, { modelTransformBinding }, { v9 })

	local state, setState = useState(false)
	local v11 = useRef(Vector2.zero)

	useEffect(function()
		local v12 = Maid.new()

		if state then
			v6({ target = 0.9 })

			local flag = true

			v12:Mark(RunService.Heartbeat:Connect(function()
				local UserInputService = game:GetService("UserInputService")
				local v13 = (UserInputService:GetMouseLocation() - v11.current).X / 300 * 3.141592653589793

				if flag then
					flag = false

					v4({ start = v13, target = v13 })
				end

				v4({ target = v13 })
			end))
		else
			v6({ target = 1 })

			v12:Mark(task.delay(1, function()
				v4({ target = 0 })
			end))
		end

		return function()
			v12:Sweep()
		end
	end, { state })

	local v12 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Visible = props.Visible,
		Ambient = props.Ambient or Color3.fromRGB(200, 200, 200),
		LightColor = props.LightColor or preview and color or Color3.fromRGB(140, 140, 140),
		ImageColor3 = props.ImageColor3 or preview and color or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.ImageTransparency or 0,
		CurrentCamera = v2,
		ZIndex = props.ZIndex or 1,
		BackgroundTransparency = 1,
		ClipsDescendants = props.ClipsDescendants,
		ref = ref
	}

	local children = {
		UIScale = createElement("UIScale", {
			Scale = v5:map(function(p)
				return p
			end)
		}),
		movementFrame = 0,
		camera = 0,
		children = 0,
		loader = 0,
		preview = 0,
		shadow = 0,
		worldModel = 0
	}

	local movementFrame = props.controllable

	if movementFrame then
		movementFrame = createElement("ImageButton", {
			Active = true,
			Size = UDim2.fromScale(1, 0.8),
			BackgroundTransparency = 1,
			ZIndex = -1,
			[React.Event.InputBegan] = function(_, p)
				if not props.controllable then
					return
				end

				if p.UserInputType == Enum.UserInputType.MouseButton1 then
					local UserInputService = game:GetService("UserInputService")
					v11.current = UserInputService:GetMouseLocation()
					setState(true)
				end
			end,
			[React.Event.InputEnded] = function(_, p)
				if not props.controllable then
					return
				end

				if p.UserInputType == Enum.UserInputType.MouseButton1 then
					setState(false)
				end
			end
		})
	end

	children.movementFrame = movementFrame

	children.camera = createElement("Camera", {
		FieldOfView = flat and 10 or 58,
		ref = v2
	})

	children.children = createElement(Fragment, nil, props.children)

	children.loader = v8 and createElement(Loader, {
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(100, 100),
		BackgroundTransparency = 1,
		Visible = true
	})

	children.preview = preview and createElement("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		FontFace = Font.new(
			"rbxasset://fonts/families/SourceSansPro.json",
			Enum.FontWeight.SemiBold,
			Enum.FontStyle.Normal
		),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.6, 0.08),
		Text = "PREVIEW",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextStrokeTransparency = 0,
		TextWrapped = true
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 4 }),
		uIStroke = createElement("UIStroke", {
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 2,
			Transparency = 0.4
		})
	})

	children.shadow = shadow and v9 and createElement("Part", {
		Anchored = true,
		BottomSurface = Enum.SurfaceType.Smooth,
		CFrame = cframe,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		EnableFluidForces = false,
		Size = Vector3.new(4 * shadowRadius, 0.001, 4 * shadowRadius),
		TopSurface = Enum.SurfaceType.Smooth,
		Transparency = 1
	}, {
		decal = createElement("Decal", {
			Face = Enum.NormalId.Top,
			Texture = "rbxassetid://10382196373",
			Transparency = 0.4
		})
	})

	children.worldModel = worldModel and createElement("WorldModel", { ref = ref2 })
	return createElement("ViewportFrame", v12, children)
end)

local v3 = memo(function(props)
	local tower = props.tower
	local skin = props.skin or "Default"

	local v3 = useMemo(function()
		if tower then
			return Troops(tower)
		end
	end, { tower })

	local v4 = Towers[tower] and Towers[tower][skin]

	if not v4 and v3 and not v4 then
		local v5 = v3.Properties.SkinData and v3.Properties.SkinData[skin]
		v4 = v5 and v5.Icon or v3.Properties.Preview.Icon
	end

	return createElement(ImageLabel, {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Visible = props.Visible,
		Image = v4 or "",
		ImageColor3 = props.ImageColor3 or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.ImageTransparency or 0,
		ScaleType = props.ScaleType or Enum.ScaleType.Fit,
		BackgroundTransparency = 1,
		ClipsDescendants = props.ClipsDescendants,
		ZIndex = props.ZIndex or 1,
		imageLoading = v4 == nil
	}, {
		children = createElement(Fragment, nil, props.children or {})
	})
end, function(data, data2): boolean
	if
		data.tower == data2.tower
		and data.skin == data2.skin
		and data.Size == data2.Size
		and data.Visible == data2.Visible
		and data.ImageColor3 == data2.ImageColor3
		and data.ImageTransparency == data2.ImageTransparency
		and data.ScaleType == data2.ScaleType
		and data.BackgroundTransparency == data2.BackgroundTransparency
		and data.ClipsDescendants == data2.ClipsDescendants
		and data.ZIndex == data2.ZIndex
	then
		return data.imageLoading == data2.imageLoading
	end

	return false
end)

local function TowerPreview(p)
	local icon = p.icon ~= false

	return createElement(icon and v3 or v2, p, p.children or {})
end

return memo(TowerPreview)