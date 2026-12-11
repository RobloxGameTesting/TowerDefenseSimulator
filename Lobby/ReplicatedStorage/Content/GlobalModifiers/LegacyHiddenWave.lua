local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local v = { ReactGameSandboxPanel = true, ReactGameTooltip = true }

return {
	onEnableClient = function(p, object, _)
		local random = Random.new()
		local v2 = {}
		local v3 = {}

		local function hookUIRoot(screenGui)
			if v[screenGui.Name] then
				return
			end

			for _, frame in screenGui:GetChildren() do
				if frame:IsA("Frame") then
					v2[frame] = { Position = frame.Position }
				end
			end

			if screenGui.Name == "ReactGameTopGameDisplay" then
				local frame = screenGui.Frame
				v3[frame.wave.title] = { TextColor3 = frame.wave.title.TextColor3 }

				v3[frame.wave.container.value] = {
					TextColor3 = frame.wave.container.value.TextColor3
				}

				v3[frame.waveTimer.container.value] = {
					TextColor3 = frame.waveTimer.container.value.TextColor3
				}

				v3[frame.waveTimer.bin.title] = {
					TextColor3 = frame.waveTimer.bin.title.TextColor3
				}
			end
		end

		local instance = p.makeInstance("ColorCorrectionEffect", { Parent = Lighting })

		spr.target(instance, 1, 3, { TintColor = Color3.fromRGB(255, 187, 187) })

		for _, screenGui in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
			if screenGui:IsA("ScreenGui") then
				hookUIRoot(screenGui)
			end
		end

		p.connect(RunService.Heartbeat, function(_: number)
			for k, v4 in v2 do
				k.Position = v4.Position + UDim2.fromOffset(random:NextInteger(-1, 1), random:NextInteger(-1, 1))
			end

			for k, _ in v3 do
				k.TextColor3 = Color3.fromHSV(tick() % 1, 1, 1)
			end
		end)

		object:Mark(function()
			for k, v4 in v2 do
				k.Position = v4.Position
			end

			for k, v4 in v3 do
				k.TextColor3 = v4.TextColor3
			end
		end)
	end
}