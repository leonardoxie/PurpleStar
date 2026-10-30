import Foundation
import CoreMotion
import UIKit

/// 摇动检测：摇动手机触发求签（2.8g 阈值 + 双摇确认 + 2 秒冷却）
final class ShakeDetector: ObservableObject {
    private let motion = CMMotionManager()
    private var lastTrigger = Date.distantPast
    private var firstShakeAt: Date?        // 双摇确认：第一次摇动的时间戳
    private var lastShakeSample = Date.distantPast
    var onShake: (() -> Void)?

    func start() {
        guard motion.isAccelerometerAvailable else { return }
        motion.accelerometerUpdateInterval = 1.0 / 20.0
        motion.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let d = data?.acceleration else { return }
            let mag = (d.x * d.x + d.y * d.y + d.z * d.z).squareRoot()
            guard mag > 2.8 else { return }
            let now = Date()
            // 同一次摇动的连续采样不算第二次：0.35 秒内只计一次
            guard now.timeIntervalSince(self.lastShakeSample) > 0.35 else { return }
            self.lastShakeSample = now
            // 双摇确认：1.2 秒内两次独立摇动才触发，否则重开窗口
            guard let first = self.firstShakeAt, now.timeIntervalSince(first) <= 1.2 else {
                self.firstShakeAt = now
                return
            }
            self.firstShakeAt = nil
            guard now.timeIntervalSince(self.lastTrigger) > 2 else { return }
            self.lastTrigger = now
            self.onShake?()
        }
    }

    func stop() {
        motion.stopAccelerometerUpdates()
    }
}

/// 轻量触感（开签/打卡的情绪物理层）
enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let g = UIImpactFeedbackGenerator(style: style)
        g.impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
