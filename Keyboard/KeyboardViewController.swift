import UIKit
import AVFoundation

final class KeyboardViewController: UIInputViewController {

    private enum Mode { case zhuyin, english, numbers }

    private var settings = KeyboardSettings()
    private var theme: KeyboardTheme = BuiltInThemes.all[0]
    private var mode: Mode = .zhuyin
    private var uppercase = false
    private var composition = ""

    private let backgroundImageView = UIImageView()
    private let candidateBar = UIView()
    private var candidateBarHeight: NSLayoutConstraint?
    private let candidateScroll = UIScrollView()
    private let candidateStack = UIStackView()
    private let keysStack = UIStackView()
    private var players: [AVAudioPlayer] = []
    private var deleteTimer: Timer?
    private let impact = UIImpactFeedbackGenerator(style: .light)

    // MARK: Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)
        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        candidateBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(candidateBar)
        candidateScroll.showsHorizontalScrollIndicator = false
        candidateScroll.translatesAutoresizingMaskIntoConstraints = false
        candidateBar.addSubview(candidateScroll)
        candidateStack.axis = .horizontal
        candidateStack.spacing = 4
        candidateStack.alignment = .center
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScroll.addSubview(candidateStack)
        candidateBarHeight = candidateBar.heightAnchor.constraint(equalToConstant: 42)
        candidateBarHeight?.isActive = true
        NSLayoutConstraint.activate([
            candidateBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            candidateBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            candidateBar.topAnchor.constraint(equalTo: view.topAnchor),
            candidateScroll.leadingAnchor.constraint(equalTo: candidateBar.leadingAnchor, constant: 6),
            candidateScroll.trailingAnchor.constraint(equalTo: candidateBar.trailingAnchor, constant: -6),
            candidateScroll.topAnchor.constraint(equalTo: candidateBar.topAnchor),
            candidateScroll.bottomAnchor.constraint(equalTo: candidateBar.bottomAnchor),
            candidateStack.leadingAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.leadingAnchor),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.trailingAnchor),
            candidateStack.topAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScroll.contentLayoutGuide.bottomAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScroll.frameLayoutGuide.heightAnchor)
        ])

        keysStack.axis = .vertical
        keysStack.spacing = 6
        keysStack.distribution = .fillEqually
        keysStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keysStack)
        NSLayoutConstraint.activate([
            keysStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 5),
            keysStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -5),
            keysStack.topAnchor.constraint(equalTo: candidateBar.bottomAnchor, constant: 2),
            keysStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6)
        ])
        let height = view.heightAnchor.constraint(equalToConstant: 292)
        height.priority = .defaultHigh
        height.isActive = true
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadSettings()
        rebuildKeys()
        updateCandidates()
    }

    private func reloadSettings() {
        settings = SharedStore.load()
        theme = SharedStore.currentTheme(settings)
        view.backgroundColor = UIColor(hex: theme.background)
        backgroundImageView.image = SharedStore.backgroundImage(named: theme.backgroundImageName)
        candidateBar.isHidden = !settings.showCandidates
        candidateBarHeight?.constant = settings.showCandidates ? 42 : 0
    }

    // MARK: Key construction

    private func makeKey(_ title: String, style: KeyStyle = .normal,
                         fontSize: CGFloat = 19, action: @escaping () -> Void) -> UIButton {
        let b = KeyButton(type: .custom)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: fontSize, weight: .semibold)
        b.layer.cornerRadius = CGFloat(theme.cornerRadius)
        b.layer.borderWidth = CGFloat(theme.borderWidth)
        b.layer.borderColor = UIColor(hex: theme.border).cgColor
        b.layer.shadowColor = UIColor.black.cgColor
        b.layer.shadowOpacity = Float(theme.shadowOpacity)
        b.layer.shadowOffset = CGSize(width: 0, height: 1.5)
        b.layer.shadowRadius = 1.5
        switch style {
        case .normal:
            b.backgroundColor = UIColor(hex: theme.key)
            b.setTitleColor(UIColor(hex: theme.text), for: .normal)
        case .special:
            b.backgroundColor = UIColor(hex: theme.specialKey)
            b.setTitleColor(UIColor(hex: theme.text), for: .normal)
        case .enter:
            b.backgroundColor = UIColor(hex: theme.enter)
            b.setTitleColor(UIColor(hex: theme.enterText), for: .normal)
        }
        b.onTap = { [weak self] in
            self?.playSwitchSound()
            self?.haptic()
            action()
        }
        return b
    }

    private enum KeyStyle { case normal, special, enter }

    private func row(_ keys: [UIView], weights: [CGFloat]? = nil) -> UIStackView {
        let stack = UIStackView(arrangedSubviews: keys)
        stack.axis = .horizontal
        stack.spacing = 5
        stack.distribution = .fill
        if let weights {
            for (i, key) in keys.enumerated() where i < weights.count {
                key.widthAnchor.constraint(equalTo: keys[0].widthAnchor,
                                           multiplier: weights[i] / weights[0]).isActive = true
            }
        } else {
            for key in keys.dropFirst() {
                key.widthAnchor.constraint(equalTo: keys[0].widthAnchor).isActive = true
            }
        }
        return stack
    }

    private func rebuildKeys() {
        keysStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        switch mode {
        case .zhuyin: buildZhuyin()
        case .english: buildEnglish()
        case .numbers: buildNumbers()
        }
    }

    private func deleteKey() -> UIButton {
        let b = makeKey("⌫", style: .special, fontSize: 17) { [weak self] in self?.deleteBackward() }
        let long = UILongPressGestureRecognizer(target: self, action: #selector(deleteLongPress(_:)))
        long.minimumPressDuration = 0.45
        b.addGestureRecognizer(long)
        return b
    }

    private func bottomRow(leftTitle: String, leftAction: @escaping () -> Void) -> UIStackView {
        var keys: [UIView] = []
        var weights: [CGFloat] = []
        if needsInputModeSwitchKey {
            let globe = makeKey("🌐", style: .special, fontSize: 16) { [weak self] in
                self?.advanceToNextInputMode()
            }
            keys.append(globe); weights.append(1.1)
        }
        keys.append(makeKey(leftTitle, style: .special, fontSize: 15, action: leftAction)); weights.append(1.2)
        keys.append(makeKey("空白", fontSize: 15) { [weak self] in self?.spaceTapped() }); weights.append(3.6)
        keys.append(makeKey("↵", style: .enter, fontSize: 18) { [weak self] in self?.enterTapped() }); weights.append(1.7)
        return row(keys, weights: weights)
    }

    private func buildZhuyin() {
        let rows: [[String]] = [
            ["ㄅ", "ㄉ", "ˇ", "ˋ", "ㄓ", "ˊ", "˙", "ㄚ", "ㄞ", "ㄢ", "ㄦ"],
            ["ㄆ", "ㄊ", "ㄍ", "ㄐ", "ㄔ", "ㄗ", "ㄧ", "ㄛ", "ㄟ", "ㄣ"],
            ["ㄇ", "ㄋ", "ㄎ", "ㄑ", "ㄕ", "ㄘ", "ㄨ", "ㄜ", "ㄠ", "ㄥ"],
            ["ㄈ", "ㄌ", "ㄏ", "ㄒ", "ㄖ", "ㄙ", "ㄩ", "ㄝ", "ㄡ", "ㄤ"]
        ]
        for (index, r) in rows.enumerated() {
            var keys: [UIView] = r.map { symbol in
                makeKey(symbol) { [weak self] in self?.zhuyinTapped(symbol) }
            }
            if index == rows.count - 1 { keys.append(deleteKey()) }
            keysStack.addArrangedSubview(row(keys))
        }
        var bottom: [UIView] = []
        var weights: [CGFloat] = []
        if needsInputModeSwitchKey {
            bottom.append(makeKey("🌐", style: .special, fontSize: 16) { [weak self] in
                self?.advanceToNextInputMode()
            }); weights.append(1.1)
        }
        bottom.append(makeKey("123", style: .special, fontSize: 15) { [weak self] in
            self?.commitCompositionRaw(); self?.mode = .numbers; self?.rebuildKeys(); self?.updateCandidates()
        }); weights.append(1.2)
        bottom.append(makeKey("EN", style: .special, fontSize: 15) { [weak self] in
            self?.commitCompositionRaw(); self?.mode = .english; self?.rebuildKeys(); self?.updateCandidates()
        }); weights.append(1.2)
        bottom.append(makeKey("空白", fontSize: 15) { [weak self] in self?.spaceTapped() }); weights.append(3.4)
        bottom.append(makeKey("↵", style: .enter, fontSize: 18) { [weak self] in self?.enterTapped() }); weights.append(1.7)
        keysStack.addArrangedSubview(row(bottom, weights: weights))
    }

    private func buildEnglish() {
        let rows = [
            ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
            ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
        ]
        for r in rows {
            keysStack.addArrangedSubview(row(r.map { ch in
                makeKey(uppercase ? ch.uppercased() : ch, fontSize: 20) { [weak self] in
                    guard let self else { return }
                    self.textDocumentProxy.insertText(self.uppercase ? ch.uppercased() : ch)
                    if self.uppercase { self.uppercase = false; self.rebuildKeys() }
                }
            }))
        }
        var third: [UIView] = [makeKey(uppercase ? "⇪" : "⇧", style: .special, fontSize: 17) { [weak self] in
            self?.uppercase.toggle(); self?.rebuildKeys()
        }]
        for ch in ["z", "x", "c", "v", "b", "n", "m"] {
            third.append(makeKey(uppercase ? ch.uppercased() : ch, fontSize: 20) { [weak self] in
                guard let self else { return }
                self.textDocumentProxy.insertText(self.uppercase ? ch.uppercased() : ch)
                if self.uppercase { self.uppercase = false; self.rebuildKeys() }
            })
        }
        third.append(deleteKey())
        keysStack.addArrangedSubview(row(third))
        keysStack.addArrangedSubview(bottomRow(leftTitle: "注音") { [weak self] in
            self?.mode = .zhuyin; self?.rebuildKeys(); self?.updateCandidates()
        })
    }

    private func buildNumbers() {
        let rows = [
            ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"],
            ["-", "/", ":", ";", "(", ")", "$", "&", "@", "\""],
            [".", ",", "?", "!", "'", "、", "。", "，", "？", "！"]
        ]
        for r in rows {
            keysStack.addArrangedSubview(row(r.map { ch in
                makeKey(ch, fontSize: 18) { [weak self] in
                    self?.textDocumentProxy.insertText(ch)
                }
            }))
        }
        keysStack.addArrangedSubview(row([
            makeKey("注音", style: .special, fontSize: 15) { [weak self] in
                self?.mode = .zhuyin; self?.rebuildKeys(); self?.updateCandidates()
            },
            makeKey("EN", style: .special, fontSize: 15) { [weak self] in
                self?.mode = .english; self?.rebuildKeys(); self?.updateCandidates()
            },
            deleteKey()
        ]))
        keysStack.addArrangedSubview(bottomRow(leftTitle: "123") { [weak self] in
            self?.updateCandidates()
        })
    }

    // MARK: Input logic

    private func zhuyinTapped(_ symbol: String) {
        composition += symbol
        updateCandidates()
    }

    private func commitCompositionRaw() {
        if !composition.isEmpty {
            textDocumentProxy.insertText(composition)
            composition = ""
        }
    }

    private func spaceTapped() {
        if !composition.isEmpty {
            let cands = BopomofoDictionary.candidates(for: composition)
            textDocumentProxy.insertText(cands.first ?? composition)
            composition = ""
            updateCandidates()
        } else {
            textDocumentProxy.insertText(" ")
        }
    }

    private func enterTapped() {
        commitCompositionRaw()
        textDocumentProxy.insertText("\n")
        updateCandidates()
    }

    private func deleteBackward() {
        if !composition.isEmpty {
            composition.removeLast()
            updateCandidates()
        } else {
            textDocumentProxy.deleteBackward()
        }
    }

    @objc private func deleteLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            deleteTimer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { [weak self] _ in
                self?.deleteBackward()
            }
        case .ended, .cancelled, .failed:
            deleteTimer?.invalidate(); deleteTimer = nil
        default: break
        }
    }

    // MARK: Candidates

    private func updateCandidates() {
        candidateStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard settings.showCandidates else { return }

        if !hasFullAccess {
            let hint = UILabel()
            hint.text = "開啟「允許完整取用」以啟用軸體音效與自訂主題"
            hint.font = .systemFont(ofSize: 12)
            hint.textColor = UIColor(hex: theme.text).withAlphaComponent(0.6)
            candidateStack.addArrangedSubview(hint)
        }

        if mode == .zhuyin && !composition.isEmpty {
            let comp = UILabel()
            comp.text = composition
            comp.font = .systemFont(ofSize: 16, weight: .bold)
            comp.textColor = .systemOrange
            candidateStack.addArrangedSubview(comp)

            for cand in BopomofoDictionary.candidates(for: composition) {
                let b = KeyButton(type: .custom)
                b.setTitle(cand, for: .normal)
                b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
                b.setTitleColor(UIColor(hex: theme.text), for: .normal)
                b.contentEdgeInsets = UIEdgeInsets(top: 4, left: 10, bottom: 4, right: 10)
                b.onTap = { [weak self] in
                    guard let self else { return }
                    self.playSwitchSound()
                    self.textDocumentProxy.insertText(cand)
                    self.composition = ""
                    self.updateCandidates()
                }
                candidateStack.addArrangedSubview(b)
            }
        } else if mode == .zhuyin {
            let hint = UILabel()
            hint.text = "小李子鍵盤 · \(theme.name) · \(SharedStore.currentSwitch(settings).name)"
            hint.font = .systemFont(ofSize: 12)
            hint.textColor = UIColor(hex: theme.text).withAlphaComponent(0.55)
            candidateStack.addArrangedSubview(hint)
        }
        candidateScroll.setContentOffset(.zero, animated: false)
    }

    // MARK: Sound & haptics (Full Access required for audio in extensions)

    private func playSwitchSound() {
        guard hasFullAccess else { return }  // silent, never crash
        let sw = SharedStore.currentSwitch(settings)
        let variant = Int.random(in: 1...3)
        guard let url = Bundle.main.url(forResource: "\(sw.soundPrefix)_\(variant)",
                                        withExtension: "wav") else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { /* keep going; player may still work */ }
        if let player = try? AVAudioPlayer(contentsOf: url) {
            player.volume = Float(settings.volume * sw.volumeScale)
            player.prepareToPlay()
            player.play()
            players.append(player)
            players = players.filter { $0.isPlaying }
        }
    }

    private func haptic() {
        guard settings.haptics else { return }
        impact.prepare()
        impact.impactOccurred()
    }
}

/// UIButton with a closure tap handler and a pressed-state dim.
final class KeyButton: UIButton {
    var onTap: (() -> Void)?
    override init(frame: CGRect) {
        super.init(frame: frame)
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    @objc private func tapped() { onTap?() }
    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.72 : 1.0 }
    }
}
