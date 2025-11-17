
//
//  Note.swift
//  App11
//

import Foundation

struct Note: Codable {
    let _id: String?
    let text: String
}

struct NotesListResponse: Codable {
    let notes: [Note]
}
