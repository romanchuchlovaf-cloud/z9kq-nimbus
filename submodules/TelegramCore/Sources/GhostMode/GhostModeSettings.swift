import Foundation

public final class GhostModeSettings {
    public static let shared = GhostModeSettings()

    private let defaults: UserDefaults
    private let readGateLock = NSLock()
    private var allowReadValue = false
    private var allowReadResetAfter = 0

    private enum Key {
        static let sendReadPackets = "ghost_sendReadPackets"
        static let sendOnlinePackets = "ghost_sendOnlinePackets"
        static let sendUploadTyping = "ghost_sendUploadTyping"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var sendReadPackets: Bool {
        get {
            return self.defaults.object(forKey: Key.sendReadPackets) as? Bool ?? true
        }
        set {
            self.defaults.set(newValue, forKey: Key.sendReadPackets)
        }
    }

    public var sendOnlinePackets: Bool {
        get {
            return self.defaults.object(forKey: Key.sendOnlinePackets) as? Bool ?? true
        }
        set {
            self.defaults.set(newValue, forKey: Key.sendOnlinePackets)
        }
    }

    public var sendUploadTyping: Bool {
        get {
            return self.defaults.object(forKey: Key.sendUploadTyping) as? Bool ?? true
        }
        set {
            self.defaults.set(newValue, forKey: Key.sendUploadTyping)
        }
    }

    public var isGhostModeActive: Bool {
        return !self.sendReadPackets && !self.sendOnlinePackets && !self.sendUploadTyping
    }

    public func setGhostMode(_ enabled: Bool) {
        self.sendReadPackets = !enabled
        self.sendOnlinePackets = !enabled
        self.sendUploadTyping = !enabled
    }

    public func toggleGhostMode() {
        self.setGhostMode(!self.isGhostModeActive)
    }

    public func setAllowReadPacket(_ allowed: Bool, resetAfter: Int) {
        self.readGateLock.lock()
        self.allowReadValue = allowed
        self.allowReadResetAfter = resetAfter
        self.readGateLock.unlock()
    }

    public var allowReadPacket: Bool {
        if self.sendReadPackets {
            return true
        }
        self.readGateLock.lock()
        defer {
            self.readGateLock.unlock()
        }
        if self.allowReadResetAfter == -1 {
            return self.allowReadValue
        }
        if self.allowReadResetAfter > 0 {
            self.allowReadResetAfter -= 1
            let current = self.allowReadValue
            if self.allowReadResetAfter == 0 {
                self.allowReadValue = false
            }
            return current
        }
        return self.allowReadValue
    }
}