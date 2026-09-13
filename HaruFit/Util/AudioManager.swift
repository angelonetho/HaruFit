//
//  AudioManager.swift
//  VisualNovelEngine
//
//  Created by Angelo Andrioli Netho on 18/04/25.
//

import Foundation
import AVFoundation
import UIKit

class AudioManager: NSObject, AVAudioPlayerDelegate {
    static let shared = AudioManager()

    private var audioPlayer: AVAudioPlayer

    /// Whether the background track is meant to be playing. Returning to the
    /// foreground used to resume it unconditionally, which restarted it in the
    /// middle of a session and undid the user turning it off.
    private var shouldPlayBGM = false

    /// The running fade, held so it can be cancelled. A fade that outlives the
    /// player it was fading will silence and stop whichever player replaced it.
    private var bgmFade: Timer?
    private var currentBGM: String?
    private var sfxPlayers: [AVAudioPlayer] = []
    private var specialSFXPlayer: AVAudioPlayer
    private var tickPlayer: AVAudioPlayer

    private override init() {
        audioPlayer = AVAudioPlayer()
        specialSFXPlayer = AVAudioPlayer()
        tickPlayer = AVAudioPlayer()
        super.init()

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
            print("Audio session configured playback.")
        } catch {
            print("Failed to setup audio: \(error)")
        }

        
        NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification,
            object: nil,
            queue: .main
        ) { _ in
            self.audioPlayer.pause()
        }
        
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { _ in
            guard self.shouldPlayBGM else { return }
            self.audioPlayer.play()
        }
    }
    
    func playSound(named: String) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav") else {
            print("Audio file not found")
            return
        }

        bgmFade?.invalidate()
        bgmFade = nil
        shouldPlayBGM = true

        // Repeated calls for the track already playing must not restart it from
        // the top; they only need to undo a fade that was in progress.
        if currentBGM == named, audioPlayer.isPlaying {
            audioPlayer.volume = 1.0
            return
        }

        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer.numberOfLoops = -1
            audioPlayer.volume = 1.0
            audioPlayer.play()
            currentBGM = named
        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }

    func playSFX(named: String) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav") else {
            print("Audio file not found")
            return
        }
        
        do {
            // Cada toque cria um player próprio, mantido vivo no pool `sfxPlayers`
            // enquanto toca. Assim, toques rápidos sobrepõem os sons em vez de
            // cortarem o anterior. O delegate remove o player ao terminar.
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            player.volume = 2.0
            sfxPlayers.append(player)
            player.play()

        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        sfxPlayers.removeAll { $0 === player }
    }
    
    func stopBGM(duration: TimeInterval = 2.0) {
        shouldPlayBGM = false
        bgmFade?.invalidate()
        bgmFade = nil

        let player = audioPlayer
        guard player.isPlaying, duration > 0 else {
            player.stop()
            player.volume = 1.0
            currentBGM = nil
            return
        }

        let steps = 30
        let stepVolume = player.volume / Float(steps)
        var remaining = steps

        bgmFade = Timer.scheduledTimer(withTimeInterval: duration / Double(steps), repeats: true) { [weak self] timer in
            // If the track was restarted mid-fade, `audioPlayer` is a different
            // instance and this timer has no business touching it.
            guard let self, player === self.audioPlayer else {
                timer.invalidate()
                return
            }

            remaining -= 1
            player.volume = max(0, player.volume - stepVolume)

            if remaining <= 0 {
                timer.invalidate()
                self.bgmFade = nil
                player.stop()
                player.volume = 1.0
                self.currentBGM = nil
            }
        }
    }

    func playSpecialSFX(named: String, duration: TimeInterval, fadeOutDuration: TimeInterval = 1) {
        guard let url = Bundle.main.url(forResource: named, withExtension: "wav") else {
            print("Audio file not found")
            return
        }
        
        let adjustedDuration = max(0, duration - 0.25)
        
        do {
            // Usa um player dedicado para as pistas de respiração, separado do
            // sfxPlayer usado pelos sons de botão (ex.: MenuButtonSound), para
            // que um não interrompa o outro.
            try specialSFXPlayer = AVAudioPlayer(contentsOf: url)
            specialSFXPlayer.volume = 1.0
            specialSFXPlayer.play()

            // Agenda o fade out
            let fadeStartTime = adjustedDuration - fadeOutDuration
            if fadeStartTime > 0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + fadeStartTime) {
                    self.fadeOutAudio(player: self.specialSFXPlayer, duration: fadeOutDuration)
                }
            }

            // Para o som após o tempo total
            DispatchQueue.main.asyncAfter(deadline: .now() + adjustedDuration) {
                self.specialSFXPlayer.stop()
            }
            
        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }

    private func fadeOutAudio(player: AVAudioPlayer, duration: TimeInterval) {
        let steps = 20 // quanto mais passos, mais suave
        let delay = duration / Double(steps)
        for i in 0..<steps {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay * Double(i)) {
                let newVolume = max(0, player.volume - (1.0 / Float(steps)))
                player.volume = newVolume
                if newVolume <= 0 {
                    player.stop()
                }
            }
        }
    }

    
    // MARK: - Tick utilitário
    func prepareTick(named: String = "tick", ext: String = "wav", volume: Float = 0.9) {
        guard let url = Bundle.main.url(forResource: named, withExtension: ext) else { return }
        do {
            try tickPlayer = AVAudioPlayer(contentsOf: url)
            tickPlayer.volume = volume
            tickPlayer.prepareToPlay()
        } catch { print(error) }
    }
    
    func playTickPulse() {
        if tickPlayer.isPlaying { tickPlayer.currentTime = 0 }
        tickPlayer.play()
    }
    
    
    
    
    
    
}

