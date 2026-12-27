/** Key labels by layout, in physical order. A key is [code, label, width in units]. */
type Key = [code: string, label: string, width?: number]

const Q = ['QWERTYUIOPĞÜ', 'ASDFGHJKLŞİ,', '<ZXCVBNMÖÇ.']
const F = ['FGĞIODRNHPQW', 'UİEAÜTKMLYŞX', '<JÖVCÇZSB.,']
const upper = [...'QWERTYUIOP'].map((c) => `Key${c}`).concat('BracketLeft', 'BracketRight')
const home = [...'ASDFGHJKL'].map((c) => `Key${c}`).concat('Semicolon', 'Quote', 'Backslash')
const lower = ['IntlBackslash', ...[...'ZXCVBNM'].map((c) => `Key${c}`), 'Comma', 'Period', 'Slash']

export type Layout = 'q' | 'f'

export function rows(layout: Layout): Key[][] {
  const [a, b, c] = layout === 'q' ? Q : F
  const zip = (codes: string[], labels: string): Key[] => codes.map((code, i) => [code, labels[i]])
  const symbols = layout === 'q' ? ['"', '*', '-'] : ['+', '/', '-']
  return [
    [['Escape', 'Esc'], ...Array.from({ length: 12 }, (_, i): Key => [`F${i + 1}`, `F${i + 1}`]), ['Delete', 'Del', 2]],
    [['Backquote', symbols[0]], ...[...'1234567890'].map((d): Key => [`Digit${d}`, d]), ['Minus', symbols[1]], ['Equal', symbols[2]], ['Backspace', 'Sil', 2]],
    [['Tab', 'Tab', 1.5], ...zip(upper, a), ['Enter', 'Enter', 1.5]],
    [['CapsLock', 'Caps', 1.75], ...zip(home, b), ['PageUp', 'PgUp', 1.25]],
    [['ShiftLeft', 'Shift', 1.25], ...zip(lower, c), ['ShiftRight', 'Shift', 1.75], ['ArrowUp', '↑'], ],
    [['ControlLeft', 'Ctrl', 1.25], ['MetaLeft', 'Win', 1.25], ['AltLeft', 'Alt', 1.25], ['Space', 'Boşluk', 5.25], ['AltRight', 'AltGr', 1.5], ['ControlRight', 'Ctrl', 1.5], ['ArrowLeft', '←'], ['ArrowDown', '↓'], ['ArrowRight', '→']],
  ]
}

export const numpad: Key[] = [
  ['NumLock', 'Num'], ['NumpadDivide', '/'], ['NumpadMultiply', '*'], ['NumpadSubtract', '-'], ['NumpadAdd', '+'], ['NumpadDecimal', ','], ['NumpadEnter', 'Ent'],
  ...[...'1234567890'].map((d): Key => [`Numpad${d}`, d]),
]

/** Common Turkish words for the speed test. */
export const words = `
ve bir bu da de için ile çok daha gibi kadar sonra önce ama ancak her şey zaman insan gün yıl iş ev yol su el göz baş çocuk anne baba
kardeş arkadaş okul öğretmen öğrenci kitap kalem masa kapı pencere şehir köy ülke dünya hayat yaşam sabah akşam gece bugün yarın dün
hafta saat dakika büyük küçük yeni eski güzel iyi kötü doğru yanlış uzun kısa geniş dar sıcak soğuk kolay zor hızlı yavaş açık kapalı
gelmek gitmek yapmak olmak almak vermek görmek bilmek istemek bulmak söylemek konuşmak yazmak okumak dinlemek çalışmak beklemek
düşünmek anlamak sevmek başlamak bitirmek kullanmak değiştirmek geldi gitti yaptı oldu aldı verdi gördü söyledi yazdı okudu başladı
geliyor gidiyor yapıyor biliyor istiyor çalışıyor bekliyor düşünüyor anlatıyor para ekmek yemek kahve çay süt meyve sebze bahçe ağaç
çiçek deniz dağ nehir orman yağmur kar rüzgar güneş yıldız gökyüzü toprak hava mevsim bahar yaz kış renk mavi kırmızı yeşil sarı
beyaz siyah ses müzik film oyun resim fotoğraf haber gazete mektup telefon bilgisayar ekran klavye tuş program dosya sayfa kelime
cümle soru cevap neden nasıl nerede kim hangi bazı bütün hiç hep yine artık belki tam yani çünkü eğer ayrıca birlikte karşı doğal
önemli gerekli mümkün farklı aynı özel genel kişi toplum devlet hukuk mahkeme karar dava belge tarih kültür dil sanat bilim sağlık
hastane doktor ilaç spor takım maç yarış araba otobüs tren uçak yolcu bilet sokak cadde köprü bina kat oda mutfak salon
`.trim().split(/\s+/)
