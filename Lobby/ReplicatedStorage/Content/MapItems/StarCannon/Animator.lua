local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Moonlite = require(ReplicatedStorage.Client.Modules.Moonlite)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)

local v = { on = 121370449791581, humLoop = 76986390773985 }

local function StarCannonInitialize(folder, p, object)
	local v2 = {}

	v2.maid = Maid.new()
	v2.sounds = {}

	function v2.Destroy(_)
		v2.maid:Sweep()
	end

	for k, v3 in pairs(v) do
		local create = Create("Sound", {
			Name = k,
			SoundId = "rbxassetid://" .. tostring(v3),
			Volume = 1,
			Looped = string.match(k, "Loop$"),
			Parent = folder.RotationPart
		})

		v2.maid:Mark(create)

		v2.sounds[k] = create
	end

	local _position = folder.RotationPart.Position
	local cframe = folder.RotationPart.CFrame
	local v3 = cframe * CFrame.Angles(0.5235987755982988, 0, 0)

	local hitSoundAttachment = Instance.new("Attachment")
	hitSoundAttachment.Name = "HitSoundAttachment"
	hitSoundAttachment.Parent = workspace.Terrain
	local create = Create("Sound", {
		Name = "HitSound",
		SoundId = "rbxassetid://133203273388015",
		Volume = 7,
		Parent = hitSoundAttachment
	})

	local cframeValue = Instance.new("CFrameValue")
	cframeValue.Value = cframe

	local v4 = SpringClass.new(0, 0.2, 12)
	local v5 = SpringClass.new(0, 0.45, 10)

	v2.maid:Mark(RunService.Heartbeat:Connect(function()
		local p2 = v4.p
		folder.RotationPart.CFrame = cframeValue.Value * CFrame.Angles(math.rad(p2), 0, 0) * CFrame.new(0, 0, v5.p)

		folder.CannonFoundation.FoundationPart2.Orientation = Vector3.new(0, folder.RotationPart.Orientation.Y + 90, 0)
	end))

	function v2:_updateEnabled(enabled: boolean)
		if enabled then
			v2.sounds.humLoop:Play()
			v2.sounds.on:Play()
		end

		folder.Attachment.AmountText.Enabled = enabled
		folder.Attachment.Images.Enabled = enabled

		if enabled then
			for _, descendant in folder:GetDescendants() do
				if descendant:IsA("SurfaceAppearance") then
					TweenService:Create(
						descendant,
						TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Color = Color3.new(1, 1, 1) }
					):Play()
				end

				if descendant:IsA("BasePart") then
					TweenService:Create(
						descendant,
						TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Transparency = 0 }
					):Play()
				end
			end

			TweenService:Create(cframeValue, TweenInfo.new(1, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
				Value = v3
			}):Play()

			TimescaleUtilities.Delay(0.95, function()
				TweenService:Create(folder.StarCannon.Neon, TweenInfo.new(0.8), {
					Color = Color3.fromRGB(255, 159, 70)
				}):Play()

				TweenService:Create(
					workspace.Map.Environment.StarCannonLight.LightAttachment.SpotLight,
					TweenInfo.new(8, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out),
					{ Brightness = 7.5 }
				):Play()

				for _, emitter in workspace.Map.Environment.StarCannonLight:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = true
					end
				end

				v4.v += 70
			end)
		else
			for _, surfaceAppearance in folder:GetDescendants() do
				if surfaceAppearance:IsA("SurfaceAppearance") then
					TweenService:Create(
						surfaceAppearance,
						TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Color = Color3.new(0, 0, 0) }
					):Play()
				end
			end
		end
	end

	function v2:Shoot()
		if not self._vfxPlayer then
			local starCannonVFX = folder.StarCannon.StarCannonVFX
			local player = Moonlite.CreatePlayer(starCannonVFX)
			player.Looped = false
			player.RestoreDefaults = false
			self._vfxPlayer = player
		end

		self._vfxPlayer.TimePosition = 0
		self._vfxPlayer:Play()
	end

	function v2:_flash()
		TweenService:Create(Lighting, TweenInfo.new(0.06), { ExposureCompensation = 2 }):Play()
		TimescaleUtilities.Delay(0.06, function()
			TweenService:Create(Lighting, TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				ExposureCompensation = 0
			}):Play()
		end)
	end

	function v2:_animateVignette(data)
		VignetteStore.setAnimationData({
			transparency = data.transparency,
			tweenInfo = data.tweenInfo,
			color = data.color
		})
	end

	function v2.Initialize(_)
		v2.Executables = {
			Shoot = function(self)
				local lord_Exo = workspace:FindFirstChild("Lord_Exo")
				TweenService:Create(cframeValue, TweenInfo.new(1, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
					Value = CFrame.new(v3.Position, self or lord_Exo.PrimaryPart.Root.Torso.WorldPosition)
				}):Play()

				TimescaleUtilities.Delay(0.45, function()
					TweenService:Create(
						folder.StarCannon.Neon,
						TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						{ Color = Color3.fromRGB(255, 70, 230) }
					):Play()

					v2:_animateVignette({
						transparency = 0,
						tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
						color = Color3.new(0, 0, 0)
					})

					folder.StarCannon.CannonPart2.BeamEnd.WorldPosition = self
						or lord_Exo.PrimaryPart.Root.Torso.WorldPosition

					folder.StarCannon.CannonPart2.Fire:Play()
					v2:Shoot()

					task.delay(0.76, function()
						TweenService:Create(folder.StarCannon.Neon, TweenInfo.new(0.03), {
							Color = Color3.fromRGB(255, 255, 255)
						}):Play()

						task.delay(0.05, function()
							TweenService:Create(
								folder.StarCannon.Neon,
								TweenInfo.new(4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
								{ Color = Color3.fromRGB(255, 159, 70) }
							):Play()
						end)

						v5.v += 80
						Shaker:Shake({ 5, 25, 0, 2, 5 }, 0.5, 2)

						if not self then
							hitSoundAttachment.WorldPosition = folder.StarCannon.CannonPart2.BeamEnd.WorldPosition
							create:Play()
						end

						v2:_flash()
						v2:_animateVignette({
							transparency = 1,
							tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
							color = Color3.new(0, 0, 0)
						})
					end)
				end)
			end
		}

		v2:_updateEnabled(object:WaitForState("Enabled"))
		object:GetStateChangedSignal("Enabled"):Connect(function(p2)
			v2:_updateEnabled(p2)
		end)

		local function updateBatteries(batteries)
			folder.Attachment.AmountText.TextLabel.Text = `{batteries} | 3`

			for i = 1, p.MaxBatteries do
				local v6 = folder.Attachment.Images.Holder[tostring(i)]
				v6.ImageColor3 = Color3.new()
				v6.ImageTransparency = 0.44
			end

			for i = 1, batteries do
				local v6 = folder.Attachment.Images.Holder[tostring(i)]
				v6.ImageColor3 = Color3.fromRGB(255, 208, 0)
				v6.ImageTransparency = 0
			end
		end

		object:GetStateChangedSignal("Batteries"):Connect(updateBatteries)
		updateBatteries(object:WaitForState("Batteries"))
	end

	function v2.Step(_, _) end

	return v2
end

return { new = StarCannonInitialize }