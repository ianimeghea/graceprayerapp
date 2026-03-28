import Foundation

// MARK: - Bible Verse Data

struct BibleData {

    static let dailyVerses: [BibleVerse] = [
        BibleVerse(reference: "John 3:16", text: "For God so loved the world that he gave his one and only Son, that whoever believes in him shall not perish but have eternal life.", book: "John", chapter: 3, verse: 16, theme: .salvation),
        BibleVerse(reference: "Jeremiah 29:11", text: "\"For I know the plans I have for you,\" declares the Lord, \"plans to prosper you and not to harm you, plans to give you hope and a future.\"", book: "Jeremiah", chapter: 29, verse: 11, theme: .hope),
        BibleVerse(reference: "Philippians 4:13", text: "I can do all this through him who gives me strength.", book: "Philippians", chapter: 4, verse: 13, theme: .strength),
        BibleVerse(reference: "Psalm 23:1", text: "The Lord is my shepherd, I lack nothing. He makes me lie down in green pastures, he leads me beside quiet waters, he refreshes my soul.", book: "Psalm", chapter: 23, verse: 1, theme: .peace),
        BibleVerse(reference: "Romans 8:28", text: "And we know that in all things God works for the good of those who love him, who have been called according to his purpose.", book: "Romans", chapter: 8, verse: 28, theme: .faith),
        BibleVerse(reference: "Isaiah 40:31", text: "But those who hope in the Lord will renew their strength. They will soar on wings like eagles; they will run and not grow weary, they will walk and not be faint.", book: "Isaiah", chapter: 40, verse: 31, theme: .strength),
        BibleVerse(reference: "Proverbs 3:5–6", text: "Trust in the Lord with all your heart and lean not on your own understanding; in all your ways submit to him, and he will make your paths straight.", book: "Proverbs", chapter: 3, verse: 5, theme: .guidance),
        BibleVerse(reference: "Matthew 11:28", text: "Come to me, all you who are weary and burdened, and I will give you rest.", book: "Matthew", chapter: 11, verse: 28, theme: .peace),
        BibleVerse(reference: "Psalm 46:1", text: "God is our refuge and strength, an ever-present help in trouble.", book: "Psalm", chapter: 46, verse: 1, theme: .protection),
        BibleVerse(reference: "Romans 15:13", text: "May the God of hope fill you with all joy and peace as you trust in him, so that you may overflow with hope by the power of the Holy Spirit.", book: "Romans", chapter: 15, verse: 13, theme: .hope),
        BibleVerse(reference: "Philippians 4:6–7", text: "Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God. And the peace of God, which transcends all understanding, will guard your hearts and your minds in Christ Jesus.", book: "Philippians", chapter: 4, verse: 6, theme: .prayer),
        BibleVerse(reference: "Joshua 1:9", text: "Have I not commanded you? Be strong and courageous. Do not be afraid; do not be discouraged, for the Lord your God will be with you wherever you go.", book: "Joshua", chapter: 1, verse: 9, theme: .strength),
        BibleVerse(reference: "1 Corinthians 13:4–5", text: "Love is patient, love is kind. It does not envy, it does not boast, it is not proud. It does not dishonor others, it is not self-seeking, it is not easily angered, it keeps no record of wrongs.", book: "1 Corinthians", chapter: 13, verse: 4, theme: .love),
        BibleVerse(reference: "Psalm 28:7", text: "The Lord is my strength and my shield; my heart trusts in him, and he helps me. My heart leaps for joy, and with my song I praise him.", book: "Psalm", chapter: 28, verse: 7, theme: .faith),
        BibleVerse(reference: "Isaiah 41:10", text: "So do not fear, for I am with you; do not be dismayed, for I am your God. I will strengthen you and help you; I will uphold you with my righteous right hand.", book: "Isaiah", chapter: 41, verse: 10, theme: .protection),
        BibleVerse(reference: "James 1:5", text: "If any of you lacks wisdom, you should ask God, who gives generously to all without finding fault, and it will be given to you.", book: "James", chapter: 1, verse: 5, theme: .wisdom),
        BibleVerse(reference: "Psalm 119:105", text: "Your word is a lamp for my feet, a light on my path.", book: "Psalm", chapter: 119, verse: 105, theme: .guidance),
        BibleVerse(reference: "Romans 12:12", text: "Be joyful in hope, patient in affliction, faithful in prayer.", book: "Romans", chapter: 12, verse: 12, theme: .prayer),
        BibleVerse(reference: "2 Timothy 1:7", text: "For the Spirit God gave us does not make us timid, but gives us power, love and self-discipline.", book: "2 Timothy", chapter: 1, verse: 7, theme: .strength),
        BibleVerse(reference: "Lamentations 3:22–23", text: "Because of the Lord's great love we are not consumed, for his compassions never fail. They are new every morning; great is your faithfulness.", book: "Lamentations", chapter: 3, verse: 22, theme: .love),
        BibleVerse(reference: "Psalm 34:18", text: "The Lord is close to the brokenhearted and saves those who are crushed in spirit.", book: "Psalm", chapter: 34, verse: 18, theme: .healing),
        BibleVerse(reference: "Matthew 6:33", text: "But seek first his kingdom and his righteousness, and all these things will be given to you as well.", book: "Matthew", chapter: 6, verse: 33, theme: .faith),
        BibleVerse(reference: "Galatians 6:9", text: "Let us not become weary in doing good, for at the proper time we will reap a harvest if we do not give up.", book: "Galatians", chapter: 6, verse: 9, theme: .hope),
        BibleVerse(reference: "1 John 4:19", text: "We love because he first loved us.", book: "1 John", chapter: 4, verse: 19, theme: .love),
        BibleVerse(reference: "Psalm 16:8", text: "I keep my eyes always on the Lord. With him at my right hand, I will not be shaken.", book: "Psalm", chapter: 16, verse: 8, theme: .faith),
        BibleVerse(reference: "John 14:27", text: "Peace I leave with you; my peace I give you. I do not give to you as the world gives. Do not let your hearts be troubled and do not be afraid.", book: "John", chapter: 14, verse: 27, theme: .peace),
        BibleVerse(reference: "1 Peter 5:7", text: "Cast all your anxiety on him because he cares for you.", book: "1 Peter", chapter: 5, verse: 7, theme: .prayer),
        BibleVerse(reference: "Psalm 91:1–2", text: "Whoever dwells in the shelter of the Most High will rest in the shadow of the Almighty. I will say of the Lord, 'He is my refuge and my fortress, my God, in whom I trust.'", book: "Psalm", chapter: 91, verse: 1, theme: .protection),
        BibleVerse(reference: "Hebrews 11:1", text: "Now faith is confidence in what we hope for and assurance about what we do not see.", book: "Hebrews", chapter: 11, verse: 1, theme: .faith),
        BibleVerse(reference: "Psalm 37:4", text: "Take delight in the Lord, and he will give you the desires of your heart.", book: "Psalm", chapter: 37, verse: 4, theme: .gratitude),
        BibleVerse(reference: "Romans 8:38–39", text: "For I am convinced that neither death nor life, neither angels nor demons, neither the present nor the future, nor any powers, neither height nor depth, nor anything else in all creation, will be able to separate us from the love of God that is in Christ Jesus our Lord.", book: "Romans", chapter: 8, verse: 38, theme: .love),
    ]

    static var todayVerse: BibleVerse {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return dailyVerses[(dayOfYear - 1) % dailyVerses.count]
    }
}

