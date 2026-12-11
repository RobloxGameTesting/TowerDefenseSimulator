local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Animator = {}

local _ = {
	Intro = "rbxassetid://15686958960",
	Loop = "rbxassetid://15686958360",
	Eat = "rbxassetid://15686939985"
}

Random.new()

local function toggleParticles(folder, enabled: boolean)
	for _, emitter in folder:GetDescendants() do
		if emitter.Name ~= "crumbs" and emitter:IsA("ParticleEmitter") then
			emitter.Enabled = enabled
		end
	end
end

function Animator:Initialize()
	local marshmello = self.Character.Instance:WaitForChild("Seat"):WaitForChild("Marshmello")
	local mesh = marshmello:WaitForChild("Mesh")

	local lastTime = tick()
	local flag = true

	self:OnTrackPlayed("rbxassetid://15686958360", function(p)
		while p.IsPlaying do
			RunService.Heartbeat:Wait()

			if not flag then
				continue
			end

			local v = tick() - lastTime
			mesh.VertexColor = (Vector3.new(1, 1, 1)):Lerp(Vector3.new(0, 0, 0), (math.clamp(v / 40, 0, 1)))

			if v >= 40 then
				toggleParticles(marshmello, true)
				break
			end
		end
	end)

	self:OnTrackPlayed("rbxassetid://15686958960", function(p)
		flag = false

		p.Stopped:Once(function()
			flag = true
			lastTime = tick()
		end)
	end)

	self:OnTrackPlayed("rbxassetid://15686939985", function(object)
		flag = false

		local connection = object:GetMarkerReachedSignal("Event"):Connect(function(p)
			if p == "Eat" then
				marshmello.Transparency = 1
				marshmello.EatSound:Play()
				marshmello.crumbs:Emit(5)
			elseif p == "Grow" then
				marshmello.Mesh.Scale = Vector3.new(0, 0, 0)
				marshmello.Transparency = 0
				TweenService:Create(
					marshmello.Mesh,
					TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
					{ Scale = Vector3.new(3, 3, 3) }
				):Play()
			end
		end)

		object.Stopped:Once(function()
			mesh.VertexColor = Vector3.new(1, 1, 1)
			toggleParticles(marshmello, false)

			lastTime = tick()
			flag = true
			connection:Disconnect()
		end)
	end)

	if not self.Local then
		return
	end

	self.playing = true
	self.binding = Instance.new("BindableEvent")

	self.thread = task.spawn(function()
		self:PlayTrack("rbxassetid://15686958960").Stopped:Wait()

		while self.playing do
			self.binding.Event:Wait()
			self:PlayTrack("rbxassetid://15686939985").Stopped:Wait()
		end
	end)

	if not self.Preview then
		ContextActionService:BindAction("EAT_MARSHMELLO", function()
			if self.binding then
				self.binding:Fire()
			end

			return Enum.ContextActionResult.Pass
		end, true, Enum.UserInputType.MouseButton1)

		ContextActionService:SetTitle("EAT_MARSHMELLO", "Eat")
	end
end

function Animator:Destroy()
	self.playing = false

	if self.thread then
		task.cancel(self.thread)
		self.thread = nil
	end

	if self.binding then
		self.binding:Destroy()
		self.binding = nil
	end

	if self.Local and not self.Preview then
		ContextActionService:UnbindAction("EAT_MARSHMELLO")
	end
end

return Animator