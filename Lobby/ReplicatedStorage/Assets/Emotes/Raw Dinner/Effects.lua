game:GetService("TweenService")

return {
	Eat = function(_, instance)
		local meat = instance:FindFirstChild("Meat")

		if meat then
			local sound = meat.Handle.EatSound:Clone()
			sound.Name = "Sound"
			sound.PlaybackSpeed = Random.new():NextNumber(0.8, 1.2)
			sound.Parent = meat.Handle
			sound:Play()
			game.Debris:AddItem(sound, sound.TimeLength)

			meat.Handle.Crumbs:Emit(10)
		end
	end
}