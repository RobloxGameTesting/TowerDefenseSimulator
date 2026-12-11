local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local createElement = React.createElement
local useRef = React.useRef
local useState = React.useState

local function getFigure8Points()
	local function calculatePoint(p) -- 5 equivalent calls inferred from this helper
		return math.cos(p) * 10 / (math.sin(p) ^ 2 + 1), math.sin(p) * 15 * math.cos(p) / (math.sin(p) ^ 2 + 1)
	end

	local function calculateTangent(p)
		local point, v = calculatePoint(p) -- inferred equivalent call
		local point2, v2 = calculatePoint(p + 0.0001) -- inferred equivalent call
		local v3 = point2 - point
		local v4 = v2 - v
		local v5 = math.sqrt(v3 * v3 + v4 * v4)
		return v3 / v5, v4 / v5
	end

	local figure8Points = {}

	for i = 0, 46 do
		local v = i * 0.13368479376977843
		local point, v2 = calculatePoint(v) -- inferred equivalent call
		local point2, v3 = calculatePoint(v) -- inferred equivalent call
		local point3, v4 = calculatePoint(v + 0.0001) -- inferred equivalent call
		local v5 = point3 - point2
		local v6 = v4 - v3
		local v7 = math.sqrt(v5 * v5 + v6 * v6)
		local v8 = v5 / v7
		table.insert(figure8Points, { point, v2, (math.atan2(v6 / v7, v8)) })
	end

	return figure8Points
end

local function getCirclePoints(radius: number)
	local v = math.floor(6.283185307179586 * radius * 0.5)
	local v2 = 6.283185307179586 / v
	local circlePoints = {}

	for i = 0, v - 1 do
		local v3 = i * v2

		local v4 = radius * math.cos(v3)
		local v5 = radius * math.sin(v3)

		table.insert(circlePoints, { v4, v5, math.atan2(v4, v5) + 1.5707963267948966 })
	end

	return circlePoints
end

local function RadiusPoint(props)
	local offset = props.Offset
	local rotation = props.Rotation or CFrame.new()

	local v = useRef()

	return createElement("Part", {
		Anchored = false,
		Transparency = 0,
		BrickColor = BrickColor.new("Institutional white"),
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Massless = true,
		Material = Enum.Material.SmoothPlastic,
		Color = Color3.new(1, 1, 1),
		Size = Vector3.new(0.8, 0, 0.2),
		ref = v
	}, {
		mesh = createElement("SpecialMesh", {
			MeshType = Enum.MeshType.FileMesh,
			MeshId = "rbxassetid://17118103950",
			Scale = Vector3.new(0.8, 0, 0.2)
		}),
		weld = createElement("Weld", {
			Part0 = props.Ref,
			Part1 = v,
			C0 = CFrame.Angles(1.5707963267948966, 0, 0) * offset * CFrame.Angles(-1.5707963267948966, 0, 0),
			C1 = rotation
		}),
		children = React.createElement(React.Fragment, {}, props.children or {})
	})
end

local function FigureEightPath(p)
	local ref = p.Ref
	local figure8Points = getFigure8Points()
	local children = {}

	for k, figure8Point in figure8Points do
		local v = figure8Point[1]
		local v2 = figure8Point[2]
		local v3 = figure8Point[3]

		children[`point{k}`] = createElement(
			RadiusPoint,
			{ Offset = CFrame.new(v, v2, 0), Rotation = CFrame.Angles(0, v3, 0), Ref = ref },
			{}
		)
	end

	return React.createElement(React.Fragment, {}, children)
end

local function CirclePath(p)
	local ref = p.Ref
	local children = {}

	for k, v in getCirclePoints(p.Radius) do
		local v2 = v[1]
		local v3 = v[2]
		local v4 = v[3]

		children[`point{k}`] = createElement(RadiusPoint, {
			Offset = CFrame.new(v3, v2, 0),
			Rotation = CFrame.Angles(0, v4, 0),
			Ref = ref
		})
	end

	return React.createElement(React.Fragment, {}, children)
end

return {
	HideDefaultRing = true,
	Render = function(props)
		local mapped = props.FlightRange:map(function(p)
			return if p < 0.01 then 20 else p
		end)

		local target = props.Target
		local parent = target and target.Parent
		local v = useTagReplicatorInstance(parent, "TowerReplicator", "Tower")

		local rangeRef = props.RangeRef
		local state, setState = useState(mapped:getValue())

		local v2 = useReplicatedState(v, "CurrentMode") == "Figure8"

		useReactBindings(function(p)
			if mapped ~= p then
				setState(p)
			end
		end, { mapped }, { state })

		return createElement("Model", {}, {
			highlight = createElement("Highlight", {
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				FillTransparency = 0,
				FillColor = Color3.fromRGB(114, 179, 223),
				OutlineTransparency = 0,
				OutlineColor = Color3.new(1, 1, 1)
			}),
			figureEight = v2 and createElement(FigureEightPath, { Ref = rangeRef }),
			circle = not v2 and createElement(CirclePath, {
				Radius = state / 2,
				Ref = rangeRef
			})
		})
	end
}