local Humanoid = script.Parent:WaitForChild("Humanoid")
local animation = script:GetAttribute("Animation")
local animation2 = Instance.new("Animation")
animation2.AnimationId = `rbxassetid://{animation}`
local track = Humanoid.Animator:LoadAnimation(animation2)
track.Looped = true
track:Play()