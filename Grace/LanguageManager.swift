import Foundation
import SwiftUI

// MARK: - Supported Languages

enum AppLanguage: String, CaseIterable, Codable {
    case english  = "en"
    case romanian = "ro"

    var displayName: String {
        switch self {
        case .english:  return "English"
        case .romanian: return "Română"
        }
    }

    var flag: String {
        switch self {
        case .english:  return "🇬🇧"
        case .romanian: return "🇷🇴"
        }
    }
}

// MARK: - Language Manager

class LanguageManager: ObservableObject {

    @AppStorage("appLanguage") private var storedLanguage: String = ""
    @Published var currentLanguage: AppLanguage = .english

    // Cached localised content — rebuilt whenever language changes
    private var _cachedPrayers: [Prayer]?
    private var _cachedVerses: [BibleVerse]?

    init() {
        // Detect system language on first launch
        if storedLanguage.isEmpty {
            let systemCode = Locale.current.language.languageCode?.identifier ?? "en"
            let matched = AppLanguage.allCases.first { $0.rawValue == systemCode } ?? .english
            storedLanguage = matched.rawValue
        }
        currentLanguage = AppLanguage(rawValue: storedLanguage) ?? .english
    }

    func setLanguage(_ language: AppLanguage) {
        currentLanguage = language
        storedLanguage  = language.rawValue
        _cachedPrayers  = nil
        _cachedVerses   = nil
    }

    // MARK: - String lookup

    func t(_ key: String) -> String {
        let dict = currentLanguage == .romanian ? roStrings : enStrings
        return dict[key] ?? enStrings[key] ?? key
    }

    // MARK: - Localised content

    func localizedPrayers() -> [Prayer] {
        if let cached = _cachedPrayers { return cached }
        let base = currentLanguage == .romanian ? makeRomanianPrayers() : PrayerData.allPrayers
        _cachedPrayers = base
        return base
    }

    func prayers(for category: PrayerCategory) -> [Prayer] {
        localizedPrayers().filter { $0.category == category }
    }

    func localizedVerses() -> [BibleVerse] {
        if let cached = _cachedVerses { return cached }
        let base = currentLanguage == .romanian ? makeRomanianVerses() : BibleData.dailyVerses
        _cachedVerses = base
        return base
    }

    func todayVerse() -> BibleVerse {
        let verses = localizedVerses()
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return verses[(dayOfYear - 1) % verses.count]
    }

    // MARK: - Romanian Verses (Cornilescu)

    private func makeRomanianVerses() -> [BibleVerse] {
        let source = BibleData.dailyVerses
        let roTexts = romanianVerseTexts
        return source.enumerated().map { i, v in
            var ro = v
            if i < roTexts.count {
                ro.text      = roTexts[i].text
                ro.reference = roTexts[i].reference
                ro.book      = roTexts[i].book
            }
            return ro
        }
    }

    // 31 entries matching the order in BibleData.dailyVerses
    private let romanianVerseTexts: [(text: String, reference: String, book: String)] = [
        ("Fiindcă atât de mult a iubit Dumnezeu lumea, că a dat pe singurul Lui Fiu, pentru ca oricine crede în El să nu piară, ci să aibă viața veșnică.",
         "Ioan 3:16", "Ioan"),
        ("Căci Eu știu gândurile pe care le am cu privire la voi, zice Domnul, gânduri de pace și nu de nenorocire, ca să vă dau un viitor și o nădejde.",
         "Ieremia 29:11", "Ieremia"),
        ("Pot totul în Hristos, care mă întărește.",
         "Filipeni 4:13", "Filipeni"),
        ("Domnul este Păstorul meu: nu voi duce lipsă de nimic. El mă face să mă odihnesc în pășuni verzi; mă duce la ape liniștite; îmi înviorează sufletul.",
         "Psalmul 23:1", "Psalmul"),
        ("De altă parte, știm că toate lucrurile lucrează împreună spre binele celor ce iubesc pe Dumnezeu, și anume spre binele celor ce sunt chemați după planul Său.",
         "Romani 8:28", "Romani"),
        ("Dar cei ce se încred în Domnul își înoiesc puterea. Ei zboară ca vulturii; aleargă și nu obosesc; umblă și nu ostenesc.",
         "Isaia 40:31", "Isaia"),
        ("Încrede-te în Domnul din toată inima ta și nu te bizui pe înțelepciunea ta! Recunoaște-L în toate căile tale și El îți va netezi cărările.",
         "Proverbe 3:5–6", "Proverbe"),
        ("Veniți la Mine, toți cei trudiți și împovărați, și Eu vă voi da odihnă.",
         "Matei 11:28", "Matei"),
        ("Dumnezeu este adăpostul și puterea noastră, un ajutor, care nu lipsește niciodată în nevoi.",
         "Psalmul 46:1", "Psalmul"),
        ("Dumnezeul nădejdii să vă umple de toată bucuria și pacea în credință, ca să fiți plini de nădejde, prin puterea Duhului Sfânt!",
         "Romani 15:13", "Romani"),
        ("Nu vă îngrijorați de nimic; ci în orice lucru, aduceți cererile voastre la cunoștința lui Dumnezeu, prin rugăciuni și cereri, cu mulțumiri. Și pacea lui Dumnezeu, care întrece orice pricepere, vă va păzi inimile și gândurile în Hristos Isus.",
         "Filipeni 4:6–7", "Filipeni"),
        ("Nu ți-am dat Eu oare porunca aceasta: «Fii tare și îmbărbătează-te»? Nu te înspăimânta și nu te descuraja, căci Domnul Dumnezeul tău este cu tine în tot ce vei face.",
         "Iosua 1:9", "Iosua"),
        ("Dragostea este îndelung răbdătoare, este plină de bunătate; dragostea nu pizmuiește; dragostea nu se laudă, nu se umflă de mândrie. Nu se poartă necuviincios, nu caută folosul său, nu se mânie lesne.",
         "1 Corinteni 13:4–5", "1 Corinteni"),
        ("Domnul este tăria mea și scutul meu; în El mi se încrede inima și sunt ajutat. De aceea îmi tresaltă inima de bucurie, și Îl laud prin cântările mele.",
         "Psalmul 28:7", "Psalmul"),
        ("Nu te teme, căci Eu sunt cu tine; nu te uita cu îngrijorare, căci Eu sunt Dumnezeul tău; Eu te întăresc, tot Eu îți vin în ajutor.",
         "Isaia 41:10", "Isaia"),
        ("Dacă vreunuia dintre voi îi lipsește înțelepciunea, să o ceară de la Dumnezeu, care dă tuturor cu mână largă și fără mustrare, și ea îi va fi dată.",
         "Iacov 1:5", "Iacov"),
        ("Cuvântul Tău este o candelă pentru picioarele mele și o lumină pe cărarea mea.",
         "Psalmul 119:105", "Psalmul"),
        ("Fiți veseli în nădejde, răbdători în necaz, stăruitori în rugăciune.",
         "Romani 12:12", "Romani"),
        ("Căci Dumnezeu nu ne-a dat un duh de frică, ci de putere, de dragoste și de chibzuință.",
         "2 Timotei 1:7", "2 Timotei"),
        ("Bunătățile Domnului nu s-au sfârșit, îndurările Lui nu sunt la capăt; ci se înnoiesc în fiecare dimineață. Și credincioșia Ta este atât de mare!",
         "Plângerile lui Ieremia 3:22–23", "Plângerile lui Ieremia"),
        ("Domnul este aproape de cei cu inima zdrobită și mântuiește pe cei cu duhul înfrânt.",
         "Psalmul 34:18", "Psalmul"),
        ("Căutați mai întâi Împărăția lui Dumnezeu și neprihănirea Lui și toate aceste lucruri vi se vor da pe deasupra.",
         "Matei 6:33", "Matei"),
        ("Să nu ne lăsăm de la bine; căci, dacă nu obosim, vom secera la vremea potrivită.",
         "Galateni 6:9", "Galateni"),
        ("Noi Îl iubim pe El pentru că El ne-a iubit cel dintâi.",
         "1 Ioan 4:19", "1 Ioan"),
        ("Am pe Domnul totdeauna înaintea mea; pentru că El este la dreapta mea, nu mă voi clătina.",
         "Psalmul 16:8", "Psalmul"),
        ("Vă las pacea, vă dau pacea Mea. Eu nu vă dau pacea cum o dă lumea. Să nu vi se tulbure inima, nici să nu se înspăimânte.",
         "Ioan 14:27", "Ioan"),
        ("Aruncați asupra Lui toate îngrijorările voastre, căci El Însuși îngrijește de voi.",
         "1 Petru 5:7", "1 Petru"),
        ("Cine locuiește sub adăpostul Celui Preaînalt și se odihnește la umbra Celui Atotputernic, zice despre Domnul: «El este refugiul meu și cetățuia mea, Dumnezeul meu în care mă încred!»",
         "Psalmul 91:1–2", "Psalmul"),
        ("Și credința este o încredere neclintită în lucrurile nădăjduite, o puternică încredințare despre lucrurile care nu se văd.",
         "Evrei 11:1", "Evrei"),
        ("Delectează-te în Domnul și El îți va da poftele inimii tale.",
         "Psalmul 37:4", "Psalmul"),
        ("Căci sunt convins că nici moartea, nici viața, nici îngerii, nici stăpânirile, nici puterile, nici lucrurile de acum, nici cele viitoare, nici înălțimea, nici adâncimea, nici o altă făptură nu vor fi în stare să ne despartă de dragostea lui Dumnezeu, care este în Isus Hristos, Domnul nostru.",
         "Romani 8:38–39", "Romani"),
    ]

    // MARK: - Romanian Prayers

    private func makeRomanianPrayers() -> [Prayer] {
        let source = PrayerData.allPrayers
        let roData = romanianPrayerData
        return source.enumerated().map { i, p in
            guard i < roData.count else { return p }
            var ro = p
            ro.title = roData[i].title
            ro.body  = roData[i].body
            return ro
        }
    }

    // 45 entries matching the order in PrayerData.allPrayers
    private let romanianPrayerData: [(title: String, body: String)] = [
        // MARK: Morning (3)
        (
            "Predare de Dimineață",
            "Doamne, pe măsură ce îmi deschid ochii în această nouă zi, Ți-o predau în întregime Ție. Mi-ai dat darul acestei dimineți — să nu-l iau cu ușurință.\n\nUmple-mi inima cu pacea Ta care întrece orice pricepere. Îndrumă-mi pașii, cuvintele și gândurile. Lasă fiecare faptă a mea de astăzi să aducă slavă Numelui Tău.\n\nÎndepărtează din mine orice îngrijorare, orice frică și orice distragere. Înlocuiește-le cu un spirit de scop, bucurie și încredere nezguduită în planul Tău desăvârșit.\n\nMulțumesc, Doamne, pentru această zi. Te aleg pe Tine mai presus de orice.\n\nÎn Numele lui Isus, Amin."
        ),
        (
            "Zorile Harului",
            "Tată îndurător, milele Tale sunt noi în fiecare dimineață — și le primesc cu inimă recunoscătoare.\n\nPe măsură ce lumina acestei zile umple cerul, lasă lumina prezenței Tale să-mi umple sufletul. Îți aduc tot ce urmează: întâlnirile, conversațiile, provocările și bucuriile mele.\n\nFii călăuza și busola mea. Lasă Duhul Tău să meargă înaintea mea și să pregătească calea. Dă-mi înțelepciune să iau decizii bune, curaj să stau pentru ce este drept și smerenie să-i slujesc pe cei din jurul meu.\n\nSunt al Tău, Doamne. Folosește-mă astăzi.\n\nAmin."
        ),
        (
            "Rugăciunea Noii Zile",
            "Tată Ceresc, mulțumesc pentru minunea unui nou început.\n\nVin înaintea Ta în această dimineață cu inima deschisă. Eliberez ieri — eșecurile sale, durerea sa, lucrurile neterminate — în mâinile Tale. Astăzi este nou. Harul Tău acoperă totul.\n\nAjută-mă să umblu aproape de Tine în fiecare clipă. Când mă simt obosit, fii puterea mea. Când mă simt pierdut, fii direcția mea. Când mă simt neiu bit, amintește-mi de iubirea Ta veșnică.\n\nPun această zi în mâinile Tale. Fie rodnică, plină de sens și plăcută Ție.\n\nÎn Sfântul Tău Nume, Amin."
        ),
        // MARK: Evening (3)
        (
            "Reflecție de Seară",
            "Doamne, pe măsură ce această zi se încheie, Ți-o aduc pe toată.\n\nMulțumesc pentru fiecare clipă — cele care m-au bucurat și chiar cele care m-au întărit. Mulțumesc pentru mâna Ta nevăzută care m-a îndrumat în fiecare oră.\n\nIartă-mă pentru căile în care am dat greș astăzi. Pentru cuvintele spuse în grabă, pentru momentele în care am ales eul în locul slujirii, pentru clipele în care am uitat să mă sprijin pe Tine.\n\nPe măsură ce mă odihnesc, lasă pacea Ta să mă învăluie. Liniștește-mi mintea. Tace zgomotul. Ține-mă în această noapte, așa cum m-ai ținut în fiecare noapte de până acum.\n\nNoapte bună, Doamne. Sunt în siguranță în brațele Tale.\n\nAmin."
        ),
        (
            "Pace de Noapte",
            "Tată, mulțumesc că m-ai adus în siguranță la finalul acestei zile.\n\nÎți dau poverile mele — fiecare îngrijorare pe care am purtat-o, fiecare gând anxios care m-a urmărit. Le arunc acum la picioarele Tale, știind că Îți pasă de mine profund.\n\nVeghează asupra celor dragi mie în această noapte. Țineti-i în siguranță, ține-i cuprinși în iubirea Ta. Lasă mâine să aducă har proaspăt și noi oportunități de a-Ți sluji.\n\nÎnchid ochii în încredere. Tu nu dormi niciodată, și astfel eu pot odihni pe deplin știind că Tu veghezi.\n\nOdihnă dulce în Tine, Doamne.\n\nAmin."
        ),
        (
            "Recunoștință la Apus",
            "Doamne, pe măsură ce soarele apune peste o altă zi, mă opresc să-Ți mulțumesc.\n\nMulțumesc pentru victorii, mari și mici. Mulțumesc pentru lecțiile învățate, chiar și prin dificultate. Mulțumesc pentru prezența Ta constantă care nu m-a lăsat nici o clipă.\n\nEliberez stresul acestei zile. Eliberez lucrurile pe care nu le pot controla. Eliberez greșelile pe care le-am făcut, știind că harul Tău este mai mare.\n\nPe măsură ce întunericul cade, lasă lumina Ta să-mi umple inima. Restaurează-mi sufletul pe când dorm. Pregătește-mă pentru darul zilei de mâine.\n\nMă odihnesc în Tine, ajutorul meu veșnic prezent.\n\nAmin."
        ),
        // MARK: Gratitude (3)
        (
            "O Inimă Plină de Mulțumire",
            "Tată, vin înaintea Ta astăzi nu cu cereri, ci pur și simplu cu o inimă revărsând de recunoștință.\n\nMulțumesc pentru viața în sine — pentru respirația din plămânii mei și pentru inima care bate. Mulțumesc pentru oamenii care mă iubesc și pe care îi iubesc.\n\nMulțumesc pentru momentele obișnuite: cafeaua de dimineață, lumina caldă a soarelui, râsul, un cuvânt bun de la un necunoscut. Toate sunt darul Tău.\n\nMulțumesc pentru încercările care m-au modelat și furtunile care mi-au adâncit credința. Ai fost credincios în fiecare sezon, și am încredere că vei fi credincios în fiecare sezon viitor.\n\nEști un Tată bun, bun de tot.\n\nAmin."
        ),
        (
            "Recunoștință pentru Credincioșia lui Dumnezeu",
            "Doamne, când privesc înapoi la viața mea — chiar și la săptămâna trecută — sunt copleșit de credincioșia Ta.\n\nDe fiecare dată când am crezut că nu mai pot merge, ai oferit o cale. De fiecare dată când m-am simțit singur, ai fost acolo. De fiecare dată când am îndoit, Cuvântul Tău a rămas ferm.\n\nNu merit bunătatea Ta, dar o dai liber, generos, extravagant. Cât de mare este iubirea Ta!\n\nLasă recunoștința să fie postura constantă a inimii mele. Lasă lauda să fie pe buzele mele chiar și când circumstanțele sunt grele, pentru că Ești vrednic indiferent de situație.\n\nMulțumesc, mulțumesc, mulțumesc, Doamne.\n\nAmin."
        ),
        (
            "Numărând Binecuvântările Mele",
            "Dumnezeu îndurător, astăzi aleg să-mi număr binecuvântările în loc de poverile mele.\n\nÎți văd provizia în mâncarea de pe masa mea, acoperișul de deasupra capului meu, hainele de pe spatele meu. Îți văd iubirea în fiecare relație care îmi îmbogățește viața.\n\nÎți văd frumusețea în creație — în anotimpurile schimbătoare, în stele noaptea, în sunetul ploii. Îți văd mâna în rugăciunile răspunse, în întâlnirile divine, în a doua șansă pe care nu o meritam.\n\nCând fac inventarul vieții mele, recunoștința este singura reacție rezonabilă. Ai fost atât de bun cu mine.\n\nFie viața mea o ofrandă vie de mulțumire Ție.\n\nAmin."
        ),
        // MARK: Healing (3)
        (
            "Rugăciune pentru Vindecare Fizică",
            "Doamne, Tu ești Dumnezeul care vindecă. Prin rănile Tale suntem vindecați — și mă sprijin pe acest adevăr astăzi.\n\nÎți aduc acest corp, știind că l-ai creat și îl cunoști intim. Cer atingerea Ta vindecătoare — nu numai în locurile pe care le pot vedea, ci în fiecare parte ascunsă.\n\nDă înțelepciune celor care mă îngrijesc. Lasă medicina și tratamentul să lucreze în armonie cu scopurile Tale. Și acolo unde medicina nu poate ajunge, lasă puterea Ta miraculoasă să se miște liber.\n\nMă încred în Tine cu aceasta, Doamne. Fie că vindecarea vine repede sau treptat, aleg să mă încred în timpul și bunătatea Ta.\n\nTu ești Vindecătorul meu.\n\nAmin."
        ),
        (
            "Rugăciune pentru Vindecare Emoțională",
            "Tată, există locuri în inima mea care poartă încă răni vechi. Dureri pe care nu le-am numit pe deplin, doliu pe care nu l-am procesat complet, cicatrici care dor încă.\n\nLe aduc acum înaintea Ta. Tu ești Vindecătorul inimilor zdrobite. Legi fiecare rană. Îți văd fiecare lacrimă pe care am plâns-o vreodată — și le-ai păstrat pe toate.\n\nFă lucrarea Ta adâncă de vindecare în mine, Doamne. Deznoadă nodurile durerii. Înlocuiește amărăciunea cu compasiune. Înlocuiește rușinea cu iubirea Ta.\n\nNu vreau să mai port aceasta. O eliberez în mâinile Tale.\n\nFă-mă din nou întreg, Doamne.\n\nAmin."
        ),
        (
            "Rugăciune de Restaurare",
            "Tată Ceresc, vin cerând restaurare.\n\nRestaurează-mi corpul unde este slab sau frânt. Restaurează-mi mintea unde este obosită sau tulburată. Restaurează-mi spiritul unde este rănit sau ostenit.\n\nTu ești Dumnezeul care face toate lucrurile noi. Iei ce este frânt și creezi ceva frumos. Răscumperi ce s-a pierdut și restaurezi ce s-a furat.\n\nCred în puterea Ta de a vindeca complet — trup, minte și suflet. Primesc astăzi atingerea Ta vindecătoare și am încredere că lucrezi chiar și când nu pot vedea.\n\nMulțumesc că ești Vindecătorul și Restauratorul meu.\n\nAmin."
        ),
        // MARK: Family (3)
        (
            "Rugăciune pentru Familia Mea",
            "Doamne, îi ridic înaintea Ta pe oamenii pe care îi iubesc cel mai mult din această lume — familia mea.\n\nOcrotește-i astăzi oriunde s-ar afla. Țineti-i în siguranță de rău, de ispită și de frică. Înconjoară-i cu îngerii Tăi.\n\nBinecuvântează relațiile noastre. Unde există distanță, adu apropiere. Unde există durere, adu vindecare. Unde există cuvinte nespuse, dă-ne curajul să le spunem.\n\nLasă casa noastră să fie un loc de pace, de râs, de iubire sinceră — un loc unde prezența Ta este simțită de toți cei care intră.\n\nLeagă-ne împreună, Doamne. Lasă nicio forță să nu despartă ce ai împletit Tu.\n\nAmin."
        ),
        (
            "Binecuvântare Peste Casa Mea",
            "Tată, cer binecuvântarea Ta peste fiecare persoană de sub acest acoperiș.\n\nFie casa noastră un sanctuar — un loc de refugiu din furtunile vieții. Umple-o cu bucurie, cu răbdare, cu înțelegere și cu iubire necondiționată.\n\nAjută-ne să fim rapizi la ascultare, încet la mânie și generoși cu harul. Când apare conflictul, dă-ne înțelepciunea să-l rezolvăm cu smerenie și iubire.\n\nLasă familia noastră să fie o reflecție a iubirii Tale față de lumea din jur. Fă-ne o lumină pe un deal care nu poate fi ascunsă.\n\nMulțumesc pentru darul familiei.\n\nAmin."
        ),
        (
            "Unitate în Familie",
            "Doamne, ai proiectat familia ca un loc de apartenența și iubire necondiționată.\n\nMă rog pentru unitate între noi. Unde a existat diviziune, adu reconciliere. Unde a existat neînțelegere, adu claritate. Unde a existat durere, adu vindecare.\n\nÎnvață-ne să ne tolerăm unul pe altul cu iubire, să iertăm repede și să celebrăm victoriile celorlalți. Ajută-ne să vedem fiecare membru al familiei prin ochii Tăi — ca prețios, valoros și profund iubit.\n\nLeagă inimile noastre împreună în o legătură care nu poate fi ruptă.\n\nAmin."
        ),
        // MARK: Guidance (3)
        (
            "Doamne, Arată-mi Calea",
            "Tată, mărturisesc că nu știu mereu calea cea dreaptă.\n\nExistă decizii înaintea mea care par prea mari pentru propria mea înțelepciune. Eu pot vedea atât de puțin — dar Tu vezi totul. Tu vezi sfârșitul de la început. Știi ce se află după fiecare colț.\n\nNu vreau să mă grăbesc înaintea Ta. Nu vreau să ratez ce ai Tu pentru mine luând calea ușoară.\n\nDeci aștept pe Tine, Doamne. Vorbește clar. Dă-mi un spirit de discernământ. Liniștește zgomotul opiniei și așteptărilor ca să-Ți pot auzi vocea.\n\nCondu-mă, Doamne. Voi urma.\n\nAmin."
        ),
        (
            "Rugăciune pentru o Decizie Importantă",
            "Dumnezeule, stau la o răscruce și am nevoie de înțelepciunea Ta.\n\nPun această decizie înaintea Ta complet — dorințele mele, fricile mele, speranțele mele și confuzia mea. Nu am încredere în propriile mele instincte acum, deci mă sprijin în întregime pe ale Tale.\n\nDă-mi claritate unde este ceață. Dă-mi pacea care confirmă calea cea dreaptă. Închide ușile care nu sunt pentru mine, chiar dacă par atrăgătoare. Deschide uși la care nu m-aș gândi să bat.\n\nAm încredere că ai un plan. Am încredere că planul Tău este mai bun decât al meu.\n\nGhidează-mă, Doamne. Ascult.\n\nAmin."
        ),
        (
            "Direcție Divină",
            "Tată Ceresc, Cuvântul Tău spune că mă vei instrui și mă vei învăța calea pe care trebuie să merg.\n\nAm nevoie de acea instrucțiune astăzi. Am nevoie de direcție divină pentru alegerile din față. Înțelegerea mea este limitată, dar înțelepciunea Ta este infinită.\n\nAjută-mă să am încredere în Tine din toată inima și să nu mă bazez pe propria mea înțelegere. În toate căile mele, Te recunosc, știind că Îmi vei îndrepta cărările.\n\nDă-mi urechi să-Ți aud vocea și o inimă dispusă să asculte, chiar și când calea pe care mi-o arați nu este ceea ce mă așteptam.\n\nÎmi predau planurile Ție, Doamne. Condu-mă.\n\nAmin."
        ),
        // MARK: Strength (3)
        (
            "Când Sunt Obosit",
            "Doamne, sunt obosit. Obosit până în adâncul oaselor și al sufletului.\n\nVin înaintea Ta nu cu cuvinte șlefuite, ci cu onestitate: nu știu cât mai am în mine. Greutatea se simte grea astăzi.\n\nDar Cuvântul Tău spune că cei care speră în Tine îți vor reînnoi puterea. Vor zbura. Vor alerga și nu se vor obosi.\n\nDeci vin la Tine așa cum sunt — gol — și îți cer să mă umpli. Nu prin efort sau strădanie, ci cu puterea Ta supranaturală care curge când a mea se termină.\n\nFii puterea mea, Doamne. Am nevoie de Tine mai mult ca niciodată astăzi.\n\nAmin."
        ),
        (
            "Putere Reînnoită",
            "Tată Ceresc, puterea mea slăbește, dar a Ta nu slăbește niciodată.\n\nCând sunt slab, Tu ești puternic. Când nu pot merge mai departe, Tu mă porți. Când muntele pare prea înalt, Tu îl muți sau îmi dai puterea să-l urc.\n\nSchimb slăbiciunea mea pentru puterea Ta. Îmi tranzacționez epuizarea pentru rezistența Ta. Eliberez poverile mele în mâinile Tale capabile.\n\nÎnnoiește-mi puterea, Doamne. Umple-mă cu forța Ta. Ajută-mă să continui, știind că harul Tău este suficient pentru mine și puterea Ta este desăvârșită în slăbiciunea mea.\n\nCu Tine, pot face toate lucrurile.\n\nAmin."
        ),
        (
            "Curaj pentru Astăzi",
            "Doamne, am nevoie de curaj astăzi.\n\nCurajul de a înfrunta ce mă înspăimântă. Curajul de a sta ferm când vin presiunile. Curajul de a face ce este drept chiar și când este greu.\n\nCuvântul Tău îmi spune să fiu puternic și curajos, să nu mă tem și să nu mă descurajez, căci Tu ești cu mine oriunde merg. Acea promisiune este ancora mea astăzi.\n\nÎntărește-mi hotărârea. Fortifică-mi spiritul. Dă-mi îndrăzneala care vine numai din știința că Tu mergi alături de mine.\n\nNu voi fi clătinat, căci Tu ești tăria mea și scutul meu.\n\nAmin."
        ),
        // MARK: Peace (3)
        (
            "Rugăciune pentru Pace Interioară",
            "Doamne Isuse, ai spus: «Vă las pacea Mea.» Astăzi, primesc acel dar.\n\nLumea din jurul meu este zgomotoasă. Mintea mea aleargă uneori. Anxietatea se strecoară la marginile zilei mele. Dar Tu ești pacea mea — nu un sentiment care vine și pleacă, ci o Persoană care este mereu prezentă.\n\nLiniștește furtuna din mine. Tăcuiește gândurile anxioase. Înlocuiește neliniștea cu odihnă, haosul cu calm, frica cu credința.\n\nAncorea-zi-mi inima la Tine, Doamne. Lasă pacea Ta să fie ca un foc cald în mine — constant, stabil, mângâietor.\n\nMulțumesc că îmi dai ce lumea nu poate da.\n\nAmin."
        ),
        (
            "Liniștește-mi Sufletul",
            "Tată, liniștește-mi sufletul înaintea Ta.\n\nZgomotul acestei lumi este asurzitor. Cerințele sunt nesfârșite. Haosul se simte copleșitor. Dar în prezența Ta este pace desăvârșită.\n\nTăcuiește vocile care concurează pentru atenția mea. Liniștește îngrijorările care îmi fură odihna. Potolește tulburarea care îmi perturbă bucuria.\n\nLasă-mă să-mi găsesc centrul în Tine. Lasă-mă să mă odihnesc în cunoștința că Tu ești în control, că lucrezi toate lucrurile pentru bine, și că nimic nu mă poate despărți de iubirea Ta.\n\nFii liniștit, suflete al meu. Domnul este de partea mea.\n\nAmin."
        ),
        (
            "Pacea Care Întrece Orice Înțelegere",
            "Doamne, am nevoie de pace care nu are sens dat fiind circumstanțele mele.\n\nPace care întrece orice înțelegere. Pace care îmi păzește inima și mintea chiar și când totul în jur este nesigur.\n\nÎți aduc îngrijorările mele, fricile mele, presupunerile mele. Le pun la picioarele Tale și îți cer să le înlocuiești cu pacea Ta supranaturală.\n\nAjută-mă să-mi fixez gândurile pe Tine — pe ce este adevărat, nobil, drept, pur, plăcut și vrednic de laudă. Pe măsură ce fac aceasta, lasă pacea Ta să stăpânească în inima mea.\n\nTu ești pacea mea, Doamne. Tu ești liniștea mea în fiecare furtună.\n\nAmin."
        ),
        // MARK: Protection (3)
        (
            "Scutul Protecției",
            "Tată Ceresc, Tu ești adăpostul și cetatea mea. În Tine mă încred.\n\nAstăzi cer acoperirea Ta peste viața mea. Păzește-mi mintea de întuneric și înșelăciune. Protejează-mi inima de amărăciune și disperare. Ține-mi familia în siguranță de rău văzut și nevăzut.\n\nRevenific Psalmul 91 peste viața mea: Nicio nenorocire nu se va apropia de locuința mea. Îngerii Tăi au grijă de mine să mă păzească în toate căile mele.\n\nMulțumesc, Doamne, că trăiesc sub umbra Celui Atotputernic — cel mai sigur loc din univers.\n\nAmin."
        ),
        (
            "Gardianul Sufletului Meu",
            "Doamne, Tu ești protectorul și apărătorul meu.\n\nCer protecția Ta peste fiecare zonă a vieții mele astăzi. Protejează-mi ieșirile și intrările. Protejează-mi relațiile de diviziune și mintea de minciuni.\n\nÎnconjoară-mă cu îngerii Tăi. Acoperă-mă cu prezența Ta. Lasă nicio armă îndreptată împotriva mea să nu prospere, și lasă orice limbă care se ridică împotriva mea să fie dovedită greșită.\n\nMerg cu încredere știind că Tu ești scutul meu și turnul meu cel tare. În Tine, sunt în siguranță.\n\nMulțumesc pentru protecția Ta credincioasă.\n\nAmin."
        ),
        (
            "Armura Spirituală",
            "Tată, îmbrac azi toată armura lui Dumnezeu.\n\nÎmi strâng centura adevărului în jurul taliei. Îmbrac platoșa neprihănirii să-mi păzesc inima. Îmi pun încălțămintea păcii să-mi ghideze pașii.\n\nRidic scutul credinței să sting fiecare săgeată arzătoare a vrăjmașului. Pun coiful mântuirii pe cap și iau sabia Duhului în mână.\n\nOcrotește-mă, Doamne, de fiecare atac spiritual. Ține-mă alert și vigilent. Ajută-mă să stau ferm în Tine.\n\nSunt mai mult decât biruitor prin Hristos care mă întărește.\n\nAmin."
        ),
        // MARK: Forgiveness (3)
        (
            "Rugăciune pentru Iertare",
            "Tată, vin smerit înaintea Ta astăzi.\n\nNu am fost mereu cine m-ai chemat să fiu. Am păcătuit în gând, cuvânt și faptă. Am căzut departe de slava Ta — și știu aceasta.\n\nDar Cuvântul Tău este clar: dacă mărturisesc, Tu ești credincios și drept să mă ierți. Nu ești un Dumnezeu care poartă supărare. Ești un Tată care aleargă să mă întâmpine pe drum.\n\nPrimesc astăzi iertarea Ta. Nu pentru că am câștigat-o — nu am câștigat-o — ci din cauza crucii, unde fiecare datorie a fost plătită.\n\nAjută-mă și pe mine să-i iert pe alții, Doamne, la fel de liber cum m-ai iertat Tu pe mine.\n\nMulțumesc pentru harul care acoperă totul.\n\nAmin."
        ),
        (
            "Eliberare din Vinovăție",
            "Doamne, vin purtând vinovăție și rușine pe care nu eram destinat să le port.\n\nM-ai iertat deja, dar mă lupt să mă iert pe mine însumi. Reiau greșelile mele. Repet eșecurile. Mă întreb dacă pot fi cu adevărat curat vreodată.\n\nDar Cuvântul Tău spune că acum nu mai este nicio osândire pentru cei care sunt în Hristos Isus. Ai îndepărtat păcatele mele cât este de departe răsăritul de apus. Nu le mai pomeneș ti.\n\nAjută-mă să primesc acel adevăr. Ajută-mă să las să plece ceea ce Tu ai eliberat deja. Eliberează-mă din închisoarea propriei mele vinovății.\n\nSunt iertat. Sunt liber. Sunt al Tău.\n\nAmin."
        ),
        (
            "Iertând pe Alții",
            "Tată, m-ai chemat să iert așa cum am fost iertat.\n\nDar mărturisesc că este greu. Durerea este adâncă. Trădarea doare încă. O parte din mine vrea să se agațe de ofensă.\n\nȘtiu totuși că neiert area mă doare numai pe mine. Este o otravă pe care o beau sperând că altcineva va suferi. Nu mai vreau să trăiesc în acea robie.\n\nDeci aleg să iert, Doamne. Nu pentru că merită, ci pentru că mi-ai arătat cum arată adevărata iertare. Îi eliberez de datoria pe care mi-o datorează.\n\nVindecă-mi inima pe măsură ce iert. Eliberează-mă pe măsură ce dau drumul.\n\nMulțumesc pentru harul Tău care face iertarea posibilă.\n\nAmin."
        ),
        // MARK: Anxiety (3)
        (
            "Când Anxietatea Mă Copleșește",
            "Doamne, chiar acum inima mea bate repede și mintea mea nu se poate liniști.\n\nMi-e frică. Sunt anxios. Știu că Cuvântul Tău spune să nu-mi fac griji — și totuși iată-mă, luptând exact cu aceasta.\n\nNu vin la Tine prefăcând că sunt bine. Vin așa cum sunt.\n\nIa această greutate de la mine, Doamne. Ești suficient de mare să ții tot ce simt chiar acum. Respiră pacea Ta în acest moment. Amintește-mi că Tu ești în control — că nu un singur lucru care se întâmplă în viața mea Te-a surprins.\n\nÎți dau această anxietate. Schimb frica mea pentru credința Ta.\n\nTu ești suficient. Tu ești cu mine.\n\nAmin."
        ),
        (
            "Aruncând Îngrijorările Mele",
            "Tată, Cuvântul Tău îmi spune să arunc toate grijile mele asupra Ta, căci Îți pasă de mine.\n\nIată-le deci, Doamne. Fiecare îngrijorare, fiecare frică, fiecare gând anxios. Le pun la picioarele Tale și refuz să le ridic din nou.\n\nȘtii ce am nevoie înainte de a cere. Îți văd ce eu nu pot vedea. Lucrezi chiar și când nu pot percepe.\n\nAjută-mă să am mai multă încredere în Tine. Ajută-mă să eliberez strânsoarea mea asupra lucrurilor pe care nu le pot controla și să-mi pun încrederea în Cel care controlează toate lucrurile.\n\nÎți pasă de mine. Ți-ai rezolvat asta. Pot odihni.\n\nAmin."
        ),
        (
            "Libertate de Frică",
            "Doamne, frica încearcă să pună stăpânire pe inima mea, dar refuz să o las să câștige.\n\nNu ne-ai dat un duh de frică, ci de putere, de dragoste și de chibzuință. Revenific acea promisiune astăzi.\n\nResping fiecare gând temător care nu vine de la Tine. Înlocuiesc anxietatea cu încredere, îngrijorarea cu adorare și frica cu credința.\n\nIubirea Ta desăvârșită alungă orice frică. Înconjoară-mă cu acea iubire chiar acum. Ține-mă aproape. Amintește-mi că sunt în siguranță în mâinile Tale.\n\nNu mă voi teme de niciun rău, căci Tu ești cu mine.\n\nAmin."
        ),
        // MARK: Relationships (3)
        (
            "Rugăciune pentru Relații",
            "Doamne, Tu ești un Dumnezeu al conexiunii. Ne-ai pus în comunitate pentru că ai știut că nu suntem destinați să mergem singuri.\n\nMă rog pentru relațiile mele astăzi. Pentru prieteniile profunde, cele complicate și cele care se formează încă. Dă-mi harul să fiu un prieten bun — răbdător, amabil, sincer, loial.\n\nPentru relațiile care suferă: adu vindecare și reconciliere unde este posibil. Dă-mi înțelepciunea să știu când să vorbesc și când să ascult.\n\nAjută-mă să iubesc oamenii așa cum mă iubești Tu pe mine — necondiționat, constant, chiar și când costă.\n\nFă-mă cineva care adaugă viață oamenilor din jurul meu.\n\nAmin."
        ),
        (
            "Vindecarea Relațiilor Frânte",
            "Tată, există relații în viața mea care sunt fracturate, și îmi frânge inima.\n\nUnde există distanță, adu apropiere. Unde există ziduri, dă curaj să le dărâme. Unde există neînțelegeri, adu claritate și adevăr.\n\nNu pot repara aceste relații în propria mea putere. Am nevoie de vindecarea Ta supranaturală. Înmoaie inimile împietrite, inclusiv a mea. Creează oportunități de reconciliere.\n\nDă-mi smerenia de a-mi cere iertare când greșesc și harul de a ierta când sunt rănit. Ajută-mă să fiu un pacificator, un constructor de punți, un agent al iubirii Tale.\n\nRestaurează ce a fost frânt, Doamne.\n\nAmin."
        ),
        (
            "Înțelepciune în Relații",
            "Doamne, am nevoie de înțelepciunea Ta în felul în care mă relaționez cu ceilalți.\n\nArată-mi cine are nevoie de timpul și atenția mea. Dă-mi discernământ să recunosc relațiile sănătoase și curajul să stabilesc limite acolo unde este nevoie.\n\nAjută-mă să fiu mai mult ascultător decât vorbitor, mai mult sprijinitor decât critic, mai mult încurajator decât judecător. Învață-mă să iubesc cu iubirea Ta — genul care acoperă o mulțime de păcate.\n\nLasă fiecare relație în care investesc să fie plăcută Ție și benefică pentru ambele părți. Ghidează-mă în construirea conexiunilor care Te onorează.\n\nMulțumesc pentru darul relației.\n\nAmin."
        ),
        // MARK: Provision (3)
        (
            "Rugăciune pentru Provizii",
            "Tată, Tu ești Iehova Iire — Dumnezeul care prevede.\n\nÎți aduc astăzi nevoile mele financiare, încrezând că le vezi și că Îți pasă. Știi ce am nevoie înainte de a cere, și ai promis că vei furniza toate nevoile mele conform bogăției Tale în slavă.\n\nDă-mi înțelepciunea să gestionez ce mi-ai dat. Ajută-mă să fiu generos, recunoscător și mulțumit. Când resursele se simt rare, amintește-mi că Tu deții vitele pe o mie de dealuri.\n\nNu mă voi îngrijora pentru mâine, căci Tu ești deja acolo. Mă încred în Tine să prevezi.\n\nEști credincios, Doamne. Ai fost mereu.\n\nAmin."
        ),
        (
            "Prosperitate Financiară",
            "Doamne, mă confrunt cu presiune financiară și am nevoie de un progres.\n\nNu ești limitat de circumstanțele mele. Poți face o cale acolo unde nu pare să fie nicio cale. Poți deschide uși pe care nimeni nu le poate închide.\n\nCer înțelepciune în deciziile mele, favoare în oportunitățile mele și binecuvântare peste munca mea. Lasă-mă să Te onoreze cu finanțele mele, încrezând că atunci când Te pun pe Tine primul, totul cade la loc.\n\nResping spiritul de frică și anxietate față de bani. Aleg credința. Aleg să cred că vei avea grijă de mine.\n\nTu ești furnizorul meu, Doamne.\n\nAmin."
        ),
        (
            "Mulțumire și Recunoștință",
            "Tată, învață-mă să fiu mulțumit în orice circumstanțe mă aflu.\n\nFie că am mult sau puțin, ajută-mă să am încredere că Tu ești suficient. Tu satisfaci cele mai profunde doruri ale inimii mele în moduri pe care banii nu le-ar putea satisface niciodată.\n\nOcrotește-mă de dragostea de bani și de capcana comparației. Ajută-mă să folosesc ce mi-ai dat pentru Împărăția Ta și gloria Ta. Fă-mă generos cu ce mi-ai dat.\n\nSunt bogat în modurile care contează cu adevărat — Te am pe Tine, am mântuirea, am viața veșnică. Totul altceva este temporar.\n\nMulțumesc că prevezi tot ce am cu adevărat nevoie.\n\nAmin."
        ),
        // MARK: Nation (3)
        (
            "Rugăciune pentru Națiunea Noastră",
            "Tată, îți ridic națiunea noastră înaintea Tronului Tău astăzi.\n\nÎntr-o lume a diviziunii, adu unitate. Într-o cultură a zgomotului, vorbește adevărul care se ridică deasupra. Dă înțelepciune liderilor noștri care depășește înțelegerea umană. Lasă dreptatea să curgă ca un râu și neprihănirea ca un pârâu nesecat.\n\nOcrotește-i pe cei mai vulnerabili. Dă voce celor fără voce. Vindecă ce a fost frânt de ură, lăcomie și frică.\n\nTrezeș te-ne, Doamne. Lasă o generație să se ridice care foamete după Tine, care umblă cu smerenie, care urmărește dreptatea și iubește mila.\n\nFie Împărăția Ta să vină și voia Ta să se facă — în națiunea noastră ca în cer.\n\nAmin."
        ),
        (
            "Binecuvântare Peste Liderii Noștri",
            "Tată Ceresc, mă rog pentru cei care se află în poziții de conducere în națiunea noastră.\n\nDă-le înțelepciune dincolo de vârsta și experiența lor. Acordă-le claritate a minții, puritate a inimii și curaj de a face ce este drept chiar și când este nepopular.\n\nOcrotește-i de corupție și înșelăciune. Înconjoară-i cu consilieri înțelepți care se tem de Tine și vorbesc adevărul. Ajută-i să conducă cu integritate, smerenie și compasiune.\n\nFie recunosc că toată autoritatea vine de la Tine și că vor da socoteală Ție pentru cum o gestionează.\n\nFie voia Ta să se facă prin ei, Doamne.\n\nAmin."
        ),
        (
            "Vindecare Națională",
            "Doamne, națiunea noastră suferă și este divizată. Avem nevoie de atingerea Ta vindecătoare.\n\nVindecă rănile trecutului nostru. Înpodeste prăpăstiile prezentului nostru. Unește-ne în jurul a ce este adevărat, nobil, drept și just.\n\nRidică voci de rațiune și reconciliere. Tăcuiește vocile de ură și diviziune. Lasă iubirea să înlăture frica și adevărul să înlăture minciunile.\n\nAduce trezirei țării noastre, Doamne. Lasă-o să înceapă cu mine. Lasă-o să înceapă în Biserică. Lasă-o să se răspândească ca un foc până când fiecare colț al acestei națiuni este atins de slava Ta.\n\nVindecă pământul nostru, Dumnezeule. Strigăm la Tine.\n\nAmin."
        ),
        // MARK: Children (3)
        (
            "Rugăciune pentru Copiii Mei",
            "Doamne, îi țin pe acești prețioși înaintea Ta cu mâini larg deschise.\n\nNu sunt ai mei — sunt ai Tăi, încredințați îngrijirii mele pentru un sezon. Îi iubești chiar mai mult decât îi iubesc eu, oricât de imposibil ar părea aceasta.\n\nOcrotește-i în moduri pe care nu le pot. Păzește-le inimile de rănile care pot modela o viață greșit. Umple-i cu curiozitate, cu bunătate, cu curajul de a fi exact cine i-ai făcut să fie.\n\nDă-mi înțelepciune ca părintele lor. Ajută-mă să modelez o credință care este reală, nu numai religioasă. Ajută-mă să vorbesc viață peste ei în fiecare zi.\n\nCrește-i în oameni care Te iubesc pe Tine și îi iubesc pe alții profund.\n\nAmin."
        ),
        (
            "Protecție Peste Copii",
            "Tată, cer protecția Ta peste fiecare copil — ai mei și cei din întreaga lume.\n\nPăzește-le nevinovăția. Ocrotește-i de vătămare, abuz și exploatare. Înconjoară-i cu oameni care îi vor hrăni, nu răni.\n\nDă-le fundamente puternice pe care să-și construiască viețile. Lasă-i să știe că sunt iubiți, valoroși și creați cu scop. Scutește-i de minciunile despre identitatea și valoarea lor.\n\nRidică-i să fie schimbătorii lumii, Doamne. Lasă-i să Te cunoască de la o vârstă tânără și să nu se îndepărteze niciodată de acea cunoaștere.\n\nEi sunt viitorul, Doamne. Binecuvântează-i din belșug.\n\nAmin."
        ),
        (
            "Înțelepciune pentru Parenting",
            "Doamne, a fi părinte este cel mai greu și cel mai important lucru pe care îl voi face vreodată.\n\nAm nevoie de înțelepciunea Ta în fiecare zi. Arată-mi cum să disciplinez cu iubire, cum să corectez cu har, cum să ghidez fără a controla.\n\nAjută-mă să văd fiecare copil așa cum îl vei Tu — creat în mod unic cu daruri și scopuri pe care numai el le poate împlini. Dă-mi răbdare când sunt obosit și perspectivă când sunt frustrat.\n\nLasă casa mea să fie un loc unde copiii se simt în siguranță să fie ei înșiși, să facă greșeli, să pună întrebări, să crească în propriul ritm.\n\nÎnvață-mă să-i îndrum spre Tine în toate.\n\nAmin."
        ),
    ]

    // MARK: - English string dictionary

    let enStrings: [String: String] = [
        // Tabs
        "tab.home":          "Home",
        "tab.pray":          "Pray",
        "tab.journal":       "Journal",
        "tab.scripture":     "Scripture",
        "tab.profile":       "Profile",

        // Greetings
        "greeting.morning":  "Good Morning",
        "greeting.afternoon":"Good Afternoon",
        "greeting.evening":  "Good Evening",

        // Home
        "home.verse_of_day":         "VERSE OF THE DAY",
        "home.read_more":            "Read more",
        "home.prayed_today":         "Prayed today",
        "home.day_streak":           "day streak 🔥",
        "home.prayer_awaits":        "Your prayer awaits",
        "home.stat.streak":          "Day Streak",
        "home.stat.mins":            "Mins Prayed",
        "home.stat.prayers":         "Prayers Said",
        "home.quick_prayer":         "QUICK PRAYER",
        "home.explore_prayers":      "Explore Prayers",
        "home.see_all":              "See All",
        "home.recent_reflections":   "Recent Reflections",
        "home.active_prayers":       "ACTIVE PRAYERS",
        "home.view_all_requests":    "View all %d requests",
        "home.begin_journey":        "Begin your journey",
        "home.journal_link":         "Open Journal",

        // Pray
        "pray.title":                "Prayers",
        "pray.library_count":        "%d prayers in your library",
        "pray.search":               "Search prayers...",
        "pray.all":                  "All",
        "pray.favorites":            "My Favorites",
        "pray.my_prayers":           "My Prayers",
        "pray.no_prayers":           "No prayers found",
        "pray.no_prayers_sub":       "Try a different search or category",
        "pray.complete":             "Complete & Save Prayer",
        "pray.saved":                "Saved!",
        "pray.add_title":            "Add New Prayer",
        "pray.edit_title":           "Edit Prayer",
        "pray.prayer_title":         "Prayer Title",
        "pray.prayer_body":          "Your prayer...",
        "pray.category":             "Category",
        "pray.save":                 "Save Prayer",
        "pray.cancel":               "Cancel",
        "pray.duration":             "Estimated Duration",
        "pray.minutes":              "%d minutes",

        // Scripture
        "scripture.title":           "Scripture",
        "scripture.subtitle":        "God's Word, always with you",
        "scripture.search":          "Search verses, books...",
        "scripture.today":           "TODAY'S VERSE",
        "scripture.tap_read":        "Tap to read more",
        "scripture.my_reflection":   "MY REFLECTION",
        "scripture.reflection_ph":   "What does this verse mean to you?",
        "scripture.related":         "RELATED VERSES",
        "scripture.saved":           "Saved",
        "scripture.save":            "Save",
        "scripture.share":           "Share",
        "scripture.no_saved":        "No Saved Verses",
        "scripture.no_saved_sub":    "Save verses to read them here",
        "scripture.no_found":        "No Verses Found",
        "scripture.no_found_sub":    "Try a different search",
        "scripture.all_verses":      "All Verses",
        "scripture.saved_verses":    "Saved Verses",

        // Journal
        "journal.title":             "Journal",
        "journal.subtitle":          "Your prayer life, in writing",
        "journal.reflections":       "Reflections",
        "journal.requests":          "Prayer Requests",
        "journal.reflection_title":  "Reflection Journal",
        "journal.entry_count":       "%d entries written",
        "journal.encourage":         "Keep pouring your heart out to God 🙏",
        "journal.mood_overview":     "MOOD OVERVIEW",
        "journal.begin_story":       "Begin Your Story",
        "journal.active_req":        "Active Requests",
        "journal.answered":          "Answered Prayers",
        "journal.mark_answered":     "Mark as Answered",
        "journal.no_requests":       "No Prayer Requests Yet",
        "journal.no_requests_sub":   "Tap + to add your first prayer request",
        "journal.how_feeling":       "How are you feeling?",
        "journal.writing_prompts":   "Writing Prompts",
        "journal.pour_heart":        "Pour your heart out...",
        "journal.gratitude_list":    "Gratitude List",
        "journal.add_item":          "Add item...",
        "journal.link_verse":        "Link a Verse",
        "journal.save_entry":        "Save Entry",
        "journal.new_entry":         "New Entry",
        "journal.new_request":       "New Prayer Request",
        "journal.request_title":     "Request Title",
        "journal.request_details":   "Details (optional)...",
        "journal.add_request":       "Add Request",
        "journal.no_entries":        "No Journal Entries",
        "journal.no_entries_sub":    "Start writing your first reflection",
        "journal.gratitude":         "Gratitude",
        "journal.answered_at":       "Answered",
        "journal.edit":              "Edit",
        "journal.entry_title":       "Entry title (optional)",
        "journal.prompt1":           "What are you grateful for today?",
        "journal.prompt2":           "Where did you see God's hand today?",
        "journal.prompt3":           "What is weighing on your heart right now?",
        "journal.prompt4":           "What would you like to say to God today?",
        "journal.prompt5":           "How has God answered a recent prayer?",
        "journal.prompt6":           "What scripture is speaking to you today?",
        "journal.prompt7":           "What fear do you want to surrender to God?",
        "journal.prompt8":           "Write a letter to God from your heart.",
        "journal.request_section":   "Prayer Request",
        "journal.request_placeholder": "What do you need prayer for?",
        "journal.details_section":   "Details (Optional)",
        "journal.add_request_btn":   "Add",
        "journal.request_verse":     "\"Do not be anxious about anything, but in every situation, by prayer and petition, present your requests to God.\" — Philippians 4:6",

        // Premium
        "premium.unlock":            "Unlock with Premium",
        "premium.grace_premium":     "Grace Premium",
        "premium.free_plan":         "Free Plan",
        "premium.unlock_grace":      "Unlock Grace Premium",
        "premium.banner_sub":        "All prayers, full journal, all themes · Free trial",

        // Profile
        "profile.my_journey":        "My Journey",
        "profile.free_plan":         "Free Plan",
        "profile.premium":           "Grace Premium",
        "profile.stat.streak":       "Day Streak",
        "profile.stat.mins":         "Mins Prayed",
        "profile.stat.prayers":      "Prayers Said",
        "profile.stat.entries":      "Journal Entries",
        "profile.stat.verses":       "Saved Verses",
        "profile.stat.answered":     "Answered Prayers",
        "profile.section.appearance":"Appearance",
        "profile.section.experience":"Prayer Experience",
        "profile.section.intentions":"My Intentions",
        "profile.section.language":  "Language",
        "profile.section.about":     "About",
        "profile.theme":             "App Theme",
        "profile.text_size":         "Prayer Text Size",
        "profile.reminders":         "Prayer Reminders",
        "profile.bg_sound":          "Background Sound",
        "profile.haptics":           "Haptic Feedback",
        "profile.night_mode":        "Auto Night Mode",
        "profile.about_grace":       "About Grace",
        "profile.version":           "Version 1.0",
        "profile.privacy":           "Privacy Policy",
        "profile.terms":             "Terms of Service",
        "profile.restart_onboarding":"Restart Onboarding",
        "profile.upgrade":           "Upgrade to Premium",
        "profile.verse":             "Be joyful in hope, patient in affliction, faithful in prayer. — Romans 12:12",
        "profile.your_name":         "Your name",

        // Paywall
        "paywall.subtitle":          "Your complete spiritual companion,\nunlocked and unlimited.",
        "paywall.feat1":             "Unlimited guided prayers",
        "paywall.feat2":             "Background sounds during prayer",
        "paywall.feat3":             "Daily streak tracking & milestones",
        "paywall.feat4":             "Create custom prayers",
        "paywall.feat5":             "Prayer requests & answered prayers",
        "paywall.feat6":             "Unlimited prayer reminders",
        "paywall.feat7":             "All themes & customization",
        "paywall.feat8":             "Full prayer journal with prompts",
        "paywall.load_error":        "Unable to load subscription options",
        "paywall.load_error_retry":  "Unable to load subscription options. Please try again.",
        "paywall.try_again":         "Try Again",
        "paywall.best_value":        "BEST VALUE",
        "paywall.start_trial":       "Start Free 7-Day Trial",
        "paywall.subscribe":         "Subscribe Now",
        "paywall.maybe_later":       "Maybe Later",
        "paywall.after_trial":       "%@ after trial • Cancel anytime",
        "paywall.restore":           "Restore Purchase",
        "paywall.terms":             "Terms of Use (EULA)",
        "paywall.privacy":           "Privacy Policy",
        "paywall.restore_error":     "Unable to restore purchases. Please try again.",
        "paywall.purchase_pending":  "Purchase is pending approval.",
        "paywall.purchase_failed":   "Purchase failed. Please try again.",
        "paywall.plan_monthly":      "Monthly",
        "paywall.plan_annual":       "Annual",
        "paywall.plan_lifetime":     "Lifetime",
        "paywall.per_month":         "/month",
        "paywall.per_year":          "/year",
        "paywall.once":              " once",
        "paywall.forever":           "Forever",

        // Reminders
        "reminder.title":            "Reminders",
        "reminder.subtitle":         "Never miss your time with God",
        "reminder.schedule":         "Your prayer schedule",
        "reminder.active":           "%d active reminder(s)",
        "reminder.none":             "No Reminders Set",
        "reminder.add_first":        "Add First Reminder",
        "reminder.new":              "New Reminder",
        "reminder.edit":             "Edit Reminder",
        "reminder.name":             "Reminder Name",
        "reminder.message":          "Message",
        "reminder.time":             "Time",
        "reminder.days":             "Days",
        "reminder.sound":            "Sound",
        "reminder.category":         "Category",
        "reminder.everyday":         "Everyday",
        "reminder.weekdays":         "Weekdays",
        "reminder.weekends":         "Weekends",
        "reminder.cancel":           "Cancel",
        "reminder.save":             "Save",
        "reminder.details":          "Reminder Details",
        "reminder.title_placeholder": "Title",
        "reminder.message_placeholder": "Message",
        "reminder.prayer_time":      "Prayer Time",
        "reminder.repeat":           "Repeat",

        // Onboarding
        "onboard.welcome":           "Welcome to Grace",
        "onboard.welcome_sub":       "Your daily companion for prayer, scripture, and reflection.",
        "onboard.pray_title":        "Pray with Purpose",
        "onboard.pray_sub":          "A library of guided prayers for every moment of your life — morning, evening, and everything in between.",
        "onboard.scripture_title":   "Rooted in Scripture",
        "onboard.scripture_sub":     "Dive into God's Word daily with curated verses, themes, and personal reflections.",
        "onboard.journal_title":     "Journal Your Journey",
        "onboard.journal_sub":       "Track your prayer life, moods, and answered prayers. See how God is working in your life.",
        "onboard.intentions_title":  "What brings you to Grace?",
        "onboard.intentions_sub":    "Choose what matters most to you. We'll personalize your experience.",
        "onboard.notify_title":      "Never Miss a Prayer",
        "onboard.notify_sub":        "Let Grace gently remind you to pray each day at the time that works best for you.",
        "onboard.notify_enable":     "Turn On & Get Started",
        "onboard.notify_skip":       "Not now",
        "onboard.continue":          "Continue",
        "onboard.begin":             "Begin My Journey",
        "onboard.select_all":        "Select all that apply",
        "onboard.page1_sub":         "Your companion for prayer,\nscripture, and spiritual growth",
        "onboard.stat1":             "Daily Prayers",
        "onboard.stat2":             "a day",
        "onboard.stat3":             "feel closer to God",
        "onboard.page2_title":       "Just 5 minutes a day\ncan change everything",
        "onboard.page2_sub":         "Research shows that a few minutes of daily prayer reduces anxiety, increases peace, and deepens your faith.",
        "onboard.page3_title":       "Everything you need\nto grow in faith",
        "onboard.page3_sub":         "Prayer, scripture, journaling, and more — all in one beautiful app.",
        "onboard.feat1_title":       "Guided Prayers",
        "onboard.feat1_desc":        "Scripture-based prayers for every season of life",
        "onboard.feat2_title":       "Prayer Journal",
        "onboard.feat2_desc":        "Record your thoughts, moods, and answered prayers",
        "onboard.feat3_title":       "Daily Scripture",
        "onboard.feat3_desc":        "A new verse each day to guide and inspire you",
        "onboard.feat4_title":       "Smart Reminders",
        "onboard.feat4_desc":        "Gentle nudges to keep you consistent",
        "onboard.feat5_title":       "Prayer Streaks",
        "onboard.feat5_desc":        "Track your progress and build lasting habits",
        "onboard.feat6_title":       "Prayer Requests",
        "onboard.feat6_desc":        "Keep track of what you're believing God for",
        "onboard.great_choices":     "Great choices — Grace will personalize your experience ✨",
        "onboard.name_title":        "What's your name?",
        "onboard.name_sub":          "We'll use this to personalize your experience",
        "onboard.name_placeholder":  "Enter your name",
        "onboard.welcome_name":      "Welcome",
        "onboard.notify_preview1":   "Start your day with 5 minutes in God's presence ✨",
        "onboard.notify_preview2":   "End your day with gratitude and prayer 🙏",

        // PrayerCategory localized names
        "cat.morning":       "Morning",
        "cat.evening":       "Evening",
        "cat.gratitude":     "Gratitude",
        "cat.healing":       "Healing",
        "cat.family":        "Family",
        "cat.guidance":      "Guidance",
        "cat.strength":      "Strength",
        "cat.peace":         "Peace",
        "cat.protection":    "Protection",
        "cat.forgiveness":   "Forgiveness",
        "cat.anxiety":       "Anxiety & Fear",
        "cat.relationship":  "Relationships",
        "cat.finances":      "Provision",
        "cat.nation":        "Nation & Leaders",
        "cat.children":      "Children",
        "cat.custom":        "My Prayers",

        // VerseTheme
        "theme.love":        "Love",
        "theme.faith":       "Faith",
        "theme.hope":        "Hope",
        "theme.peace":       "Peace",
        "theme.strength":    "Strength",
        "theme.guidance":    "Guidance",
        "theme.healing":     "Healing",
        "theme.gratitude":   "Gratitude",
        "theme.salvation":   "Salvation",
        "theme.prayer":      "Prayer",
        "theme.protection":  "Protection",
        "theme.wisdom":      "Wisdom",

        // PrayerMood
        "mood.joyful":       "Joyful",
        "mood.peaceful":     "Peaceful",
        "mood.hopeful":      "Hopeful",
        "mood.struggling":   "Struggling",
        "mood.grateful":     "Grateful",
        "mood.anxious":      "Anxious",
        "mood.thankful":     "Thankful",

        // PrayerIntention
        "intention.closerToGod": "Grow closer to God",
        "intention.healing":     "Seek healing",
        "intention.guidance":    "Find guidance",
        "intention.gratitude":   "Express gratitude",
        "intention.family":      "Pray for family",
        "intention.peace":       "Find inner peace",
        "intention.strength":    "Build strength",
        "intention.anxiety":     "Overcome anxiety",

        // Weekday short
        "day.sun.short": "Sun",
        "day.mon.short": "Mon",
        "day.tue.short": "Tue",
        "day.wed.short": "Wed",
        "day.thu.short": "Thu",
        "day.fri.short": "Fri",
        "day.sat.short": "Sat",
        // Weekday full
        "day.sun": "Sunday",
        "day.mon": "Monday",
        "day.tue": "Tuesday",
        "day.wed": "Wednesday",
        "day.thu": "Thursday",
        "day.fri": "Friday",
        "day.sat": "Saturday",

        // ReminderSound
        "sound.gentle":  "Gentle Chime",
        "sound.bells":   "Church Bells",
        "sound.nature":  "Morning Birds",
        "sound.silent":  "Silent",
        "sound.default": "Default",

        // BackgroundSound
        "bg.none":    "None",
        "bg.rain":    "Soft Rain",
        "bg.ambient": "Ambient Hum",
        "bg.nature":  "Nature",
        "bg.worship": "Worship Tones",
    ]

    // MARK: - Romanian string dictionary

    let roStrings: [String: String] = [
        // Tabs
        "tab.home":          "Acasă",
        "tab.pray":          "Rugăciune",
        "tab.journal":       "Jurnal",
        "tab.scripture":     "Scriptură",
        "tab.profile":       "Profil",

        // Greetings
        "greeting.morning":  "Bună Dimineața",
        "greeting.afternoon":"Bună Ziua",
        "greeting.evening":  "Bună Seara",

        // Home
        "home.verse_of_day":         "VERSETUL ZILEI",
        "home.read_more":            "Citește mai mult",
        "home.prayed_today":         "Am rugat astăzi",
        "home.day_streak":           "zile consecutive 🔥",
        "home.prayer_awaits":        "Rugăciunea te așteaptă",
        "home.stat.streak":          "Zile Consecutive",
        "home.stat.mins":            "Min. Rugăciune",
        "home.stat.prayers":         "Rugăciuni Spuse",
        "home.quick_prayer":         "RUGĂCIUNE RAPIDĂ",
        "home.explore_prayers":      "Explorează Rugăciunile",
        "home.see_all":              "Vezi Tot",
        "home.recent_reflections":   "Reflecții Recente",
        "home.active_prayers":       "CERERI ACTIVE",
        "home.view_all_requests":    "Vezi toate %d cereri",
        "home.begin_journey":        "Începe călătoria ta",
        "home.journal_link":         "Deschide Jurnalul",

        // Pray
        "pray.title":                "Rugăciuni",
        "pray.library_count":        "%d rugăciuni în biblioteca ta",
        "pray.search":               "Caută rugăciuni...",
        "pray.all":                  "Toate",
        "pray.favorites":            "Favoritele Mele",
        "pray.my_prayers":           "Rugăciunile Mele",
        "pray.no_prayers":           "Nu s-au găsit rugăciuni",
        "pray.no_prayers_sub":       "Încearcă o altă căutare sau categorie",
        "pray.complete":             "Completează și Salvează Rugăciunea",
        "pray.saved":                "Salvat!",
        "pray.add_title":            "Adaugă Rugăciune Nouă",
        "pray.edit_title":           "Editează Rugăciunea",
        "pray.prayer_title":         "Titlul Rugăciunii",
        "pray.prayer_body":          "Rugăciunea ta...",
        "pray.category":             "Categorie",
        "pray.save":                 "Salvează Rugăciunea",
        "pray.cancel":               "Anulează",
        "pray.duration":             "Durată Estimată",
        "pray.minutes":              "%d minute",

        // Scripture
        "scripture.title":           "Scriptură",
        "scripture.subtitle":        "Cuvântul lui Dumnezeu, mereu cu tine",
        "scripture.search":          "Caută versete, cărți...",
        "scripture.today":           "VERSETUL DE AZI",
        "scripture.tap_read":        "Atinge pentru a citi mai mult",
        "scripture.my_reflection":   "REFLECȚIA MEA",
        "scripture.reflection_ph":   "Ce înseamnă acest verset pentru tine?",
        "scripture.related":         "VERSETE CONEXE",
        "scripture.saved":           "Salvat",
        "scripture.save":            "Salvează",
        "scripture.share":           "Distribuie",
        "scripture.no_saved":        "Niciun Verset Salvat",
        "scripture.no_saved_sub":    "Salvează versete pentru a le citi aici",
        "scripture.no_found":        "Niciun Verset Găsit",
        "scripture.no_found_sub":    "Încearcă o altă căutare",
        "scripture.all_verses":      "Toate Versetele",
        "scripture.saved_verses":    "Versete Salvate",

        // Journal
        "journal.title":             "Jurnal",
        "journal.subtitle":          "Viața ta de rugăciune, în scris",
        "journal.reflections":       "Reflecții",
        "journal.requests":          "Cereri de Rugăciune",
        "journal.reflection_title":  "Jurnal de Reflecție",
        "journal.entry_count":       "%d intrări scrise",
        "journal.encourage":         "Continuă să îți verși inima înaintea lui Dumnezeu 🙏",
        "journal.mood_overview":     "STAREA DE SPIRIT",
        "journal.begin_story":       "Începe Povestea Ta",
        "journal.active_req":        "Cereri Active",
        "journal.answered":          "Rugăciuni Răspunse",
        "journal.mark_answered":     "Marchează ca Răspuns",
        "journal.no_requests":       "Nicio Cerere de Rugăciune Încă",
        "journal.no_requests_sub":   "Atinge + pentru a adăuga prima ta cerere",
        "journal.how_feeling":       "Cum te simți?",
        "journal.writing_prompts":   "Sugestii de Scriere",
        "journal.pour_heart":        "Varsă-ți inima...",
        "journal.gratitude_list":    "Lista Recunoștinței",
        "journal.add_item":          "Adaugă un element...",
        "journal.link_verse":        "Leagă un Verset",
        "journal.save_entry":        "Salvează Intrarea",
        "journal.new_entry":         "Intrare Nouă",
        "journal.new_request":       "Cerere Nouă de Rugăciune",
        "journal.request_title":     "Titlul Cererii",
        "journal.request_details":   "Detalii (opțional)...",
        "journal.add_request":       "Adaugă Cererea",
        "journal.no_entries":        "Nicio Intrare în Jurnal",
        "journal.no_entries_sub":    "Începe să scrii prima ta reflecție",
        "journal.gratitude":         "Recunoștință",
        "journal.answered_at":       "Răspuns",
        "journal.edit":              "Editează",
        "journal.entry_title":       "Titlul intrării (opțional)",
        "journal.prompt1":           "Pentru ce ești recunoscător azi?",
        "journal.prompt2":           "Unde ai văzut mâna lui Dumnezeu azi?",
        "journal.prompt3":           "Ce apasă pe inima ta chiar acum?",
        "journal.prompt4":           "Ce ai vrea să îi spui lui Dumnezeu azi?",
        "journal.prompt5":           "Cum a răspuns Dumnezeu la o rugăciune recentă?",
        "journal.prompt6":           "Ce scriptură îți vorbește azi?",
        "journal.prompt7":           "Ce teamă vrei să predai lui Dumnezeu?",
        "journal.prompt8":           "Scrie o scrisoare lui Dumnezeu din inimă.",
        "journal.request_section":   "Cerere de Rugăciune",
        "journal.request_placeholder": "Pentru ce ai nevoie de rugăciune?",
        "journal.details_section":   "Detalii (Opțional)",
        "journal.add_request_btn":   "Adaugă",
        "journal.request_verse":     "\"Nu vă îngrijorați de nimic; ci în orice lucru, aduceți cererile voastre la cunoștința lui Dumnezeu.\" — Filipeni 4:6",

        // Premium
        "premium.unlock":            "Deblochează cu Premium",
        "premium.grace_premium":     "Grace Premium",
        "premium.free_plan":         "Plan Gratuit",
        "premium.unlock_grace":      "Deblochează Grace Premium",
        "premium.banner_sub":        "Toate rugăciunile, jurnal complet, toate temele · Perioadă de probă",

        // Profile
        "profile.my_journey":        "Călătoria Mea",
        "profile.free_plan":         "Plan Gratuit",
        "profile.premium":           "Grace Premium",
        "profile.stat.streak":       "Zile Consecutive",
        "profile.stat.mins":         "Min. Rugăciune",
        "profile.stat.prayers":      "Rugăciuni Spuse",
        "profile.stat.entries":      "Intrări Jurnal",
        "profile.stat.verses":       "Versete Salvate",
        "profile.stat.answered":     "Rugăciuni Răspunse",
        "profile.section.appearance":"Aspect",
        "profile.section.experience":"Experiența Rugăciunii",
        "profile.section.intentions":"Intențiile Mele",
        "profile.section.language":  "Limbă",
        "profile.section.about":     "Despre",
        "profile.theme":             "Tema Aplicației",
        "profile.text_size":         "Dimensiunea Textului",
        "profile.reminders":         "Remindere de Rugăciune",
        "profile.bg_sound":          "Sunet de Fundal",
        "profile.haptics":           "Feedback Haptic",
        "profile.night_mode":        "Mod Noapte Auto",
        "profile.about_grace":       "Despre Grace",
        "profile.version":           "Versiunea 1.0",
        "profile.privacy":           "Politica de Confidențialitate",
        "profile.terms":             "Termeni și Condiții",
        "profile.restart_onboarding":"Reîncepere Introducere",
        "profile.upgrade":           "Upgrade la Premium",
        "profile.verse":             "Bucurați-vă în nădejde; fiți răbdători în necaz; stăruiți în rugăciune. — Romani 12:12",
        "profile.your_name":         "Numele tău",

        // Paywall
        "paywall.subtitle":          "Însoțitorul tău spiritual complet,\ndezvelit și nelimitat.",
        "paywall.feat1":             "Rugăciuni ghidate nelimitate",
        "paywall.feat2":             "Sunete de fundal în timpul rugăciunii",
        "paywall.feat3":             "Urmărire streak zilnic & jaloane",
        "paywall.feat4":             "Creează rugăciuni personalizate",
        "paywall.feat5":             "Cereri de rugăciune & răspunsuri",
        "paywall.feat6":             "Remindere de rugăciune nelimitate",
        "paywall.feat7":             "Toate temele & personalizarea",
        "paywall.feat8":             "Jurnal complet cu sugestii de scriere",
        "paywall.load_error":        "Nu se pot încărca opțiunile de abonament",
        "paywall.load_error_retry":  "Nu se pot încărca opțiunile de abonament. Încearcă din nou.",
        "paywall.try_again":         "Încearcă din Nou",
        "paywall.best_value":        "CEL MAI BUN",
        "paywall.start_trial":       "Începe Proba Gratuită de 7 Zile",
        "paywall.subscribe":         "Abonează-te Acum",
        "paywall.maybe_later":       "Poate Mai Târziu",
        "paywall.after_trial":       "%@ după perioadă de probă • Anulează oricând",
        "paywall.restore":           "Restaurează Achiziția",
        "paywall.terms":             "Termeni de Utilizare (EULA)",
        "paywall.privacy":           "Politica de Confidențialitate",
        "paywall.restore_error":     "Nu se pot restaura achizițiile. Încearcă din nou.",
        "paywall.purchase_pending":  "Achiziția este în așteptarea aprobării.",
        "paywall.purchase_failed":   "Achiziția a eșuat. Încearcă din nou.",
        "paywall.plan_monthly":      "Lunar",
        "paywall.plan_annual":       "Anual",
        "paywall.plan_lifetime":     "Pe Viață",
        "paywall.per_month":         "/lună",
        "paywall.per_year":          "/an",
        "paywall.once":              " o dată",
        "paywall.forever":           "Pentru Totdeauna",

        // Reminders
        "reminder.title":            "Remindere",
        "reminder.subtitle":         "Nu rata niciodată timpul cu Dumnezeu",
        "reminder.schedule":         "Programul tău de rugăciune",
        "reminder.active":           "%d reminder(e) active",
        "reminder.none":             "Niciun Reminder Setat",
        "reminder.add_first":        "Adaugă Primul Reminder",
        "reminder.new":              "Reminder Nou",
        "reminder.edit":             "Editează Reminder",
        "reminder.name":             "Numele Reminderului",
        "reminder.message":          "Mesaj",
        "reminder.time":             "Ora",
        "reminder.days":             "Zile",
        "reminder.sound":            "Sunet",
        "reminder.category":         "Categorie",
        "reminder.everyday":         "Zilnic",
        "reminder.weekdays":         "Zile Lucrătoare",
        "reminder.weekends":         "Weekend",
        "reminder.cancel":           "Anulează",
        "reminder.save":             "Salvează",
        "reminder.details":          "Detalii Reminder",
        "reminder.title_placeholder": "Titlu",
        "reminder.message_placeholder": "Mesaj",
        "reminder.prayer_time":      "Ora Rugăciunii",
        "reminder.repeat":           "Repetă",

        // Onboarding
        "onboard.welcome":           "Bun Venit la Grace",
        "onboard.welcome_sub":       "Însoțitorul tău zilnic pentru rugăciune, scriptură și reflecție.",
        "onboard.pray_title":        "Roagă-te cu Scop",
        "onboard.pray_sub":          "O bibliotecă de rugăciuni ghidate pentru fiecare moment al vieții tale — dimineața, seara și tot ce e între.",
        "onboard.scripture_title":   "Înrădăcinat în Scriptură",
        "onboard.scripture_sub":     "Intră zilnic în Cuvântul lui Dumnezeu cu versete selecționate, teme și reflecții personale.",
        "onboard.journal_title":     "Jurnalizează-ți Călătoria",
        "onboard.journal_sub":       "Urmărește-ți viața de rugăciune, stările de spirit și rugăciunile răspunse. Vezi cum lucrează Dumnezeu în viața ta.",
        "onboard.intentions_title":  "Ce te aduce la Grace?",
        "onboard.intentions_sub":    "Alege ce contează cel mai mult pentru tine. Vom personaliza experiența ta.",
        "onboard.notify_title":      "Nu Rata Nicio Rugăciune",
        "onboard.notify_sub":        "Lasă Grace să-ți amintească blând să te rogi în fiecare zi la ora care ți se potrivește cel mai bine.",
        "onboard.notify_enable":     "Activează și Începe",
        "onboard.notify_skip":       "Nu acum",
        "onboard.continue":          "Continuă",
        "onboard.begin":             "Începe Călătoria Mea",
        "onboard.select_all":        "Selectează tot ce se aplică",
        "onboard.page1_sub":         "Însoțitorul tău pentru rugăciune,\nscriptură și creștere spirituală",
        "onboard.stat1":             "Rugăciuni Zilnice",
        "onboard.stat2":             "pe zi",
        "onboard.stat3":             "se simt mai aproape de Dumnezeu",
        "onboard.page2_title":       "Doar 5 minute pe zi\npot schimba totul",
        "onboard.page2_sub":         "Studiile arată că câteva minute de rugăciune zilnică reduc anxietatea, sporesc pacea și aprofundează credința.",
        "onboard.page3_title":       "Tot ce ai nevoie\npentru a crește în credință",
        "onboard.page3_sub":         "Rugăciune, scriptură, jurnal și mai mult — totul într-o aplicație frumoasă.",
        "onboard.feat1_title":       "Rugăciuni Ghidate",
        "onboard.feat1_desc":        "Rugăciuni bazate pe Scriptură pentru fiecare anotimp al vieții",
        "onboard.feat2_title":       "Jurnal de Rugăciune",
        "onboard.feat2_desc":        "Înregistrează gândurile, stările și rugăciunile răspunse",
        "onboard.feat3_title":       "Scriptură Zilnică",
        "onboard.feat3_desc":        "Un verset nou în fiecare zi să te ghideze și inspire",
        "onboard.feat4_title":       "Remindere Inteligente",
        "onboard.feat4_desc":        "Îndemnuri blânde să rămâi consecvent",
        "onboard.feat5_title":       "Șiruri de Rugăciune",
        "onboard.feat5_desc":        "Urmărește progresul și construiește obiceiuri durabile",
        "onboard.feat6_title":       "Cereri de Rugăciune",
        "onboard.feat6_desc":        "Urmărește pentru ce crezi în Dumnezeu",
        "onboard.great_choices":     "Alegeri bune — Grace îți va personaliza experiența ✨",
        "onboard.name_title":        "Care este numele tău?",
        "onboard.name_sub":          "Vom folosi aceasta pentru a personaliza experiența ta",
        "onboard.name_placeholder":  "Introdu numele tău",
        "onboard.welcome_name":      "Bun venit",
        "onboard.notify_preview1":   "Începe ziua cu 5 minute în prezența lui Dumnezeu ✨",
        "onboard.notify_preview2":   "Încheie ziua cu recunoștință și rugăciune 🙏",

        // PrayerCategory
        "cat.morning":       "Dimineață",
        "cat.evening":       "Seară",
        "cat.gratitude":     "Recunoștință",
        "cat.healing":       "Vindecare",
        "cat.family":        "Familie",
        "cat.guidance":      "Îndrumare",
        "cat.strength":      "Putere",
        "cat.peace":         "Pace",
        "cat.protection":    "Protecție",
        "cat.forgiveness":   "Iertare",
        "cat.anxiety":       "Anxietate și Frică",
        "cat.relationship":  "Relații",
        "cat.finances":      "Provizii",
        "cat.nation":        "Națiune și Lideri",
        "cat.children":      "Copii",
        "cat.custom":        "Rugăciunile Mele",

        // VerseTheme
        "theme.love":        "Dragoste",
        "theme.faith":       "Credință",
        "theme.hope":        "Speranță",
        "theme.peace":       "Pace",
        "theme.strength":    "Putere",
        "theme.guidance":    "Îndrumare",
        "theme.healing":     "Vindecare",
        "theme.gratitude":   "Recunoștință",
        "theme.salvation":   "Mântuire",
        "theme.prayer":      "Rugăciune",
        "theme.protection":  "Protecție",
        "theme.wisdom":      "Înțelepciune",

        // PrayerMood
        "mood.joyful":       "Vesel",
        "mood.peaceful":     "Liniștit",
        "mood.hopeful":      "Plin de Speranță",
        "mood.struggling":   "Luptând",
        "mood.grateful":     "Recunoscător",
        "mood.anxious":      "Anxios",
        "mood.thankful":     "Mulțumitor",

        // PrayerIntention
        "intention.closerToGod": "Apropierea de Dumnezeu",
        "intention.healing":     "Căutarea vindecării",
        "intention.guidance":    "Găsirea îndrumării",
        "intention.gratitude":   "Exprimarea recunoștinței",
        "intention.family":      "Rugăciunea pentru familie",
        "intention.peace":       "Găsirea păcii interioare",
        "intention.strength":    "Construirea puterii",
        "intention.anxiety":     "Depășirea anxietății",

        // Weekday short
        "day.sun.short": "Dum",
        "day.mon.short": "Lun",
        "day.tue.short": "Mar",
        "day.wed.short": "Mie",
        "day.thu.short": "Joi",
        "day.fri.short": "Vin",
        "day.sat.short": "Sâm",
        // Weekday full
        "day.sun": "Duminică",
        "day.mon": "Luni",
        "day.tue": "Marți",
        "day.wed": "Miercuri",
        "day.thu": "Joi",
        "day.fri": "Vineri",
        "day.sat": "Sâmbătă",

        // ReminderSound
        "sound.gentle":  "Clopoțel Blând",
        "sound.bells":   "Clopote de Biserică",
        "sound.nature":  "Păsări de Dimineață",
        "sound.silent":  "Silențios",
        "sound.default": "Implicit",

        // BackgroundSound
        "bg.none":    "Niciunul",
        "bg.rain":    "Ploaie Ușoară",
        "bg.ambient": "Zgomot Ambiental",
        "bg.nature":  "Natură",
        "bg.worship": "Tonuri de Închinare",
    ]
}
