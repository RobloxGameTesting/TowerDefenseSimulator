local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CustomAccessories = require(ReplicatedStorage.Shared.Modules.CustomAccessories)
local NewEmotes = require(ReplicatedStorage.Shared.Modules.Asset.Handlers.NewEmotes)
local EmoteReplicator = require(ReplicatedStorage.Client.Modules.Replicators.EmoteReplicator)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local Player = require(ReplicatedStorage.Client.Interfaces.Components.Player)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local memo = React.memo

local LocalPlayer = Players.LocalPlayer

local function EmoteWheelAnimation(props)
	local name = props.name
	local transparency = props.transparency
	local active = props.active == true

	local v = useRef(nil)
	local state, setState = useState(nil)
	local v2

	if ReplicatedStorage.Assets.Emotes:FindFirstChild(name) then
		v2 = NewEmotes(name)
	else
		v2 = nil
	end

	useEffect(function()
		if not state or v2 == nil or not active or not state:FindFirstChild("Humanoid") then
			return
		end

		local v3 = {}
		local v4 = {
			Humanoid = state.Humanoid,
			Animator = state.Humanoid.Animator,
			Root = state.PrimaryPart,
			Instance = state,
			Player = {
				Character = state,
				UserId = LocalPlayer.UserId,
				SetAttribute = function(_, p, p2)
					v3[p] = p2
				end,
				GetAttribute = function(_, p)
					return v3[p]
				end
			},
			StopEmoting = function() end,
			AddAccessories = function(_, p)
				return CustomAccessories.AddAccessories(state, p)
			end
		}

		local v5 = EmoteReplicator.new(v4, name)
		v5.Preview = true
		v5.Sound = nil
		v5:Play(0)

		return function()
			if v5 then
				v5:Destroy()
			end
		end
	end, { name, active, state })

	local fragment = React.Fragment
	local v3 = {
		camera = createElement("Camera", { CFrame = CFrame.new(), FieldOfView = 1, ref = v }),
		image = 0,
		viewport = 0
	}
	local image

	if not active then
		image = createElement(ImageLabel, {
			Image = `rbxassetid://{v2 and v2.Icon or 0}`,
			ImageTransparency = transparency:map(function(p)
				return 1 - p
			end),
			Ambient = Color3.fromRGB(240, 240, 240),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(48, 48, 48),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Selectable = true,
			Size = UDim2.fromScale(0.85, 0.85)
		})
	end

	v3.image = image
	local viewport

	if active then
		viewport = createElement("ViewportFrame", {
			ImageTransparency = transparency:map(function(p)
				return 1 - p
			end),
			Ambient = Color3.fromRGB(240, 240, 240),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(48, 48, 48),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Selectable = true,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
			CurrentCamera = v
		}, {
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint"),
			player = createElement(Player, {
				rigType = Enum.HumanoidRigType.R15,
				onPlayerCharacter = function(instance)
					if state ~= instance then
						setState(instance)

						instance.DescendantAdded:Connect(function(sound)
							if sound:IsA("Sound") then
								sound.Volume = 0
							end
						end)
					end
				end,
				origin = CFrame.new(0, 0, -400) * CFrame.Angles(0, 3.141592653589793, 0),
				useWorldModel = true
			})
		})
	end

	v3.viewport = viewport
	return createElement(fragment, {}, v3)
end

return memo(EmoteWheelAnimation)