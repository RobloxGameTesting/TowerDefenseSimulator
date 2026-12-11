return function()
	local GameRules = require(script.Parent.GameRules)

	describe("Sensible defaults", function()
		it("Should have Invincible set to false", function()
			expect(GameRules.Get("Invincible")).to.equal(false)
		end)

		it("Should have InfiniteConsumables set to false", function()
			expect(GameRules.Get("InfiniteConsumables")).to.equal(false)
		end)

		it("Should have NoConsumableCooldowns set to false", function()
			expect(GameRules.Get("NoConsumableCooldowns")).to.equal(false)
		end)

		it("Should have InfiniteCash set to false", function()
			expect(GameRules.Get("InfiniteCash")).to.equal(false)
		end)

		it("Should have ProgressionDisabled set to false", function()
			expect(GameRules.Get("ProgressionDisabled")).to.equal(false)
		end)

		it("Should have MusicEnabled set to true", function()
			expect(GameRules.Get("MusicEnabled")).to.equal(true)
		end)

		it("Should have VoteSkipEnabled set to true", function()
			expect(GameRules.Get("VoteSkipEnabled")).to.equal(true)
		end)

		it("Should have HiddenWave set to false", function()
			expect(GameRules.Get("HiddenWave")).to.equal(false)
		end)
	end)
end