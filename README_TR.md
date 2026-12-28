# MercuryFloatingTabBar

[English documentation](README.md)

SwiftUI için özelleştirilebilir bir floating tab bar bileşenidir. Sekmeleri
içeriğin üzerinde duran kapsül içinde gösterir, iOS 26 ve sonrasında doğal
Liquid Glass kullanır, iPhone, iPad ve iPhone Duo'da yerini kendisi bulur ve
kullanıcı kaydırırken yumuşak biçimde yalnızca ikonlardan oluşan kompakt hale
geçebilir.

## Nasıl görünür?

| iPhone | iPad |
| --- | --- |
| <img src="Media/iphone-demo.gif" alt="iPhone üzerinde çalışan MercuryFloatingTabBar" width="220"> | <img src="Media/ipad-demo.gif" alt="iPad üzerinde çalışan MercuryFloatingTabBar" width="332"> |

| iPhone Duo, kapalı | iPhone Duo, açık |
| --- | --- |
| <img src="Media/iphone-duo-closed-demo.gif" alt="Kapalı iPhone Duo'da içeriğin yanındaki MercuryFloatingTabBar" width="220"> | <img src="Media/iphone-duo-open-demo.gif" alt="Açık iPhone Duo'da içeriğin yanındaki MercuryFloatingTabBar" width="332"> |

| Durum | Beklenen görünüm |
| --- | --- |
| Geniş | Her sekmenin ikonunu ve isteğe bağlı başlığını içeren geniş bir kapsül. |
| Kompakt | Yalnızca ikonların bulunduğu, ortalanmış küçük bir kapsül. |
| Aşağı kaydırma | Ayarlanan aşağı hareket mesafesinden sonra küçülür. |
| Yukarı kaydırma | Ayarlanan yukarı hareket mesafesinden sonra büyür. |
| Başka bir sekme seçme | Büyür. |
| Kaydırma durduğunda | Mevcut durumunu korur; kendiliğinden büyümez veya küçülmez. |

Geniş bar, iPad'in altında da dik tutulan bir iPhone'daki genişliğindedir. Altıncı
sekmeden itibaren her sekmeyle birlikte, penceresinin izin verdiği kadar genişler.

## Özellikler

- iOS 26+ için doğal Liquid Glass
- iOS 16–25 için otomatik `.ultraThinMaterial` fallback
- iPhone, iPad ve iPhone Duo'da, her yönde ve pencere boyutunda yerini kendisi bulma
- `NavigationStack`, `NavigationSplitView` ve UIKit ekranları dahil, içeriğin
  barın altında kalmaması
- Dokunarak veya parmağı bar üzerinde kaydırarak seçim. iOS 26+ üzerinde parmağı
  sistemin kendi cam merceği izler
- Seçili ve seçili olmayan öğeler için ayrı renkler
- Ayarlanabilir arka plan tonu, kenarlık, gölge, ikon boyutu ve yazı tipi
- `.regular` ve `.clear` Liquid Glass görünümleri
- SF Symbols ve özel asset ikonları
- Tüm bar veya tek bir sekme için isteğe bağlı başlıklar
- Rozetler
- VoiceOver, büyük yazı, Hareketi Azalt, Kontrastı Artır ve sağdan sola yazım desteği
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
| iPhone Duo'nun bar şeridi ve katı | iOS 27.1+, iOS 27.1 SDK'sı veya sonrasıyla derlenince |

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
5. Minimum sürüm alanına `1.5.0` yazın.
6. Uygulama target'ınızı seçip **Add Package** düğmesine basın.
7. Kullanacağınız Swift dosyasına `import MercuryFloatingTabBar` ekleyin.

### `Package.swift` ile ekleme

```swift
dependencies: [
    .package(
        url: "https://github.com/erdncyz/MercuryFloatingTabBar.git",
        from: "1.5.0"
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
kullanın. `from: "1.5.0"` kuralı ile Xcode uyumlu yeni `1.x.x` sürümlerini
yükleyebilir. İleride çıkabilecek `2.0.0`, kırıcı API değişiklikleri
içerebileceği için açıkça seçilmelidir.

## Eksiksiz entegrasyon örneği

`floatingTabBar`, barı her cihazda doğru yere koyar ve içeriğin barın altında
kalmasını önler. İçerideki scroll view'a eklenen `minimizesTabBar`, aşağı
kaydırırken barı küçültür.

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
        tabContent
            .floatingTabBar(selection: $selection, tabs: tabs, style: tabBarStyle)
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
        }
        .minimizesTabBar()
    }
}
```

Scroll sırasında küçülme gerekmiyorsa `.minimizesTabBar()` modifier'ını
kullanmayın.

## Yerleşim

### Otomatik

`placement` verilmezse bar, cihaz için en uygun yeri seçer; cihaz döndürülünce,
katlanınca veya pencere boyutu değişince oraya kayar. Ne bar ne de içeriğiniz
yeniden oluşturulur.

| Cihaz | Barın yeri |
| --- | --- |
| Dik iPhone, iPad | Altta, ortada. |
| Yatay iPhone | Dynamic Island'a değmeden trailing kenarda. |
| Sistemin barlarını içeriğin yanına dizdiği iPhone Duo | Aynı şeritte, kameraya değmeden. Bar yalnızca ikonları gösterir; parmak üzerinde bekleyince başlıklar açılır. |
| Diğer duruşlardaki iPhone Duo | Altta, ortada. |

### Sabit

```swift
content
    .floatingTabBar(selection: $selection, tabs: tabs, placement: .leading)
```

`placement`; `.bottom`, `.leading` ve `.trailing` değerlerini alır. Sabit bar da
kameradan, yarı katlı iPhone Duo'da ise kat çizgisinden uzak durur. `.leading` ve
`.trailing`, sağdan sola arayüzlerde yön değiştirir.

### Barı gizleme

Detay ekranları çoğu zaman tüm ekranı ister. Bar kendi kenarından dışarı kayar,
içerik de boşalan yeri kullanır:

```swift
NavigationStack(path: $path) {
    content
}
.floatingTabBar(selection: $selection, tabs: tabs, isHidden: !path.isEmpty)
```

### Barın yanındaki içerik

Bar, kapladığı yeri içeriğin safe area'sına ekler; böylece son satır barın
altında kalmaz. `NavigationStack`, `NavigationSplitView`, sayfalı `TabView` ve
kendi UIKit ekranlarınızdaki listeler de buna dahildir. Klavye barı yukarı itmez,
üstünü örter.

Bir yer sisteme aittir: iOS 26 ve sonrası, dik iPhone'da ve iPhone Duo'nun
şeridinde alt araç çubuklarını ve `NavigationStack`'in varsayılan arama alanını safe
area'ya bakmadan en alta, yani barın arkasına koyar. Araç çubuğu öğelerini üstte tutup
`.searchable(text: $text, placement: .navigationBarDrawer(displayMode: .always))`
kullanın veya o ekranda barı gizleyin.

iPhone Duo'nun şeridinde geri düğmesi ve gezinme çubuğunun araç düğmeleri de durur.
Dört sekmeye kadar bar, her duruşta geri düğmesine ve iki düğmeye daha yer bırakır.
Daha fazlası gereken ekranlar araç çubuğunu başlığın yanında tutabilir:

```swift
.toolbar {
    ToolbarItemGroup {
        // Düğmeleriniz
    }
    .axisBehavior(.horizontalOnly) // iOS 27.1+
}
```

### Barı kendiniz yerleştirme

`FloatingTabBar`, barın tek başına hâlidir. Yerini ve içeriğin bardan uzak
durmasını sizin düzeniniz belirler, ikisini aynı `TabBarScrollState` bağlar:

```swift
ZStack(alignment: placement.alignment) {
    content
        .minimizesTabBar(scrollState)

    FloatingTabBar(
        selection: $selection,
        tabs: tabs,
        scrollState: scrollState,
        placement: placement
    )
    .padding(placement.isVertical ? .horizontal : .bottom, 8)
}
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

Veya yalnızca belirli bir öğeye başlık vermeyebilirsiniz. VoiceOver'ın adını
okuyabilmesi için ona bir `accessibilityLabel` verin:

```swift
FloatingTabItem(
    id: AppTab.search,
    systemImage: "magnifyingglass",
    accessibilityLabel: "Ara"
)
```

### Rozetler

```swift
FloatingTabItem(id: AppTab.inbox, title: "Gelen", systemImage: "tray", badge: "3")
```

Metni kısa tutun, örneğin `"99+"`. `nil` rozeti gizler.

### Seçili sekmeye yeniden dokunma

```swift
content
    .floatingTabBar(selection: $selection, tabs: tabs) { tab in
        // Başa kaydırın veya sekmenin ilk ekranına dönün.
    }
```

SwiftUI, bazı iOS sürümlerinde liste hâlâ kayarken `ScrollViewReader`'ın
`scrollTo` çağrısını yok sayar.

## Renkler ve görünüm ayarları

Tüm görsel ayarlar `FloatingTabBarStyle` üzerinden yapılır.

| Özellik | Varsayılan | Etkisi |
| --- | --- | --- |
| `selectedColor` | Açık modda siyaha yakın, koyu modda açık gri | Seçili ikonun ve başlığın rengi. |
| `unselectedColor` | Orta gri | Seçili olmayan ikonların ve başlıkların rengi. |
| `selectedIndicatorColor` | Açık modda %8 siyah, koyu modda %14 beyaz | Seçili sekmenin kapsül göstergesinin tonu. |
| `backgroundColor` | `.clear` | iOS 26+ Liquid Glass tint rengi; eski iOS sürümlerinde material üzerine çizilen renk. |
| `borderColor` | Hafif siyah veya beyaz | Fallback kapsülünün kenarlık rengi. |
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
| `selectionAnimation` | Hızlı spring | Seçim başka bir sekmeye geçerken kullanılan animasyon. |
| `placementAnimation` | Yumuşak spring | Uygulamanız `placement`, `isHidden` veya sekme sayısını değiştirince kullanılan animasyon. |

Varsayılan renkler açık ve koyu moda, ayrıca Kontrastı Artır ayarına uyum sağlar.
Uygulamanız iki modu da destekliyorsa kendi renklerinizi de uyumlu seçin, örneğin
asset catalog'dan alın.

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

Parmağın altındaki mercek, SwiftUI ikonlarının üstünde görünmeden duran doğal bir
`UISegmentedControl`'den gelir. İkonları sistemin tab bar'ındaki gibi büker ve
büyütür. Liquid Glass kapalıyken ve Hareketi Azalt açıkken parmağın altındaki
sekmeyi bunun yerine düz bir kapsül gösterir.

## Scroll sırasında küçülme davranışı

Modifier'ı ilgisiz bir parent'a değil, doğrudan gerçek `ScrollView` veya `List`
üzerine ekleyin. Etrafındaki `floatingTabBar`'ın barını kendisi bulur:

```swift
ScrollView {
    content
}
.minimizesTabBar()
```

Eşikleri değiştirmek veya `isCompact` ile `isAtScrollBottom` değerlerini kendi
view'larınızda okumak için state'i kendiniz oluşturun:

```swift
@State private var scrollState = TabBarScrollState(
    expandThreshold: 4,
    collapseThreshold: 24,
    upwardExpansionDistance: 6
)

content
    .floatingTabBar(selection: $selection, tabs: tabs, scrollState: scrollState)
```

- `expandThreshold`: Scroll view'ın üst kısmına yaklaşınca barı büyütür.
- `collapseThreshold`: Geniş barı küçültmek için gereken aşağı hareket mesafesi.
- `upwardExpansionDistance`: Kompakt barı büyütmek için gereken yukarı hareket mesafesi.
- İçeriğin sonunda bar ayarlanan geçişle genişler ve geniş kalır.
- Başka bir sekme seçilince de bar genişler; çünkü o sekmede kaydırılacak bir şey olmayabilir.
- Scroll durunca bar mevcut durumunu korur.
- Küçük yön değişikliklerinde biriken mesafe sıfırlanarak titreme önlenir.

State'i `@StateObject` yerine `@State` ile tutun: bar boyut değiştirince onu
barındıran view'ın tamamı değil, yalnızca bar yeniden çizilir. Değerlerini
kullanan view'larda `@ObservedObject` ile izleyin.

Barı içeriğin sonundan önce büyütmek için, bunu yapacak view'ı işaretleyin:

```swift
ScrollView {
    LazyVStack {
        content

        footer
            .tabBarBottomAnchor(scrollState)
    }
}
.minimizesTabBar(scrollState)
```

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

## Erişilebilirlik

- VoiceOver her sekmenin adını, rozetini ve seçili olup olmadığını okur.
- Bardaki başlıklar küçük kalır. Çok büyük yazı boyutlarında, üzerinde bekleyen
  parmak sekmeyi sistemin tab bar'ındaki gibi büyütülmüş gösterir.
- Hareketi Azalt açıkken bar boyutunu, yerini ve seçimini animasyonsuz değiştirir.
- Saydamlığı Azalt ve Kontrastı Artır; camı, material'i ve varsayılan renkleri
  değiştirir.

## Sorun giderme

### Bar küçülmüyor

- Cihazın iOS 18 veya daha yeni olduğundan emin olun.
- `.minimizesTabBar()` modifier'ını, `floatingTabBar`'ın içeriğindeki scroll view'a
  doğrudan ekleyin.
- `FloatingTabBar` kullanıyorsanız bara ve `.minimizesTabBar(scrollState)`
  modifier'ına aynı `scrollState` nesnesini verin.
- İçeriğin scroll oluşturacak kadar uzun olduğunu kontrol edin.

### Alt araç çubuğu veya arama alanı barın arkasında kalıyor

[Barın yanındaki içerik](#barın-yanındaki-içerik) bölümüne bakın.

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
| `View.floatingTabBar(selection:tabs:…)` | Barı doğru yere ekler ve içeriğin altında kalmasını önler. |
| `FloatingTabBar` | Kendi yerleşimini yapan ekranlar için barın tek başına hâli. |
| `FloatingTabItem` | Sekme kimliği, isteğe bağlı başlık ve rozet, normal/seçili ikonlar. |
| `FloatingTabBarPlacement` | `.bottom`, `.leading` ve `.trailing`. |
| `FloatingTabBarStyle` | Renkler, tipografi, Liquid Glass ve animasyonlar. |
| `FloatingTabBarLiquidGlassStyle` | `.regular` ve `.clear` cam seçenekleri. |
| `TabBarScrollState` | Yön duyarlı kompakt/geniş durum yönetimi. |
| `View.minimizesTabBar()` | Bu scroll view aşağı kayarken barı küçültür. |
| `View.tabBarBottomAnchor(_:)` | Bu view görünür olunca barı büyütür. |

## Testler

Demo scheme'i, paketin birim testlerini ve demonun arayüz testlerini birlikte
çalıştırır:

```bash
xcodebuild test \
    -workspace MercuryFloatingTabBar.xcworkspace \
    -scheme MercuryFloatingTabBarDemo \
    -destination 'platform=iOS Simulator,name=iPhone 17'
```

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
