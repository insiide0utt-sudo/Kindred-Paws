//
//  LocationService.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation
import CoreLocation

@MainActor
class LocationService: NSObject, ObservableObject {
    static let shared = LocationService()
    
    @Published var currentLocation: LocationInfo?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let locationManager = CLLocationManager()
    private var geocoder = CLGeocoder()
    
    // 模拟位置（用于开发测试）
    var mockLocation: LocationInfo? {
        didSet {
            if let mock = mockLocation {
                currentLocation = mock
            }
        }
    }
    
    private override init() {
        super.init()
        setupLocationManager()
    }
    
    // MARK: - 初始化
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
    }
    
    // MARK: - 公开方法
    
    func requestLocation() {
        isLoading = true
        errorMessage = nil
        
        if let mock = mockLocation {
            // 使用模拟位置
            currentLocation = mock
            isLoading = false
            return
        }
        
        // 请求真实位置
        locationManager.requestLocation()
    }
    
    func reverseGeocode(location: CLLocation) async -> LocationInfo? {
        return await withCheckedContinuation { continuation in
            geocoder.reverseGeocodeLocation(location) { placemarks, error in
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    continuation.resume(returning: nil)
                    return
                }
                
                guard let placemark = placemarks?.first else {
                    continuation.resume(returning: nil)
                    return
                }
                
                let locationInfo = LocationInfo(
                    latitude: location.coordinate.latitude,
                    longitude: location.coordinate.longitude,
                    city: placemark.locality ?? "未知城市",
                    district: placemark.subLocality ?? "",
                    country: placemark.country ?? ""
                )
                
                continuation.resume(returning: locationInfo)
            }
        }
    }
    
    // MARK: - 辅助方法
    
    func getFormattedLocation() -> String {
        guard let location = currentLocation else {
            return "正在定位..."
        }
        
        if location.district.isEmpty {
            return location.city
        }
        
        return "\(location.district), \(location.city)"
    }
    
    func getCityName() -> String {
        return currentLocation?.city ?? "正在定位..."
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        Task {
            let locationInfo = await reverseGeocode(location: location)
            await MainActor.run {
                self.currentLocation = locationInfo
                self.isLoading = false
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        isLoading = false
        errorMessage = error.localizedDescription
        
        // 设置默认位置（北京市朝阳区）
        let defaultLocation = LocationInfo(
            latitude: 39.9042,
            longitude: 116.4074,
            city: "北京市",
            district: "朝阳区",
            country: "中国"
        )
        currentLocation = defaultLocation
    }
}
