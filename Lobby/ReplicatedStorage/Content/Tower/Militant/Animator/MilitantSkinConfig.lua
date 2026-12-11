local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
return {
	SuperFan = {
		dontLoadAnimations = true,
		onInit = function(state)
			state._sounds = {}

			for _, sound in state.Model:GetDescendants() do
				if not (sound:IsA("Sound") and sound.Name == "Loop") then
					continue
				end

				sound.PlaybackSpeed = 0
				table.insert(state._sounds, sound)
			end

			state._timer = Cooldown.new(0)
			state.Maid:Mark(state._timer)
		end,
		onFire = function(object, _, worldPosition)
			local loop = object.Model.Weapon.Gun.Configuration.Handle.Value.Loop

			object._currentFireEffect = loop.Parent.Attachment

			for _, effect in object._currentFireEffect:GetChildren() do
				if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
					effect.Enabled = true
				end
			end

			object._currentFireEffect.Attachment.WorldPosition = worldPosition

			if not object._aiming then
				TweenService:Create(loop, TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
					PlaybackSpeed = loop:GetAttribute("Playback"),
					Volume = 0.1
				}):Play()

				loop:Play()

				if object._currentFireAnimation then
					object._currentFireAnimation:Stop()
				end

				object._aiming = true
				object:Animate("Intro")
				object._currentFireAnimation = object:Animate("FireLoop")
			end

			object._timer:setTime(1)
		end,
		onIdle = function(object)
			if object._currentFireEffect then
				for _, effect in object._currentFireEffect:GetChildren() do
					if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
						effect.Enabled = false
					end
				end
			end

			if object._aiming and not object._timer:isActive() then
				for _, instance in object._sounds do
					TweenService:Create(instance, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						PlaybackSpeed = 0.2
					}):Play()
					TweenService:Create(instance, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Volume = 0
					}):Play()
				end

				object._currentFireAnimation:Stop()
				object:Animate("Outro")
				object._aiming = false
			end
		end
	}
}