local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CustomAccessories = require(ReplicatedStorage.Shared.Modules.CustomAccessories)
local NewEmotes = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewEmotes)
local EmoteReplicator = require(ReplicatedStorage.Client.Modules.Replicators.EmoteReplicator)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local Loader = require(ReplicatedStorage.Client.Interfaces.Components.Loader)
local Player = require(ReplicatedStorage.Client.Interfaces.Components.Player)
local React = require(ReplicatedStorage.Shared.UI.React)

local Fragment = React.Fragment

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo
local useBinding = React.useBinding

local LocalPlayer = Players.LocalPlayer
local nameSet = {}

local function LiveEmotePreivew(props)
	local name = props.name
	local cameraOffset = props.cameraOffset

	local v = props.playing == nil or props.playing
	local v2 = props.shadow == nil or props.shadow

	local v3 = useRef(nil)

	local cframe, v4 = useBinding(CFrame.new(0, 0, 0))
	local state, setState = useState(nil)

	local state2, setState2 = useState(nil)
	local state3, setState3 = useState(true)

	useEffect(function()
		if not (state2 and v) then
			return
		end

		if state2._track then
			state2._track:AdjustSpeed(v and 1 or 0)
		end

		if state2._tracks then
			for _, track in ipairs(state2._tracks) do
				track:AdjustSpeed(v and 1 or 0)
			end
		end
	end, { state2, v })

	useEffect(function()
		local flag = true
		local v5 = nil

		local thread = task.spawn(function()
			if not nameSet[name] then
				setState3(true)
				nameSet[name] = true
			end

			local newEmotes = NewEmotes(props.name)

			if not flag then
				return
			end

			if not state or not v or newEmotes == nil then
				setState3(false)
				return
			end

			local v6 = {}
			local v7 = {
				Humanoid = state.Humanoid,
				Animator = state.Humanoid.Animator,
				Root = state.PrimaryPart,
				Instance = state,
				Player = {
					Character = state,
					UserId = LocalPlayer.UserId,
					SetAttribute = function(_, p, p2)
						v6[p] = p2
					end,
					GetAttribute = function(_, p)
						return v6[p]
					end
				},
				StopEmoting = function() end,
				AddAccessories = function(_, p)
					return CustomAccessories.AddAccessories(state, p)
				end
			}

			v5 = EmoteReplicator.new(v7, name)
			v5.Preview = true
			v5.Sound = nil
			v5.Fade = 0
			v5:Play(0)

			if flag then
				setState2(v5)
				setState3(false)
			else
				v5:Destroy()
				v5 = nil
			end
		end)

		return function()
			flag = false
			task.cancel(thread)

			if v5 then
				v5:Destroy()
			end
		end
	end, { name, state, v })

	return createElement("Frame", {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Visible = props.Visible,
		BackgroundTransparency = 1,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder
	}, {
		camera = createElement("Camera", {
			CFrame = cameraOffset or CFrame.new(0, 0, 0),
			FieldOfView = 1,
			ref = v3
		}),
		viewport = createElement("ViewportFrame", {
			ImageTransparency = props.ImageTransparency or 0,
			Ambient = Color3.fromRGB(240, 240, 240),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(48, 48, 48),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Selectable = true,
			Size = UDim2.fromScale(1, 1),
			CurrentCamera = v3,
			Visible = not state3,
			ZIndex = props.ZIndex or 1
		}, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
			children = createElement(Fragment, nil, props.children),
			player = createElement(Player, {
				rigType = Enum.HumanoidRigType.R15,
				useWorldModel = true,
				origin = CFrame.new(0, 0, -500) * CFrame.Angles(0, 3.141592653589793, 0),
				onPlayerCharacter = function(instance)
					if instance == state then
						return
					end

					local primaryPart = instance.PrimaryPart
					local humanoid = instance:FindFirstChildOfClass("Humanoid")
					local v5

					if primaryPart and humanoid then
						v5 = Vector3.new(0, 0.5 * primaryPart.Size.Y + humanoid.HipHeight, 0)
					else
						v5 = Vector3.new(0, instance:GetExtentsSize().Y / 2, 0)
					end

					v4((CFrame.new(0, 0, -500) - v5) * CFrame.Angles(0.3490658503988659, 0, 0))

					setState(instance)
				end
			}),
			shadow = v2 and state and state2 and createElement("Part", {
				Anchored = true,
				BottomSurface = Enum.SurfaceType.Smooth,
				CFrame = cframe,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				EnableFluidForces = false,
				Size = Vector3.new(5.5, 0.001, 5.5),
				TopSurface = Enum.SurfaceType.Smooth,
				Transparency = 1
			}, {
				decal = createElement("Decal", {
					Face = Enum.NormalId.Top,
					Texture = "rbxassetid://10382196373",
					Transparency = 0.4
				})
			})
		}),
		loader = state3 and createElement(Loader, {
			Visible = state3,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(100, 100),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1
		})
	})
end

local function IconEmotePreview(props)
	local name = props.name
	local v = props.playing == nil or props.playing

	local state, setState = useState(nil)
	local state2, setState2 = useState(true)

	local icon = state and tonumber(state.Icon)

	useEffect(function()
		local thread = task.spawn(function()
			setState(nil)

			if not nameSet[name] then
				setState2(true)
				nameSet[name] = true
			end

			local newEmotes = NewEmotes(props.name)

			if v and newEmotes ~= nil then
			end

			setState(newEmotes)
			setState2(false)
		end)

		return function()
			task.cancel(thread)
		end
	end, { name, v })

	return createElement("Frame", {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Visible = props.Visible,
		BackgroundTransparency = 1,
		ZIndex = props.ZIndex or 1,
		LayoutOrder = props.LayoutOrder
	}, {
		content = createElement(ImageLabel, {
			Size = UDim2.fromScale(0.8, 0.8),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = icon and `rbxassetid://{icon}` or "",
			ImageTransparency = props.ImageTransparency,
			imageLoading = state2,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = props.ZIndex or 1
		}, {
			children = createElement(Fragment, nil, props.children)
		})
	})
end

local function EmotePreview(p)
	return createElement((p.playing == nil or p.playing) and LiveEmotePreivew or IconEmotePreview, p, p.children)
end

return memo(EmotePreview)