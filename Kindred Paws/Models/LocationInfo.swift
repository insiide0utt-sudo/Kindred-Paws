//
//  LocationInfo.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation
import CoreLocation

struct LocationInfo: Identifiable, Codable {
    let id = UUID()
    let latitude: Double
    let longitude: Double
    let city: String
    let district: String
    let country: String
    
    init(latitude: Double, longitude: Double, city: String, district: String, country: String) {
        self.latitude = latitude
        self.longitude = longitude
        self.city = city
        self.district = district
        self.country = country
    }
    
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
    
    var fullAddress: String {
        if district.isEmpty {
            return "\(city), \(country)"
        }
        return "\(district), \(city), \(country)"
    }
    
    var shortAddress: String {
        if district.isEmpty {
            return city
        }
        return "\(district), \(city)"
    }
}
