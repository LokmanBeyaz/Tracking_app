# Widgets 

Uygulama genelinde kullanılan atomik bileşenler burada toplanmaktadır.

## Son Değişiklikler (04.04.2026)
- **ProductCard:** Alt metin alanı, fiyat değişim zamanına (`priceLastChangedAt`) duyarlı hale getirildi. 
- **product_detail/:** Fiyat geçmişi listesi (`PriceHistoryList`) bağımsız bir organ haline getirildi.
- **common/:** `AuthHeader` ve `AppTextField` bileşenleri kayıt ekranındaki yeni akışa göre optimize edildi.

## Dosyalar
- `product_card.dart`: Liste elemanlarının dinamik zaman gösterimi.
- `widgets/product_detail/`: Detay sayfası alt bileşenleri.
- `common/`: Merkezi yönetilen atomik UI parçaları.
