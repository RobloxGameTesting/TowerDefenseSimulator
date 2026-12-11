local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local clone = nil

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		humanoidRootPart.CFrame = CFrame.new(
			humanoidRootPart.CFrame.Position,
			(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
		)
	end

	local v = Animation.new({
		Track = self.Model.Animations.Shield,
		Target = self.Model.AnimationController
	}):Play()

	self.Executables = {
		Face = function(p)
			self.Face(p)
		end,
		Hammer = function(list, duration, p)
			local v2 = false
			local radius = p or self.Stats.HammerRadius or 5

			local v3 = Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			v3:GetMarkerReachedSignal("Action"):Connect(function(p2)
				if p2 == "Throw" then
					clone = self.Model.Hammer:Clone()
					clone.PrimaryPart.Anchored = true
					clone.Parent = workspace.CurrentCamera

					for _, descendant in pairs(self.Model.Hammer:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Decal") then
							descendant.Transparency = 1
						end
					end

					for i = 1, #list do
						if not (clone ~= nil and v2 == false) then
							continue
						end

						TweenService:Create(
							clone.PrimaryPart,
							TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
							{
								CFrame = CFrame.new(list[i], clone.PrimaryPart.Position) * CFrame.Angles(1.5707963267948966, 0, 0)
							}
						):Play()
						self:Delay(duration)

						if clone == nil then
							continue
						end

						clone.Grip["Hit" .. i]:Play()
						coroutine.wrap(function(_)
							EffectsController.Explosion({
								["Position"] = list[i],
								Radius = radius,
								Color = BrickColor.new("White"),
								Sound = 440145223,
								Material = Enum.Material.Neon,
								Particles = false,
								Visible = true
							})
						end)(self)
					end

					v3.TimePosition = 1.4
				elseif p2 == "Return" then
					v2 = true
					TweenService:Create(
						clone.PrimaryPart,
						TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
						{ CFrame = self.Model.Hammer.PrimaryPart.CFrame }
					):Play()
					self:Delay(0.2)
					clone:Destroy()

					for _, descendant in pairs(self.Model.Hammer:GetDescendants()) do
						if descendant:IsA("BasePart") or descendant:IsA("Decal") then
							descendant.Transparency = 0
						end
					end
				end
			end)
		end,
		Shield = function()
			self.Model.Shield.Emitter:Emit(math.random(35, 45))
			self.Model.Shield.Break:Play()
			self.Model.Shield.Transparency = 1
			v:Stop()
		end,
		Death = function()
			Animation.new({
				Track = self.Model.Animations.Died,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Dead:Play()
		end
	}
end

return Animator