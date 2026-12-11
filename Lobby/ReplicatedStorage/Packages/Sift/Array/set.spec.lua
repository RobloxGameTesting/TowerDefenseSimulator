return function()
	local set = require(script.Parent.set)

	it("should set the given value in the given array", function()
		local v = set({ 1, 2, 3 }, 2, 4)

		expect(v[2]).to.equal(4)
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		set(v, 2, 4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
	end)
end