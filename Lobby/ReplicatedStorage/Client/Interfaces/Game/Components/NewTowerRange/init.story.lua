local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Selection = game:GetService("Selection")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

local function Component(p)
	return createElement(parentModule, {
		Target = p.Target,
		Range = 0,
		Boundary = 9,
		Deadzone = 6,
		Buildzone = 10,
		Valid = false
	})
end

return function(_)
	local RANGE_TARGET = workspace.Terrain:FindFirstChild("RANGE_TARGET")

	if RANGE_TARGET then
		RANGE_TARGET:Destroy()
	end

	local RANGE_TARGET2 = Instance.new("Part")
	RANGE_TARGET2.Name = "RANGE_TARGET"
	RANGE_TARGET2.CFrame = CFrame.identity
	RANGE_TARGET2.Size = Vector3.new(1, 1, 1)
	RANGE_TARGET2.Transparency = 1
	RANGE_TARGET2.Parent = workspace.Terrain
	Selection:Set({ RANGE_TARGET2 })

	local element = createElement(Component, { Target = RANGE_TARGET2 })

	local root = ReactRoblox.createRoot(RANGE_TARGET2)
	root:render(element)

	return function()
		RANGE_TARGET2:Destroy()
		root:unmount()
	end
end