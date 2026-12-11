local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local FanArtUser = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.FanArtUser)
local React = require(ReplicatedStorage.Shared.UI.React)
local useTagged = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagged)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useBinding = React.useBinding

local fanArt = workspace:WaitForChild("Lobby"):WaitForChild("FanArt")

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = { fanArt }

local function render()
	local state, setState = useState(nil)
	local position, v = useBinding(UDim2.fromScale(0.5, 0.5))
	local state2, setState2 = useState(nil)

	local v2 = useTagged("FanArtScreen")
	useEffect(function()
		if #v2 == 0 then
			return
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function(_)
			local mouseLocation = UserInputService:GetMouseLocation()
			local screenPointToRay = workspace.CurrentCamera:ScreenPointToRay(
				mouseLocation.X,
				mouseLocation.Y - GuiService:GetGuiInset().Y
			)

			local raycastResult = workspace:Raycast(
				screenPointToRay.Origin,
				screenPointToRay.Direction * 120,
				raycastParams
			)

			if not (raycastResult and raycastResult.Instance:HasTag("FanArtScreen")) then
				setState(nil)

				return
			end

			setState((raycastResult.Instance:GetAttribute("ArtistName")))
			setState2(raycastResult.Instance)
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { v2 })

	useEffect(function()
		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			if state2 then
				local worldToScreenPoint, v3 = workspace.CurrentCamera:WorldToScreenPoint(state2.Position + Vector3.new(0, -1, 0))

				if v3 then
					v(UDim2.fromOffset(worldToScreenPoint.X, worldToScreenPoint.Y))
				else
					v(UDim2.fromScale(0.5, -2))
				end
			end
		end)
		return function()
			heartbeatConnection:Disconnect()
		end
	end, { state2 })

	return createElement(FanArtUser, {
		enabled = state ~= nil,
		userName = state or "",
		position = position
	})
end

return function()
	return createElement(render, {})
end