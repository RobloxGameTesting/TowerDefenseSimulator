return function()
	local delete = require(script.Parent.delete)

	it("should delete a value from a set", function()
		local v = { hello = true }

		local v2 = delete(v, "hello")

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal(nil)
	end)

	it("should not modify the original set", function()
		local v = { hello = true }

		delete(v, "hello")

		expect(v).to.be.a("table")
		expect(v.hello).to.equal(true)
	end)
end