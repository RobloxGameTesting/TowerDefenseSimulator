local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ABController = require(ReplicatedStorage.Client.Controllers.Shared.ABController)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect
local useState = React.useState

local function useExperiment(p: string)
	local state, setState = useState(false)

	useEffect(function()
		setState(ABController.get(p))
		return ABController.subscribe(p, setState)
	end, { p })

	return state
end

return useExperiment