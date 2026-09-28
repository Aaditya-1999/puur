//
//  AgoraManager.swift
//  Puur
//
//  Created by Admin on 07/01/26.
//

import Foundation
import AgoraRtcKit

final class AgoraManager: NSObject {

    // MARK: - Singleton
    static let shared = AgoraManager()
    private override init() {}

    // MARK: - Properties
    private var agoraKit: AgoraRtcEngineKit?
//    private(set) var isJoined: Bool = false
    var isJoined: Bool = false
    private var appId: String = AppConstants.AgoraAppId
    private var channelName: String?
    private var token: String?

    // MARK: - Setup (call ONCE at app launch)
    func setupAgora() {
        guard agoraKit == nil else { return }

        agoraKit = AgoraRtcEngineKit.sharedEngine(
            withAppId: appId,
            delegate: self
        )

        agoraKit?.setChannelProfile(.communication)
        agoraKit?.setAudioProfile(.speechStandard)
        agoraKit?.enableAudio()

        print("✅ Agora initialized")
    }

    // MARK: - Join Call
    func joinChannel(
        token: String,
        channelId: String,
        uid: UInt = 0
    ) {
        guard let agoraKit else { return }
        guard !isJoined else { return }

        self.token = token
        self.channelName = channelId
        let option = AgoraRtcChannelMediaOptions()
        option.clientRoleType = .broadcaster
        option.channelProfile = .communication

        agoraKit.joinChannel(byToken: token, channelId: channelId, uid: 0, mediaOptions: option, joinSuccess: { [weak self] _, _, _ in
//            self?.isJoined = true
            print("✅ Joined Agora channel")
        })


    }

    // MARK: - Leave Call
    func leaveChannel() {
        guard let agoraKit else { return }
        guard isJoined else { return }

        agoraKit.leaveChannel(nil)
        isJoined = false
        channelName = nil
        token = nil

        print("👋 Left Agora channel")
    }

    // MARK: - Audio Controls
    func muteLocalAudio(_ mute: Bool) {
        agoraKit?.muteLocalAudioStream(mute)
    }

    func enableAudio() {
        agoraKit?.enableAudio()
    }

    func disableAudio() {
        agoraKit?.disableAudio()
    }

    func setSpeakerEnabled(_ enabled: Bool) {
        agoraKit?.setEnableSpeakerphone(enabled)
    }

    // MARK: - Cleanup (optional)
    func destroy() {
        AgoraRtcEngineKit.destroy()
        agoraKit = nil
        isJoined = false
    }
}

// MARK: - Agora Delegate
extension AgoraManager: AgoraRtcEngineDelegate {

    func rtcEngine(
        _ engine: AgoraRtcEngineKit,
        didJoinChannel channel: String,
        withUid uid: UInt,
        elapsed: Int
    ) {
        print("🎧 Local user joined, uid:", uid)
    }

    func rtcEngine(
        _ engine: AgoraRtcEngineKit,
        didJoinedOfUid uid: UInt,
        elapsed: Int
    ) {
        print("👤 Remote user joined:", uid)
    }

    func rtcEngine(
        _ engine: AgoraRtcEngineKit,
        didOfflineOfUid uid: UInt,
        reason: AgoraUserOfflineReason
    ) {
        print("❌ Remote user left:", uid)
    }

    func rtcEngine(
        _ engine: AgoraRtcEngineKit,
        didOccurError errorCode: AgoraErrorCode
    ) {
        print("⚠️ Agora error:", errorCode.rawValue)
    }
}
