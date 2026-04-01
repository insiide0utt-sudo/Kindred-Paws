//
//  PetListViewModel.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import Foundation

@MainActor
class PetListViewModel: ObservableObject {
    @Published var pets: [Pet] = []
    @Published var filteredPets: [Pet] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedFilter: PetFilter = PetFilter()
    @Published var favoritePetIds: Set<String> = []
    
    private var currentPage = 0
    private var hasMore = true
    
    var canLoadMore: Bool { hasMore }
    
    init() {
        loadPets()
    }
    
    // MARK: - 数据加载
    
    func loadPets() {
        Task {
            await fetchPets()
        }
    }
    
    func refreshPets() {
        currentPage = 0
        hasMore = true
        pets.removeAll()
        loadPets()
    }
    
    private func fetchPets() async {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            let newPets = try await CloudBaseService.shared.fetchPets(
                filter: selectedFilter,
                limit: AppConstants.defaultPageSize,
                skip: currentPage * AppConstants.defaultPageSize
            )
            
            pets.append(contentsOf: newPets)
            currentPage += 1
            
            if newPets.count < AppConstants.defaultPageSize {
                hasMore = false
            }
            
            applyFilter()
        } catch {
            errorMessage = "加载失败: \(error.localizedDescription)"
        }
    }
    
    // MARK: - 搜索和筛选
    
    func searchPets(query: String) {
        searchText = query
        
        Task {
            if query.isEmpty {
                applyFilter()
            } else {
                isLoading = true
                defer { isLoading = false }
                
                do {
                    let results = try await CloudBaseService.shared.searchPets(query: query)
                    filteredPets = results
                } catch {
                    errorMessage = "搜索失败: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func applyFilter(filter: PetFilter? = nil) {
        if let filter = filter {
            selectedFilter = filter
        }
        
        var result = pets
        
        if let species = selectedFilter.species {
            result = result.filter { $0.species == species.rawValue }
        }
        
        if let ageMin = selectedFilter.ageMin {
            result = result.filter { $0.age >= ageMin }
        }
        
        if let ageMax = selectedFilter.ageMax {
            result = result.filter { $0.age <= ageMax }
        }
        
        if let gender = selectedFilter.gender {
            result = result.filter { $0.gender == gender }
        }
        
        if let location = selectedFilter.location {
            result = result.filter { $0.location.contains(location) }
        }
        
        if !selectedFilter.tags.isEmpty {
            result = result.filter { pet in
                selectedFilter.tags.contains { pet.tags.contains($0) }
            }
        }
        
        filteredPets = result
    }
    
    // MARK: - 收藏功能
    
    func toggleFavorite(petId: String) {
        Task {
            do {
                if favoritePetIds.contains(petId) {
                    favoritePetIds.remove(petId)
                    guard let userId = AuthService.shared.currentUser?.id else { return }
                    try await CloudBaseService.shared.removeFavorite(petId: petId, userId: userId)
                } else {
                    favoritePetIds.insert(petId)
                    guard let userId = AuthService.shared.currentUser?.id else { return }
                    try await CloudBaseService.shared.addFavorite(petId: petId, userId: userId)
                }
            } catch {
                errorMessage = "操作失败: \(error.localizedDescription)"
            }
        }
    }
    
    func loadFavorites() {
        Task {
            guard let userId = AuthService.shared.currentUser?.id else { return }
            
            do {
                let favorites = try await CloudBaseService.shared.fetchFavorites(userId: userId)
                favoritePetIds = Set(favorites.map { $0.id })
            } catch {
                errorMessage = "加载收藏失败: \(error.localizedDescription)"
            }
        }
    }
    
    // MARK: - 分页加载
    
    func loadMorePets() {
        guard !isLoading && hasMore else { return }
        Task {
            await fetchPets()
        }
    }
}
