local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local PlayerHoverHint = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PlayerHoverHint)

local PlayerHoverHintStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.PlayerHoverHintStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local useAtom = require(ReplicatedStorage.Client.Interfaces.Hooks.useAtom)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect

local function PlayerHoverHintView(p)
	local setDisplayOrder = p.setDisplayOrder
	local setIgnoreGuiInset = p.setIgnoreGuiInset
	local visible = useAtom(PlayerHoverHintStore.getVisible)
	local position, v = useBinding(UserInputService:GetMouseLocation())

	useEffect(function()
		setDisplayOrder(2)
		setIgnoreGuiInset(true)
	end, { setDisplayOrder, setIgnoreGuiInset })

	useEffect(function()
		if not visible then
			return
		end

		v(UserInputService:GetMouseLocation())
		local renderSteppedConnection = RunService.RenderStepped:Connect(function()
			v(UserInputService:GetMouseLocation())
		end)

		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { visible })

	return createElement(PlayerHoverHint, { visible = visible, position = position })
end

return PlayerHoverHintView