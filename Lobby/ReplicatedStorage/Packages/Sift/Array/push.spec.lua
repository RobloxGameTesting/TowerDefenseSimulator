return function()
	local push = require(script.Parent.push)

	it("should return an array with new value(s) added", function()
		local v = push({ 1, 2, 3 }, "Hello")

		expect(v).to.be.a("table")
		expect(#v).to.equal(4)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).to.equal("Hello")
	end)

	it("should not modify the original array", function()
		local v = { 1, 2, 3 }

		push(v, "Hello")

		expect(v).to.be.a("table")
		expect(#v).to.equal(3)

		expect(v[1]).to.equal(1)
		expect(v[2]).to.equal(2)
		expect(v[3]).to.equal(3)
		expect(v[4]).never.to.be.ok()
	end)
end