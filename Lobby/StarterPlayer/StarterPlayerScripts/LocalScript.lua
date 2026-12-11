local workspace = workspace
local Players = game:GetService("Players")
local v = { workspace, Players, game:GetService("ReplicatedStorage") }

local Arcade = Enum.Font.Arcade

local function run(folder)
	for _, guiObject in ipairs(folder:GetDescendants()) do
		if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
			guiObject.Font = Arcade
		end
	end

	folder.DescendantAdded:Connect(function(guiObject)
		if guiObject:IsA("TextLabel") or guiObject:IsA("TextButton") then
			guiObject.Font = Arcade
		end
	end)
end

for _, v2 in ipairs(v) do
	run(v2)
end