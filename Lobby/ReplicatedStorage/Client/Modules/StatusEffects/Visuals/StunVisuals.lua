local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)

local particles = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Particles")
local StunVisuals = {}

function StunVisuals.onAdded(state, p)
	if p.definitionName ~= Enum2.StatusEffect.Stunned then
		return nil
	end

	local model = state.Model
	local primaryPart = model and model.PrimaryPart

	if not primaryPart then
		return nil
	end

	local v = state.BaseStunParticles

	if not (v and v.Parent) then
		local dizzy = particles:FindFirstChild("Dizzy")

		if not dizzy then
			return nil
		end

		v = dizzy:Clone()
		v.Parent = workspace.Trash
		TransientVFX.track(v, { profileName = "BaseStun" })
		v.Anchored = false

		if state.Maid then
			state.Maid:Mark(v)
		end

		state.BaseStunParticles = v
	end

	local rotate = v:FindFirstChild("Rotate")

	if rotate and rotate:IsA("JointInstance") then
		rotate.Part1 = primaryPart
	end

	EmitterManager.toggle(v, true)

	local sound = v:FindFirstChild("Sound", true)

	if sound and sound:IsA("Sound") then
		EasySound.Play({
			id = sound.SoundId,
			position = primaryPart.Position,
			volume = sound.Volume,
			playbackSpeed = sound.PlaybackSpeed,
			soundGroupName = "Towers"
		})
	end

	return { effect = v }
end

function StunVisuals.onRemoved(state, _, p)
	if not (p and p.effect) then
		return
	end

	local effect = p.effect
	EmitterManager.toggle(effect, false)

	if state.BaseStunParticles == effect then
		state.BaseStunParticles = nil
	end

	if state.Maid then
		state.Maid:Unmark(effect)
	end

	Debris:AddItem(effect, 3)
end

return StunVisuals