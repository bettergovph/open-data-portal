/// <reference types="node" />

import { execFileSync } from "node:child_process"
import { describe, expect, it } from "vite-plus/test"

describe("formatDate", () => {
  it.each([
    ["America/Los_Angeles", "Oct 7, 2025"],
    ["Asia/Manila", "Oct 8, 2025"],
  ])("preserves catalog dates and localizes timestamps in %s", (timeZone, localDate) => {
    const moduleUrl = new URL("./utils.ts", import.meta.url).href
    const script = `
      import { formatDate } from ${JSON.stringify(moduleUrl)}
      console.log(JSON.stringify(["2025-10-08", "2025-10-08T00:00:00Z", ""].map(formatDate)))
    `
    const output = execFileSync(process.execPath, ["--input-type=module", "-e", script], {
      encoding: "utf8",
      env: { ...process.env, TZ: timeZone },
    })
    expect(JSON.parse(output)).toEqual(["Oct 8, 2025", localDate, "N/A"])
  })
})
