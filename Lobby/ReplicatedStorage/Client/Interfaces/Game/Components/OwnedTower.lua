local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Scheduler = require(ReplicatedStorage.Shared.Modules.Scheduler)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef

local SharedGameConstants = require(ReplicatedStorage.Shared.Modules.SharedGameConstants)

local v = {}

local function calculateRange(p: number, p2: number) -- 1 equivalent call inferred from this helper
	return p * p2
end

local function Boundary(p)
	local boundary = p.Boundary
	local pixelsPerStud = p.PixelsPerStud or 32

	return createElement("SurfaceGui", {
		Brightness = 4,
		PixelsPerStud = pixelsPerStud,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		Face = Enum.NormalId.Top,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, {
		frame = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 132, 198),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = boundary:map(function(p2)
				return UDim2.fromOffset(p2, p2)
			end)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(0, 132, 198),
				Thickness = 4
			})
		})
	})
end

local v2 = {}

Scheduler.add("OwnedTowerRings", RunService.Heartbeat, function()
	local currents = {}
	local cframes = {}
	local flag = false

	for k, part in pairs(v) do
		local current = k.current

		if current then
			local v3

			if part:IsA("BasePart") then
				v3 = part.Position
			else
				v3 = part.WorldPosition
			end

			local targetY = current:GetAttribute("TargetY") or v3.Y
			local vector3 = Vector3.new(v3.X, targetY + 0.2, v3.Z)
			local vector = v2[k]

			if not (vector and vector:FuzzyEq(vector3, 0.001)) then
				table.insert(currents, current)
				table.insert(cframes, CFrame.new(vector3))
				flag = true
			end
		else
			v[k] = nil
			v2[k] = nil
		end
	end

	if flag then
		workspace:BulkMoveTo(currents, cframes, Enum.BulkMoveMode.FireCFrameChanged)
	end
end)

return function(props)
	local target = props.Target

	if target then
		assert(
			typeof(target) == "Instance" and target:IsA("BasePart") or target:IsA("Attachment"),
			"Target part must be a BasePart or Attachment"
		)
	end

	local v3 = props.Enabled ~= nil and not props.Enabled and 0
		or props.Boundary
		or SharedGameConstants.DEFAULT_BOUNDARY_SIZE

	local v4, v5 = useSpring(0, 0.6, 30, true)
	local mapped = v4:map(function(p)
		return calculateRange(p, 32) -- inferred equivalent call
	end)

	local state, setState = React.useState(false)

	React.useEffect(function()
		local targetModel = target and target:FindFirstAncestorWhichIsA("Model")
		local flyingChangedConnection

		if targetModel then
			flyingChangedConnection = targetModel:GetAttributeChangedSignal("Flying"):Connect(function()
				if targetModel:GetAttribute("Flying") then
					setState(true)
				else
					setState(false)
				end
			end)

			if targetModel:GetAttribute("Flying") then
				setState(true)
			else
				setState(false)
			end
		else
			flyingChangedConnection = nil
		end

		return function()
			if flyingChangedConnection then
				flyingChangedConnection:Disconnect()
			end
		end
	end, { target })

	React.useEffect(function()
		v5(v3)
	end, { v3 })

	local ref = useRef(nil)
	v[ref] = target

	local v6 = {}

	if target then
		v6.boundary = createElement(Boundary, { Boundary = mapped, PixelsPerStud = 32 })
	end

	React.useEffect(function()
		return function()
			v[ref] = nil
			v2[ref] = nil
		end
	end, {})

	local ownCircle = {
		Name = "OwnCircle",
		Anchored = true,
		BrickColor = BrickColor.new("Institutional white"),
		CFrame = 0,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Massless = true,
		Color = 0,
		Material = 0,
		Size = 0,
		Transparency = 1,
		ref = 0
	}
	local cframe

	if target then
		if target:IsA("BasePart") then
			cframe = target.CFrame
		else
			cframe = target.WorldCFrame
		end
	end

	ownCircle.CFrame = cframe

	ownCircle.Color = Color3.fromRGB(255, 255, 255)
	ownCircle.Material = Enum.Material.Glass
	ownCircle.Size = Vector3.new(state and 0 or v3, 0.001, state and 0 or v3)

	ownCircle.ref = ref
	return createElement("Part", ownCircle, v6)
end