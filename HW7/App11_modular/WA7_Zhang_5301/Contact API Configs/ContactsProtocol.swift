//
//  ContactsProtocol.swift
//  App11
//
//  Created by Sakib Miazi on 5/29/23.
//

import Foundation

protocol ContactsProtocol{
    func getAllContacts()
    // completion: (success, message)
    func addANewContact(contact: Contact, completion: ((Bool, String?)->Void)?)
    func getContactDetails(name: String)
    func deleteContact(name: String, completion: ((Bool, String?)->Void)?)
}
