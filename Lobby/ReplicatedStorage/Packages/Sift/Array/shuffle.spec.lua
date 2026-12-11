return function()
	local shuffle = require(script.Parent.shuffle)

	it("should return a shuffled array", function()
		local v = { 1, 2, 3 }

		local v2 = shuffle(v)

		expect(v2).to.be.a("table")
		expect(#v2).to.equal(3)
		expect(v2).never.to.equal(v)
	end)
end