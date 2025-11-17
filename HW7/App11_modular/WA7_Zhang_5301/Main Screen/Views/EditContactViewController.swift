import UIKit

class EditContactViewController: UIViewController {
    var contact: Contact?
    var onSave: ((Contact) -> Void)?

    private let nameField = UITextField()
    private let phoneField = UITextField()
    private let emailField = UITextField()
    private let saveButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    override func loadView() {
        view = UIView()
        view.backgroundColor = .systemBackground

        nameField.placeholder = "Name"
        nameField.borderStyle = .roundedRect
        nameField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nameField)

        phoneField.placeholder = "Phone"
        phoneField.borderStyle = .roundedRect
        phoneField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(phoneField)

        emailField.placeholder = "Email"
        emailField.borderStyle = .roundedRect
        emailField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emailField)

        saveButton.setTitle("Save", for: .normal)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(saveButton)

        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(cancelButton)

        NSLayoutConstraint.activate([
            nameField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            nameField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nameField.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            nameField.heightAnchor.constraint(equalToConstant: 44),

            phoneField.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 12),
            phoneField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            phoneField.widthAnchor.constraint(equalTo: nameField.widthAnchor),
            phoneField.heightAnchor.constraint(equalToConstant: 44),

            emailField.topAnchor.constraint(equalTo: phoneField.bottomAnchor, constant: 12),
            emailField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emailField.widthAnchor.constraint(equalTo: nameField.widthAnchor),
            emailField.heightAnchor.constraint(equalToConstant: 44),

            saveButton.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 20),
            saveButton.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -60),

            cancelButton.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 20),
            cancelButton.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 60),
        ])
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Edit Contact"
        saveButton.addTarget(self, action: #selector(onSaveTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(onCancelTapped), for: .touchUpInside)

        if let c = contact {
            nameField.text = c.name
            phoneField.text = String(c.phone)
            emailField.text = c.email
        }
    }

    @objc private func onSaveTapped() {
        guard let name = nameField.text, !name.isEmpty else { return }
    let phone = phoneField.text ?? ""
    let email = emailField.text ?? ""
    let phoneInt = Int(phone) ?? 0
    let newContact = Contact(name: name, email: email, phone: phoneInt)
        onSave?(newContact)
        dismiss(animated: true)
    }

    @objc private func onCancelTapped() {
        dismiss(animated: true)
    }
}
