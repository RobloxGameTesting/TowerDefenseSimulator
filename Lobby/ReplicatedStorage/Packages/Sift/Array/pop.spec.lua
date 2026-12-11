return function()
	local pop = require(script.Parent.pop)

	it("should remove the last element of the given array", function()
		local v = pop({ 1, 2, 3 })

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).never.to.be.ok()
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		pop(v)

		expect(v[3]).to.equal(3)
	end)

	it("should pop multiple elements from the array", function()
		local v = pop({ 1, 2, 3, 4, 5 }, 2)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).never.to.be.ok()
	end)
end