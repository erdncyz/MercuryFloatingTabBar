# MercuryFloatingTabBar

[English documentation](README.md)

SwiftUI için özelleştirilebilir bir floating tab bar bileşenidir. Sekmeleri
içeriğin üzerinde duran kapsül içinde gösterir, iOS 26 ve sonrasında doğal
Liquid Glass kullanır ve kullanıcı kaydırırken yumuşak biçimde yalnızca
ikonlardan oluşan kompakt hale geçebilir.

## Nasıl görünür?

| iPhone | iPad |
| --- | --- |
| <img src="Media/iphone-demo.gif" alt="iPhone üzerinde çalışan MercuryFloatingTabBar" width="220"> | <img src="Media/ipad-demo.gif" alt="iPad üzerinde çalışan MercuryFloatingTabBar" width="332"> |

| Durum | Beklenen görünüm |
| --- | --- |
| Geniş | Her sekmenin ikonunu ve isteğe bağlı başlığını içeren geniş bir kapsül. |
| Kompakt | Yalnızca ikonların bulunduğu, ortalanmış küçük bir kapsül. |
| Aşağı kaydırma | Ayarlanan aşağı hareket mesafesinden sonra küçülür. |
| Yukarı kaydırma | Ayarlanan yukarı hareket mesafesinden sonra büyür. |
| Kaydırma durduğunda | Mevcut durumunu korur; kendiliğinden büyümez veya küçülmez. |

Landscape görünümde ve iPad'de geniş bar en fazla 358 point olur; böylece
iPhone'un dikey görünümündeki oranlarını korur.

## Özellikler

- iOS 26+ için doğal Liquid Glass
- iOS 16–25 için otomatik `.ultraThinMaterial` fallback
- iOS 26+ için akışkan, iOS 16–25 için normal seçili sekme göstergesi
- Seçili ve seçili olmayan öğeler için ayrı renkler
- Ayarlanabilir arka plan tonu, kenarlık, gölge, ikon boyutu ve yazı tipi
- `.regular` ve `.clear` Liquid Glass görünümleri
- SF Symbols ve özel asset ikonları
- Tüm bar veya tek bir sekme için isteğe bağlı başlıklar
- Özelleştirilebilir, yumuşak küçülme ve büyüme animasyonları
- iOS 18+ için scroll yönünü algılayan küçülme davranışı
- Herhangi bir `Hashable` sekme kimliğiyle çalışma
- Üçüncü taraf bağımlılık bulunmaması

## Gereksinimler

- iOS 16.0+
- Swift 5.9+
- iOS 26 SDK'sını içeren Xcode (Liquid Glass API'sini derlemek için gereklidir)

| Yetenek | Kullanılabilirlik |
| --- | --- |
| Floating tab bar | iOS 16+ |
| Scroll sırasında küçülme | iOS 18+ |
| Doğal Liquid Glass | iOS 26+ |
| Material fallback | iOS 16–25 |

Paket iOS 16 ve sonrası için derlenir. Yeni görsel API'ler availability
kontrolleriyle korunur ve eski sürümlerde uygun fallback otomatik kullanılır.

## Kurulum

### Demo uygulamasını simülatörde çalıştırma

Repository kökündeki `Package.swift` bir kütüphane tanımlar; tek başına
simülatöre kurulabilen bir uygulama üretmez. Çalışan örneği görmek için
repository kökündeki `MercuryFloatingTabBar.xcworkspace` dosyasını Xcode ile
açın,
`MercuryFloatingTabBarDemo` scheme'ini ve bir iOS simülatörünü seçip Run'a
basın.

### Xcode ile paketi ekleme

1. Uygulama projenizi Xcode'da açın.
2. **File → Add Package Dependencies…** menüsünü seçin.
3. Aşağıdaki repository adresini yapıştırın:

   ```text
   https://github.com/erdncyz/MercuryFloatingTabBar.git
   ```

4. **Dependency Rule** olarak **Up to Next Major Version** seçin.
5. Minimum sürüm alanına `1.4.0` yazın.
6. Uygulama target'ınızı seçip **Add Package** düğmesine basın.
7. Kullanacağınız Swift dosyasına `import MercuryFloatingTabBar` ekleyin.

### `Package.swift` ile ekleme

```swift
dependencies: [
    .package(
        url: "https://github.com/erdncyz/MercuryFloatingTabBar.git",
        from: "1.4.0"
    )
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["MercuryFloatingTabBar"]
    )
]
```

### Paketi güncelleme

Xcode'da **File → Packages → Update to Latest Package Versions** seçeneğini
kullanın. `from: "1.4.0"` kuralı ile Xcode uyumlu yeni `1.x.x` sürümlerini
yükleyebilir. İleride çıkabilecek `2.0.0`, kırıcı API değişiklikleri
içerebileceği için açıkça seçilmelidir.

## Eksiksiz entegrasyon örneği

Aynı `TabBarScrollState` nesnesi hem scroll view'a bağlanmalı hem de
`FloatingTabBar` içine verilmelidir.

```swift
import SwiftUI
import MercuryFloatingTabBar

enum AppTab: Hashable {
    case home
    case search
    case favorites
    case profile
}

struct ContentView: View {
    @State private var selection: AppTab = .home
    @StateObject private var tabBarScrollState = TabBarScrollState()

    private let tabs: [FloatingTabItem<AppTab>] = [
        FloatingTabItem(
            id: .home,
            title: "Ana Sayfa",
            systemImage: "house",
            selectedSystemImage: "house.fill"
        ),
        FloatingTabItem(
            id: .search,
            title: "Ara",
            systemImage: "magnifyingglass"
        ),
        FloatingTabItem(
            id: .favorites,
            title: "Favoriler",
            systemImage: "heart",
            selectedSystemImage: "heart.fill"
        ),
        FloatingTabItem(
            id: .profile,
            title: "Profil",
            systemImage: "person",
            selectedSystemImage: "person.fill"
        )
    ]

    private let tabBarStyle = FloatingTabBarStyle(
        selectedColor: .white,
        unselectedColor: .white.opacity(0.55),
        selectedIndicatorColor: .white.opacity(0.14),
        backgroundColor: .indigo.opacity(0.24),
        borderColor: .white.opacity(0.16),
        borderWidth: 1,
        shadowColor: .black.opacity(0.3),
        shadowRadius: 16,
        iconSize: 26,
        titleFont: .system(size: 10, weight: .medium),
        showsTitles: true,
        usesLiquidGlassWhenAvailable: true,
        liquidGlassStyle: .regular
    )

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .minimizesTabBar(tabBarScrollState)

            FloatingTabBar(
                selection: $selection,
                tabs: tabs,
                scrollState: tabBarScrollState,
                style: tabBarStyle
            )
            .padding(.bottom, 8)
        }
    }

    private var tabContent: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(0..<40, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.indigo.opacity(0.12))
                        .frame(height: 120)
                        .overlay(Text("Satır \(index)"))
                }
            }
            .padding(16)
            .padding(.bottom, 110)
        }
    }
}
```

Scroll sırasında küçülme gerekmiyorsa `.minimizesTabBar(...)` modifier'ını ve
`scrollState` parametresini kullanmayın:

```swift
FloatingTabBar(selection: $selection, tabs: tabs, style: tabBarStyle)
```

## Sekme öğeleri oluşturma

### SF Symbols

```swift
FloatingTabItem(
    id: AppTab.home,
    title: "Ana Sayfa",
    systemImage: "house",
    selectedSystemImage: "house.fill"
)
```

`selectedSystemImage` isteğe bağlıdır. Verilmezse seçili ve seçili olmayan
durumlarda aynı sembol kullanılır.

### Özel image asset'leri

Görselleri uygulamanızın asset catalog'una ekleyin ve SwiftUI `Image` olarak
verin:

```swift
FloatingTabItem(
    id: AppTab.profile,
    title: "Profil",
    icon: Image("profile-outline"),
    selectedIcon: Image("profile-filled")
)
```

İkonlar template rendering kullanır. Renklerini `selectedColor` ve
`unselectedColor` değerlerinden aldıkları için tek renkli template asset'leri
en iyi sonucu verir.

### Yalnızca ikon gösterme

Tüm başlıkları style üzerinden kapatabilirsiniz:

```swift
let style = FloatingTabBarStyle(showsTitles: false)
```

Veya yalnızca belirli bir öğeye başlık vermeyebilirsiniz:

```swift
FloatingTabItem(id: AppTab.search, systemImage: "magnifyingglass")
```

## Renkler ve görünüm ayarları

Tüm görsel ayarlar `FloatingTabBarStyle` üzerinden yapılır.

| Özellik | Varsayılan | Etkisi |
| --- | --- | --- |
| `selectedColor` | Açık gri | Seçili ikonun ve başlığın rengi. |
| `unselectedColor` | Gri | Seçili olmayan ikonların ve başlıkların rengi. |
| `selectedIndicatorColor` | %14 beyaz | Seçili sekmenin kapsül göstergesinin tonu. |
| `backgroundColor` | `.clear` | iOS 26+ Liquid Glass tint rengi; eski iOS sürümlerinde material üzerine çizilen renk. |
| `borderColor` | Hafif beyaz | iOS 16–25 fallback kapsülünün kenarlık rengi. |
| `borderWidth` | `1` | Fallback kapsülünün kenarlık kalınlığı. |
| `shadowColor` | %35 siyah | Fallback gölge rengi. |
| `shadowRadius` | `16` | Fallback gölge yumuşaklığı. |
| `iconSize` | `26` | İkonun point cinsinden genişliği ve yüksekliği. |
| `titleFont` | 10 pt medium | Sekme başlığının fontu. |
| `showsTitles` | `true` | Bar genişken başlıkları gösterir. Kompakt mod her zaman yalnızca ikondur. |
| `usesLiquidGlassWhenAvailable` | `true` | iOS 26+ üzerinde doğal Liquid Glass kullanır. |
| `liquidGlassStyle` | `.regular` | `.regular` veya `.clear` cam görünümünü seçer. |
| `compactAnimation` | Yumuşak spring | Küçülürken kullanılan animasyon. |
| `expandAnimation` | Daha yavaş spring | Büyürken kullanılan animasyon. |

Doğal bir cam görünümü için yarı şeffaf arka plan renkleri kullanın. Tamamen
opak renkler material veya cam etkisinin büyük bölümünü gizleyebilir.

### Koyu ve nötr cam

Beklenen sonuç: parlak seçili içerik ve daha soluk diğer öğelerin bulunduğu,
koyu ve yarı şeffaf bir kapsül.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .white,
    unselectedColor: .white.opacity(0.5),
    backgroundColor: .black.opacity(0.18),
    liquidGlassStyle: .regular
)
```

### Renkli cam

Beklenen sonuç: mavi tonlu bir cam kapsül. Barın arkasındaki içerik görünmeye
devam eder ve cam görünümüne katkıda bulunur.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .white,
    unselectedColor: .white.opacity(0.6),
    backgroundColor: .blue.opacity(0.25),
    liquidGlassStyle: .regular
)
```

### Açık ve daha şeffaf cam

Beklenen sonuç: arkadaki içeriğin daha fazla göründüğü hafif bir yüzey. Renkli
veya görsel içeren içeriklerin üzerinde daha belirgin görünür.

```swift
let style = FloatingTabBarStyle(
    selectedColor: .primary,
    unselectedColor: .secondary,
    backgroundColor: .white.opacity(0.08),
    liquidGlassStyle: .clear
)
```

### Liquid Glass'ı kapatma

Bu ayar desteklenen tüm iOS sürümlerinde material fallback'i zorlar:

```swift
let style = FloatingTabBarStyle(
    backgroundColor: .purple.opacity(0.2),
    usesLiquidGlassWhenAvailable: false
)
```

## Liquid Glass davranışı

| Ayar | iOS 26+ görünümü | iOS 16–25 görünümü |
| --- | --- | --- |
| `.regular` | Daha belirgin kırılma ve daha yoğun buzlu cam görünümü. | `.ultraThinMaterial` fallback. |
| `.clear` | Daha açık ve şeffaf; arkadaki içerik daha fazla görünür. | `.ultraThinMaterial` fallback. |
| `backgroundColor` | Doğal camın tint rengi olarak uygulanır. | Material üzerine yarı şeffaf renk olarak çizilir. |
| Liquid Glass kapalı | `.ultraThinMaterial` fallback. | `.ultraThinMaterial` fallback. |

Liquid Glass işletim sistemi tarafından çizilir. Parlaklık, kırılma ve kontrast;
barın arkasındaki içeriğe, açık/koyu renk moduna, erişilebilirlik ayarlarına ve
iOS sürümüne göre otomatik uyarlanır.

## Scroll sırasında küçülme davranışı

```swift
@StateObject private var scrollState = TabBarScrollState(
    expandThreshold: 4,
    collapseThreshold: 24,
    upwardExpansionDistance: 6
)
```

- `expandThreshold`: Scroll view'ın üst kısmına yaklaşınca barı büyütür.
- `collapseThreshold`: Geniş barı küçültmek için gereken aşağı hareket mesafesi.
- `upwardExpansionDistance`: Kompakt barı büyütmek için gereken yukarı hareket mesafesi.
- Scroll view'ın en altında bar ayarlanan geçişle genişler ve geniş kalır.
- Scroll durunca bar mevcut durumunu korur.
- Küçük yön değişikliklerinde biriken mesafe sıfırlanarak titreme önlenir.

Modifier'ı ilgisiz bir parent'a değil, doğrudan gerçek `ScrollView` veya `List`
üzerine ekleyin:

```swift
ScrollView {
    LazyVStack {
        content

        Color.clear
            .frame(height: 1)
            .tabBarBottomAnchor(scrollState)
    }
}
.minimizesTabBar(scrollState)
```

Son içerik elemanında `tabBarBottomAnchor(_:)` kullanıldığında bu elemanın
görünürlüğü kesin alt sınır sinyali olur; elastik overscroll tab bar durumunu
değiştiremez.

Scroll davranışı iOS 18 scroll geometry API'lerini kullanır. iOS 16 ve 17'de
modifier güvenli biçimde etkisiz kalır ve bar geniş görünümünü korur.

## Özel animasyonlar

```swift
let style = FloatingTabBarStyle(
    compactAnimation: .spring(
        response: 0.48,
        dampingFraction: 0.88,
        blendDuration: 0.15
    ),
    expandAnimation: .spring(
        response: 0.62,
        dampingFraction: 0.9,
        blendDuration: 0.2
    )
)
```

Daha yavaş bir geçiş için `response` değerini artırın. Zıplama etkisini azaltmak için
`dampingFraction` değerini `1` değerine yaklaştırın.

## Sorun giderme

### Bar küçülmüyor

- Cihazın iOS 18 veya daha yeni olduğundan emin olun.
- `.minimizesTabBar(scrollState)` modifier'ını doğrudan scroll view'a ekleyin.
- `FloatingTabBar` içine aynı `scrollState` nesnesini verdiğinizden emin olun.
- İçeriğin scroll oluşturacak kadar uzun olduğunu kontrol edin.

### Liquid Glass görünmüyor

- Doğal Liquid Glass için iOS 26 veya sonrası gerekir.
- `usesLiquidGlassWhenAvailable` değerinin `true` olduğunu kontrol edin.
- Daha belirgin görünüm için `.regular` kullanın.
- Barın arkasında görsel içerik bulundurun; düz zeminde cam etkisi daha hafiftir.
- Tamamen opak bir `backgroundColor` kullanmayın.

### Arka plan rengi çok yoğun

Genellikle `0.08`–`0.30` arası daha düşük opacity kullanın:

```swift
backgroundColor: .indigo.opacity(0.18)
```

### Özel ikonların kendi renkleri kayboluyor

İkonlar template rendering kullandığı için bu beklenen davranıştır. Tek renkli
asset kullanın ve tint rengini `selectedColor` ile `unselectedColor` üzerinden
ayarlayın.

## API özeti

| Tip | Amacı |
| --- | --- |
| `FloatingTabBar` | Floating kapsül görünümü ve selection binding'i. |
| `FloatingTabItem` | Sekme kimliği, isteğe bağlı başlık ve normal/seçili ikonlar. |
| `FloatingTabBarStyle` | Renkler, tipografi, Liquid Glass ve animasyonlar. |
| `FloatingTabBarLiquidGlassStyle` | `.regular` ve `.clear` cam seçenekleri. |
| `TabBarScrollState` | Yön duyarlı kompakt/geniş durum yönetimi. |
| `View.minimizesTabBar(_:)` | Scroll geometry bilgisini state'e bağlar. |

## Sürümleme ve yayınlar

MercuryFloatingTabBar semantic versioning kullanır:

- Patch (`1.0.1`): Geriye uyumlu hata düzeltmeleri.
- Minor (`1.1.0`): Geriye uyumlu yeni özellikler.
- Major (`2.0.0`): Kırıcı API değişiklikleri.

Proje sahipleri **Actions → Release → Run workflow** üzerinden `patch`, `minor`
veya `major` seçerek yeni sürüm yayınlayabilir. Normal commit'ler otomatik olarak
yeni paket sürümü oluşturmaz.

## Lisans

MIT lisansı ile yayınlanmıştır. Ayrıntılar için [LICENSE](LICENSE) dosyasına bakın.


### Yatay ekranda sağ / sol yerleşim

`placement` parametresi `.bottom` (varsayılan), `.leading` (sol) veya `.trailing` (sağ) olabilir. Yan yerleşimde sekmeler dikey dizilir; seçim, cam efekti ve kaydırınca küçülme davranışı korunur. Üst kapsayıcıyı aynı `placement.alignment` değeriyle hizalayın. Demo uygulamasındaki Alt / Sol / Sağ seçimi saklanır; dikey ekranda bar altta kalır.

```swift
GeometryReader { geometry in
    let placement: FloatingTabBarPlacement = geometry.size.width > geometry.size.height
        ? .trailing : .bottom

    ZStack(alignment: placement.alignment) {
        content
        FloatingTabBar(
            selection: $selection,
            tabs: tabs,
            scrollState: scrollState,
            placement: placement
        )
        .padding(placement.isVertical ? .horizontal : .bottom, 8)
    }
}
```

Demo, yan barı içerik üzerinde gösterir; ayrı bir yan sütun için yer ayırmaz. Bar merkezinden yukarı ve aşağı doğru büyüyüp küçülür; küçük modda genişliği de ikonlara uyacak şekilde daralır. `.leading` ve `.trailing`, sağdan sola arayüzlerde yön değiştirir.


iOS 26 ve üzerinde Liquid Glass açıkken dokunma ve sürükleme, SwiftUI ikonlarının altında yer alan native `UISegmentedControl` tarafından yönetilir. Alt yerleşimde yatay, yan yerleşimde dikey çalışır. Bu, özel görünümle kullanılan sistem seçim kontrolüdür; standart `TabView` değildir. Önceki iOS sürümlerinde veya Liquid Glass kapalıyken özel sürükleme uygulanır. Native kontrolün görsel ve etkileşim doğrulaması henüz tamamlanmamıştır.
