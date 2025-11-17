
//
//  NotesViewController.swift
//  App11
//

import UIKit

class NotesViewController: UIViewController {
    let tableView = UITableView()
    var notes: [Note] = []
    let textField = UITextField()
    let buttonAdd = UIButton(type: .system)

    override func loadView() {
        view = UIView()
        view.backgroundColor = .systemBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        let bottomBar = UIView()
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomBar)

        textField.placeholder = "New note"
        textField.borderStyle = .roundedRect
        textField.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.addSubview(textField)

        buttonAdd.setTitle("Add", for: .normal)
        buttonAdd.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.addSubview(buttonAdd)

        NSLayoutConstraint.activate([
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            bottomBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            bottomBar.heightAnchor.constraint(equalToConstant: 44),

            textField.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor),
            textField.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),

            buttonAdd.leadingAnchor.constraint(equalTo: textField.trailingAnchor, constant: 8),
            buttonAdd.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor),
            buttonAdd.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),
            buttonAdd.widthAnchor.constraint(equalToConstant: 60),

            textField.heightAnchor.constraint(equalToConstant: 36),

            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor, constant: -8)
        ])
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Notes"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Logout", style: .plain, target: self, action: #selector(onLogout))
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "noteCell")

        buttonAdd.addTarget(self, action: #selector(onAddTapped), for: .touchUpInside)

        loadNotes()
    }

    @objc func onAddTapped(){
        guard let text = textField.text, !text.isEmpty else { return }
        NotesAPICalls.addNote(text: text) { success, msg in
            DispatchQueue.main.async {
                if success {
                    self.textField.text = ""
                    self.loadNotes()
                } else {
                    let a = UIAlertController(title: "Error", message: msg ?? "Failed to add", preferredStyle: .alert)
                    a.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(a, animated: true)
                }
            }
        }
    }

    func loadNotes(){
        NotesAPICalls.getAllNotes { success, notes, err in
            DispatchQueue.main.async {
                if success, let n = notes {
                    self.notes = n
                    self.tableView.reloadData()
                } else {
                    let a = UIAlertController(title: "Error", message: err ?? "Failed to load notes", preferredStyle: .alert)
                    a.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(a, animated: true)
                }
            }
        }
    }

    @objc func onLogout(){
        AuthAPI.logout { _, _ in
            DispatchQueue.main.async {
                TokenStorage.clearToken()
                let authVC = AuthViewController()
                UIApplication.shared.windows.first?.rootViewController = UINavigationController(rootViewController: authVC)
            }
        }
    }
}

extension NotesViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "noteCell", for: indexPath)
        cell.textLabel?.text = notes[indexPath.row].text
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // option: delete on long press or swipe
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            if let id = notes[indexPath.row]._id {
                NotesAPICalls.deleteNote(id: id) { success, msg in
                    DispatchQueue.main.async {
                        if success {
                            self.notes.remove(at: indexPath.row)
                            self.tableView.deleteRows(at: [indexPath], with: .automatic)
                        } else {
                            let a = UIAlertController(title: "Error", message: msg ?? "Failed to delete", preferredStyle: .alert)
                            a.addAction(UIAlertAction(title: "OK", style: .default))
                            self.present(a, animated: true)
                        }
                    }
                }
            }
        }
    }
}
