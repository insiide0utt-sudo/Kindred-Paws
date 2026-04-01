//
//  AdoptionCenterView.swift
//  Kindred Paws
//
//  Created by 松 on 2026/3/31.
//

import SwiftUI

struct AdoptionCenterView: View {
    @StateObject private var viewModel = PetListViewModel()
    @State private var showFilter = false
    @State private var selectedPet: Pet?
    
    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                // 顶部导航栏
                LocationHeaderView()
                
                // 搜索栏
                SearchBarView(text: $viewModel.searchText) { query in
                    viewModel.searchPets(query: query)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                
                // 轮播图
                BannerSection()
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                
                // 统计数据
                StatsSection()
                    .padding(.bottom, 24)
                
                // 分类入口
                CategoryGridView { category in
                    var filter = PetFilter()
                    filter.species = category.species
                    if category.name == "幼年" {
                        filter.ageMax = 12
                    } else if category.name == "成年" {
                        filter.ageMin = 12
                    }
                    viewModel.applyFilter(filter: filter)
                }
                .padding(.bottom, 24)
                
                // 筛选标签
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterChip(title: "全部", isSelected: viewModel.selectedFilter.species == nil) {
                            viewModel.applyFilter(filter: PetFilter())
                        }
                        
                        FilterChip(title: "猫", isSelected: viewModel.selectedFilter.species == .cat) {
                            var filter = PetFilter()
                            filter.species = .cat
                            viewModel.applyFilter(filter: filter)
                        }
                        
                        FilterChip(title: "狗", isSelected: viewModel.selectedFilter.species == .dog) {
                            var filter = PetFilter()
                            filter.species = .dog
                            viewModel.applyFilter(filter: filter)
                        }
                        
                        FilterChip(title: "更多", isIcon: true) {
                            showFilter = true
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 8)
                
                // 成功案例
                SuccessStoriesSection()
                    .padding(.bottom, 24)
                
                // 宠物列表
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("全部宠物")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("\(viewModel.filteredPets.count) 只")
                            .font(.system(size: 14))
                            .foregroundColor(AppColors.textSecondary)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    
                    if viewModel.isLoading && viewModel.filteredPets.isEmpty {
                        LoadingView(message: "加载中...")
                            .frame(height: 300)
                    } else if viewModel.filteredPets.isEmpty {
                        EmptyStateView(
                            imageSystemName: "pawprint.fill",
                            title: "暂无宠物",
                            message: "没有找到符合条件的宠物,试试其他筛选条件吧"
                        )
                        .frame(height: 300)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 16) {
                                ForEach(viewModel.filteredPets) { pet in
                                    PetCardView(
                                        pet: pet,
                                        isFavorite: viewModel.favoritePetIds.contains(pet.id)
                                    ) {
                                        selectedPet = pet
                                    } onFavoriteToggle: {
                                        viewModel.toggleFavorite(petId: pet.id)
                                    }
                                    .frame(width: 280)
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.bottom, 24)
            }
            .background(AppColors.backgroundPrimary)
            .refreshable {
                viewModel.refreshPets()
            }
            .sheet(isPresented: $showFilter) {
                FilterView(filter: $viewModel.selectedFilter) { filter in
                    viewModel.applyFilter(filter: filter)
                    showFilter = false
                }
            }
            .sheet(item: $selectedPet) { pet in
                PetDetailView(pet: pet)
            }
        }
    }
}

struct SearchBarView: View {
    @Binding var text: String
    let onSearch: (String) -> Void
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColors.textTertiary)
            
            TextField("搜索宠物、品种...", text: $text)
                .font(AppTypography.body)
                .foregroundColor(AppColors.textPrimary)
                .autocapitalization(.none)
                .onChange(of: text) { newValue in
                    onSearch(newValue)
                }
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                    onSearch("")
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColors.textTertiary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(AppColors.backgroundSecondary)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 2)
    }
}

struct FilterChip: View {
    let title: String
    var isSelected: Bool = false
    var isIcon: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(AppTypography.body)
                
                if isIcon {
                    Image(systemName: "slider.horizontal.3")
                        .font(AppTypography.caption)
                }
            }
            .foregroundColor(isSelected ? .white : AppColors.textSecondary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? AppColors.primary : AppColors.backgroundSecondary)
            .cornerRadius(20)
        }
    }
}

#Preview {
    AdoptionCenterView()
}
