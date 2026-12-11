local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}
	self._beams = {}
	self._currentTarget = nil

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self._animations.Spawn:Play()
	self:Delay(1)

	local function clearBeams()
		if #self._beams > 0 then
			for _, beam in self._beams do
				beam:Destroy()
			end

			self._beams = {}
		end
	end

	self.OnDestroy:Connect(function()
		clearBeams()
	end)

	self.Executables = {
		Stun = function(vector3: Vector3?, currentTarget)
			local start = self.Model.PrimaryPart:FindFirstChild("Start", true)

			if vector3 and start then
				self:Face(vector3, TweenInfo.new(0.25), true)
				self._animations.Shoot:Play()

				if currentTarget and (#self._beams == 0 or currentTarget ~= self._currentTarget) then
					if self._currentTarget ~= currentTarget then
						clearBeams()
					end

					self._currentTarget = currentTarget
					local clones = {}

					for _, child in ReplicatedStorage.Assets.Effects.Mob["Corrupted Medic"].Beams:GetChildren() do
						local corruptedSentryBeamAttachment = currentTarget.PrimaryPart
							and currentTarget.PrimaryPart:FindFirstChild("CorruptedSentryBeamAttachment")

						if not corruptedSentryBeamAttachment then
							corruptedSentryBeamAttachment = Instance.new("Attachment")
							corruptedSentryBeamAttachment.Name = "CorruptedSentryBeamAttachment"
							corruptedSentryBeamAttachment.Parent = currentTarget.PrimaryPart
						end

						local clone = child:Clone()
						clone.Attachment0 = start
						clone.Attachment1 = corruptedSentryBeamAttachment
						clone.Parent = workspace.Trash
						table.insert(clones, clone)
					end

					self._beams = clones
				end
			else
				self._animations.Shoot:Stop()
				clearBeams()
			end
		end
	}
end

return Animator