//
//  ContentView.swift
//  book
//
//  Created by user03 on 2025/11/5.
//

import SwiftUI

// MARK: - Models (Static Data)

struct Movie: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let year: String
    let synopsis: String
    let photos: [String] // Asset names
    let directorName: String?
}

struct Director: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let bio: String
    let photos: [String] // Asset names
    let notableWorks: [String]
}

// MARK: - Sample Data

enum SampleData {
    static let movies: [Movie] = [
        Movie(
            title: "海邊的日子",
            year: "2016",
            synopsis: "一部關於記憶與時間的詩意之作，透過海潮的呼吸，將人與城市的孤獨緩緩沖淡。",
            photos: ["movie1", "movie2", "movie3"],
            directorName: "林某某"
        ),
        Movie(
            title: "夜色漫遊",
            year: "2019",
            synopsis: "夜行的步伐像是尋找遺落在城市縫隙中的星光，微弱、卻不曾熄滅。",
            photos: ["movie4", "movie5"],
            directorName: "張某某"
        ),
        Movie(
            title: "風中的信",
            year: "2022",
            synopsis: "當風將信紙吹起，我們才發現那些從未說出口的話，原來一直在等待被讀懂。",
            photos: ["movie6", "movie7", "movie8", "movie9"],
            directorName: "陳某某"
        )
    ]

    static let directors: [Director] = [
        Director(
            name: "林某某",
            bio: "以詩性敘事與長鏡頭著稱，擅長在日常細節中捕捉情感波動。",
            photos: ["director1", "director2", "director3"],
            notableWorks: ["海邊的日子", "午後的影子"]
        ),
        Director(
            name: "張某某",
            bio: "作品以城市夜色為背景，探索人與人之間微妙的距離與連結。",
            photos: ["director4", "director5"],
            notableWorks: ["夜色漫遊", "霓虹與雨"]
        ),
        Director(
            name: "陳某某",
            bio: "善用自然元素與留白，讓影像在沉默中自行呼吸。",
            photos: ["director6"],
            notableWorks: ["風中的信", "白日微光"]
        )
    ]
}

// MARK: - Reusable Views

struct PhotoGalleryView: View {
    let imageNames: [String]
    let columns: [GridItem]

    // 支援點擊放大（用索引）
    @Binding var selectedIndex: Int?
    var namespace: Namespace.ID?
    var tapAnimation: Animation = .spring(response: 0.35, dampingFraction: 0.85, blendDuration: 0.2)

    init(
        imageNames: [String],
        columns: Int = 3,
        selectedIndex: Binding<Int?> = .constant(nil),
        namespace: Namespace.ID? = nil
    ) {
        self.imageNames = imageNames
        self.columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: max(1, columns))
        self._selectedIndex = selectedIndex
        self.namespace = namespace
    }

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(Array(imageNames.enumerated()), id: \.offset) { index, name in
                let thumb = Image(name)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.black.opacity(0.06), lineWidth: 0.5)
                    )
                    .accessibilityLabel(Text(name))

                Group {
                    if let ns = namespace {
                        thumb
                            .matchedGeometryEffect(id: name, in: ns)
                    } else {
                        thumb
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(tapAnimation) {
                        selectedIndex = index
                    }
                }
            }
        }
    }
}

// MARK: - Movies

struct MovieListView: View {
    let movies: [Movie]

    var body: some View {
        List {
            ForEach(movies) { movie in
                NavigationLink(value: movie) {
                    HStack(spacing: 12) {
                        // First photo as thumbnail if exists
                        if let cover = movie.photos.first {
                            Image(cover)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 56, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.15))
                                Image(systemName: "film")
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 56, height: 56)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(movie.title)
                                .font(.headline)
                            HStack(spacing: 8) {
                                Text(movie.year)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                if let director = movie.directorName {
                                    Text("· \(director)")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .lineLimit(1)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationDestination(for: Movie.self) { movie in
            MovieDetailView(movie: movie)
        }
        // 新增：在電影分頁的 NavigationStack 內也註冊導演詳情頁
        .navigationDestination(for: Director.self) { director in
            DirectorDetailView(director: director)
        }
        .navigationTitle("電影")
    }
}

struct MovieDetailView: View {
    let movie: Movie

    @Namespace private var ns
    @State private var selectedIndex: Int? = nil
    private let overlayAnimation: Animation = .spring(response: 0.35, dampingFraction: 0.85, blendDuration: 0.2)

    // 依據電影中的導演名稱，找到對應的導演物件
    private var linkedDirector: Director? {
        guard let name = movie.directorName else { return nil }
        return SampleData.directors.first { $0.name == name }
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text(movie.title)
                            .font(.largeTitle.bold())
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 8) {
                            Text(movie.year)
                            if let director = linkedDirector {
                                Text("·")
                                NavigationLink(value: director) {
                                    Text(director.name)
                                        .underline(pattern: .solid)
                                }
                                .accessibilityLabel("前往導演：\(director.name)")
                            } else if let name = movie.directorName {
                                Text("· \(name)")
                            }
                        }
                        .foregroundStyle(.secondary)
                    }

                    // Synopsis
                    VStack(alignment: .leading, spacing: 8) {
                        Text("簡介")
                            .font(.title3.bold())
                        Text(movie.synopsis)
                            .font(.body)
                            .foregroundStyle(.primary)
                    }

                    // Gallery
                    if !movie.photos.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("照片集")
                                .font(.title3.bold())
                            PhotoGalleryView(
                                imageNames: movie.photos,
                                columns: 3,
                                selectedIndex: $selectedIndex,
                                namespace: ns
                            )
                        }
                    }

                    Spacer(minLength: 12)
                }
                .padding()
            }

            // 放大覆蓋層（可左右滑動）
            if let index = selectedIndex {
                ZoomOverlay(
                    imageNames: movie.photos,
                    selectedIndex: $selectedIndex,
                    initialIndex: index,
                    namespace: ns,
                    onDismiss: {
                        withAnimation(overlayAnimation) {
                            selectedIndex = nil
                        }
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .navigationTitle(movie.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Directors

struct DirectorListView: View {
    let directors: [Director]

    var body: some View {
        List {
            ForEach(directors) { director in
                NavigationLink(value: director) {
                    HStack(spacing: 12) {
                        if let cover = director.photos.first {
                            Image(cover)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 56, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 28))
                        } else {
                            ZStack {
                                Circle()
                                    .fill(Color.gray.opacity(0.15))
                                Image(systemName: "person")
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 56, height: 56)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(director.name)
                                .font(.headline)
                            if !director.notableWorks.isEmpty {
                                Text(director.notableWorks.joined(separator: "、"))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationDestination(for: Director.self) { director in
            DirectorDetailView(director: director)
        }
        .navigationTitle("導演")
    }
}

struct DirectorDetailView: View {
    let director: Director

    @Namespace private var ns
    @State private var selectedIndex: Int? = nil
    private let overlayAnimation: Animation = .spring(response: 0.35, dampingFraction: 0.85, blendDuration: 0.2)

    var body: some View {
        ZStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text(director.name)
                            .font(.largeTitle.bold())
                            .fixedSize(horizontal: false, vertical: true)
                        if !director.notableWorks.isEmpty {
                            Text("代表作：\(director.notableWorks.joined(separator: "、"))")
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Bio
                    VStack(alignment: .leading, spacing: 8) {
                        Text("個人資訊")
                            .font(.title3.bold())
                        Text(director.bio)
                            .font(.body)
                            .foregroundStyle(.primary)
                    }

                    // Gallery
                    if !director.photos.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("照片集")
                                .font(.title3.bold())
                            PhotoGalleryView(
                                imageNames: director.photos,
                                columns: 3,
                                selectedIndex: $selectedIndex,
                                namespace: ns
                            )
                        }
                    }

                    Spacer(minLength: 12)
                }
                .padding()
            }

            // 放大覆蓋層（可左右滑動）
            if let index = selectedIndex {
                ZoomOverlay(
                    imageNames: director.photos,
                    selectedIndex: $selectedIndex,
                    initialIndex: index,
                    namespace: ns,
                    onDismiss: {
                        withAnimation(overlayAnimation) {
                            selectedIndex = nil
                        }
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .navigationTitle(director.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Zoom Overlay (Paging)

struct ZoomOverlay: View {
    let imageNames: [String]
    @Binding var selectedIndex: Int?
    let initialIndex: Int
    let namespace: Namespace.ID
    var onDismiss: () -> Void

    @State private var currentIndex: Int = 0
    @State private var scale: CGFloat = 1.0
    @State private var offset: CGSize = .zero

    private var animation: Animation { .spring(response: 0.35, dampingFraction: 0.85, blendDuration: 0.2) }

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(animation) {
                        onDismiss()
                    }
                }

            TabView(selection: $currentIndex) {
                ForEach(Array(imageNames.enumerated()), id: \.offset) { idx, name in
                    ZStack {
                        Color.clear // for proper centering
                        // 只有當前索引使用 matchedGeometryEffect 以承接縮圖動畫
                        Group {
                            if idx == initialIndex {
                                Image(name)
                                    .resizable()
                                    .scaledToFit()
                                    .matchedGeometryEffect(id: name, in: namespace)
                            } else {
                                Image(name)
                                    .resizable()
                                    .scaledToFit()
                            }
                        }
                        .scaleEffect(idx == currentIndex ? scale : 1.0)
                        .offset(idx == currentIndex ? offset : .zero)
                        .shadow(radius: 12)
                        .animation(.default, value: idx == currentIndex)
                    }
                    .tag(idx)
                    .padding()
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .indexViewStyle(.page(backgroundDisplayMode: .interactive))
            .gesture(
                DragGesture(minimumDistance: 10, coordinateSpace: .local)
                    .onChanged { value in
                        // 僅在垂直拖曳優勢時做關閉手勢，以免影響水平分頁滑動
                        if abs(value.translation.height) > abs(value.translation.width) {
                            offset = CGSize(width: 0, height: value.translation.height)
                            let dragAmount = min(200, abs(value.translation.height))
                            let shrink = max(0.9, 1 - dragAmount / 2000)
                            scale = shrink
                        }
                    }
                    .onEnded { value in
                        if abs(value.translation.height) > abs(value.translation.width),
                           abs(value.translation.height) > 180 {
                            withAnimation(animation) {
                                onDismiss()
                            }
                        } else {
                            withAnimation(animation) {
                                offset = .zero
                                scale = 1.0
                            }
                        }
                    }
            )
            .onChange(of: currentIndex) { _, newValue in
                // 當使用者滑動頁面時，同步外部的 selectedIndex
                selectedIndex = newValue
            }
        }
        .transition(.opacity)
        .animation(animation, value: selectedIndex)
        .onAppear {
            currentIndex = initialIndex
        }
    }
}

// MARK: - Root

struct ContentView: View {
    // Static datasets
    private let movies = SampleData.movies
    private let directors = SampleData.directors

    var body: some View {
        TabView {
            NavigationStack {
                MovieListView(movies: movies)
            }
            .tabItem {
                Label("電影", systemImage: "film")
            }

            NavigationStack {
                DirectorListView(directors: directors)
            }
            .tabItem {
                Label("導演", systemImage: "person.text.rectangle")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
