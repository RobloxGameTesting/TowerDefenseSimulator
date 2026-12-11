local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	intro = "rbxassetid://71613044882249",
	loop = "rbxassetid://132189764188590",
	drink = "rbxassetid://115937733117583"
}

local v2 = {
	forwards = 77283182280600,
	backwards = 112561062173219,
	spawn = 106131052533767,
	drink = 78811629445116
}

local v3 = { RockForwards = "forwards", RockBackwards = "backwards", Drink = "drink" }

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local rockingChair = instance:WaitForChild("RockingChair")
	local mug = rockingChair:WaitForChild("Mug")

	mug.Transparency = 1

	self._sounds = tbl.reduce(v2, function(p, id: number, p2: string)
		p[p2] = EasySound.Create({
			id = id,
			name = `{p2}_SOUND`,
			soundGroupName = "Emotes",
			timeScaled = false,
			parent = rockingChair.PrimaryPart,
			volume = 0.5
		})

		return p
	end, {})

	self._loop = self:PreloadTrack("rbxassetid://132189764188590")
	self._drink = self:PreloadTrack("rbxassetid://115937733117583")

	if self.Local then
		local random = Random.new()

		self._running = true
		self._thread = task.spawn(function()
			while self._running do
				self._loop.DidLoop:Wait()

				if random:NextNumber() < 0.7 then
					continue
				end

				self._loop:AdjustSpeed(0)
				self._drink:Play()

				task.wait(3.9)
				self._loop:AdjustSpeed(1)
			end
		end)

		self.Maid:Mark(function()
			self._running = false
			task.cancel(self._thread)
		end)
	end

	if not self.Preview then
		self._sounds.spawn:Play()

		for _, v4 in { "loop", "drink" } do
			self:OnTrackPlayed(v[v4], function(object)
				for k, v5 in v3 do
					object:GetMarkerReachedSignal(k):Connect(function()
						self._sounds[v5]:Play()
					end)
				end
			end)
		end
	end

	self:OnTrackPlayed("rbxassetid://71613044882249", function(object)
		rockingChair:ScaleTo(0.01)
		spr.target(rockingChair, 0.6, 2, { Scale = instance:GetScale() })

		task.delay(0.5, function()
			EmitterManager.Emit("WinterPoof", mug.CFrame, 2)
			mug.Transparency = 0
		end)

		task.wait(1.4)
		object:Stop()
		self:PlayTrack("rbxassetid://132189764188590")
	end)
end

function Animator.update(_, _: number) end

function Animator:Destroy()
	if self._sounds then
		for _, sound in self._sounds do
			sound:Destroy()
		end
	end
end

return Animator