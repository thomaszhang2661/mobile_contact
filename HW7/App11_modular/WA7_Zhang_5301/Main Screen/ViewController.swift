//
//  ViewController.swift
//  App11
//
//  Created by Sakib Miazi on 5/26/23.
//

import UIKit
import Alamofire

class ViewController: UIViewController {
    let mainScreen = MainScreenView()
    
    //MARK: list to display the contact names in the TableView...
    var contactNames = [String]()
    
    override func loadView() {
        view = mainScreen
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Contacts JSON API"
        
        //MARK: setting the delegate and data source...
        mainScreen.tableViewContacts.dataSource = self
        mainScreen.tableViewContacts.delegate = self
        //MARK: removing the separator line...
        mainScreen.tableViewContacts.separatorStyle = .none
        
        //get all contact names when the main screen loads...
        getAllContacts()
        
        //MARK: add action to Add Contact button...
        mainScreen.buttonAdd.addTarget(self, action: #selector(onButtonAddTapped), for: .touchUpInside)

        // add logout
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Logout", style: .plain, target: self, action: #selector(onLogoutTapped))
    }

    @objc func onLogoutTapped(){
        AuthAPI.logout { _, _ in
            DispatchQueue.main.async {
                TokenStorage.clearToken()
                let authVC = AuthViewController()
                UIApplication.shared.windows.first?.rootViewController = UINavigationController(rootViewController: authVC)
            }
        }
    }
    
    @objc func onButtonAddTapped(){
        //do the validations...
        if let name = mainScreen.textFieldAddName.text,
           let email = mainScreen.textFieldAddEmail.text,
           let phoneText = mainScreen.textFieldAddPhone.text{
            
            if let phone = Int(phoneText){
                //The String 'phoneText' is successfully converted to an Int...
                let contact = Contact(name: name, email: email, phone: phone)
                print(contact)
                //MARK: call add a new contact API endpoint...
                addANewContact(contact: contact) { success, message in
                    DispatchQueue.main.async {
                        if success {
                            let info = message ?? "Contact added"
                            let alert = UIAlertController(title: "Success", message: info, preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: "OK", style: .default))
                            self.present(alert, animated: true)
                        } else {
                            let err = message ?? "Failed to add contact"
                            let alert = UIAlertController(title: "Error", message: err, preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: "OK", style: .default))
                            self.present(alert, animated: true)
                        }
                    }
                }
            }else{
                //alert...
            }
        }
        else{
            //alert....
        }
    }
    
    func clearAddViewFields(){
        mainScreen.textFieldAddName.text = ""
        mainScreen.textFieldAddEmail.text = ""
        mainScreen.textFieldAddPhone.text = ""
    }
    
    func showDetailsInAlert(data: Contact){
        //MARK: show alert...
        let message = """
            name: \(data.name)
            email: \(data.email)
            phone: \(data.phone)
            """
        let alert = UIAlertController(title: "Selected Contact", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alert, animated: true)
        
    }
    
    
    
    func editSelectedFor(contact: Int){
        let originalName = contactNames[contact]
        // fetch full contact details to prefill fields
        fetchContact(name: originalName) { fetched, err in
            DispatchQueue.main.async {
                if let contactData = fetched {
                    let editVC = EditContactViewController()
                    editVC.contact = contactData
                    editVC.onSave = { newContact in
                        // perform delete original then add new
                        self.deleteContact(name: originalName) { delSuccess, delMsg in
                            DispatchQueue.main.async {
                                if delSuccess {
                                    self.addANewContact(contact: newContact) { addSuccess, addMsg in
                                        DispatchQueue.main.async {
                                            if addSuccess {
                                                let info = addMsg ?? "Contact updated"
                                                let ok = UIAlertController(title: "Success", message: info, preferredStyle: .alert)
                                                ok.addAction(UIAlertAction(title: "OK", style: .default))
                                                self.present(ok, animated: true)
                                            } else {
                                                let err = addMsg ?? "Failed to add updated contact"
                                                let e = UIAlertController(title: "Error", message: err, preferredStyle: .alert)
                                                e.addAction(UIAlertAction(title: "OK", style: .default))
                                                self.present(e, animated: true)
                                            }
                                        }
                                    }
                                } else {
                                    let err = delMsg ?? "Failed to delete original contact"
                                    let e = UIAlertController(title: "Error", message: err, preferredStyle: .alert)
                                    e.addAction(UIAlertAction(title: "OK", style: .default))
                                    self.present(e, animated: true)
                                }
                            }
                        }
                    }
                    let nav = UINavigationController(rootViewController: editVC)
                    self.present(nav, animated: true)
                } else {
                    let e = UIAlertController(title: "Error", message: err ?? "Could not fetch contact", preferredStyle: .alert)
                    e.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(e, animated: true)
                }
            }
        }
    }
    
    func deleteSelectedFor(contact: Int){
        let name = contactNames[contact]
        // confirm delete
        let alert = UIAlertController(title: "Delete Contact", message: "Are you sure you want to delete \(name)?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
            self.deleteContact(name: name) { success, msg in
                DispatchQueue.main.async {
                    if success {
                        let info = msg ?? "Deleted"
                        let a = UIAlertController(title: "Deleted", message: info, preferredStyle: .alert)
                        a.addAction(UIAlertAction(title: "OK", style: .default))
                        self.present(a, animated: true)
                    } else {
                        let err = msg ?? "Failed to delete"
                        let a = UIAlertController(title: "Error", message: err, preferredStyle: .alert)
                        a.addAction(UIAlertAction(title: "OK", style: .default))
                        self.present(a, animated: true)
                    }
                }
            }
        })
        DispatchQueue.main.async {
            self.present(alert, animated: true)
        }
    }
}

extension ViewController: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contactNames.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "names", for: indexPath) as! ContactsTableViewCell
        cell.labelName.text = contactNames[indexPath.row]
        
        //MARK: crating an accessory button...
        let buttonOptions = UIButton(type: .system)
        buttonOptions.sizeToFit()
        buttonOptions.showsMenuAsPrimaryAction = true
        //MARK: setting an icon from sf symbols...
        buttonOptions.setImage(UIImage(systemName: "slider.horizontal.3"), for: .normal)
        
        //MARK: setting up menu for button options click...
        buttonOptions.menu = UIMenu(title: "Edit/Delete?",
                                    children: [
                                        UIAction(title: "Edit",handler: {(_) in
                                            self.editSelectedFor(contact: indexPath.row)
                                        }),
                                        UIAction(title: "Delete",handler: {(_) in
                                            self.deleteSelectedFor(contact: indexPath.row)
                                        })
                                    ])
        //MARK: setting the button as an accessory of the cell...
        cell.accessoryView = buttonOptions
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        getContactDetails(name: self.contactNames[indexPath.row])
    }
}

