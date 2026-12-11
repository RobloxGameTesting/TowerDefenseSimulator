local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunService = game:GetService("RunService")

local Cache = require(ReplicatedStorage.Client.Modules.Cache)
local Render = require(ReplicatedStorage.Shared.Modules.Render)
require(ReplicatedStorage.Shared.Modules.Utils.math)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Count = {}
Count.Default = 86400
Count.Functions = {}

function Count:Add(p)
	tbl.insert(self.Functions, p)
end

function Count:Refresh()
	Cache("Login"):Get():andThen(function(p)
		local time = p.Time

		if time then
			self.Time = time
			Count.Default += self.Time
		end
	end)
end

function Count.Update()
	local now = os.time()

	for _, callback in pairs(Count.Functions) do
		local success, result = pcall(callback, now)

		if success or not RunService:IsStudio() then
			continue
		end

		warn(result)
	end
end

Render:Add("Count", Enum.RenderPriority.Last, Count.Update)

return Count