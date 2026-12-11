local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useState = React.useState

local content = Content("NewEnemies")

local function useContentEnemy(p)
	local state, setState = useState()

	useEffect(function()
		if not p or p.name == "" then
			setState(nil)
			return
		end

		local child = content:FindFirstChild(p.name)

		if not child then
			setState(nil)
			return
		end

		local stats = child:FindFirstChild("Stats")

		if not (stats and stats:IsA("ModuleScript")) then
			setState(nil)
			return
		end

		local success, result = pcall(require, stats)

		if success then
			setState(result)
			return
		end

		warn(`Failed to load enemy stats for {p.name}: {result}`)
		setState(nil)
	end, { p })

	return state
end

return useContentEnemy