local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BulletProjectile = require(ReplicatedStorage.Client.Modules.VisualEffects.BulletProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local function fireBulletPart(p, childName, worldPosition, goal, p2)
	if SettingsController.Game:Get("Bullet Trails") == false then
		return
	end

	local part = ReplicatedStorage.Assets.Effects.Projectile:FindFirstChild(childName)

	if not (part and part:IsA("BasePart")) then
		return
	end

	local duration = (p.Model.FlightPos.Position - goal).Magnitude / p2

	if duration <= 0 or (goal - worldPosition).Magnitude <= 0 then
		return
	end

	BulletProjectile.Fire({
		template = part,
		start = worldPosition,
		goal = goal,
		duration = duration,
		maid = p.Maid
	})
end

return {
	BULLET = {
		Moon = function(p, p2, p3, goal)
			fireBulletPart(
				p,
				p2 >= 5 and "MoonAcePilotMaxBullet" or "MoonAcePilotBaseBullet",
				p3.WorldPosition,
				goal,
				75
			)
		end
	},
	EXTRA_FIRE_END_SOUNDS = {
		Moon = {
			[5] = function(state)
				if state._fireLoop then
					state._fireLoop:Stop()
				end

				if not state._fireEnd then
					local fireEnd = state.Model.Weapon.Main:FindFirstChild("FireEnd")

					if not fireEnd or not fireEnd:IsA("Sound") or fireEnd.SoundId == "" then
						return
					end

					local fireEnd2 = EasySound.Create({
						id = fireEnd.SoundId,
						parent = fireEnd.Parent,
						volume = fireEnd.Volume,
						audioGroup = "Towers"
					})

					state._fireEnd = fireEnd2
					state.Maid:Mark(function()
						fireEnd2:Stop()
						EasySound.Destroy(fireEnd2)
						state._fireEnd = nil
					end)
				end

				if not state._fireEnd.IsPlaying then
					state._fireEnd:SetAttribute("PlaybackSpeed", Random.new():NextNumber(0.85, 1.1))
					state._fireEnd.TimePosition = 0
					state._fireEnd:Play()
				end
			end
		},
		Default = {
			[5] = function(p, p2: number)
				if p2 > 0.85 then
					local fireEnd = p.Model.Weapon.Main:FindFirstChild("FireEnd")

					if fireEnd and fireEnd:IsA("Sound") then
						local v = string.match(fireEnd.SoundId or "", "%d+")
						local id = v and tonumber(v)

						if id then
							local volume = fireEnd.Volume
							TweenService:Create(EasySound.Play({
								id = id,
								parent = p.Model.Weapon.Main,
								volume = 0,
								playbackSpeed = 1 + Random.new():NextNumber(-0.05, 0.05),
								audioGroup = "Towers",
								destroyOnEnd = true
							}), TweenInfo.new(0.35), { Volume = volume }):Play()
						end
					end
				end
			end
		}
	},
	SHOOT_SOUNDS = {
		Moon = {
			[5] = function(object)
				if not object._fireLoop then
					local sound = object:_getWeaponConfigValue("FireSound")

					if not sound or not sound:IsA("Sound") or sound.SoundId == "" then
						return
					end

					local fireLoop = EasySound.Create({
						id = sound.SoundId,
						parent = sound.Parent,
						volume = sound.Volume,
						playbackSpeed = sound.PlaybackSpeed,
						looped = true,
						audioGroup = "Towers"
					})

					object._fireLoop = fireLoop
					object.Maid:Mark(function()
						fireLoop:Stop()
						EasySound.Destroy(fireLoop)
						object._fireLoop = nil
					end)
				end

				if not object._fireLoop.IsPlaying then
					object._fireLoop:Play()
				end
			end
		},
		Default = {
			[5] = function(object, p)
				task.spawn(function()
					for _ = 1, 10 do
						local shootSound = object:_shootSound(p)

						if shootSound then
							TweenService:Create(shootSound, TweenInfo.new(0.043), { Volume = 0 }):Play()
						end

						RunService.RenderStepped:Wait()
					end
				end)
			end
		}
	}
}