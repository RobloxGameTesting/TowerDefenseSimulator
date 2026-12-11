local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Laser = require(ReplicatedStorage.Client.Modules.Laser)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TimescaleUtilities2 = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local ThunderStorm = { map = nil, maid = nil, data = {} }

local create = Create("ColorCorrectionEffect", {
	Name = "ThunderStorm",
	Brightness = 0.3,
	Contrast = 0.1,
	Saturation = 0.1,
	TintColor = Color3.fromRGB(255, 247, 26),
	Parent = game.Lighting,
	Enabled = false
})

create:AddTag("DONT_TOUCH")

local create2 = Create("Sound", {
	SoundId = "rbxassetid://12222030",
	Parent = workspace,
	Volume = 1
})

local v = { Color3.fromRGB(255, 238, 0) }

local random = Random.new()

local function ShootLighting()
	for _ = 1, math.random(1, 3) do
		create2.PlaybackSpeed = random:NextNumber(0.93, 1.09)
		create2:Play()

		local v2 = ThunderStorm.map:GetExtentsSize() / 20
		local position = ThunderStorm.map:GetPivot().Position

		local x = position.X
		local z = position.Z

		local vector3 = Vector3.new(x + random:NextNumber(-v2.X, v2.X), 200, z + random:NextNumber(-v2.Z, v2.Z))

		local raycastResult = workspace:Raycast(vector3, -Vector3.new(0, 210, 0))

		if not raycastResult then
			break
		end

		local v3 = raycastResult.Position + Vector3.new(random:NextNumber(-4, 4), 0, random:NextNumber(-4, 4))

		local v4 = {
			Color = v[math.random(1, #v)],
			Start = vector3,
			End = v3,
			Lifetime = 0.4,
			Offset = Random.new():NextNumber(1, 2),
			minWidth = 0.1,
			maxWidth = 2,
			Bursts = 1
		}

		task.spawn(function()
			create.Enabled = true
			TimescaleUtilities2.Wait(0.2)
			create.Enabled = false
			TimescaleUtilities2.Wait(0.1)
			create.Enabled = true
			TimescaleUtilities2.Wait(0.2)
			create.Enabled = false
		end)

		Laser:Lightning(v4)
		TimescaleUtilities2.Wait(random:NextNumber(1, 3))
	end
end

function ThunderStorm:rewind()
	if self._thread then
		task.cancel(self._thread)
	end
end

function ThunderStorm:start()
	self._thread = task.spawn(function()
		TimescaleUtilities.Wait(3)

		while true do
			ShootLighting()
			TimescaleUtilities.Wait(5)
		end
	end)
end

return ThunderStorm