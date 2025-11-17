
//
//  NotesAPICalls.swift
//  App11
//

import Foundation
import Alamofire
import UIKit

class NotesAPICalls {
    static func getAllNotes(completion: @escaping (Bool, [Note]?, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "note/getall"
        var headers: HTTPHeaders = []
        if let token = TokenStorage.getToken() {
            headers.add(name: "x-access-token", value: token)
        }
        AF.request(url, method: .get, headers: headers).responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    // try decode as notes array or wrapper
                    if let dict = try JSONSerialization.jsonObject(with: data, options: []) as? [String:Any], let arr = dict["notes"] as? [[String:Any]] {
                        let json = try JSONSerialization.data(withJSONObject: arr, options: [])
                        let notes = try JSONDecoder().decode([Note].self, from: json)
                        completion(true, notes, nil)
                        return
                    }
                    // try decode as array
                    let notes = try JSONDecoder().decode([Note].self, from: data)
                    completion(true, notes, nil)
                } catch {
                    completion(false, nil, "Decoding error: \(error)")
                }
            case .failure(let err):
                completion(false, nil, err.localizedDescription)
            }
        }
    }

    static func addNote(text: String, completion: @escaping (Bool, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "note/post"
        var headers: HTTPHeaders = []
        if let token = TokenStorage.getToken() {
            headers.add(name: "x-access-token", value: token)
        }
        AF.request(url, method: .post, parameters: ["text": text], headers: headers).responseData { response in
            switch response.result {
            case .success(let data):
                if let dict = try? JSONSerialization.jsonObject(with: data, options: []) as? [String:Any] {
                    if let info = dict["info"] as? String { completion(true, info); return }
                    if let msg = dict["message"] as? String { completion(true, msg); return }
                }
                completion(true, nil)
            case .failure(let err):
                completion(false, err.localizedDescription)
            }
        }
    }

    static func deleteNote(id: String, completion: @escaping (Bool, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "note/delete"
        var headers: HTTPHeaders = []
        if let token = TokenStorage.getToken() {
            headers.add(name: "x-access-token", value: token)
        }
        AF.request(url, method: .post, parameters: ["id": id], headers: headers).responseData { response in
            switch response.result {
            case .success(let data):
                if let dict = try? JSONSerialization.jsonObject(with: data, options: []) as? [String:Any] {
                    if let info = dict["info"] as? String { completion(true, info); return }
                    if let err = dict["error"] as? String { completion(false, err); return }
                }
                completion(true, nil)
            case .failure(let err):
                completion(false, err.localizedDescription)
            }
        }
    }
}
