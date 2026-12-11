game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	local v = {}

	for _, part in pairs(self.Model:GetChildren()) do
		if part:IsA("MeshPart") then
			table.insert(v, { part.Transparency, part })
		end
	end

	self.Executables = {
		Hide = function(p)
			local smoke = self.Model.Torso:FindFirstChild("Smoke")
			local poof = self.Model.Torso:FindFirstChild("Poof")
			local alert = self.Model.HumanoidRootPart.Node:FindFirstChild("Alert")

			if smoke and poof and alert then
				alert:Emit(1)

				local emitCount = smoke:GetAttribute("EmitCount")

				if emitCount then
					smoke:Emit(emitCount)
					poof:Play()
				end
			end

			for _, v2 in ipairs(v) do
				v2[2].Transparency = v2[1] + 0.5
			end

			TimescaleUtilities.Delay(p, function()
				if not self.Maid then
					return
				end

				for _, v2 in ipairs(v) do
					v2[2].Transparency = v2[1]
				end
			end)
		end
	}
end

return Animator