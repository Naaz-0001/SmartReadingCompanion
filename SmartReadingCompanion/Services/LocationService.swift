//
//  LocationService.swift
//  SmartReadingCompanion
//
//  Created by Cort Reynolds-Bolan on 2026-12-10.
//

import Foundation
import CoreLocation
import MapKit

@Observable
class LocationService: NSObject, CLLocationManagerDelegate {
    var currentLocation: CLLocation?
    var placeName: String?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var isLoading = false
    var errorMessage: String?
    
    private let manager = CLLocationManager()
    
    private var locationRequestPending = false
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorizationStatus = manager.authorizationStatus
    }
    
    var isAuthorized: Bool {
        authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways
    }
    
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }
    
    func requestLocation() {
        errorMessage = nil
        switch authorizationStatus {
        case .notDetermined:
            locationRequestPending = true
            requestPermission()
        case .authorizedAlways, .authorizedWhenInUse:
            isLoading = true
            manager.requestLocation()
        default:
            errorMessage = "Location access is off. You can turn it on in the Settings app."
        }
    }
    
    func clearLocation() {
        currentLocation = nil
        placeName = nil
        errorMessage = nil
        isLoading = false
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        if locationRequestPending && isAuthorized {
            locationRequestPending = false
            requestLocation()
        }
    }
    
    // When a location is found
    func locationManager (_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        
        Task {
            await reverseGeocode(location)
        }
    }
    
    // When a location could not be found
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
        errorMessage = "Could not get your location. Please try again."
        print("Location error: \(error.localizedDescription)")
    }
    
    // Turns a location into a readable place name
    func reverseGeocode(_ location: CLLocation) async {
        defer { isLoading = false }
        
        guard let request = MKReverseGeocodingRequest(location: location) else {
            placeName = nil
            return
        }
        
        do {
            let mapItems = try await request.mapItems
            let item = mapItems.first
            
            placeName = item?.addressRepresentations?.cityWithContext
                ?? item?.address?.shortAddress
                ?? item?.name
        } catch {
            placeName = nil
            print("Reverse geocoding error: \(error.localizedDescription)")
        }
    }
    
}
