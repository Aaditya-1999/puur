
 

import AVFoundation

func configureAudioSession() {
  printDebug("Configuring audio session")
  let session = AVAudioSession.sharedInstance()
  do {
      try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowAirPlay, .allowBluetoothA2DP,.allowBluetooth])
  } catch (let error) {
    printDebug("Error while configuring audio session: \(error)")
  }
}

func startAudio() {
  printDebug("Starting audio->")
  PuurCallAudio.sharedHelper.playRingTone()

}

func startInAudio() {
  printDebug("Starting incoming audio->")

}

func stopAudio() {
  printDebug("Stopping audio")
}
