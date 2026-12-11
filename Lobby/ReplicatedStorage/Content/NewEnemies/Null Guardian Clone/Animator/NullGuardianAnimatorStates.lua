return {
	{
		name = "Walk",
		onEnter = function(p)
			p.animations.WalkAnimation:Play()
		end
	},
	{
		name = "Death",
		onEnter = function(state)
			if not state._isDead then
				state.animations.Death:Play()
				state._isDead = true

				if state._nullBubbleEffect then
					state._nullBubbleEffect:Destroy()
				end
			end
		end
	}
}