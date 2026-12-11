local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommunicationConfig = require(ReplicatedStorage.Shared.Data.CommunicationConfig)
local React = require(ReplicatedStorage.Packages.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createBinding = React.createBinding
local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useRef = React.useRef
local useSpring = ReactFlow.useSpring

local Ping = CommunicationConfig.Ping
local FallbackImage = Ping.FallbackImage
local FallbackRadius = Ping.FallbackRadius
local FallbackColor = Ping.FallbackColor
local Height = Ping.Height

local function getImage(imageId) -- 1 equivalent call inferred from this helper
	local selected = imageId or FallbackImage

	if typeof(selected) == "number" then
		return `rbxassetid://{selected}`
	end

	if string.find(selected, "^rbx") then
		return selected
	end

	return `rbxassetid://{selected}`
end

local function SuggestionPing(props)
	local v = useRef(nil)
	local v2 = useRef(nil)
	local color = props.color or FallbackColor
	local v3 = math.max(props.radius or FallbackRadius, 0) * 2

	local binding, v4 = createBinding(props.endTimestamp - workspace:GetServerTimeNow())

	local v5, v6 = useSpring({ start = 0, target = 0, speed = 20, damper = 0.35 })

	local v7, v8 = useSpring({ start = 3, target = 0, speed = 20, damper = 0.35 })

	local v9, v10 = useSpring({ start = 0.01, target = 0, speed = 20, damper = 0.35 })

	useEffect(function()
		v6({ target = 1 })

		v8({ force = -100 })

		v10({ target = 1 })
	end, {})

	useEffect(function()
		local thread = task.spawn(function()
			while binding:getValue() > 0 do
				task.wait(0.1)

				local v11 = math.max(props.endTimestamp - workspace:GetServerTimeNow(), 0)
				local v12

				if v11 > 1 then
					v12 = math.round(v11)
				else
					v12 = math.round(v11 * 10) / 10
				end

				v4(v12)
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, { props.endTimestamp })

	return createElement("Part", {
		Size = v9:map(function(p: number)
			return (Vector3.new(v3 * p, 0.1, v3 * p))
		end),
		Anchored = true,
		Position = props.position,
		AudioCanCollide = false,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Transparency = 1
	}, {
		SurfaceGui = createElement("SurfaceGui", { Face = Enum.NormalId.Top, Brightness = 5 }, {
			Image = createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://92386711394241",
				ImageColor3 = color,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ImageTransparency = 0.5
			})
		}),
		RootAtt = createElement("Attachment", { ref = v }, {
			TopNode = createElement("Attachment", {
				Position = v7:map(function(p: number)
					return (Vector3.new(0, Height + p, 0))
				end),
				ref = v2
			}, {
				BillboardGui = createElement("BillboardGui", {
					Active = true,
					AlwaysOnTop = true,
					Size = v9:map(function(p: number)
						return UDim2.fromScale(p * 6, p * 6)
					end),
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				}, {
					SubHeader = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Medium,
							Enum.FontStyle.Normal
						),
						Position = UDim2.fromScale(0.5, 0.525),
						Size = UDim2.fromScale(0.7, 0.1),
						Text = binding:map(function(p)
							return props.requesterName .. " - " .. tostring(p) .. "s"
						end),
						TextColor3 = color,
						TextScaled = true,
						ZIndex = 2
					}, {
						UIStroke = createElement("UIStroke", {
							Color = Color3.fromRGB(43, 43, 43),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Thickness = 0.1
						})
					}),
					Header = createElement("TextLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.ExtraBold,
							Enum.FontStyle.Normal
						),
						Position = UDim2.fromScale(0.5, 0.375),
						Size = UDim2.fromScale(0.8, 0.2),
						Text = props.header,
						TextColor3 = Color3.new(1, 1, 1),
						TextScaled = true,
						ZIndex = 2
					}, {
						UIStroke = createElement("UIStroke", {
							Color = Color3.fromRGB(43, 43, 43),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Thickness = 0.1
						})
					}),
					ImageLabel = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Image = getImage(props.imageId), -- inferred equivalent call
						Position = UDim2.fromScale(0.5, 0.25),
						Size = UDim2.fromScale(0.5, 0.5)
					}, {
						UIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
					})
				})
			}),
			Beam = createElement("Beam", {
				Attachment0 = v,
				Attachment1 = v2,
				FaceCamera = true,
				LightEmission = 1,
				Color = ColorSequence.new(color),
				Segments = 1,
				Texture = "rbxassetid://82101317617559",
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.25),
					NumberSequenceKeypoint.new(0.7, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Width0 = v5:map(function(p: number)
					return p * 0.05
				end),
				Width1 = v5:map(function(p: number)
					return p * 2
				end)
			})
		})
	})
end

return memo(SuggestionPing)