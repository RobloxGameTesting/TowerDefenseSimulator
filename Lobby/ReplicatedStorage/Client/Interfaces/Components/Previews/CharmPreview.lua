game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local ui = ReplicatedStorage.Shared.UI
local Modules = ReplicatedStorage.Shared.Modules

local React = require(ui.React)
local NewTotems = require(Modules.Asset.Handlers.NewTotems)
require(ui.ItemPresentations)
require(Modules.Upgrades)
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

local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)

local nameSet = {}
local color = Color3.fromRGB(30, 30, 30)

local function useCharmModel(p)
	local name = p.name
	local ref = p.ref

	local v = useRef()
	local v2 = useRef()
	local v3 = useRef(CFrame.new())

	local state, setState = useState()
	local state2, setState2 = useState(true)

	useEffect(function()
		setState2(true)

		if not ref.current then
			return
		end

		local lastTime = tick()
		local clone = nil

		v.current = lastTime
		v3.current = CFrame.new()

		local thread = task.spawn(function()
			local v4 = nameSet[name] ~= nil

			if not nameSet[name] then
				nameSet[name] = true
			end

			local newTotems = NewTotems(name)
			local model = newTotems and newTotems.Model

			local v5 = tick() - lastTime

			if not v4 and v5 < 0.5 then
				task.wait(0.5 - v5)
			end

			if v.current ~= lastTime then
				return
			end

			if not model then
				setState2(false)
				return
			end

			local boundingBox = model:GetBoundingBox()
			local pivotOffset = model.PrimaryPart and model.PrimaryPart.PivotOffset
				or model.WorldPivot:ToObjectSpace(boundingBox)

			clone = model:Clone()

			if clone.PrimaryPart then
				clone.PrimaryPart.PivotOffset = clone.PrimaryPart.CFrame:ToObjectSpace(boundingBox)
			else
				clone.WorldPivot = boundingBox
			end

			clone.Parent = ref.current

			clone:PivotTo(CFrame.new())
			clone:SetAttribute("BaseOffset", clone:GetPivot())

			v2.current = pivotOffset

			setState(clone)
			setState2(false)
		end)

		return function()
			v.current = nil
			v2.current = nil

			if thread then
				task.cancel(thread)
				thread = nil
			end

			if clone then
				clone:Destroy()
				clone = nil
			end

			setState(nil)
		end
	end, { name, ref })

	return state2, state, v2, v3
end

local function CharmPreview(props)
	local name = props.name
	local preview = props.preview

	local shadow = props.shadow ~= false
	local flat = props.flat ~= false
	local playing = props.playing ~= false

	local cameraOffset = props.cameraOffset or CFrame.new()
	local modelTransformBinding = props.modelTransformBinding or useBinding(CFrame.new())

	local ref = useRef()
	local v = useRef()

	local v2, v3, cframe, v4 = useCharmModel({ name = name, ref = ref })

	useEffect(function()
		if not (ref.current and v3) then
			return
		end

		local lastTime = tick()
		local baseOffset = v3:GetAttribute("BaseOffset") or v3:GetPivot()

		if playing then
			local heartbeatConnection = RunService.Heartbeat:Connect(function()
				local value = modelTransformBinding:getValue()
				local v5 = tick() - lastTime

				v3:PivotTo(baseOffset * CFrame.Angles(0, 0.2617993877991494 * v5, 0) * value)
			end)

			return function()
				heartbeatConnection:Disconnect()
			end
		end

		v3:PivotTo(baseOffset)
	end, { ref, v3, playing })

	useReactBindings(function(p)
		if v3 and v3:GetAttribute("BaseOffset") then
			v3:PivotTo(v3:GetAttribute("BaseOffset") * p)
		end
	end, { modelTransformBinding }, { v3 })

	return createElement("ViewportFrame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.new(0.5, 0, 0.5, 0),
		Size = props.Size or UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex or 1,
		BackgroundColor3 = Color3.fromRGB(31, 31, 31),
		Visible = props.Visible,
		Ambient = props.Ambient or Color3.fromRGB(200, 200, 200),
		LightColor = props.LightColor or preview and color or Color3.fromRGB(140, 140, 140),
		ImageColor3 = props.ImageColor3 or preview and color or Color3.fromRGB(255, 255, 255),
		ImageTransparency = props.ImageTransparency or 0,
		CurrentCamera = v,
		BackgroundTransparency = 1,
		ClipsDescendants = props.ClipsDescendants,
		ref = ref
	}, {
		children = createElement(Fragment, nil, props.children),
		camera = createElement("Camera", {
			FieldOfView = flat and 10 or 58,
			CFrame = joinBindings({}):map(function(_)
				return v4.current * cameraOffset * (flat and CFrame.new(0, 2, 25) or CFrame.new(0, 0, 4.5)) * CFrame.Angles(-0.08726646259971647, 0, 0)
			end),
			ref = v
		}),
		loader = v2 and createElement(Loader, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(100, 100),
			BackgroundTransparency = 1,
			Visible = true
		}),
		preview = preview and createElement("TextLabel", {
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
		}),
		shadow = shadow and v3 and createElement("Part", {
			Anchored = true,
			BottomSurface = Enum.SurfaceType.Smooth,
			CFrame = cframe,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			EnableFluidForces = false,
			Size = Vector3.new(4, 0.001, 4),
			TopSurface = Enum.SurfaceType.Smooth,
			Transparency = 1
		}, {
			decal = createElement("Decal", {
				Face = Enum.NormalId.Top,
				Texture = "rbxassetid://10382196373",
				Transparency = 0.4
			})
		})
	})
end

return memo(CharmPreview)