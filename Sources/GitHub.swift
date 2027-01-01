import Foundation

let calendarQuery = """
    query($to: DateTime!) { viewer { contributionsCollection(to: $to) { contributionCalendar {
      weeks { contributionDays { date contributionCount } }
    } } } }
    """

func fetchDays(until date: String) throws -> [Day] {
    let gh = Process()
    let output = Pipe()
    gh.executableURL = URL(filePath: "/usr/bin/env")
    gh.arguments = [
        "PATH=/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin",
        "gh", "api", "graphql",
        "-f", "query=\(calendarQuery)",
        "-f", "to=\(date)T23:59:59Z",
        "--jq", "[.data.viewer.contributionsCollection.contributionCalendar.weeks[].contributionDays[]]",
    ]
    gh.standardOutput = output
    try gh.run()
    let timeout = DispatchWorkItem { gh.terminate() }
    DispatchQueue.global().asyncAfter(deadline: .now() + 30, execute: timeout)
    defer { timeout.cancel() }
    return try JSONDecoder().decode([Day].self, from: output.fileHandleForReading.readDataToEndOfFile())
}
