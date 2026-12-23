# SpotFish

**Cutefish OS** için yerel Spotlight tarzı bir başlatıcı: uygulamalar ve
dosyaları arayın, hesaplama yapın ve klavyeden kalkmadan istediğinizi açın.

![SpotFish](docs/screenshot.png)

## Özellikler

- Uygulamaları ve dosyaları tek arama kutusunda bulur.
- Satır içinde hesaplama yapar.
- Sonuçları klavye veya fare ile açar.
- Her bölümde ilk üç sonucu ve kalanlarını isteğe bağlı olarak gösterir.
- İngilizce, İspanyolca, Fransızca, Almanca, İtalyanca, Portekizce, Rusça,
  Türkçe ve Çince olmak üzere birden fazla dili destekler.

## Derleme

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
cd build && ctest --output-on-failure
```

## Kullanıcıya kurulum

```bash
./install.sh
```

SpotFish varsayılan olarak isteğe bağlı çalışır: çağrıldığında açılır ve
penceresi kapatıldığında tamamen kapanır. Otomatik daemon kurulmaz.

```bash
spotfish --toggle
spotfish --show
spotfish --hide
spotfish --daemon   # İsteğe bağlı: arka planda kalan mod
```

Kullanıcı yerel kurulumu `~/.local` altına yapılır. Türkçe arayüz için sistem
veya oturum dili `tr_TR.UTF-8` gibi bir Türkçe locale olmalıdır.
