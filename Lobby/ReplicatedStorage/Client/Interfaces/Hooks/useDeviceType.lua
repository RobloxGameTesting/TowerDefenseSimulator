local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local React = require(ReplicatedStorage.Shared.UI.React)
local useScreenSize = require(script.Parent.useScreenSize)

local useEffect = React.useEffect
local useState = React.useState

local function getPlatform(_)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Mobile"
	end

	return UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1
		and UserInputService.GamepadEnabled
		and "Console"
		or "PC"
end

return function()
	local state, setState = useState("PC")
	local v = useScreenSize()

	useEffect(function()
		local v2 = Maid.new()
		setState(UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Mobile" or UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 and UserInputService.GamepadEnabled and "Console" or "PC")

		local function update()
			setState(UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and "Mobile" or UserInputService:GetLastInputType() == Enum.UserInputType.Gamepad1 and UserInputService.GamepadEnabled and "Console" or "PC")
		end

		v2:Mark(UserInputService.TouchStarted:Connect(update))
		v2:Mark(UserInputService.GamepadConnected:Connect(update))
		v2:Mark(UserInputService.GamepadDisconnected:Connect(update))

		v2:Mark(UserInputService.LastInputTypeChanged:Connect(update))
		v2:Mark(UserInputService.GamepadConnected:Connect(update))
		v2:Mark(UserInputService.GamepadDisconnected:Connect(update))

		return function()
			v2:Sweep()
		end
	end, { v })

	return state
end