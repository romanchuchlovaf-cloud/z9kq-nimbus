import Foundation
import TelegramApi

enum GhostModeInterception<T> {
    case proceed
    case fake(T)
    case drop
}

enum GhostModeRequestInterceptor {
    private static let typingPacketNames: Set<String> = [
        "messages.setTyping",
        "messages.setEncryptedTyping"
    ]

    private static let readPacketNames: Set<String> = [
        "messages.readHistory",
        "messages.readEncryptedHistory",
        "messages.readDiscussion",
        "messages.readMessageContents",
        "channels.readHistory",
        "channels.readMessageContents"
    ]

    static func intercept<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>)) -> GhostModeInterception<T> {
        let settings = GhostModeSettings.shared
        let name = data.0.name

        if GhostModeRequestInterceptor.typingPacketNames.contains(name) {
            if !settings.sendUploadTyping {
                return GhostModeRequestInterceptor.fakeBool(data.2)
            }
            return .proceed
        }

        if GhostModeRequestInterceptor.readPacketNames.contains(name) {
            if !settings.sendReadPackets {
                if settings.allowReadPacket {
                    return .proceed
                }
                if name == "messages.readHistory" || name == "messages.readMessageContents" {
                    return GhostModeRequestInterceptor.fakeAffectedMessages(data.2)
                } else {
                    return GhostModeRequestInterceptor.fakeBool(data.2)
                }
            }
            return .proceed
        }

        return .proceed
    }

    private static func fakeBool<T>(_ deserialize: DeserializeFunctionResponse<T>) -> GhostModeInterception<T> {
        let buffer = Buffer()
        Api.Bool.boolTrue.serialize(buffer, true)
        if let result = deserialize.parse(buffer) {
            return .fake(result)
        }
        return .drop
    }

    private static func fakeAffectedMessages<T>(_ deserialize: DeserializeFunctionResponse<T>) -> GhostModeInterception<T> {
        let buffer = Buffer()
        Api.messages.AffectedMessages.affectedMessages(Api.messages.AffectedMessages.Cons_affectedMessages(pts: -1, ptsCount: 0)).serialize(buffer, true)
        if let result = deserialize.parse(buffer) {
            return .fake(result)
        }
        return .drop
    }
}