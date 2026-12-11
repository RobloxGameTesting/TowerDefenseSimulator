local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Selection = game:GetService("Selection")

local OwnedTower = require(script.Parent.OwnedTower)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

return function(_)
	local OWN_TARGET = workspace.Terrain:FindFirstChild("OWN_TARGET")

	if OWN_TARGET then
		OWN_TARGET:Destroy()
	end

	local OWN_TARGET2 = Instance.new("Part")
	OWN_TARGET2.Name = "OWN_TARGET"
	OWN_TARGET2.CFrame = CFrame.identity
	OWN_TARGET2.Size = Vector3.new(1, 1, 1)
	OWN_TARGET2.Transparency = 1
	OWN_TARGET2.Parent = workspace.Terrain
	Selection:Set({ OWN_TARGET2 })

	local element = createElement(OwnedTower, { Target = OWN_TARGET2, Boundary = 5 })

	local root = ReactRoblox.createRoot(OWN_TARGET2)
	root:render(element)

	return function()
		OWN_TARGET2:Destroy()
		root:unmount()
	end
end