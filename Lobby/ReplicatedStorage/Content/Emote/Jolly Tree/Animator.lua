local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local v = { HumanoidRootPart = true, Head = true, Collider = true, Camera = true }

local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local instance = self.Character.Instance
	local humanoidRootPart = instance:WaitForChild("HumanoidRootPart")
	local humanoid = instance:WaitForChild("Humanoid")

	if self.Preview then
		local hipHeight = humanoid.HipHeight

		humanoid.HipHeight = 2
		local transparenciesByPart = {}

		for _, part in instance:GetChildren() do
			local name = part.Name

			if not part:IsA("BasePart") or v[name] then
				continue
			end

			transparenciesByPart[part] = part.Transparency
			part.Transparency = 1
		end

		self.Maid:Mark(function()
			humanoid.HipHeight = hipHeight

			for k, transparency in transparenciesByPart do
				k.Transparency = transparency
			end
		end)
	else
		local jollyTreeAccessory = instance:WaitForChild("JollyTreeAccessory")
		local preloadTrack = self:PreloadTrack("rbxassetid://76443658660552")
		local v2 = self:PlayTrack("rbxassetid://125747725390673")

		self._connections = {}
		self._transparencyCache = {}

		for _, part in instance:GetChildren() do
			local name = part.Name

			if not part:IsA("BasePart") or v[name] then
				continue
			end

			self._transparencyCache[part] = part.Transparency
		end

		v2.Ended:Once(function()
			if not self:IsPlaying() then
				return
			end

			for k, _ in self._transparencyCache do
				k.Transparency = 1
			end
		end)

		local function playSound(id: number, flag: boolean?)
			EasySound.Play({
				id = id,
				parent = humanoidRootPart,
				timeScaled = false,
				destroyOnEnd = true,
				pitch = flag and random:NextNumber(0.8, 1.2),
				soundGroupName = "Emotes"
			})
		end

		local v3 = SpringClass.new(0, 0.2, 12)
		self._connections.Movement = RunService.RenderStepped:Connect(function()
			jollyTreeAccessory:ScaleTo(1 + v3.p)
			local v4

			if humanoid.WalkSpeed > 0 then
				v4 = humanoid.MoveDirection.Magnitude > 0
			else
				v4 = false
			end

			if v4 and not preloadTrack.IsPlaying then
				preloadTrack:Play()
				v3.v += 0.5
			end
		end)

		self._connections.IntroSpring = v2:GetMarkerReachedSignal("Impulse"):Connect(function(p: number)
			v3.v += p
		end)
		self._connections.IntroParticles = v2:GetMarkerReachedSignal("Particles"):Connect(function()
			jollyTreeAccessory.Tree.Grass:Emit(20)
		end)
		self._connections.IntroSounds = v2:GetMarkerReachedSignal("Sound"):Connect(playSound)
		self._connections.HopSounds = preloadTrack:GetMarkerReachedSignal("Sound"):Connect(function(id: number)
			EasySound.Play({
				id = id,
				parent = humanoidRootPart,
				timeScaled = false,
				destroyOnEnd = true,
				pitch = random:NextNumber(0.8, 1.2),
				soundGroupName = "Emotes"
			})

			v3.v += 0.5
		end)

		v2.Stopped:Wait()
		humanoid.WalkSpeed = 12
	end
end

function Animator:Destroy()
	if self.Preview then
		return
	end

	for _, connection in pairs(self._connections) do
		connection:Disconnect()
	end

	for k, transparency in self._transparencyCache do
		k.Transparency = transparency
	end
end

return Animator