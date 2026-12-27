---
title: "Klavye Testi: Tuş Testi ve Klavye Hız Testi"
titleTemplate: false
description: "Ücretsiz klavye testi: çalışmayan ve çift basan tuşları bulun, 1, 3 ya da 5 dakikalık hız testiyle dakikada kaç kelime yazdığınızı ölçün. Kurulum yok."
app: true
faq:
  - q: "Klavye tuş testi nasıl yapılır?"
    a: "Sayfadaki klavyeye tıklayın ve tuşlara sırayla basın. Basılan tuş yeşile döner. Yeşile dönmeyen tuş bilgisayara hiç sinyal göndermiyor demektir. Altta henüz basmadığınız harf ve rakamlar yazar."
  - q: "Tuş testte çalışıyor ama harf yanlış çıkıyor, neden?"
    a: "Tuş sağlamdır, klavye dili farklı seçilmiştir. Windows'ta Win ve Boşluk tuşlarıyla, Mac'te menü çubuğundaki giriş kaynağından Türkçe Q ya da Türkçe F düzenini seçin."
  - q: "Dakikada kaç kelime yazmak iyidir?"
    a: "Amacınıza bağlı. Somut bir ölçü isterseniz zabıt kâtipliği uygulama sınavına bakabilirsiniz: üç dakikada en az 90 doğru kelime, yani dakikada 30 kelime gerekiyor."
  - q: "Telefonda klavye testi yapılır mı?"
    a: "Hız testi telefonda da çalışır. Daha gerçekçi bir sonuç için otomatik düzeltmeyi ve kelime önerilerini kapatın. Tuş testi ise bilgisayara ya da telefona bağlı bir klavye ister."
  - q: "Yazdıklarım bir yere gönderiliyor mu?"
    a: "Hayır. İki test de tarayıcınızda çalışır, bastığınız tuşlar kaydedilmez ve gönderilmez."
---

# Klavye testi

Tuşlarınız çalışıyor mu, yoksa ne kadar hızlı yazdığınızı mı merak ediyorsunuz? **Tuş testi** bozuk ve çift basan tuşları gösterir. **Hız testi** dakikada kaç doğru kelime yazdığınızı ölçer. İsterseniz yazarken gerçek bir mekanik switch'in sesini de açabilirsiniz.

<KlavyeTesti />

## Klavye tuş testi sonucu nasıl okunur?

| Gördüğünüz | Anlamı |
| --- | --- |
| Tuş yeşile döndü | Tuş çalışıyor |
| Tuş hiç değişmedi | Sinyal gelmiyor: kir, sıvı teması ya da bozuk switch |
| Tuş kırmızı oldu | Bir basış iki kez algılandı |
| Tuş beyaz kaldı | Tuş basılı kalmış ya da takılmış |

**Çift basma** uyarısı, aynı tuş bırakıldıktan sonra 40 milisaniye içinde yeniden basılmış görünürse çıkar. Parmakla bu kadar hızlı basmak zordur, bu yüzden genelde switch'in kendisi titriyordur. Tek uyarıyla karar vermeyin, tuşa on kez daha basıp tekrarlayıp tekrarlamadığına bakın.

**Aynı anda en çok** sayısı, klavyenizin kaç tuşu birlikte algıladığını gösterir. Oyunda kullandığınız tuşları birlikte basılı tutun: biri görünmüyorsa klavyeniz o birleşimi desteklemiyordur.

Bazı tuşlar hiçbir web sayfasında görünmez. Dizüstündeki **Fn** tuşu çoğu klavyede bilgisayara değil klavyenin kendi devresine gider. **Print Screen** ile **Windows** tuşunu da işletim sistemi sayfadan önce yakalayabilir. Bu üçü tepki vermiyorsa bozuk olduklarını düşünmeyin.

## Bir tuş çalışmıyorsa

1. Klavyeyi başka bir USB girişinde, kablosuzsa yeni pille deneyin.
2. Klavyeyi başka bir bilgisayarda test edin. Orada çalışıyorsa sorun ilk bilgisayardadır.
3. Bilgisayarı kapatın, tuşun çevresini basınçlı havayla temizleyin.
4. Switch'i sökülebilen (hot-swap) bir klavyede, bozuk tuşun switch'ini sağlam bir tuşunkiyle değiştirin. Sorun switch'le birlikte taşınıyorsa yalnız onu yenilemeniz yeter.

## Klavye hız testi nasıl ölçüyor?

Süre, ilk harfi yazdığınızda başlar. Her kelimeden sonra boşluğa basın. Kelime harfi harfine doğruysa sayılır, düzeltme yapmak için boşluğa basmadan önce silebilirsiniz. Sonuçta dakikadaki **doğru kelime** sayısını, doğruluk oranınızı ve yanlış yazdığınız kelimeleri görürsünüz.

Kelimeler her denemede karışık gelir, yani ezberlenmiş bir metinle sonucunuz yükselmez. Gelişiminizi izlemek için hep aynı süreyi seçin. Tuşların yerini daha öğrenmediyseniz önce [F ve Q klavye çalışma dersleriyle](/tr/klavye-calisma) başlayın.

### Kâtiplik sınavına hazırlananlar için

Adalet Bakanlığı'nın [2026 sözleşmeli personel ilanında](https://pgm.adalet.gov.tr/Home/SayfaDetay/2026sozlesmelitasra) uygulama sınavının şartı açık: vuruş hesabı yapılmadan, **üç dakikada en az 90 kelime**, yanlışsız ve tekrarsız. **3 dakika** seçeneği sonucunuzu bu sınırla karşılaştırır. Gerçek sınavda karışık kelime değil, önceden ilan edilen metinlerden biri yazdırılır. Bu test hızınızı görmek içindir, sınavın provası yerine geçmez.

## Yazarken switch sesi

**Tuş sesi** listesinden Cherry MX Brown, Red, Black, Blue ya da NovelKeys Cream'i seçtiğinizde her tuşta o switch'in kaydı çalar. Kayıtlar, Mac için ücretsiz [KeyCream](/) uygulamasının içindeki seslerdir. Yedisini tek tek karşılaştırmak isterseniz [ses testi sayfası](/sounds) (İngilizce) var.

## Sık sorulan sorular

<Faq />
