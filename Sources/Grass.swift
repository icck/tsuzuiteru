struct Day: Decodable {
    let date: String
    let contributionCount: Int
}

struct Stage {
    let from: Int
    let icon: String
    let title: String
    let line: String
}

let stages = [
    Stage(from: 0, icon: "🟫", title: "草も生えない", line: "（土です）"),
    Stage(from: 1, icon: "🌱", title: "草", line: "は、生えました…！"),
    Stage(from: 7, icon: "🌿", title: "草生える", line: "いい感じに茂ってきた。自分で言うけど"),
    Stage(from: 30, icon: "🌾", title: "大草原", line: "見渡すかぎり、俺"),
    Stage(from: 100, icon: "🌳", title: "草超えて森", line: "最近、鳥が住みはじめた"),
    Stage(from: 365, icon: "🦜", title: "森超えてアマゾン", line: "地球の酸素、だいたい俺"),
]

struct Grass {
    let streak: Int
    let today: Int
    let ancestor: Int

    init(days: [Day], today date: String) {
        let past = days.filter { $0.date < date }.map(\.contributionCount)
        let alive = past.reversed().prefix { $0 > 0 }.count
        today = days.first { $0.date == date }?.contributionCount ?? 0
        streak = alive + (today > 0 ? 1 : 0)
        ancestor = past.dropLast(alive).reversed().drop { $0 == 0 }.prefix { $0 > 0 }.count
    }

    var stage: Stage { stages.last { $0.from <= streak }! }
    var isThirsty: Bool { today == 0 && streak > 0 }
    var count: String { streak < 365 ? "\(streak)" : "365+" }
    var label: String { "\(isThirsty ? "🥀" : stage.icon) \(count)" }
    var line: String { isThirsty ? "水、まだ？" : stage.line }
    var lastWords: String { "\(count)日生きた。今夜が峠です" }
}
