//
//  ReadingSession.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-10.
//

import Foundation
import SwiftData
import CoreLocation

@Model
class ReadingSession {
    var id: UUID
    var bookID: UUID
    var bookTitle: String
    var date: Date
    var pagesRead: Int
    var minutesSpent: Int
    
    var latitude: Double?
    var longitude: Double?
    var placeName: String?
    
    init(
        bookID: UUID,
        bookTitle: String,
        pagesRead: Int,
        minutesSpent: Int,
        date: Date = Date(),
        latitude: Double? = nil,
        longitude: Double? = nil,
        placeName: String? = nil
    ) {
        self.id = UUID()
        self.bookID = bookID
        self.bookTitle = bookTitle
        self.date = date
        self.pagesRead = pagesRead
        self.minutesSpent = minutesSpent
        self.latitude = latitude
        self.longitude = longitude
        self.placeName = placeName
    }
    
    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
