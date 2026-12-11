local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)

local function createAnimation(p: number)
	return Create("Animation", { AnimationId = `rbxassetid://{p}` })
end

local Animator = {}

function Animator:Initialize()
	local maid = Maid.new()
	self.Maid = maid

	local animator = self.Animator
	local bucket = self.Character.Instance:WaitForChild("Bucket")

	local track = animator:LoadAnimation(createAnimation(15178564323))
	local track2 = animator:LoadAnimation(createAnimation(15178543623))

	track2:Play(0)

	local v = self.Started + track2.Length
	local v2 = 0

	for _, v3 in {
		track2:GetMarkerReachedSignal("Appear"):Connect(function()
			bucket.Handle.Transparency = 0
		end),
		track:GetMarkerReachedSignal("Eat"):Connect(function()
			local emitter = bucket.PopcornEffect.Emitter
			emitter:Emit(emitter:GetAttribute("EmitCount") or 5)
		end),
		track:GetMarkerReachedSignal("Sound"):Connect(function(p)
			if not self.Preview then
				bucket.PopcornEffect[p]:Play()
			end
		end),
		RunService.Heartbeat:Connect(function()
			if track2.IsPlaying or track.IsPlaying or self.Preview then
				return
			end

			local v3 = math.floor(workspace:GetServerTimeNow() - v)

			if v3 ~= v2 and v3 % 4 == 0 then
				v2 = v3
				track:Play()
			end
		end)
	} do
		maid:Mark(v3)
	end

	maid:Mark(function()
		track:Stop()
		track2:Stop()
	end)
end

function Animator:Destroy()
	if self.Maid then
		self.Maid:Sweep()
		self.Maid = nil
	end
end

return Animator