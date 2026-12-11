local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useGameStateBinding = require(script.Parent.useGameStateBinding)
local useReactBindings = require(script.Parent.useReactBindings)

local useState = React.useState

return function()
	local state, setState = useState(false)

	local v = useGameStateBinding("SandboxAdminGamepassOwners", {})
	local v2 = useGameStateBinding("SandboxAdmins", {})

	useReactBindings(function()
		local userId = tostring(game.Players.LocalPlayer.UserId)
		setState(v:getValue()[userId] == true or v2:getValue()[userId] == true)
	end, { v, v2 })

	return state
end