local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local content

if RunService:IsRunning() then
	content = ReplicatedStorage:WaitForChild("Content")
else
	content = ServerStorage:WaitForChild("Content")
end

return function(childName: string)
	return (content:WaitForChild(childName))
end