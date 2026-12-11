local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local React = require(ReplicatedStorage.Shared.UI.React)
local useChild = require(script.Parent.useChild)

local useState = React.useState

local v = {
	ImageID = 0,
	Difficulty = Enum2.Difficulty.Easy,
	Creator = { 13323714 }
}

return function(p: string)
	local folder = useChild(useChild(useChild(ReplicatedStorage, "Content"), "Maps"), p)

	local state, setState = useState(true)
	local state2, setState2 = useState(v)

	React.useEffect(function()
		if folder then
			local moduleScript

			if folder:IsA("Folder") then
				moduleScript = folder:FindFirstChild("Data")
			else
				moduleScript = folder
			end

			assert(moduleScript and moduleScript:IsA("ModuleScript"), "Map data not found")

			setState2(require(moduleScript))
		else
			setState2(v)
		end

		setState(folder == nil)
	end, { folder })

	return state2, state
end