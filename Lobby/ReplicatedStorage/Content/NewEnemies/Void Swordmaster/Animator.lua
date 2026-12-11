local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local VoidSwordmaster = ReplicatedStorage.Assets.Effects.Mob.VoidSwordmaster

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "VoidTear",
			onEnter = function(position: Vector3, p: number)
				self:Face(position, TweenInfo.new())
				self._animations.VoidTear:Play()

				self:Delay(4.7, function()
					if self:IsAlive() then
						EasySound.Play({
							id = "rbxassetid://119055402065449",
							parent = self.Model.PrimaryPart,
							audioGroup = "Enemies",
							volume = 0.5,
							destroyOnEnd = true
						})
					end
				end)

				self:Delay(2, function()
					if self:IsAlive() then
						EasySound.Play({
							id = "rbxassetid://133797969140431",
							parent = self.Model.PrimaryPart,
							audioGroup = "Enemies",
							volume = 0.5,
							destroyOnEnd = true
						})
					end
				end)

				local position2 = self.Model.PrimaryPart.Position
				local vector3 = Vector3.new(position.X - position2.X, 0, position.Z - position2.Z)
				local v = math.atan2(vector3.X, vector3.Z)
				local stats = self.Stats
				local voidTearHitbox = stats.VoidTearHitbox

				local function spawnSlash(p2: number)
					local clone = VoidSwordmaster.VoidSlash:Clone()
					clone.Size = Vector3.new(voidTearHitbox.X, clone.Size.Y, voidTearHitbox.Z)
					clone.Parent = workspace.Trash
					clone.Anchored = true
					clone.CFrame = CFrame.new(position) * CFrame.fromEulerAnglesYXZ(0, p2, 0)
					self.Maid:Mark(clone)
					EmitterManager.toggle(clone, true)
					EmitterManager.manualEmit(clone)
					return clone
				end

				local v2 = {}

				for _, voidTearSlashAngle in stats.VoidTearSlashAngles do
					table.insert(v2, spawnSlash(v + math.rad(voidTearSlashAngle)))
				end

				self:Wait(p)
				Shaker:Shake({ 1.5, 10, 0.1, 1 }, 0.2, 0.5, { position = position, radius = 120 })

				for _, v3 in v2 do
					v3:Destroy()
				end

				local voidTearExplosionCount = stats.VoidTearExplosionCount
				local v3 = voidTearHitbox.Z / 2

				for _, voidTearSlashAngle in stats.VoidTearSlashAngles do
					for _, v4 in { 1, -1 } do
						local v5 = v + math.rad(voidTearSlashAngle)

						if v4 == -1 then
							v5 += 3.141592653589793
						end

						local vector3_2 = Vector3.new(math.sin(v5), 0, (math.cos(v5)))

						for i = 1, voidTearExplosionCount do
							local v6 = position + vector3_2 * (i / voidTearExplosionCount * v3)
							local clone = VoidSwordmaster.VoidExplosion:Clone()
							clone.Size = Vector3.new(voidTearHitbox.X, clone.Size.Y, voidTearHitbox.X)
							clone.Parent = workspace.Trash
							clone.Anchored = true
							clone.CFrame = CFrame.new(v6)
							self.Maid:Mark(clone)
							EasySound.Play({
								id = "rbxassetid://105120922633794",
								parent = clone,
								audioGroup = "Enemies",
								volume = 0.5,
								destroyOnEnd = true
							})

							EmitterManager.toggle(clone, true)
							EmitterManager.manualEmit(clone)
							self:Delay(2, function()
								local surfaceGui = clone:FindFirstChildWhichIsA("SurfaceGui", true)

								if surfaceGui then
									for _, image in surfaceGui:GetDescendants() do
										if image:IsA("ImageLabel") then
											TweenService:Create(image, TweenInfo.new(0.5), {
												ImageTransparency = 1
											}):Play()
										end
									end

									self:Wait(0.5)
								end

								if clone and clone.Parent then
									clone:Destroy()
								end
							end)
						end
					end
				end
			end
		},
		{
			name = "ImpalingSword",
			onEnter = function(items)
				self._animations.ImpalingSword:Play()

				EasySound.Play({
					id = "rbxassetid://72911576315131",
					parent = self.Model.PrimaryPart,
					audioGroup = "Enemies",
					volume = 0.5,
					destroyOnEnd = true
				})

				self:Wait(self.Stats.ImpalingSwordStartDelay)

				for k, position in items do
					self:Delay(k * self.Stats.ImpalingSwordBladeDelay, function()
						Shaker:Shake({ 0.75, 10, 0.1, 1 }, 0.15, 0.4, {
							position = position,
							radius = 90
						})

						local clone = VoidSwordmaster.VoidExplosion:Clone()
						clone.Parent = workspace.Trash
						clone.Anchored = true
						clone.CFrame = CFrame.new(position)
						self.Maid:Mark(clone)
						EmitterManager.toggle(clone, true)
						EmitterManager.manualEmit(clone)
						self:Delay(2, function()
							local surfaceGui = clone:FindFirstChildWhichIsA("SurfaceGui", true)

							if surfaceGui then
								for _, image in surfaceGui:GetDescendants() do
									if image:IsA("ImageLabel") then
										TweenService:Create(image, TweenInfo.new(0.5), {
											ImageTransparency = 1
										}):Play()
									end
								end

								self:Wait(0.5)
							end

							if clone and clone.Parent then
								clone:Destroy()
							end
						end)
					end)
				end
			end
		},
		{
			name = "Rage",
			onEnter = function()
				self._animations.Rage:Play()
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end
	}
end

return Animator