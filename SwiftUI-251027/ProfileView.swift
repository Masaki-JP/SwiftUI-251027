import SwiftUI

struct ProfileView<Header: View, each PageContent: View>: View {
    private let header: Header
    private let symbolImageNames: [String]
    private let pages: (repeat each PageContent)
    private let onRefresh: () async -> Void
    
    init(
        @ViewBuilder header: () -> Header,
        @PagesBuilder pages: () -> ([String], (repeat each PageContent)),
        onRefresh: @escaping () async -> Void
    ) {
        let pages = pages()
        let symbolImageNames = pages.0
        let symbolImageNameCount = symbolImageNames.count
        
        self.header = header()
        self.symbolImageNames = symbolImageNames
        self.pages = pages.1
        self.onRefresh = onRefresh
        
        self._activeTab = .init(initialValue: symbolImageNames.first)
        self._pageScrollViewTopOffsets = .init(initialValue: .init(repeating: 0, count: symbolImageNameCount))
        self._pageScrollViewScrollPositions = .init(initialValue: .init(repeating: .init(), count: symbolImageNameCount))
    }
    
    @State private var activeTab: String?
    @State private var headerHeight: CGFloat = 0
    @State private var mainScrollViewScrollPhase: ScrollPhase = .idle
    @State private var mainScrollViewScrollGeometory: ScrollGeometry = .init()
    @State private var pageScrollViewTopOffsets: [CGFloat]
    @State private var pageScrollViewScrollPositions: [ScrollPosition]
    
    var body: some View {
        GeometryReader { geometory in
            ScrollView(.horizontal) {
                HStack(spacing: .zero) {
                    Group(subviews: TupleView(pages)) { subviewsCollection in
                        if subviewsCollection.count + symbolImageNames.count != 0,
                           subviewsCollection.count == symbolImageNames.count,
                           symbolImageNames.count == Set(symbolImageNames).count {
                            ForEach(symbolImageNames, id: \.self) { symbolImageName in
                                PageScrollView(symbolImageName: symbolImageName, size: geometory.size, subviewsCollection: subviewsCollection)
                            }
                        } else {
                            Text("Something is wrong!")
                                .frame(width: geometory.size.width, height: geometory.size.height)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $activeTab)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, newPhase in
                mainScrollViewScrollPhase = newPhase
            }
            .onScrollGeometryChange(for: ScrollGeometry.self) {
                $0
            } action: { oldValue, newValue in
                mainScrollViewScrollGeometory = newValue
            }
            .mask {
                Rectangle()
                    .ignoresSafeArea(.all, edges: .bottom) // ⚠️
            }
        }
    }
    
    @ViewBuilder
    func PageScrollView(symbolImageName: String, size: CGSize, subviewsCollection: SubviewsCollection) -> some View {
        let index = symbolImageNames.firstIndex { $0 == symbolImageName } ?? 0
        
        ScrollView(.vertical) {
            LazyVStack(spacing: .zero, pinnedViews: [.sectionHeaders]) {
                if activeTab == symbolImageName {
                    header
                        .visualEffect { content, proxy in
                            content
                                .offset(x: -(proxy.frame(in: .scrollView(axis: .horizontal)).minX))
                        }
                        .onGeometryChange(for: CGFloat.self) {
                            $0.size.height
                        } action: { newValue in
                            headerHeight = newValue
                        }
                        .transition(.identity)
                } else {
                    Rectangle()
                        .foregroundStyle(.clear)
                        .frame(height: headerHeight)
                        .transition(.identity)
                }
                
                Section {
                    subviewsCollection[index]
                        .frame(minHeight: size.height - 40, alignment: .top)
                } header: {
                    if activeTab == symbolImageName {
                        CustomTabBar()
                            .visualEffect { content, proxy in
                                let xOffset = -(proxy.frame(in: .scrollView(axis: .horizontal)).minX)
                                return content
                                    .offset(x: xOffset)
                            }
                            .transition(.identity)
                    } else {
                        Rectangle()
                            .foregroundStyle(.clear)
                            .frame(height: 40) // ※1
                            .transition(.identity)
                    }
                }
            }
        }
        .onScrollGeometryChange(for: CGFloat.self) {
            $0.offsetY
        } action: { _, newValue in
            pageScrollViewTopOffsets[index] = newValue
            
            if newValue == 0 {
                resetScrollViews(symbolImageName)
            }
        }
        .scrollPosition($pageScrollViewScrollPositions[index])
        .onScrollPhaseChange { oldPhase, newPhase in
            guard pageScrollViewTopOffsets[index] > 0 else { return }
            
            let maxOffset = min(pageScrollViewTopOffsets[index], headerHeight)
            
            if newPhase == .idle && maxOffset <= headerHeight {
                updateOtherScrollViews(symbolImageName, to: maxOffset)
            }
        }
        .frame(width: size.width)
        .scrollClipDisabled() // ⚠️ Important
        .refreshable {
            await onRefresh()
        }
    }
    
    @ViewBuilder
    func CustomTabBar() -> some View {
        let progress = mainScrollViewScrollGeometory.offsetX / mainScrollViewScrollGeometory.containerSize.width
        
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: .zero) {
                ForEach(symbolImageNames, id: \.self) { symbolImageName in
                    Image(systemName: symbolImageName)
                        .frame(maxWidth: .infinity)
                        .frame(height: 25)
                        .foregroundStyle(activeTab == symbolImageName ? Color.primary : .gray)
                        .contentShape(.rect)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                activeTab = symbolImageName
                            }
                        }
                }
            }
            
            Capsule()
                .frame(width: 50, height: 4)
                .containerRelativeFrame(.horizontal) { value, _ in
                    value / .init(symbolImageNames.count)
                }
                .visualEffect { content, proxy in
                    content
                        .offset(x: proxy.size.width * progress)
                }
                .background { // Workaround
                    Capsule()
                        .frame(width: 1000, height: 4)
                        .opacity(0.1)
                }
        }
        .frame(height: 40) // ※1
        .background(.background)
        .allowsHitTesting(mainScrollViewScrollPhase == .idle)
    }
    
    func resetScrollViews(_ from: String) {
        for index in symbolImageNames.indices {
            let symbolImageNames = symbolImageNames[index]
            
            if symbolImageNames != from {
                pageScrollViewScrollPositions[index].scrollTo(y: 0)
            }
        }
    }
    
    func updateOtherScrollViews(_ from: String, to: CGFloat) {
        for index in symbolImageNames.indices {
            let symbolImageName = symbolImageNames[index]
            let offset = pageScrollViewTopOffsets[index]
            
            let wantsUpdate = offset < headerHeight || to < headerHeight
            
            if wantsUpdate && symbolImageName != from {
                pageScrollViewScrollPositions[index].scrollTo(y: to)
            }
        }
    }
}

#Preview {
    ContentView()
}
