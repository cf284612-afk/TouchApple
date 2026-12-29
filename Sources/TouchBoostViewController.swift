import UIKit

final class TouchBoostViewController: UIViewController {

    private var isZeroDelayEnabled = false
    private var tapCount = 0

    // Adia gestos de borda do sistema (Central de Controle / Central de Notificações) quando ativado
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge {
        return isZeroDelayEnabled ? .all : []
    }

    private let statusLabel: UILabel = {
        let label = UILabel()
        label.text = "Status: Padrão iOS (Com delay de gesto)"
        label.textColor = .systemGray
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var boostButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Aumentar resposta do toque", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 14
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(toggleZeroDelay), for: .touchUpInside)
        return button
    }()

    private let testPadView: InstantTouchPad = {
        let view = InstantTouchPad()
        view.backgroundColor = UIColor.secondarySystemBackground
        view.layer.cornerRadius = 20
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.systemGray4.cgColor
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let counterLabel: UILabel = {
        let label = UILabel()
        label.text = "Toques registrados: 0\nToque na área abaixo para testar"
        label.numberOfLines = 2
        label.textAlignment = .center
        label.font = .monospacedDigitSystemFont(ofSize: 16, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        setupTouchPad()
    }

    private func setupLayout() {
        view.addSubview(statusLabel)
        view.addSubview(boostButton)
        view.addSubview(counterLabel)
        view.addSubview(testPadView)

        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            boostButton.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 16),
            boostButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            boostButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            boostButton.heightAnchor.constraint(equalToConstant: 56),

            counterLabel.topAnchor.constraint(equalTo: boostButton.bottomAnchor, constant: 36),
            counterLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            counterLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            testPadView.topAnchor.constraint(equalTo: counterLabel.bottomAnchor, constant: 16),
            testPadView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            testPadView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            testPadView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24)
        ])
    }

    private func setupTouchPad() {
        testPadView.onInstantTrigger = { [weak self] modeText in
            guard let self = self else { return }
            self.tapCount += 1
            self.counterLabel.text = "Toques registrados: \(self.tapCount)\nModo: \(modeText)"
        }
    }

    @objc private func toggleZeroDelay() {
        isZeroDelayEnabled.toggle()
        testPadView.zeroDelayActive = isZeroDelayEnabled
        setNeedsUpdateOfScreenEdgesDeferringSystemGestures()

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        if isZeroDelayEnabled {
            statusLabel.text = "Status: ZERO DELAY ATIVO (0ms de espera)"
            statusLabel.textColor = .systemGreen
            boostButton.setTitle("Resposta do toque: MÁXIMA", for: .normal)
            boostButton.backgroundColor = .systemGreen
            testPadView.layer.borderColor = UIColor.systemGreen.cgColor
        } else {
            statusLabel.text = "Status: Padrão iOS (Com delay de gesto)"
            statusLabel.textColor = .systemGray
            boostButton.setTitle("Aumentar resposta do toque", for: .normal)
            boostButton.backgroundColor = .systemBlue
            testPadView.layer.borderColor = UIColor.systemGray4.cgColor
        }
    }
}

// View customizada que alterna entre toque comum e leitura imediata de hardware
final class InstantTouchPad: UIView {

    var zeroDelayActive: Bool = false {
        didSet {
            standardTapGesture.isEnabled = !zeroDelayActive
        }
    }

    var onInstantTrigger: ((String) -> Void)?
    private lazy var standardTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleStandardTap))

    override init(frame: CGRect) {
        super.init(frame: frame)
        isMultipleTouchEnabled = true
        addGestureRecognizer(standardTapGesture)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Dispara no milissegundo exato em que o dedo encosta na tela (0ms de espera)
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard zeroDelayActive else { return }

        flashFeedback(color: .systemGreen)
        onInstantTrigger?("Zero Delay (touchesBegan)")
    }

    // Dispara apenas quando o dedo levanta e o iOS valida que não foi deslize
    @objc private func handleStandardTap() {
        flashFeedback(color: .systemBlue)
        onInstantTrigger?("Padrão iOS (UITapGesture)")
    }

    private func flashFeedback(color: UIColor) {
        backgroundColor = color.withAlphaComponent(0.35)
        UIView.animate(withDuration: 0.12, delay: 0, options: [.allowUserInteraction, .beginFromCurrentState]) {
            self.backgroundColor = .secondarySystemBackground
        }
    }
}
