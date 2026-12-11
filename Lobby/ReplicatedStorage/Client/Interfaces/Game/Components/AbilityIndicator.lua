local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local function useCharacterRoot() -- 1 equivalent call inferred from this helper
	local state, setState = useState(nil)

	useEffect(function()
		local function onCharacterAdded(instance)
			if instance then
				setState(instance:FindFirstChild("HumanoidRootPart") or instance:WaitForChild("HumanoidRootPart", 5))
			else
				setState(nil)
			end
		end

		local characterAddedConnection = Players.LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
		task.spawn(onCharacterAdded, Players.LocalPlayer.Character)

		return function()
			characterAddedConnection:Disconnect()
		end
	end, {})

	return state
end

return function(props)
	local icon = props.Icon
	local model = props.Target
	local enabled
	local part = useCharacterRoot() -- inferred equivalent call

	if part == nil or model == nil then
		enabled = false
	else
		enabled = props.Visible ~= false
	end

	local v = useRef()
	local ref = useRef()
	local ref2 = useRef()

	local v2 = useRef()
	local ref3 = useRef()
	local ref4 = useRef()

	if model and model:IsA("Model") then
		model = model.PrimaryPart
	end

	useEffect(function()
		local current = v.current
		local current2 = ref2.current
		local current3 = v2.current
		local current4 = ref4.current

		if not (current3 and current and current2 and current4) then
			return
		end

		if not enabled then
			current4.Part1 = nil
			current2.Part1 = nil
		end

		current4.Part1 = model
		current2.Part1 = part
	end, { model, part, enabled })

	return createElement("Folder", { Name = "AbilityIndicator" }, {
		from = createElement("Part", {
			BottomSurface = Enum.SurfaceType.Smooth,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Anchored = part == nil,
			Size = Vector3.new(1, 1, 1),
			TopSurface = Enum.SurfaceType.Smooth,
			Transparency = 1,
			ref = v
		}, {
			attachment = createElement("Attachment", { CFrame = CFrame.new(), ref = ref }, {
				beam = createElement("Beam", {
					Enabled = enabled,
					FaceCamera = true,
					LightEmission = 0.5,
					Segments = 1,
					Texture = "rbxassetid://142506854",
					TextureLength = 2.25,
					TextureMode = Enum.TextureMode.Static,
					TextureSpeed = 2,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 0)
					}),
					Width0 = 3,
					Width1 = 3,
					Attachment0 = ref.current,
					Attachment1 = ref3.current
				})
			}),
			weldConstraint = createElement("Weld", { Part0 = v, ref = ref2 })
		}),
		to = createElement("Part", {
			BottomSurface = Enum.SurfaceType.Smooth,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Size = Vector3.new(1, 1, 1),
			TopSurface = Enum.SurfaceType.Smooth,
			Anchored = model == nil,
			Transparency = 1,
			ref = v2
		}, {
			attachment1 = createElement("Attachment", { CFrame = CFrame.new(), ref = ref3 }, {
				billboardGui = createElement("BillboardGui", {
					Active = true,
					AlwaysOnTop = true,
					Enabled = enabled,
					ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					Size = UDim2.fromScale(2, 2)
				}, {
					bounding = createElement("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.5),
						Rotation = 45,
						Size = UDim2.fromScale(1, 1),
						ZIndex = 5
					}, {
						uIStroke = createElement("UIStroke", {
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.fromRGB(255, 255, 255),
							LineJoinMode = Enum.LineJoinMode.Miter,
							Thickness = 6
						})
					}),
					imageButton = createElement("ImageButton", {
						Image = icon,
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.8, 0.8)
					})
				})
			}),
			weldConstraint1 = createElement("Weld", { Part0 = v2, ref = ref4 })
		})
	})
end