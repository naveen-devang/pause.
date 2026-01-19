import UserNotifications
import UIKit

class NotificationManager {
    static let shared = NotificationManager()
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }
    
    func scheduleNotifications(for item: ImpulseItem) {
        let center = UNUserNotificationCenter.current()
        
        let total = item.waitDuration
        let intervals = [0.25, 0.50, 0.75, 1.00]
        
        for percent in intervals {
            let delay = total * percent
            let triggerDate = item.startedAt.addingTimeInterval(delay)
            let timeRemaining = triggerDate.timeIntervalSinceNow
            
            if timeRemaining > 0 {
                let content = UNMutableNotificationContent()
                if percent < 1.0 {
                    content.title = "Impulse Timer"
                    content.body = "You've waited \(Int(percent * 100))% for \(item.name). Still want it?"
                } else {
                    content.title = "Time's Up"
                    content.body = "You waited for \(item.name). Do you still want it?"
                    content.sound = .default
                }
                
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeRemaining, repeats: false)
                let request = UNNotificationRequest(identifier: "\(item.id.uuidString)-\(Int(percent * 100))", content: content, trigger: trigger)
                
                center.add(request)
            }
        }
    }
    
    func cancelNotifications(for item: ImpulseItem) {
        let center = UNUserNotificationCenter.current()
        let ids = [25, 50, 75, 100].map { "\(item.id.uuidString)-\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
