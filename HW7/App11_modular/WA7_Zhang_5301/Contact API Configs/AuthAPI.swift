
//
//  AuthAPI.swift
//  App11
//

import Foundation
import Alamofire

struct AuthResponse: Codable {
    let token: String?
}

class AuthAPI {
    // register
    static func register(name: String, email: String, password: String, completion: @escaping (Bool, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "auth/register"
        AF.request(url, method: .post, parameters: ["name": name, "email": email, "password": password])
            .responseData { response in
                switch response.result {
                case .success(let data):
                    // try decode message or token
                    if let s = String(data: data, encoding: .utf8) {
                        completion(true, s)
                        return
                    }
                    completion(true, nil)
                case .failure(let err):
                    completion(false, err.localizedDescription)
                }
            }
    }

    // login: returns token in completion on success
    static func login(email: String, password: String, completion: @escaping (Bool, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "auth/login"
        AF.request(url, method: .post, parameters: ["email": email, "password": password])
            .responseData { response in
                switch response.result {
                case .success(let data):
                    // Helpful debug dump for diagnosing token field names
                    if let s = String(data: data, encoding: .utf8) {
                        #if DEBUG
                        print("[AuthAPI.login] raw response: \(s)")
                        #endif
                    }

                    // Check headers first (some servers send token in headers)
                    if let headers = response.response?.allHeaderFields as? [String: Any] {
                        #if DEBUG
                        print("[AuthAPI.login] response headers: \(headers)")
                        #endif
                        let headerKeys = ["x-access-token", "X-Access-Token", "authorization", "Authorization", "Auth-Token", "auth-token"]
                        for hk in headerKeys {
                            if let raw = headers[hk] as? String, !raw.isEmpty {
                                // some Authorization headers use "Bearer <token>"
                                if raw.lowercased().hasPrefix("bearer ") {
                                    let token = String(raw.dropFirst(7))
                                    completion(true, token)
                                    return
                                } else {
                                    completion(true, raw)
                                    return
                                }
                            }
                        }
                    }

                    // Try multiple common token locations in body
                    do {
                        if let dict = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                            // common top-level keys
                            let possibleKeys = ["token", "accessToken", "access_token", "x-access-token", "authToken", "auth_token"]
                            for k in possibleKeys {
                                if let token = dict[k] as? String, !token.isEmpty {
                                    completion(true, token)
                                    return
                                }
                            }

                            // nested shapes like { data: { token: "..." } }
                            if let dataObj = dict["data"] as? [String: Any] {
                                for k in possibleKeys {
                                    if let token = dataObj[k] as? String, !token.isEmpty {
                                        completion(true, token)
                                        return
                                    }
                                }
                            }

                            // some servers return { message: "..." } on success with token in header
                            if let msg = dict["message"] as? String {
                                completion(true, msg)
                                return
                            }
                        }

                        // fallback: raw string
                        if let s = String(data: data, encoding: .utf8), !s.isEmpty {
                            completion(true, s)
                        } else {
                            completion(false, "Unexpected login response")
                        }
                    } catch {
                        completion(false, "Decoding error: \(error.localizedDescription)")
                    }
                case .failure(let err):
                    completion(false, err.localizedDescription)
                }
            }
    }

    static func logout(completion: ((Bool,String?)->Void)? = nil) {
        let url = APIConfigs.notesBaseURL + "auth/logout"
        var headers: HTTPHeaders = []
        if let token = TokenStorage.getToken() {
            headers.add(name: "x-access-token", value: token)
        }
        AF.request(url, method: .get, headers: headers).responseData { response in
            TokenStorage.clearToken()
            completion?(true, nil)
        }
    }

    static func me(completion: @escaping (Bool, [String:Any]?, String?)->Void) {
        let url = APIConfigs.notesBaseURL + "auth/me"
        var headers: HTTPHeaders = []
        if let token = TokenStorage.getToken() {
            headers.add(name: "x-access-token", value: token)
        }
        AF.request(url, method: .get, headers: headers).responseData { response in
            switch response.result {
            case .success(let data):
                do {
                    if let dict = try JSONSerialization.jsonObject(with: data, options: []) as? [String:Any] {
                        completion(true, dict, nil)
                    } else {
                        completion(false, nil, "Unexpected response")
                    }
                } catch {
                    completion(false, nil, "Decoding error")
                }
            case .failure(let err):
                completion(false, nil, err.localizedDescription)
            }
        }
    }
}
