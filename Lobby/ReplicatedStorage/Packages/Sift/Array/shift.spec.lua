return function()
	local shift = require(script.Parent.shift)

	it("should remove the first item from the array", function()
		local v = shift({ 1, 2, 3 })

		expect(v[1]).to.equal(2)
		expect(v[2]).to.equal(3)
		expect(v[3]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		shift(v)

		expect(v[1]).to.equal(1)
	end)

	it("should shift given a number of items to remove", function()
		local v = shift({ 1, 2, 3, 4, 5 }, 2)

		expect(v[1]).to.equal(3)
		expect(v[2]).to.equal(4)
		expect(v[3]).to.equal(5)
		expect(v[4]).never.to.be.ok()
	end)
end