import AVKit
import UIKit

final class FlightController: UIViewController {
    private let screen = AVPlayerViewController()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let jump = UIButton(configuration: .bordered())
        jump.setTitle("Jump to 6 s", for: .normal)
        jump.accessibilityIdentifier = "flight.player.jump"
        jump.addTarget(self, action: #selector(seek), for: .touchUpInside)

        addChild(screen)
        let stack = UIStackView(arrangedSubviews: [screen.view, jump])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: safe.topAnchor),
            stack.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
            jump.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])
        screen.didMove(toParent: self)

        guard let url = Bundle.main.url(forResource: "balloon", withExtension: "mp4") else {
            jump.isEnabled = false
            jump.setTitle("Missing balloon.mp4", for: .disabled)
            return
        }
        screen.player = AVPlayer(url: url)
    }

    @objc private func seek() {
        screen.player?.seek(to: CMTime(seconds: 6, preferredTimescale: 600))
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if screen.presentedViewController == nil { screen.player?.pause() }
    }
}
