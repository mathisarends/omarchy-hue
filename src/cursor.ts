/** Ordered room, zone, home or setup keys. Selection survives bridge snapshots by ID. */
export function stepStop(stops: string[], current: string, delta: number): string {
  if (!stops.length) {
    return ""
  }
  const index = stops.indexOf(current)
  return index < 0 ? stops[0] : stops[(index + delta + stops.length) % stops.length]
}
