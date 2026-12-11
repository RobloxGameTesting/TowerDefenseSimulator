local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TagObserver = require(ReplicatedStorage.Shared.Modules.TagObserver)

local Assets = ReplicatedStorage:WaitForChild("Assets")

for k, childName in {
	Tower = "Troops",
	Unit = "Units",
	Enemy = "NewEnemies",
	LegacyEnemy = "Enemies"
} do
	local parent = Assets:FindFirstChild(childName)
	local v = k == "Enemy" or k == "LegacyEnemy"

	if not parent then
		parent = Instance.new("Folder")
		parent.Name = childName
		parent.Parent = Assets
	end

	TagObserver(`{string.upper(k)}_STREAM`, function(p)
		if v then
			p.Name = p.Parent.Parent.Name
		end

		p.Parent = parent
		return function() end
	end)
end

return nil