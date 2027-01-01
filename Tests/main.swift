func grass(_ counts: [Int]) -> Grass {
    let days = counts.enumerated().map { Day(date: String(1000 + $0.offset), contributionCount: $0.element) }
    return Grass(days: days, today: days.last!.date)
}

func check<T: Equatable>(_ name: String, _ actual: T, _ expected: T) {
    print(actual == expected ? "✅" : "❌", name, actual)
    precondition(actual == expected, "expected \(expected)")
}

func ones(_ count: Int) -> [Int] { Array(repeating: 1, count: count) }

check("土", grass([0, 0]).label, "🟫 0")
check("芽", grass([0, 1]).label, "🌱 1")
check("6日", grass([0] + ones(6)).label, "🌱 6")
check("7日", grass([0] + ones(7)).label, "🌿 7")
check("30日", grass([0] + ones(30)).label, "🌾 30")
check("100日", grass([0] + ones(100)).label, "🌳 100")
check("364日", grass([0] + ones(364)).label, "🌳 364")
check("365日", grass(ones(366)).label, "🦜 365+")

check("今日まだ", grass([0] + ones(12) + [0]).label, "🥀 12")
check("今日まだのセリフ", grass([1, 0]).line, "水、まだ？")
check("通知", grass([0] + ones(12) + [0]).lastWords, "12日生きた。今夜が峠です")
check("昨日サボると枯れる", grass(ones(12) + [0, 0]).label, "🟫 0")

check("享年", grass([0] + ones(37) + [0, 0, 1]).ancestor, 37)
check("枯れた直後の享年", grass([0] + ones(37) + [0, 0]).ancestor, 37)
check("先代なし", grass([0, 1, 1]).ancestor, 0)
