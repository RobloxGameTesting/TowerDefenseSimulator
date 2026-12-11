local TweenService = game:GetService("TweenService")

local parent = script.Parent.Parent
local Types = require(parent.Types)
require(parent.Timezone)

return Types({
	name = "Example",
	startsAt = DateTime.fromUniversalTime(2023, 1, 1),
	endsAt = DateTime.fromUniversalTime(2023, 12, 25),
	nights = {
		{
			map = "Crossroads",
			startsAt = DateTime.fromUniversalTime(2023, 8, 24)
		},
		{
			map = "Four Seasons",
			startsAt = DateTime.fromUniversalTime(2023, 8, 25)
		},
		{
			map = "Chess Board",
			startsAt = DateTime.fromUniversalTime(2023, 8, 26)
		},
		{
			map = "Candy Valley",
			startsAt = DateTime.fromUniversalTime(2023, 8, 27)
		}
	},
	init = function(player)
		player.Character.Parent = nil
		player.Model.Statue.Transparency = 0
		player.Interaction.Enabled = false
	end,
	intro = function(p)
		local tweenInfo = TweenInfo.new(2)

		TweenService:Create(p.Model.Lock.Tombstone, tweenInfo, {
			Position = p.Model.Lock.Tombstone.Position - Vector3.new(0, 4, 0)
		}):Play()

		TweenService:Create(p.Model.Lock.Lock, tweenInfo, {
			Position = p.Model.Lock.Lock.Position - Vector3.new(0, 4, 0)
		}):Play()

		p.Model.Lock.Tombstone.Sink:Play()
		p.Model.Lock.Tombstone.Dirt.Enabled = true

		task.wait(tweenInfo.Time)
	end,
	unlock = function(player)
		player.Model.Statue.Transparency = 1
		player.Model.Statue.Break:Play()
		player.Model.Statue.StoneParticle:Emit(50)
		player.Model.Lock:Destroy()

		player.Character.Parent = player.Model
		player.Interaction.Enabled = true
	end,
	countDown = function(p, p2: number)
		local lock = p.Model:FindFirstChild("Lock")
		local counter = lock and lock:FindFirstChild("Counter", true)

		if not counter then
			return
		end

		counter.Text = `Days: {math.floor(p2 / 86400)}, Hours: {math.floor(p2 / 3600 % 24)}\nMinutes: {math.floor(p2 / 60 % 60)}, Seconds: {math.floor(p2 % 60)}`
	end
})