local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local isRunning = RunService:IsRunning()

local LocalPlayer = Players.LocalPlayer
local playerGui = isRunning and LocalPlayer:WaitForChild("PlayerGui") or nil

local function resolveSoundId(soundId) -- 1 equivalent call inferred from this helper
	if typeof(soundId) == "string" then
		return soundId
	end

	if soundId then
		return `rbxassetid://{soundId}`
	end
end

local Sound = {}

local v = {}

local parent = Create("ScreenGui", { Name = "SoundGui", ResetOnSpawn = false, Parent = playerGui })

local class = {}
class.__index = class

function class.new(p)
	local object = setmetatable(tbl.merge({ Modifiers = Maid.new() }, p), class)

	object.Sound = Create(
		"Sound",
		tbl.merge(object.Properties, {
			Name = object.Name,
			SoundId = resolveSoundId(object.Properties.SoundId), -- inferred equivalent call
			Parent = parent
		})
	)

	object.Finished = object.Sound.Ended

	task.spawn(function()
		ContentProvider:PreloadAsync({ object.Sound })
	end)

	task.defer(function()
		if not object.Sound.SoundGroup then
			object.Sound.SoundGroup = SoundService.Master
		end
	end)

	return object
end

function class:Play(p, playbackSpeed)
	if not p then
		self.Sound:Play()

		return self
	end

	local clone = self.Sound:Clone()

	if playbackSpeed then
		if typeof(playbackSpeed) == "number" then
			clone.PlaybackSpeed = playbackSpeed
		else
			clone.PlaybackSpeed = Random.new():NextNumber(playbackSpeed[1], playbackSpeed[2])
		end
	end

	clone.Parent = parent

	local endedConnection = nil

	endedConnection = clone.Ended:Connect(function()
		endedConnection:Disconnect()

		clone:Destroy()
	end)

	clone:Play()
	return self
end

function class:Stop()
	self.Sound:Stop()

	return self
end

function class.Group(p, childName)
	p.Sound.SoundGroup = SoundService:FindFirstChild(childName)
end

function Sound.Register(_, p, p2)
	v[p] = p2
end

function Sound.Template(_, p, p2)
	local v2 = v[p]

	local merged = v2 and tbl.merge({ SoundId = p2 }, v2.Properties or {})

	if merged then
		return (class.new({ Name = p2, Properties = merged }))
	end
end

local object = setmetatable({}, {
	__index = function(p, p2)
		local function fn() end
		rawset(p, p2, fn)
		return fn
	end
})

setmetatable(Sound, {
	__call = function(p, ...)
		if not isRunning then
			return object
		end

		local v2 = { ... }

		local name = v2 and v2[1]

		if not name then
			return
		end

		local v3 = p[name]

		local v4 = v2[2]

		if v3 then
			if v3 and v4 then
				local properties = v4.Properties

				if properties then
					local sound = v3.Sound

					if sound then
						for k, property in pairs(properties) do
							if k == "SoundId" and typeof(property) ~= "string" then
								if property then
									property = `rbxassetid://{property}`
								else
									property = nil
								end
							end

							sound[k] = property
						end
					end
				end
			end
		elseif v4 then
			local v5 = class.new(tbl.merge({ Name = name }, v4))

			if v4 and v4.Tag then
				v5.Sound:AddTag(v4.Tag)
			end

			p[name] = v5
			return v5
		end

		return v3
	end
})

return Sound