import assert from "node:assert/strict"
import { it } from "node:test"
import { stepStop } from "../src/cursor.ts"

it("moves between rooms and the whole home, wrapping in both directions", () => {
  const stops = ["room:a", "room:b", "home"]
  assert.equal(stepStop(stops, "room:a", 1), "room:b")
  assert.equal(stepStop(stops, "room:a", -1), "home")
  assert.equal(stepStop(stops, "home", 1), "room:a")
  assert.equal(stepStop(stops, "room:removed", 1), "room:a")
  assert.equal(stepStop([], "", 1), "")
})
