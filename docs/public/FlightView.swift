import AVKit
import SwiftUI

struct FlightView: View {
    @State private var player: AVPlayer?

    var body: some View {
        if let url = Bundle.main.url(forResource: "balloon", withExtension: "mp4") {
            VStack {
                VideoPlayer(player: player)
                Button("Jump to 6 s") {
                    player?.seek(to: CMTime(seconds: 6, preferredTimescale: 600))
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .disabled(player == nil)
                .accessibilityIdentifier("flight.player.jump")
            }
            .task {
                if player == nil { player = AVPlayer(url: url) }
            }
            .onDisappear { player?.pause() }
        } else {
            Text("Missing balloon.mp4")
                .accessibilityIdentifier("flight.player.missing")
        }
    }
}
