local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Battlepass = ReplicatedStorage.Client.Interfaces.Lobby.Components.Battlepass

local BattlepassPreview = require(Battlepass.BattlepassPreview)
local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local Tooltip = require(ReplicatedStorage.Client.Interfaces.Components.Tooltip)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)
local useRightClickMenu = require(ReplicatedStorage.Client.Interfaces.Hooks.useRightClickMenu)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useUserInfo = require(ReplicatedStorage.Client.Interfaces.Hooks.useUserInfo)

local createElement = React.createElement

local channel = NewNetwork.Channel("Sandbox")

return function(props)
	local v = useGameStateValue("SandboxAdmins", {})
	local v2 = useUserInfo(props.id)

	local v3 = v[tostring(props.id)]

	local ref = React.useRef(nil)
	local ref2 = React.useRef(Players.LocalPlayer)
	local v4 = useAttribute(ref2, "IsPartyHost")

	local v5 = useSound("Click")

	useRightClickMenu(ref, {
		Kick = function()
			channel:fireServer("Kick", props.id)
		end,
		Blacklist = function()
			channel:fireServer("Blacklist", props.id)
		end
	}, v4 and props.id ~= ref2.current.UserId, { props.id })

	return createElement(BattlepassPreview, {
		innerSize = UDim2.fromScale(1, 1),
		color = v3 and Color3.fromRGB(219, 200, 113) or Color3.fromRGB(58, 58, 58),
		reference = ref,
		clicked = function()
			v5()
			channel:fireServer("SetAdmin", props.id, not v[tostring(props.id)])
		end
	}, {
		Tooltip = createElement(Tooltip, {
			Name = v2.DisplayName,
			Header = v2.DisplayName,
			Disabled = not props.enabled,
			Content = {
				{
					Text = "Admin: " .. (v[tostring(props.id)] and "Yes" or "No")
				},
				{
					Text = "Able to modify: " .. ((props.owned or not v[tostring(props.id)]) and "Yes" or "No")
				}
			}
		}),
		icon = createElement(ImageLabel, {
			Image = `rbxthumb://type=AvatarHeadShot&id={props.id}&w=150&h=150`,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.96, 0.96),
			ZIndex = 2,
			ImageTransparency = 0
		}, { uICorner = createElement("UICorner") })
	})
end