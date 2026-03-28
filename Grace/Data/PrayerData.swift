import Foundation

// MARK: - Built-in Prayer Content

struct PrayerData {

    static let allPrayers: [Prayer] = [

        // MARK: Morning
        Prayer(title: "Morning Surrender",
               body: "Lord, as I open my eyes to this new day, I surrender it entirely to You. You have given me the gift of this morning — let me not take it lightly.\n\nFill my heart with Your peace that surpasses all understanding. Guide my steps, my words, and my thoughts. Let every action I take today bring glory to Your name.\n\nRemove from me all worry, all fear, and all distraction. Replace them with a spirit of purpose, joy, and unwavering trust in Your perfect plan.\n\nThank You, Lord, for this day. I choose You above all else.\n\nIn Jesus' name, Amen.",
               category: .morning, duration: 4),

        Prayer(title: "Dawn of Grace",
               body: "Gracious Father, Your mercies are new every morning — and I receive them with a grateful heart.\n\nAs the light of this day fills the sky, let the light of Your presence fill my soul. I bring before You everything that lies ahead: my meetings, my conversations, my challenges, and my joys.\n\nBe my guide and my compass. Let Your Spirit go before me and prepare the way. Give me wisdom to make good decisions, courage to stand for what is right, and humility to serve those around me.\n\nI am Yours, Lord. Use me today.\n\nAmen.",
               category: .morning, duration: 3),

        Prayer(title: "Prayer of the New Day",
               body: "Heavenly Father, thank You for the miracle of a new beginning.\n\nI come before You this morning with an open heart. I release yesterday — its failures, its pain, its unfinished business — into Your hands. Today is new. Your grace covers all.\n\nHelp me to walk closely with You through each moment. When I feel tired, be my strength. When I feel lost, be my direction. When I feel unloved, remind me of Your everlasting love.\n\nI place this day in Your hands. May it be fruitful, meaningful, and pleasing to You.\n\nIn Your holy name, Amen.",
               category: .morning, duration: 4),

        // MARK: Evening
        Prayer(title: "Evening Reflection",
               body: "Lord, as this day comes to a close, I bring it all before You.\n\nThank You for every moment — the ones that made me smile, and even the ones that made me stronger. Thank You for Your unseen hand guiding me through each hour.\n\nForgive me for the ways I fell short today. For the words said in haste, for the moments I chose self over service, for the times I forgot to lean on You.\n\nAs I lay down to rest, let Your peace wash over me. Still my mind. Quiet the noise. Hold me through the night, just as You have held me through every night before.\n\nGood night, Lord. I am safe in Your arms.\n\nAmen.",
               category: .evening, duration: 4),

        Prayer(title: "Night Peace",
               body: "Father, thank You for bringing me safely to the close of this day.\n\nI give You my burdens — every worry I've been carrying, every anxious thought that has followed me. I cast them at Your feet now, knowing You care for me deeply.\n\nWatch over my loved ones through the night. Keep them safe, keep them held in Your love. Let tomorrow bring fresh grace and new opportunities to serve You.\n\nI close my eyes in trust. You never sleep, and so I can rest fully knowing You are watching.\n\nSweet rest in You, Lord.\n\nAmen.",
               category: .evening, duration: 3),

        Prayer(title: "Sunset Gratitude",
               body: "Lord, as the sun sets on another day, I pause to thank You.\n\nThank You for the victories, large and small. Thank You for the lessons learned, even through difficulty. Thank You for Your constant presence that never left me for even a moment.\n\nI release the stress of this day. I release the things I cannot control. I release the mistakes I made, knowing Your grace is greater.\n\nAs darkness falls, let Your light fill my heart. Restore my soul as I sleep. Prepare me for the gift of tomorrow.\n\nI rest in You, my ever-present help.\n\nAmen.",
               category: .evening, duration: 3),

        // MARK: Gratitude
        Prayer(title: "A Heart Full of Thanks",
               body: "Father, I come before You not with requests today, but simply with a heart overflowing with gratitude.\n\nThank You for life itself — for breath in my lungs and a beating heart. Thank You for people who love me and whom I get to love in return.\n\nThank You for the ordinary moments: morning coffee, warm sunlight, laughter, a kind word from a stranger. All of it is Your gift.\n\nThank You for trials that shaped me and storms that deepened my faith. You have been faithful in every season, and I trust You will be faithful in every season still to come.\n\nYou are a good, good Father.\n\nAmen.",
               category: .gratitude, duration: 3),

        Prayer(title: "Gratitude for God's Faithfulness",
               body: "Lord, when I look back at my life — even just at this past week — I am undone by Your faithfulness.\n\nEvery time I thought I couldn't go on, You provided a way. Every time I felt alone, You were there. Every time I doubted, Your Word held firm.\n\nI don't deserve Your goodness, but You give it freely, lavishly, extravagantly. How great is Your love!\n\nLet gratitude be the constant posture of my heart. Let praise be on my lips even when circumstances are hard, because You are worthy regardless.\n\nThank You, thank You, thank You, Lord.\n\nAmen.",
               category: .gratitude, duration: 3),

        Prayer(title: "Counting My Blessings",
               body: "Gracious God, today I choose to count my blessings instead of my burdens.\n\nI see Your provision in the food on my table, the roof over my head, the clothes on my back. I see Your love in every relationship that enriches my life.\n\nI see Your beauty in creation — in the changing seasons, in the stars at night, in the sound of rain. I see Your hand in answered prayers, in divine appointments, in second chances I didn't deserve.\n\nWhen I take inventory of my life, gratitude is the only reasonable response. You have been so good to me.\n\nMay my life be a living offering of thanks to You.\n\nAmen.",
               category: .gratitude, duration: 4),

        // MARK: Healing
        Prayer(title: "Prayer for Physical Healing",
               body: "Lord, You are the God who heals. By Your stripes, we are healed — and I stand on that truth today.\n\nI bring this body before You, knowing that You created it and You know it intimately. I ask for Your healing touch — not just in the places I can see, but in every hidden part.\n\nGive wisdom to those who care for me. Let medicine and treatment work in harmony with Your purposes. And where medicine cannot reach, let Your miraculous power move freely.\n\nI trust You with this, Lord. Whether healing comes swiftly or gradually, I choose to trust Your timing and Your goodness.\n\nYou are my healer.\n\nAmen.",
               category: .healing, duration: 4),

        Prayer(title: "Prayer for Emotional Healing",
               body: "Father, there are places in my heart that still carry old wounds. Hurts I haven't fully named, grief I haven't fully processed, scars that still ache.\n\nI bring them to You now. You are the Healer of broken hearts. You bind up every wound. You see every tear I've ever cried — and You have kept every one.\n\nDo Your deep healing work within me, Lord. Untangle the knots of pain. Replace bitterness with compassion. Replace shame with Your love.\n\nI don't want to carry this anymore. I release it into Your hands.\n\nMake me whole again, Lord.\n\nAmen.",
               category: .healing, duration: 4),

        Prayer(title: "Restoration Prayer",
               body: "Heavenly Father, I come asking for restoration.\n\nRestore my body where it is weak or broken. Restore my mind where it is tired or troubled. Restore my spirit where it is wounded or weary.\n\nYou are the God who makes all things new. You take what is broken and create something beautiful. You redeem what was lost and restore what was stolen.\n\nI believe in Your power to heal completely — body, mind, and soul. I receive Your healing touch today and trust that You are working even when I cannot see it.\n\nThank You for being my Healer and my Restorer.\n\nAmen.",
               category: .healing, duration: 3),

        // MARK: Family
        Prayer(title: "Prayer for My Family",
               body: "Lord, I lift up the people I love most in this world — my family.\n\nProtect them today wherever they are. Keep them safe from harm, from temptation, and from fear. Surround them with Your angels.\n\nBless our relationships. Where there is distance, bring closeness. Where there is hurt, bring healing. Where there are words left unsaid, give us the courage to say them.\n\nLet our home be a place of peace, of laughter, of honest love — a place where Your presence is felt by everyone who enters.\n\nBind us together, Lord. Let no force divide what You have knit together.\n\nAmen.",
               category: .family, duration: 4),

        Prayer(title: "Blessing Over My Household",
               body: "Father, I ask Your blessing over every person under this roof.\n\nMay our home be a sanctuary — a place of refuge from the storms of life. Fill it with joy, with patience, with understanding, and with unconditional love.\n\nHelp us to be quick to listen, slow to anger, and generous with grace. When conflict arises, give us the wisdom to work through it with humility and love.\n\nLet our family be a reflection of Your love to the world around us. Make us a light on a hill that cannot be hidden.\n\nThank You for the gift of family.\n\nAmen.",
               category: .family, duration: 3),

        Prayer(title: "Unity in Family",
               body: "Lord, You designed family to be a place of belonging and unconditional love.\n\nI pray for unity among us. Where there has been division, bring reconciliation. Where there has been misunderstanding, bring clarity. Where there has been pain, bring healing.\n\nTeach us to bear with one another in love, to forgive quickly, and to celebrate each other's victories. Help us to see each family member through Your eyes — as precious, valued, and deeply loved.\n\nKnit our hearts together in a bond that cannot be broken.\n\nAmen.",
               category: .family, duration: 3),

        // MARK: Guidance
        Prayer(title: "Lord, Show Me the Way",
               body: "Father, I confess that I don't always know the right path to take.\n\nThere are decisions before me that feel too big for my own wisdom. I can see so little — but You see everything. You see the end from the beginning. You know what lies around every corner.\n\nI don't want to rush ahead of You. I don't want to miss what You have for me by taking the easy road.\n\nSo I wait on You, Lord. Speak clearly. Give me a spirit of discernment. Quiet the noise of opinion and expectation so I can hear Your voice.\n\nLead me, Lord. I will follow.\n\nAmen.",
               category: .guidance, duration: 4),

        Prayer(title: "Prayer for a Major Decision",
               body: "God, I am standing at a crossroads and I need Your wisdom.\n\nI lay this decision before You completely — my desires, my fears, my hopes, and my confusion. I don't trust my own instincts right now, so I lean entirely on Yours.\n\nGive me clarity where there is fog. Give me peace that confirms the right path. Close doors that are not for me, even if they look attractive. Open doors I wouldn't think to knock on.\n\nI trust that You have a plan. I trust that Your plan is better than mine.\n\nGuide me, Lord. I am listening.\n\nAmen.",
               category: .guidance, duration: 3),

        Prayer(title: "Divine Direction",
               body: "Heavenly Father, Your Word says You will instruct me and teach me in the way I should go.\n\nI need that instruction today. I need divine direction for the choices ahead of me. My understanding is limited, but Your wisdom is infinite.\n\nHelp me to trust You with my whole heart and not lean on my own understanding. In all my ways, I acknowledge You, knowing You will make my paths straight.\n\nGive me ears to hear Your voice and a heart willing to obey, even when the path You show me isn't what I expected.\n\nI surrender my plans to You, Lord. Lead me.\n\nAmen.",
               category: .guidance, duration: 4),

        // MARK: Strength
        Prayer(title: "When I Am Weary",
               body: "Lord, I am tired. Bone-deep, soul-tired.\n\nI come to You not with polished words but with honesty: I don't know how much more I have in me. The weight feels heavy today.\n\nBut Your Word says those who hope in You will renew their strength. They will soar. They will run and not grow weary.\n\nSo I come to You as I am — empty — and ask You to fill me. Not with striving or effort, but with Your supernatural strength that flows when mine runs out.\n\nBe my strength, Lord. I need You today more than ever.\n\nAmen.",
               category: .strength, duration: 3),

        Prayer(title: "Renewed Strength",
               body: "Heavenly Father, my strength is failing but Yours never does.\n\nWhen I am weak, You are strong. When I cannot go on, You carry me. When the mountain seems too high, You move it or give me the power to climb it.\n\nI exchange my weakness for Your might. I trade my exhaustion for Your endurance. I release my burdens into Your capable hands.\n\nRenew my strength, Lord. Fill me with Your power. Help me to press on, knowing that Your grace is sufficient for me and Your power is made perfect in my weakness.\n\nWith You, I can do all things.\n\nAmen.",
               category: .strength, duration: 3),

        Prayer(title: "Courage for Today",
               body: "Lord, I need courage today.\n\nCourage to face what frightens me. Courage to stand firm when pressures come. Courage to do what's right even when it's hard.\n\nYour Word tells me to be strong and courageous, not to be afraid or discouraged, for You are with me wherever I go. That promise is my anchor today.\n\nStrengthen my resolve. Fortify my spirit. Give me the boldness that comes only from knowing You walk beside me.\n\nI will not be shaken, for You are my strength and my shield.\n\nAmen.",
               category: .strength, duration: 3),

        // MARK: Peace
        Prayer(title: "Prayer for Inner Peace",
               body: "Lord Jesus, You said, 'Peace I leave with you; My peace I give to you.' Today, I receive that gift.\n\nThe world around me is noisy. My mind sometimes races. Anxiety creeps in at the edges of my day. But You are my peace — not a feeling that comes and goes, but a Person who is always present.\n\nCalm the storm inside me. Still the anxious thoughts. Replace restlessness with rest, chaos with calm, fear with faith.\n\nAnchor my heart to You, Lord. Let Your peace be like a warm fire within me — steady, constant, comforting.\n\nThank You for giving me what the world cannot.\n\nAmen.",
               category: .peace, duration: 4),

        Prayer(title: "Still My Soul",
               body: "Father, still my soul before You.\n\nThe noise of this world is deafening. The demands are endless. The chaos feels overwhelming. But in Your presence, there is perfect peace.\n\nQuiet the voices that compete for my attention. Silence the worries that steal my rest. Settle the turmoil that disrupts my joy.\n\nLet me find my center in You. Let me rest in the knowledge that You are in control, You are working all things for good, and nothing can separate me from Your love.\n\nBe still, my soul. The Lord is on my side.\n\nAmen.",
               category: .peace, duration: 3),

        Prayer(title: "Peace That Surpasses Understanding",
               body: "Lord, I need peace that doesn't make sense given my circumstances.\n\nPeace that surpasses all understanding. Peace that guards my heart and mind even when everything around me is uncertain.\n\nI bring You my worries, my fears, my what-ifs. I lay them at Your feet and ask You to replace them with Your supernatural peace.\n\nHelp me to fix my thoughts on You — on what is true, noble, right, pure, lovely, and admirable. As I do, let Your peace rule in my heart.\n\nYou are my peace, Lord. You are my calm in every storm.\n\nAmen.",
               category: .peace, duration: 4),

        // MARK: Protection
        Prayer(title: "Shield of Protection",
               body: "Heavenly Father, You are my refuge and my fortress. In You, I trust.\n\nToday I pray Your covering over my life. Guard my mind from darkness and deception. Protect my heart from bitterness and despair. Keep my family safe from harm seen and unseen.\n\nI claim Psalm 91 over my life: No disaster will come near my dwelling. Your angels have charge over me to guard me in all my ways.\n\nThank You, Lord, that I live under the shadow of the Almighty — the safest place in the universe.\n\nAmen.",
               category: .protection, duration: 3),

        Prayer(title: "Guardian of My Soul",
               body: "Lord, You are my protector and my defender.\n\nI ask for Your protection over every area of my life today. Protect my going out and my coming in. Protect my relationships from division and my mind from lies.\n\nSurround me with Your angels. Cover me with Your presence. Let no weapon formed against me prosper, and let every tongue that rises against me be proven wrong.\n\nI walk in confidence knowing that You are my shield and my strong tower. In You, I am safe.\n\nThank You for Your faithful protection.\n\nAmen.",
               category: .protection, duration: 3),

        Prayer(title: "Spiritual Armor",
               body: "Father, I put on the full armor of God today.\n\nI secure the belt of truth around my waist. I put on the breastplate of righteousness to guard my heart. I strap on shoes of peace to guide my steps.\n\nI take up the shield of faith to extinguish every flaming arrow of the enemy. I place the helmet of salvation on my head and take the sword of the Spirit in my hand.\n\nProtect me, Lord, from every spiritual attack. Keep me alert and watchful. Help me to stand firm in You.\n\nI am more than a conqueror through Christ who strengthens me.\n\nAmen.",
               category: .protection, duration: 4),

        // MARK: Forgiveness
        Prayer(title: "Prayer for Forgiveness",
               body: "Father, I come humbly before You today.\n\nI have not always been who You've called me to be. I have sinned in thought, word, and deed. I have fallen short of Your glory — and I know it.\n\nBut Your Word is clear: if I confess, You are faithful and just to forgive. You are not a God who holds grudges. You are a Father who runs to meet me on the road.\n\nI receive Your forgiveness today. Not because I've earned it — I haven't — but because of the cross, where every debt was paid.\n\nHelp me also to forgive others, Lord, as freely as You have forgiven me.\n\nThank You for grace that covers all.\n\nAmen.",
               category: .forgiveness, duration: 4),

        Prayer(title: "Release from Guilt",
               body: "Lord, I come carrying guilt and shame that I was never meant to bear.\n\nYou have already forgiven me, yet I struggle to forgive myself. I replay my mistakes. I rehearse my failures. I wonder if I can ever truly be clean.\n\nBut Your Word says there is now no condemnation for those in Christ Jesus. You have removed my sins as far as the east is from the west. You remember them no more.\n\nHelp me to receive that truth. Help me to let go of what You have already released. Free me from the prison of my own guilt.\n\nI am forgiven. I am free. I am Yours.\n\nAmen.",
               category: .forgiveness, duration: 4),

        Prayer(title: "Forgiving Others",
               body: "Father, You have called me to forgive as I have been forgiven.\n\nBut I confess it's hard. The hurt runs deep. The betrayal still stings. Part of me wants to hold on to the offense.\n\nYet I know that unforgiveness only hurts me. It's a poison I drink hoping someone else will suffer. I don't want to live in that bondage anymore.\n\nSo I choose to forgive, Lord. Not because they deserve it, but because You have shown me what true forgiveness looks like. I release them from the debt they owe me.\n\nHeal my heart as I forgive. Set me free as I let go.\n\nThank You for Your grace that makes forgiveness possible.\n\nAmen.",
               category: .forgiveness, duration: 4),

        // MARK: Anxiety
        Prayer(title: "When Anxiety Overwhelms",
               body: "Lord, right now my heart is racing and my mind will not be still.\n\nI am afraid. I am anxious. I know Your Word says not to worry — and yet here I am, struggling with exactly that.\n\nI don't come to You pretending to be fine. I come as I am.\n\nTake this weight from me, Lord. You are big enough to hold everything I am feeling right now. Breathe Your peace into this moment. Remind me that You are in control — that not one thing happening in my life has surprised You.\n\nI give this anxiety to You. I exchange my fear for Your faith.\n\nYou are enough. You are with me.\n\nAmen.",
               category: .anxiety, duration: 4),

        Prayer(title: "Casting My Cares",
               body: "Father, Your Word tells me to cast all my cares on You because You care for me.\n\nSo here they are, Lord. Every worry, every fear, every anxious thought. I lay them at Your feet and refuse to pick them back up.\n\nYou know what I need before I ask. You see what I cannot see. You are working even when I cannot perceive it.\n\nHelp me to trust You more. Help me to release my grip on the things I cannot control and place my confidence in the One who controls all things.\n\nYou care for me. You've got this. I can rest.\n\nAmen.",
               category: .anxiety, duration: 3),

        Prayer(title: "Freedom from Fear",
               body: "Lord, fear is trying to take hold of my heart, but I refuse to let it win.\n\nYou have not given me a spirit of fear, but of power, love, and a sound mind. I claim that promise today.\n\nI reject every fearful thought that doesn't come from You. I replace anxiety with trust, worry with worship, and fear with faith.\n\nYour perfect love casts out all fear. Surround me with that love right now. Hold me close. Remind me that I am safe in Your hands.\n\nI will fear no evil, for You are with me.\n\nAmen.",
               category: .anxiety, duration: 3),

        // MARK: Relationships
        Prayer(title: "Prayer for Relationships",
               body: "Lord, You are a God of connection. You placed us in community because You knew we were not meant to walk alone.\n\nI pray for my relationships today. For the deep friendships, the complicated ones, and the ones still forming. Give me the grace to be a good friend — patient, kind, honest, loyal.\n\nFor relationships that are hurting: bring healing and reconciliation where it's possible. Give me wisdom to know when to speak and when to listen.\n\nHelp me to love people the way You love me — unconditionally, consistently, even when it's costly.\n\nMake me someone who adds life to the people around me.\n\nAmen.",
               category: .relationship, duration: 3),

        Prayer(title: "Healing Broken Relationships",
               body: "Father, there are relationships in my life that are fractured, and it breaks my heart.\n\nWhere there is distance, bring closeness. Where there are walls, give courage to tear them down. Where there are misunderstandings, bring clarity and truth.\n\nI cannot fix these relationships in my own strength. I need Your supernatural healing. Soften hard hearts, including my own. Create opportunities for reconciliation.\n\nGive me the humility to apologize when I'm wrong and the grace to forgive when I'm hurt. Help me to be a peacemaker, a bridge-builder, an agent of Your love.\n\nRestore what has been broken, Lord.\n\nAmen.",
               category: .relationship, duration: 4),

        Prayer(title: "Wisdom in Relationships",
               body: "Lord, I need Your wisdom in how I relate to others.\n\nShow me who needs my time and attention. Give me discernment to recognize healthy relationships and the courage to set boundaries where needed.\n\nHelp me to be a listener more than a talker, a supporter more than a critic, an encourager more than a judge. Teach me to love with Your love — the kind that covers a multitude of sins.\n\nLet every relationship I invest in be pleasing to You and beneficial to both parties. Guide me in building connections that honor You.\n\nThank You for the gift of relationship.\n\nAmen.",
               category: .relationship, duration: 3),

        // MARK: Provision
        Prayer(title: "Prayer for Provision",
               body: "Father, You are Jehovah Jireh — the God who provides.\n\nI bring my financial needs before You today, trusting that You see them and You care. You know what I need before I ask, and You have promised to supply all my needs according to Your riches in glory.\n\nGive me wisdom to steward what You've given me. Help me to be generous, grateful, and content. When resources feel scarce, remind me that You own the cattle on a thousand hills.\n\nI will not worry about tomorrow, for You are already there. I trust You to provide.\n\nYou are faithful, Lord. You always have been.\n\nAmen.",
               category: .finances, duration: 4),

        Prayer(title: "Financial Breakthrough",
               body: "Lord, I am facing financial pressure and I need a breakthrough.\n\nYou are not limited by my circumstances. You can make a way where there seems to be no way. You can open doors that no one can shut.\n\nI ask for wisdom in my decisions, favor in my opportunities, and blessing over my work. Let me honor You with my finances, trusting that when I put You first, everything else falls into place.\n\nI reject the spirit of fear and anxiety over money. I choose faith. I choose to believe that You will take care of me.\n\nYou are my provider, Lord.\n\nAmen.",
               category: .finances, duration: 3),

        Prayer(title: "Contentment and Gratitude",
               body: "Father, teach me to be content in whatever circumstances I find myself.\n\nWhether I have plenty or little, help me to trust that You are enough. You satisfy the deepest longings of my heart in ways money never could.\n\nProtect me from the love of money and the comparison trap. Help me to use what I have for Your kingdom and Your glory. Make me generous with what You've given me.\n\nI am rich in the ways that truly matter — I have You, I have salvation, I have eternal life. Everything else is temporary.\n\nThank You for providing everything I truly need.\n\nAmen.",
               category: .finances, duration: 4),

        // MARK: Nation
        Prayer(title: "Prayer for Our Nation",
               body: "Father, I lift up our nation before Your throne today.\n\nIn a world of division, bring unity. In a culture of noise, speak truth that rises above. Give wisdom to our leaders that surpasses human understanding. Let justice roll like a river and righteousness like a never-failing stream.\n\nProtect the most vulnerable. Give voice to the voiceless. Heal what has been broken by hatred, greed, and fear.\n\nRevive us, O God. Let a generation rise that hungers for You, that walks in humility, that pursues justice and loves mercy.\n\nMay Your kingdom come and Your will be done — in our nation as it is in heaven.\n\nAmen.",
               category: .nation, duration: 4),

        Prayer(title: "Blessing Over Our Leaders",
               body: "Heavenly Father, I pray for those in positions of leadership in our nation.\n\nGive them wisdom beyond their years and experience. Grant them clarity of mind, purity of heart, and courage to do what is right even when it's unpopular.\n\nProtect them from corruption and deception. Surround them with wise counselors who fear You and speak truth. Help them to lead with integrity, humility, and compassion.\n\nMay they recognize that all authority comes from You and that they will answer to You for how they steward it.\n\nLet Your will be done through them, Lord.\n\nAmen.",
               category: .nation, duration: 3),

        Prayer(title: "National Healing",
               body: "Lord, our nation is hurting and divided. We need Your healing touch.\n\nHeal the wounds of our past. Bridge the divides of our present. Unite us around what is true, noble, right, and just.\n\nRaise up voices of reason and reconciliation. Silence voices of hatred and division. Let love overcome fear, and truth overcome lies.\n\nBring revival to our land, Lord. Let it start with me. Let it start in the Church. Let it spread like wildfire until every corner of this nation is touched by Your glory.\n\nHeal our land, O God. We cry out to You.\n\nAmen.",
               category: .nation, duration: 4),

        // MARK: Children
        Prayer(title: "Prayer for My Children",
               body: "Lord, I hold these precious ones before You with hands wide open.\n\nThey are not mine — they are Yours, entrusted to my care for a season. You love them even more than I do, as impossible as that seems.\n\nProtect them in ways I cannot. Guard their hearts from the wounds that can shape a life wrongly. Fill them with curiosity, with kindness, with courage to be exactly who You made them to be.\n\nGive me wisdom as their parent. Help me model faith that is real, not just religious. Help me speak life over them every single day.\n\nGrow them into people who love You and love others deeply.\n\nAmen.",
               category: .children, duration: 4),

        Prayer(title: "Protection Over Children",
               body: "Father, I ask Your protection over every child — mine and those around the world.\n\nGuard their innocence. Protect them from harm, abuse, and exploitation. Surround them with people who will nurture them, not hurt them.\n\nGive them strong foundations to build their lives upon. Let them know they are loved, valued, and created with purpose. Shield them from lies about their identity and worth.\n\nRaise them up to be world-changers, Lord. Let them know You from a young age and never depart from that knowledge.\n\nThey are the future, Lord. Bless them abundantly.\n\nAmen.",
               category: .children, duration: 3),

        Prayer(title: "Wisdom for Parenting",
               body: "Lord, parenting is the hardest and most important thing I will ever do.\n\nI need Your wisdom every single day. Show me how to discipline with love, how to correct with grace, how to guide without controlling.\n\nHelp me to see each child as You see them — uniquely created with gifts and purposes only they can fulfill. Give me patience when I'm tired and perspective when I'm frustrated.\n\nLet my home be a place where children feel safe to be themselves, to make mistakes, to ask questions, to grow at their own pace.\n\nTeach me to point them to You in everything.\n\nAmen.",
               category: .children, duration: 4),
    ]

    static var featuredPrayers: [Prayer] {
        Array(allPrayers.prefix(6))
    }

    static func prayers(for category: PrayerCategory) -> [Prayer] {
        allPrayers.filter { $0.category == category }
    }
}
