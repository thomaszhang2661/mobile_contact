//
//  ContactsAPICalls.swift
//  App11
//
//  Created by Sakib Miazi on 5/29/23.
//

import Foundation
import UIKit
import Alamofire

extension ViewController:ContactsProtocol{
    //MARK: get all contacts call: getall endpoint...
    func getAllContacts(){
        if let url = URL(string: APIConfigs.baseURL + "getall"){
            AF.request(url, method: .get).responseData(completionHandler: { response in
                //MARK: retrieving the status code...
                let status = response.response?.statusCode
                
                switch response.result{
                case .success(let data):
                    //MARK: there was no network error...
                    
                    //MARK: status code is Optional, so unwrapping it...
                    if let uwStatusCode = status{
                        switch uwStatusCode{
                            case 200...299:
                            //MARK: the request was valid 200-level...
                                self.contactNames.removeAll()
                                let decoder = JSONDecoder()
                                do{
                                    let receivedData =
                                        try decoder
                                        .decode(ContactNames.self, from: data)
                                    for item in receivedData.contacts{
                                        self.contactNames.append(item.name)
                                    }
                                    // ensure UI updates on main thread
                                    DispatchQueue.main.async {
                                        self.mainScreen.tableViewContacts.reloadData()
                                    }
                                }catch{
                                    print("JSON couldn't be decoded.")
                                }
                                break
                    
                            case 400...499:
                            //MARK: the request was not valid 400-level...
                                print(data)
                                break
                    
                            default:
                            //MARK: probably a 500-level error...
                                print(data)
                                break
                    
                        }
                    }
                    break
                    
                case .failure(let error):
                    //MARK: there was a network error...
                    print(error)
                    break
                }
            })
        }
    }

    //MARK: delete a contact call: delete endpoint...
    func deleteContact(name: String, completion: ((Bool, String?)->Void)?){
        if let url = URL(string: APIConfigs.baseURL+"delete"){
            AF.request(url, method: .get, parameters: ["name": name])
                .responseData(completionHandler: { response in
                    let status = response.response?.statusCode
                    switch response.result {
                    case .success(let data):
                        do {
                            let dict = try JSONDecoder().decode([String:String].self, from: data)
                            if let uwStatus = status {
                                switch uwStatus {
                                case 200...299:
                                    let info = dict["info"]
                                    DispatchQueue.main.async {
                                        // refresh list
                                        self.getAllContacts()
                                    }
                                    completion?(true, info)
                                case 400...499:
                                    let err = dict["error"]
                                    completion?(false, err)
                                default:
                                    completion?(false, "Server error: \(uwStatus)")
                                }
                            }
                        } catch {
                            print("Couldn't decode delete response: \(error)")
                            completion?(false, "Decoding error")
                        }
                    case .failure(let error):
                        print(error)
                        completion?(false, error.localizedDescription)
                    }
                })
        } else {
            completion?(false, "Invalid URL")
        }
    }
    
    //MARK: get details of a contact...
    func getContactDetails(name: String){
        print(name)
        if let url = URL(string: APIConfigs.baseURL+"details"){
            AF.request(url, method: .get, parameters: ["name":name])
                .responseData(completionHandler: { response in
                //MARK: retrieving the status code...
                let status = response.response?.statusCode
                
                switch response.result{
                case .success(let data):
                    print(data)
                    //MARK: there was no network error...
                    
                    //MARK: status code is Optional, so unwrapping it...
                    if let uwStatusCode = status{
                        switch uwStatusCode{
                            case 200...299:
                            //MARK: the request was valid 200-level...
                                let decoder = JSONDecoder()
                                // Try decode Contact first; if fails, try to decode error message
                                do{
                                    let receivedData = try decoder.decode(Contact.self, from: data)
                                    print(receivedData)
                                    DispatchQueue.main.async {
                                        self.showDetailsInAlert(data: receivedData)
                                    }
                                }catch{
                                    // try to decode error JSON {"error":"..."}
                                    do {
                                        let dict = try JSONDecoder().decode([String:String].self, from: data)
                                        if let err = dict["error"] {
                                            DispatchQueue.main.async {
                                                let alert = UIAlertController(title: "Error", message: err, preferredStyle: .alert)
                                                alert.addAction(UIAlertAction(title: "OK", style: .default))
                                                self.present(alert, animated: true)
                                            }
                                        }
                                    } catch {
                                        print("Unknown response format for details endpoint")
                                    }
                                }
                                break
                    
                            case 400...499:
                            //MARK: the request was not valid 400-level...
                                print(data)
                                break
                    
                            default:
                            //MARK: probably a 500-level error...
                                print(data)
                                break
                    
                        }
                    }
                    break
                    
                case .failure(let error):
                    //MARK: there was a network error...
                    print(error)
                    break
                }
            })
        }
    }
    
    // helper: fetch contact and return via completion instead of showing alert
    func fetchContact(name: String, completion: @escaping (Contact?, String?)->Void){
        if let url = URL(string: APIConfigs.baseURL+"details"){
            AF.request(url, method: .get, parameters: ["name":name])
                .responseData(completionHandler: { response in
                    let status = response.response?.statusCode
                    switch response.result {
                    case .success(let data):
                        if let uw = status, (200...299).contains(uw) {
                            do{
                                let contact = try JSONDecoder().decode(Contact.self, from: data)
                                completion(contact, nil)
                            }catch{
                                // try error
                                do{
                                    let dict = try JSONDecoder().decode([String:String].self, from: data)
                                    completion(nil, dict["error"] ?? "Unknown error")
                                }catch{
                                    completion(nil, "Decoding error")
                                }
                            }
                        } else {
                            // non-2xx
                            do{
                                let dict = try JSONDecoder().decode([String:String].self, from: data)
                                completion(nil, dict["error"] ?? "Server error")
                            }catch{
                                completion(nil, "Server error")
                            }
                        }
                    case .failure(let error):
                        completion(nil, error.localizedDescription)
                    }
                })
        } else {
            completion(nil, "Invalid URL")
        }
    }
    
    //MARK: add a new contact call: add endpoint...
    func addANewContact(contact: Contact, completion: ((Bool, String?)->Void)?){
        if let url = URL(string: APIConfigs.baseURL+"add"){
            AF.request(url, method:.post, parameters:
                        [
                            "name": contact.name,
                            "email": contact.email,
                            "phone": contact.phone
                        ])
                .responseData(completionHandler: { response in
                    //MARK: retrieving the status code...
                    let status = response.response?.statusCode
                    
                    switch response.result{
                    case .success(let data):
                        // parse JSON response which may be {"info":"..."} or {"error":"..."}
                        do {
                            let dict = try JSONDecoder().decode([String:String].self, from: data)
                            if let uwStatusCode = status {
                                switch uwStatusCode {
                                case 200...299:
                                    let info = dict["info"]
                                    DispatchQueue.main.async {
                                        self.getAllContacts()
                                        self.clearAddViewFields()
                                    }
                                    completion?(true, info)
                                case 400...499:
                                    let err = dict["error"]
                                    completion?(false, err)
                                default:
                                    completion?(false, "Server error: \(uwStatusCode)")
                                }
                            } else {
                                completion?(false, "No status code")
                            }
                        } catch {
                            print("Couldn't decode add response: \(error)")
                            // fallback: try to show raw string
                            if let str = String(data: data, encoding: .utf8) {
                                DispatchQueue.main.async {
                                    self.getAllContacts()
                                    self.clearAddViewFields()
                                }
                                completion?(true, str)
                            } else {
                                completion?(false, "Decoding error")
                            }
                        }
                        break
                        
                    case .failure(let error):
                        //MARK: there was a network error...
                        print(error)
                        completion?(false, error.localizedDescription)
                        break
                    }
                })
        }else{
            completion?(false, "Invalid URL")
        }
    }
}
