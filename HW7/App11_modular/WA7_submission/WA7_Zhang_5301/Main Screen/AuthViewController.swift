
//
//  AuthViewController.swift
//  App11
//

import UIKit

class AuthViewController: UIViewController {
    let emailField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(type: .system)
    let registerButton = UIButton(type: .system)

    override func loadView() {
        view = UIView()
        view.backgroundColor = .systemBackground

        emailField.placeholder = "Email"
        emailField.borderStyle = .roundedRect
        emailField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emailField)

        passwordField.placeholder = "Password"
        passwordField.isSecureTextEntry = true
        passwordField.borderStyle = .roundedRect
        passwordField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(passwordField)

        loginButton.setTitle("Login", for: .normal)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loginButton)

        registerButton.setTitle("Register", for: .normal)
        registerButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(registerButton)

        NSLayoutConstraint.activate([
            emailField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emailField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            emailField.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.8),
            emailField.heightAnchor.constraint(equalToConstant: 44),

            passwordField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            passwordField.topAnchor.constraint(equalTo: emailField.bottomAnchor, constant: 12),
            passwordField.widthAnchor.constraint(equalTo: emailField.widthAnchor),
            passwordField.heightAnchor.constraint(equalToConstant: 44),

            loginButton.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 20),
            loginButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            registerButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 12),
            registerButton.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Login"
        loginButton.addTarget(self, action: #selector(onLogin), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(onRegister), for: .touchUpInside)
    }

    @objc func onLogin(){
        guard let email = emailField.text, let password = passwordField.text else { return }
        AuthAPI.login(email: email, password: password) { success, tokenOrMsg in
            DispatchQueue.main.async {
                if success, let token = tokenOrMsg {
                    // save token
                    TokenStorage.saveToken(token)
                    // switch to main tab
                    let contactsVC = ViewController()
                    contactsVC.title = "Contacts"

                    let notesVC = NotesViewController()
                    notesVC.title = "Notes"

                    let contactsNav = UINavigationController(rootViewController: contactsVC)
                    contactsNav.tabBarItem = UITabBarItem(title: "Contacts", image: UIImage(systemName: "person.2.fill"), tag: 0)

                    let notesNav = UINavigationController(rootViewController: notesVC)
                    notesNav.tabBarItem = UITabBarItem(title: "Notes", image: UIImage(systemName: "note.text"), tag: 1)

                    let tbc = UITabBarController()
                    tbc.viewControllers = [contactsNav, notesNav]
                    UIApplication.shared.windows.first?.rootViewController = tbc
                } else {
                    let a = UIAlertController(title: "Login Failed", message: tokenOrMsg ?? "Unknown error", preferredStyle: .alert)
                    a.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(a, animated: true)
                }
            }
        }
    }

    @objc func onRegister(){
        guard let email = emailField.text, let password = passwordField.text else { return }
        // simple register with same email as name
        AuthAPI.register(name: email, email: email, password: password) { success, msg in
            DispatchQueue.main.async {
                let title = success ? "Registered" : "Register Failed"
                let a = UIAlertController(title: title, message: msg ?? nil, preferredStyle: .alert)
                a.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(a, animated: true)
            }
        }
    }
}
