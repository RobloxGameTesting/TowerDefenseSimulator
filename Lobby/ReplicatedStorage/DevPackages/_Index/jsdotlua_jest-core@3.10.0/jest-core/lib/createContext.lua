require(script.Parent.Parent.Parent:WaitForChild("jest-types"))

require(script.Parent.Parent.Parent:WaitForChild("jest-runtime"))

local function createContext(config, _: nil)
	return { config = config }
end

return { default = createContext }