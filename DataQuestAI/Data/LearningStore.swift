import Foundation

final class LearningStore {
    static let shared = LearningStore()
    private let defaults = UserDefaults.standard
    private let savedKey = "dq.saved"
    private let completedKey = "dq.completed"
    private let quizBestKey = "dq.quiz.best"
    private let quizAttemptsKey = "dq.quiz.attempts"
    private let quizXPKey = "dq.quiz.xp"
    var saved: Set<String> { Set(defaults.stringArray(forKey: savedKey) ?? []) }
    var completedCount: Int { defaults.integer(forKey: completedKey) }
    var bestQuizScore: Int { defaults.integer(forKey: quizBestKey) }
    var quizAttempts: Int { defaults.integer(forKey: quizAttemptsKey) }
    var xp: Int { completedCount * 120 + saved.count * 20 + defaults.integer(forKey: quizXPKey) }
    func recordQuiz(score: Int) {
        defaults.set(quizAttempts + 1, forKey: quizAttemptsKey)
        defaults.set(max(bestQuizScore, score), forKey: quizBestKey)
        defaults.set(defaults.integer(forKey: quizXPKey) + score * 15, forKey: quizXPKey)
    }
    func toggleSaved(_ item: StudyResource) {
        var keys = saved
        if keys.contains(item.key) { keys.remove(item.key) } else { keys.insert(item.key) }
        defaults.set(Array(keys), forKey: savedKey)
    }
    func complete(_ item: StudyResource) {
        var keys = Set(defaults.stringArray(forKey: completedKey + ".ids") ?? [])
        guard keys.insert(item.key).inserted else { return }
        defaults.set(Array(keys), forKey: completedKey + ".ids")
        defaults.set(keys.count, forKey: completedKey)
    }
}
