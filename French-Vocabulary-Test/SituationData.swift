import Foundation

struct SituationScenario: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let introduction: String
    let steps: [SituationStep]

    var promptCount: Int { steps.reduce(0) { $0 + $1.prompts.count } }
}

struct SituationStep: Identifiable {
    let title: String
    let guide: String
    let prompts: [SituationPrompt]

    var id: String { title }
}

struct SituationPrompt: Identifiable {
    let id: String
    let questionFrench: String
    let questionEnglish: String
    let cueEnglish: String
    let answerFrench: String
    let alternatives: [String]
}

enum SituationData {
    static let all: [SituationScenario] = [hotel, restaurant, hostingGuests, cafePatisserie]

    private static let hostingGuests = SituationScenario(
        id: "hosting-guests",
        title: "Hosting Guests",
        subtitle: "Invite, welcome, serve, and say goodbye",
        icon: "house.fill",
        introduction: "Practice hosting friends or family from the invitation to saying goodbye. Listen to each line and type your response as the host.",
        steps: [
            SituationStep(title: "Inviting them", guide: "Invite one friend informally, or use vous for a group.", prompts: [
                turn("host-free", "Tu es libre samedi soir ?", "Ask if they are free Saturday evening.", "Tu es libre samedi soir ?"),
                turn("host-dinner", "Je peux venir dîner ?", "Invite them to dinner at your place.", "Je t'invite à dîner chez moi."),
                turn("host-group", "On a hâte de venir !", "For a group, invite everyone to dinner.", "Je vous invite à dîner."),
                turn("host-time", "À quelle heure ?", "Tell them to come around 7 p.m.", "Viens vers 19 heures."),
                turn("host-bring", "Je peux apporter quelque chose ?", "Say they need bring nothing, just themselves.", "Non, rien, juste toi !")
            ]),
            SituationStep(title: "Greeting at the door", guide: "Welcome guests warmly and ask how they found the trip.", prompts: [
                turn("host-greeting", "Salut, ça va ?", "Say hello and tell them to come in.", "Salut ! Entre, entre !"),
                turn("host-group-entry", "Bonsoir !", "Welcome a group.", "Entrez !"),
                turn("host-happy", "Bonjour !", "Say you are happy to see them.", "Je suis content de te voir !"),
                turn("host-found", "C'est joli chez toi !", "Ask whether they found the place easily.", "Tu as trouvé facilement ?")
            ]),
            SituationStep(title: "Coats and settling in", guide: "Take their coat, offer the living room, and react to a gift.", prompts: [
                turn("host-coat", "Bonjour, je suis là.", "Ask whether you can take their coat.", "Je prends ton manteau ?"),
                turn("host-shoes", "Il fait bon ici.", "Tell them they can leave their shoes here.", "Tu peux laisser tes chaussures ici."),
                turn("host-comfort", "Merci pour l'accueil !", "Tell them to make themselves at home.", "Fais comme chez toi !"),
                turn("host-gift", "C'est pour toi.", "React politely to a gift.", "Oh, merci, il ne fallait pas !"),
                turn("host-tour", "C'est quoi cette pièce ?", "Offer to show them around.", "Je te fais visiter ?")
            ]),
            SituationStep(title: "Drinks and the apéro", guide: "Offer drinks and snacks before dinner.", prompts: [
                turn("host-drink", "Qu'est-ce que tu veux boire ?", "Ask what they would like to drink.", "Qu'est-ce que tu veux boire ?"),
                turn("host-options", "Je peux avoir autre chose ?", "Offer wine, beer, and juice.", "J'ai du vin, de la bière, des jus."),
                turn("host-help", "Où puis-je m'asseoir ?", "Tell everyone to get comfortable and help themselves.", "Installez-vous, servez-vous !"),
                turn("host-cheers", "Santé !", "Toast by saying cheers.", "Santé !")
            ]),
            SituationStep(title: "Dinner", guide: "Call guests to the table and serve the meal.", prompts: [
                turn("host-table", "C'est prêt ?", "Say dinner is ready.", "À table !"),
                turn("host-seat", "Où est ma place ?", "Tell one guest to sit there.", "Assieds-toi là."),
                turn("host-group-seat", "On peut s'asseoir ?", "Tell a group to sit down.", "Asseyez-vous."),
                turn("host-bon-appetit", "Bon appétit !", "Wish everyone a good meal.", "Bon appétit !"),
                turn("host-more", "Tu en veux encore ?", "Offer the guest more food.", "Tu en veux encore ?")
            ]),
            SituationStep(title: "Making conversation", guide: "Keep dinner conversation moving and react warmly.", prompts: [
                turn("host-news", "Alors ?", "Ask what's new.", "Quoi de neuf ?"),
                turn("host-family", "Comment va votre famille ?", "Ask how their family is.", "Comment va ta famille ?"),
                turn("host-work", "Tu as vu le match ?", "Ask whether work is going well.", "Et le travail, ça se passe bien ?"),
                turn("host-holidays", "Vous avez des projets ?", "Ask about plans for the holidays.", "Vous avez des projets pour les vacances ?"),
                turn("host-repeat", "Je ne comprends pas.", "Ask them to repeat more slowly.", "Tu peux répéter plus lentement, s'il te plaît?")
            ]),
            SituationStep(title: "Dessert and coffee", guide: "Offer dessert, coffee, tea, or a digestif.", prompts: [
                turn("host-dessert", "Qui veut du dessert ?", "Ask who wants dessert.", "Qui veut du dessert ?"),
                turn("host-coffee", "Un café ou un thé ?", "Offer coffee or tea.", "Un café ? Un thé ?"),
                turn("host-digestif", "Un digestif ?", "Offer a little after-dinner drink.", "Un petit digestif ?"),
                turn("host-cheese", "On passe au fromage ?", "Ask whether you should move on to the cheese.", "On passe au fromage ?")
            ]),
            SituationStep(title: "Saying goodbye", guide: "Thank the guests and wish them a safe trip home.", prompts: [
                turn("host-going", "Il est tard, on va y aller.", "Say they should stay a little longer.", "Déjà ? Restez encore un peu !"),
                turn("host-thanks", "Merci pour cette super soirée !", "Thank them for coming.", "Merci d'être venus !"),
                turn("host-home", "On rentre maintenant.", "Wish them a safe trip home.", "Rentrez bien !"),
                turn("host-message", "Bonne nuit !", "Tell them to send a message when they arrive.", "Envoie-moi un message quand tu es arrivé."),
                turn("host-again", "À bientôt !", "Suggest seeing them again soon.", "On se refait ça bientôt !")
            ]),
            SituationStep(title: "Guests staying over", guide: "Show them to their room and take care of practical details.", prompts: [
                turn("host-room", "Où est ma chambre ?", "Show them their room.", "Voici ta chambre."),
                turn("host-towels", "Où sont les serviettes ?", "Tell them where the towels are.", "Les serviettes sont dans la salle de bain."),
                turn("host-wifi", "Quel est le code wifi ?", "Tell them the Wi-Fi password is on the fridge.", "Le code wifi est sur le frigo."),
                turn("host-breakfast", "J'ai bien dormi.", "In the morning, say breakfast is ready.", "Le petit-déjeuner est prêt !")
            ])
        ]
    )

    private static let cafePatisserie = SituationScenario(
        id: "cafe-patisserie",
        title: "Café & Pâtisserie",
        subtitle: "Enter, order pastries or coffee, pay, and leave",
        icon: "cup.and.saucer.fill",
        introduction: "Practice a complete bakery or café exchange, from greeting the staff to saying goodbye.",
        steps: [
            SituationStep(title: "Walking in", guide: "Greet the person behind the counter and wait until they serve you.", prompts: [
                turn("cafe-hello", "Bonjour monsieur !", "Say hello to the staff.", "Bonjour !"),
                turn("cafe-listen", "Monsieur ? Je vous écoute.", "Say that you are ready to order.", "Je voudrais quelque chose, s'il vous plaît.")
            ]),
            SituationStep(title: "Looking and asking", guide: "Ask about a pastry, flavor, recommendation, allergy, or price.", prompts: [
                turn("cafe-what", "Qu'est-ce que c'est, ça ?", "Ask what an item is.", "Qu'est-ce que c'est, ça ?"),
                turn("cafe-flavor", "C'est au chocolat.", "Ask what flavor it is.", "C'est quoi, le parfum ?"),
                turn("cafe-recommend", "C'est la spécialité de la maison.", "Ask what they recommend.", "Qu'est-ce que vous me conseillez ?"),
                turn("cafe-nuts", "Il y a des noix dedans ?", "Ask whether a pastry contains nuts.", "Il y a des noix dedans ?"),
                turn("cafe-price", "C'est combien ?", "Ask how much it costs.", "C'est combien ?")
            ]),
            SituationStep(title: "Ordering", guide: "Order bread or pastries politely and answer follow-up questions.", prompts: [
                turn("cafe-croissants", "Avec ceci ?", "Order a croissant and two pain au chocolat.", "Je voudrais un croissant et deux pains au chocolat, s'il vous plaît."),
                turn("cafe-baguette", "Bien cuite ou pas trop cuite ?", "Ask for a baguette.", "Une baguette, s'il vous plaît."),
                turn("cafe-point", "Vous voulez celui-ci ?", "Point to that one.", "Celle-là."),
                turn("cafe-tart", "Une part ou une boîte ?", "Ask for a slice of tart.", "Une part de tarte, s'il vous plaît."),
                turn("cafe-macarons", "Une boîte de six ?", "Ask for a box of six macarons.", "Une boîte de six macarons, s'il vous plaît."),
                turn("cafe-all", "Avec ceci ?", "Answer that that's everything.", "Ce sera tout, merci."),
                turn("cafe-bag", "Vous voulez un sac ?", "Decline or accept a bag.", "Non merci.")
            ]),
            SituationStep(title: "Ordering coffee", guide: "Choose the type of coffee and possible extras.", prompts: [
                turn("cafe-coffee", "Qu'est-ce que je vous sers ?", "Order a coffee.", "Un café, s'il vous plaît."),
                turn("cafe-creme", "Sur place ou à emporter ?", "Order a café crème.", "Un café crème, s'il vous plaît."),
                turn("cafe-milk", "Avec du lait ?", "Ask for milk.", "Avec du lait, s'il vous plaît."),
                turn("cafe-sugar", "Avec ceci ?", "Say no sugar.", "Sans sucre."),
                turn("cafe-water", "Vous désirez autre chose ?", "Ask for a glass of water.", "Un verre d'eau, s'il vous plaît.")
            ]),
            SituationStep(title: "For here or to go", guide: "Choose whether to drink or eat on the premises.", prompts: [
                turn("cafe-place", "Sur place ou à emporter ?", "Say you will stay.", "Sur place."),
                turn("cafe-takeaway", "Sur place ou à emporter ?", "Say you will take it to go.", "À emporter.")
            ]),
            SituationStep(title: "Paying", guide: "Ask to pay and respond to the staff.", prompts: [
                turn("cafe-total", "Ça fera huit euros cinquante.", "Ask whether you can pay by card.", "Je peux payer par carte ?"),
                turn("cafe-card", "La carte, c'est à partir de dix euros.", "Say you will pay in cash.", "En espèces."),
                turn("cafe-contactless", "Vous voulez payer ?", "Ask whether contactless works.", "Sans contact, ça marche ?"),
                turn("cafe-ticket", "Vous voulez le ticket ?", "Say yes to the receipt.", "Oui, merci.")
            ]),
            SituationStep(title: "Leaving", guide: "Thank the staff and respond to their greeting.", prompts: [
                turn("cafe-goodbye", "Merci, bonne journée !", "Thank them and say goodbye.", "Merci, vous aussi ! Au revoir !"),
                turn("cafe-evening", "Merci, bonne soirée !", "Respond to a good evening.", "Merci, bonne soirée à vous aussi.")
            ])
        ]
    )

    private static let hotel = SituationScenario(
        id: "hotel",
        title: "Hotel",
        subtitle: "Check in, ask for help, and check out",
        icon: "building.2.fill",
        introduction: "Follow your hotel stay from the front desk to saying goodbye. Listen to the French, read the situation cue, and type what you would say.",
        steps: [
            SituationStep(title: "Arriving at the front desk", guide: "Greet the receptionist, then explain whether you have a booking.", prompts: [
                turn("hotel-greeting", "Bonjour monsieur, je peux vous aider ?", "Say good evening.", "Bonsoir."),
                turn("hotel-reservation", "Vous avez une réservation ?", "Yes, I have a reservation under the name [name].", "Oui, j'ai une réservation au nom de [name]."),
                turn("hotel-no-reservation", "Bonsoir, vous avez réservé ?", "You didn't book. Ask if they have a room for tonight.", "Vous avez une chambre pour ce soir ?"),
                turn("hotel-nights", "Pour combien de nuits ?", "For three nights.", "Pour trois nuits."),
                turn("hotel-people", "Pour combien de personnes ?", "For two people.", "Pour deux personnes.")
            ]),
            SituationStep(title: "Checking in", guide: "Hand over your documents and confirm the room and floor.", prompts: [
                turn("hotel-passport", "Votre passeport, s'il vous plaît.", "Here you go.", "Voilà."),
                turn("hotel-card", "Et une carte bancaire pour la garantie.", "Of course, here's my card.", "Bien sûr, voici ma carte."),
                turn("hotel-floor", "Vous êtes dans la chambre 312, au troisième étage.", "Thank you.", "Merci.")
            ]),
            SituationStep(title: "Questions at check-in", guide: "Ask about breakfast, Wi-Fi, checkout, and practical details.", prompts: [
                turn("hotel-breakfast-time", "Vous avez une question sur le petit-déjeuner ?", "Ask what time breakfast is served.", "Le petit-déjeuner est servi à quelle heure ?"),
                turn("hotel-breakfast-included", "Vous avez une question sur le petit-déjeuner ?", "Ask whether breakfast is included.", "Le petit-déjeuner est compris ?"),
                turn("hotel-wifi", "Vous avez des questions sur les services de l'hôtel ?", "Ask what the Wi-Fi password is.", "Quel est le code wifi ?"),
                turn("hotel-checkout-time", "Vous avez des questions sur le départ ?", "Ask what time checkout is.", "Le départ est à quelle heure ?"),
                turn("hotel-elevator", "Vous cherchez quelque chose ?", "Ask where the elevator is.", "Où est l'ascenseur ?"),
                turn("hotel-parking", "Vous avez besoin d'autre chose ?", "Ask if there is parking.", "Il y a un parking ?"),
                turn("hotel-luggage", "Vous pouvez monter mes bagages ?", "Ask if they can bring your luggage up.", "Vous pouvez monter mes bagages ?")
            ]),
            SituationStep(title: "Problems with the room", guide: "Politely explain a problem to the front desk.", prompts: [
                turn("hotel-air-conditioning", "Quel est le problème dans votre chambre ?", "The air conditioning doesn't work.", "La climatisation ne marche pas."),
                turn("hotel-heating", "Quel est le problème dans votre chambre ?", "The heating doesn't work.", "Le chauffage ne marche pas."),
                turn("hotel-hot-water", "Quel est le problème dans votre chambre ?", "There isn't any hot water.", "Il n'y a pas d'eau chaude."),
                turn("hotel-key-card", "Quel est le problème dans votre chambre ?", "The key card doesn't work.", "La carte ne marche pas."),
                turn("hotel-noisy", "Quel est le problème dans votre chambre ?", "The room is too noisy.", "La chambre est trop bruyante."),
                turn("hotel-change-room", "Quel est le problème dans votre chambre ?", "Ask if you can change rooms.", "Est-ce que je peux changer de chambre ?"),
                turn("hotel-towels", "Quel est le problème dans votre chambre ?", "There are towels missing.", "Il manque des serviettes.")
            ]),
            SituationStep(title: "Requests during your stay", guide: "Ask for an extra item or a service in a polite way.", prompts: [
                turn("hotel-extra-towels", "Vous avez besoin de quelque chose ?", "Could I have extra towels?", "Est-ce que je pourrais avoir des serviettes supplémentaires ?"),
                turn("hotel-pillow", "Vous avez besoin de quelque chose ?", "One more pillow, please.", "Un oreiller de plus, s'il vous plaît."),
                turn("hotel-wakeup", "Vous avez besoin de quelque chose ?", "Can you give me a wake-up call at 7?", "Vous pouvez me réveiller à 7 heures ?"),
                turn("hotel-no-cleaning", "Vous avez besoin de quelque chose ?", "No housekeeping today, thanks.", "Pas de ménage aujourd'hui, merci."),
                turn("hotel-laundry", "Vous avez besoin de quelque chose ?", "Ask if there is a laundry service.", "Il y a un service de blanchisserie ?"),
                turn("hotel-gym", "Vous avez besoin de quelque chose ?", "Ask where the gym is.", "Où est la salle de sport ?")
            ]),
            SituationStep(title: "Asking for help and directions", guide: "Get a taxi, a recommendation, or directions around town.", prompts: [
                turn("hotel-taxi", "Je peux vous aider à vous déplacer ?", "Can you call me a taxi?", "Vous pouvez m'appeler un taxi ?"),
                turn("hotel-restaurant", "Je peux vous aider à trouver un restaurant ?", "Can you recommend a good restaurant nearby?", "Vous me conseillez un bon restaurant près d'ici ?"),
                turn("hotel-book-table", "Je peux vous aider à organiser votre soirée ?", "Can you book a table for us?", "Vous pouvez réserver une table pour nous ?"),
                turn("hotel-directions", "Vous cherchez votre chemin ?", "Ask how to get to the train station.", "Comment je vais à la gare ?"),
                turn("hotel-walk", "Vous cherchez votre chemin ?", "Ask if it's far on foot.", "C'est loin à pied ?"),
                turn("hotel-metro", "Vous cherchez votre chemin ?", "Ask where the nearest metro station is.", "Où est la station de métro la plus proche ?"),
                turn("hotel-map", "Vous cherchez votre chemin ?", "Ask if they have a city map.", "Vous avez un plan de la ville ?")
            ]),
            SituationStep(title: "Checking out", guide: "Settle your bill, confirm the charges, and ask about your luggage.", prompts: [
                turn("hotel-checkout", "Bonjour, je voudrais régler ma note. Chambre 312.", "Hello, I'd like to settle my bill. Room 312.", "Bonjour, je voudrais régler ma note. Chambre 312."),
                turn("hotel-minibar", "Vous avez pris quelque chose dans le minibar ?", "No, nothing.", "Non, rien."),
                turn("hotel-all-good", "Tout s'est bien passé ?", "Yes, very well, thank you.", "Oui, très bien, merci."),
                turn("hotel-invoice", "Je vous envoie la facture par e-mail ?", "Yes, please.", "Oui, s'il vous plaît."),
                turn("hotel-same-card", "Vous payez avec la même carte ?", "Yes, with the same card.", "Oui, avec la même carte.")
            ]),
            SituationStep(title: "Leaving", guide: "Ask about your luggage if needed, then thank the receptionist and say goodbye.", prompts: [
                turn("hotel-luggage-until-four", "Je peux laisser mes bagages jusqu'à 16 heures ?", "Can I leave my luggage until 4 p.m.?", "Je peux laisser mes bagages jusqu'à 16 heures ?"),
                turn("hotel-goodbye", "Merci et bon voyage !", "Thank you, goodbye!", "Merci, au revoir !")
            ])
        ]
    )

    private static let restaurant = SituationScenario(
        id: "restaurant",
        title: "Restaurant",
        subtitle: "Get a table, order, and pay",
        icon: "fork.knife",
        introduction: "Practice a restaurant visit in order, from walking in to paying. Listen to the server, read your reply cue, and type your response in French.",
        steps: [
            SituationStep(title: "Walking in", guide: "Greet the server and say whether you have a reservation.", prompts: [
                turn("restaurant-greeting", "Bonsoir !", "Good evening!", "Bonsoir !"),
                turn("restaurant-reservation", "Vous avez réservé ?", "Yes, I have a reservation under the name [name].", "Oui, j'ai une réservation au nom de [name]."),
                turn("restaurant-table", "On peut vous installer ?", "Ask if they have a table for two.", "Vous avez une table pour deux ?"),
                turn("restaurant-people", "Combien de personnes ?", "Two people.", "Deux personnes."),
                turn("restaurant-terrace", "À l'intérieur ou en terrasse ?", "Inside, please.", "À l'intérieur, s'il vous plaît."),
                turn("restaurant-wait", "Il faut attendre une dizaine de minutes.", "Okay, no problem.", "D'accord, pas de problème.")
            ]),
            SituationStep(title: "Sitting down and getting the menu", guide: "Take the menu and ask for help if you need it.", prompts: [
                turn("restaurant-menu", "Voici la carte.", "Thanks.", "Merci."),
                turn("restaurant-english-menu", "Vous avez besoin d'aide avec la carte ?", "Ask if they have an English menu.", "Vous avez une carte en anglais ?"),
                turn("restaurant-what-is-this", "Vous avez une question sur la carte ?", "Ask what an item on the menu is.", "Qu'est-ce que c'est, le… ?")
            ]),
            SituationStep(title: "Drinks", guide: "Order drinks, including water or wine.", prompts: [
                turn("restaurant-aperitif", "Vous désirez un apéritif ?", "Can I get something to drink?", "Je peux avoir quelque chose à boire ?"),
                turn("restaurant-water", "Qu'est-ce que vous désirez boire ?", "A carafe of water, please.", "Une carafe d'eau, s'il vous plaît."),
                turn("restaurant-wine", "Vous voulez du vin ?", "A glass of red wine.", "Un verre de vin rouge."),
                turn("restaurant-beer", "Vous voulez une bière ?", "A draft beer.", "Une bière pression."),
                turn("restaurant-still-sparkling", "Plate ou gazeuse ?", "Still, please.", "Plate, s'il vous plaît.")
            ]),
            SituationStep(title: "Ordering", guide: "Order a dish, ask for a recommendation, and mention special requests.", prompts: [
                turn("restaurant-ready", "Vous avez choisi ?", "Not yet, a few more minutes, please.", "Pas encore, encore quelques minutes, s'il vous plaît."),
                turn("restaurant-recommend", "Vous voulez une recommandation ?", "What do you recommend?", "Qu'est-ce que vous me conseillez ?"),
                turn("restaurant-order-main", "Et pour le plat principal ?", "I'll have the steak-frites.", "Je vais prendre le steak-frites."),
                turn("restaurant-companion", "Et pour votre femme ?", "For my wife, the salmon, please.", "Et pour ma femme, le saumon, s'il vous plaît."),
                turn("restaurant-menu-deal", "Vous prenez la formule ?", "We'll take the starter and main course.", "On va prendre la formule entrée-plat."),
                turn("restaurant-meat", "Quelle cuisson ?", "Medium, please.", "À point, s'il vous plaît."),
                turn("restaurant-side", "Avec ça, frites ou salade ?", "With fries, please.", "Avec des frites, s'il vous plaît."),
                turn("restaurant-allergy", "Vous avez une demande spéciale ?", "I'm allergic to nuts.", "Je suis allergique aux noix."),
                turn("restaurant-no-sauce", "Vous voulez de la sauce ?", "No sauce, please.", "Sans sauce, s'il vous plaît."),
                turn("restaurant-spicy", "C'est épicé ?", "Ask if it's spicy.", "C'est épicé ?")
            ]),
            SituationStep(title: "The food arrives", guide: "Respond to the server and get their attention politely if you need something.", prompts: [
                turn("restaurant-enjoy", "Bon appétit !", "Thank you!", "Merci !"),
                turn("restaurant-excusez", "Vous avez besoin de quelque chose ?", "Excuse me!", "Excusez-moi !"),
                turn("restaurant-bread", "Vous voulez encore du pain ?", "More bread, please.", "Encore du pain, s'il vous plaît."),
                turn("restaurant-no-cutlery", "Vous avez tout ce qu'il vous faut ?", "I don't have a knife or fork.", "Je n'ai pas de couteau ni de fourchette.")
            ]),
            SituationStep(title: "Checking in on you", guide: "Tell the server how everything is going.", prompts: [
                turn("restaurant-everything-good", "Ça se passe bien ? Tout va bien ?", "Yes, very good, thanks. It's delicious!", "Oui, très bien, merci. C'est délicieux !"),
                turn("restaurant-finished", "Vous avez terminé ?", "Yes, thank you. It was excellent.", "Oui, merci. C'était excellent.")
            ]),
            SituationStep(title: "Dessert and coffee", guide: "Choose dessert, coffee, or politely decline.", prompts: [
                turn("restaurant-dessert", "Vous prenez un dessert ?", "Yes, I'll have the crème brûlée.", "Oui, je vais prendre la crème brûlée."),
                turn("restaurant-dessert-choice", "Vous voulez choisir un dessert ?", "What desserts do you have?", "Qu'est-ce que vous avez comme desserts ?"),
                turn("restaurant-coffee", "Vous voulez un café ?", "No thanks, just a coffee.", "Non merci, juste un café."),
                turn("restaurant-later", "Vous voulez autre chose ?", "No thanks, that'll be all.", "Non merci, ça ira.")
            ]),
            SituationStep(title: "Asking for the check", guide: "In France, ask for the check when you're ready; it won't usually arrive automatically.", prompts: [
                turn("restaurant-check", "Vous voulez autre chose ?", "The check, please.", "L'addition, s'il vous plaît.")
            ]),
            SituationStep(title: "Paying", guide: "Say how you'd like to pay and respond to the card machine prompts.", prompts: [
                turn("restaurant-payment", "Vous payez comment ? Par carte ?", "By card, please.", "Par carte, s'il vous plaît."),
                turn("restaurant-cash", "Vous payez par carte ?", "In cash.", "En espèces."),
                turn("restaurant-separate", "Vous payez ensemble ?", "Can we pay separately?", "On peut payer séparément ?"),
                turn("restaurant-contactless", "Vous pouvez insérer votre carte.", "Contactless.", "Sans contact."),
                turn("restaurant-ticket", "Vous voulez le ticket ?", "Yes, please.", "Oui, merci.")
            ]),
            SituationStep(title: "Leaving", guide: "Thank the server and say goodbye.", prompts: [
                turn("restaurant-goodbye", "Merci, bonne soirée !", "Thank you, you too. Goodbye!", "Merci, à vous aussi ! Au revoir !"),
                turn("restaurant-delicious", "Vous avez aimé ?", "Thanks, it was really good!", "Merci, c'était très bon !")
            ])
        ]
    )

    private static func turn(
        _ id: String,
        _ questionFrench: String,
        _ cueEnglish: String,
        _ answerFrench: String,
        alternatives: [String] = []
    ) -> SituationPrompt {
        SituationPrompt(
            id: id,
            questionFrench: questionFrench,
            questionEnglish: englishQuestion(questionFrench),
            cueEnglish: cueEnglish,
            answerFrench: answerFrench,
            alternatives: alternatives
        )
    }

    private static func englishQuestion(_ french: String) -> String {
        switch french {
        case "Bonjour monsieur, je peux vous aider ?": "Good morning/hello sir, can I help you?"
        case "Vous avez une réservation ?": "Do you have a reservation?"
        case "Bonsoir, vous avez réservé ?": "Good evening, have you made a reservation?"
        case "Pour combien de nuits ?": "For how many nights?"
        case "Pour combien de personnes ?": "For how many people?"
        case "Votre passeport, s'il vous plaît.": "Your passport, please."
        case "Et une carte bancaire pour la garantie.": "And a bank card for the guarantee."
        case "Vous êtes dans la chambre 312, au troisième étage.": "You are in room 312, on the third floor."
        case "Vous avez une question sur le petit-déjeuner ?": "Do you have a question about breakfast?"
        case "Vous avez des questions sur les services de l'hôtel ?": "Do you have any questions about the hotel's services?"
        case "Vous avez des questions sur le départ ?": "Do you have any questions about check-out?"
        case "Vous cherchez quelque chose ?": "Are you looking for something?"
        case "Vous avez besoin d'autre chose ?": "Do you need anything else?"
        case "Vous pouvez monter mes bagages ?": "Can you bring my luggage upstairs?"
        case "Quel est le problème dans votre chambre ?": "What is the problem in your room?"
        case "Vous avez besoin de quelque chose ?": "Do you need anything?"
        case "Je peux vous aider à vous déplacer ?": "Can I help you get around?"
        case "Je peux vous aider à trouver un restaurant ?": "Can I help you find a restaurant?"
        case "Je peux vous aider à organiser votre soirée ?": "Can I help you arrange your evening?"
        case "Vous cherchez votre chemin ?": "Are you trying to find your way?"
        case "Bonjour, je voudrais régler ma note. Chambre 312.": "Hello, I would like to pay my bill. Room 312."
        case "Vous avez pris quelque chose dans le minibar ?": "Did you take anything from the minibar?"
        case "Tout s'est bien passé ?": "Did everything go well?"
        case "Je vous envoie la facture par e-mail ?": "Should I send the bill by email?"
        case "Vous payez avec la même carte ?": "Are you paying with the same card?"
        case "Je peux laisser mes bagages jusqu'à 16 heures ?": "Can I leave my luggage until 4 p.m?"
        case "Merci et bon voyage !": "Thank you and have a good trip!"
        case "Bonsoir !": "Good evening!"
        case "Vous avez réservé ?": "Have you made a reservation?"
        case "On peut vous installer ?": "Can we seat you?"
        case "Combien de personnes ?": "How many people?"
        case "À l'intérieur ou en terrasse ?": "Inside or on the terrace?"
        case "Il faut attendre une dizaine de minutes.": "You will need to wait about ten minutes."
        case "Voici la carte.": "Here is the menu."
        case "Vous avez besoin d'aide avec la carte ?": "Do you need help with the menu?"
        case "Vous avez une question sur la carte ?": "Do you have a question about the menu?"
        case "Vous désirez un apéritif ?": "Would you like an aperitif?"
        case "Qu'est-ce que vous désirez boire ?": "What would you like to drink?"
        case "Vous voulez du vin ?": "Would you like wine?"
        case "Vous voulez une bière ?": "Would you like a beer?"
        case "Plate ou gazeuse ?": "Still or sparkling?"
        case "Vous avez choisi ?": "Have you decided?"
        case "Vous voulez une recommandation ?": "Would you like a recommendation?"
        case "Et pour le plat principal ?": "And for the main course?"
        case "Et pour votre femme ?": "And for your wife?"
        case "Vous prenez la formule ?": "Will you have the set menu?"
        case "Quelle cuisson ?": "How would you like it cooked?"
        case "Avec ça, frites ou salade ?": "With that, fries or salad?"
        case "Vous avez une demande spéciale ?": "Do you have a special request?"
        case "Vous voulez de la sauce ?": "Would you like sauce?"
        case "C'est épicé ?": "Is it spicy?"
        case "Bon appétit !": "Enjoy your meal!"
        case "Vous avez tout ce qu'il vous faut ?": "Do you have everything you need?"
        case "Ça se passe bien ? Tout va bien ?": "Is everything going well?"
        case "Vous avez terminé ?": "Have you finished?"
        case "Vous prenez un dessert ?": "Will you have dessert?"
        case "Vous voulez choisir un dessert ?": "Would you like to choose a dessert?"
        case "Vous voulez un café ?": "Would you like a coffee?"
        case "Vous voulez autre chose ?": "Would you like anything else?"
        case "Vous payez comment ? Par carte ?": "How are you paying? By card?"
        case "Vous payez par carte ?": "Are you paying by card?"
        case "Vous payez ensemble ?": "Are you paying together?"
        case "Vous pouvez insérer votre carte.": "You can insert your card."
        case "Vous voulez le ticket ?": "Would you like the receipt?"
        case "Vous voulez encore du pain ?": "Would you like more bread?"
        case "Merci, bonne soirée !": "Thank you, have a good evening!"
        case "Vous avez aimé ?": "Did you enjoy it?"
        case "Tu es libre samedi soir ?": "Are you free Saturday evening?"
        case "Je peux venir dîner ?": "Can I come for dinner?"
        case "On a hâte de venir !": "We are looking forward to coming!"
        case "À quelle heure ?": "At what time?"
        case "Je peux apporter quelque chose ?": "Can I bring something?"
        case "Salut, ça va ?": "Hi, how are you?"
        case "Bonjour !": "Hello!"
        case "C'est joli chez toi !": "Your place is nice!"
        case "Bonjour, je suis là.": "Hello, I'm here."
        case "Il fait bon ici.": "It is nice here."
        case "Merci pour l'accueil !": "Thank you for having me!"
        case "C'est pour toi.": "This is for you."
        case "C'est quoi cette pièce ?": "What is this room?"
        case "Je peux avoir autre chose ?": "Can I have something else?"
        case "Où puis-je m'asseoir ?": "Where can I sit?"
        case "Santé !": "Cheers!"
        case "C'est prêt ?": "Is it ready?"
        case "Où est ma place ?": "Where is my place?"
        case "On peut s'asseoir ?": "Can we sit down?"
        case "Alors ?": "So?"
        case "Comment va votre famille ?": "How is your family?"
        case "Tu as vu le match ?": "Did you see the game?"
        case "Je ne comprends pas.": "I don't understand."
        case "Qui veut du dessert ?": "Who wants dessert?"
        case "Un café ou un thé ?": "A coffee or a tea?"
        case "Un digestif ?": "A digestif?"
        case "On passe au fromage ?": "Shall we move on to the cheese?"
        case "Il est tard, on va y aller.": "It's late, we're going to go."
        case "Merci pour cette super soirée !": "Thank you for a great evening!"
        case "On rentre maintenant.": "We are going home now."
        case "Bonne nuit !": "Good night!"
        case "À bientôt !": "See you soon!"
        case "Où est ma chambre ?": "Where is my room?"
        case "Où sont les serviettes ?": "Where are the towels?"
        case "Quel est le code wifi ?": "What is the Wi-Fi password?"
        case "J'ai bien dormi.": "I slept well."
        case "Bonjour monsieur !": "Hello, sir!"
        case "Monsieur ? Je vous écoute.": "Sir? I'm listening."
        case "Qu'est-ce que c'est, ça ?": "What is that?"
        case "C'est au chocolat.": "It is chocolate."
        case "Il y a des noix dedans ?": "Are there nuts in it?"
        case "C'est combien ?": "How much is it?"
        case "Avec ceci ?": "Anything else?"
        case "Bien cuite ou pas trop cuite ?": "Well baked or not too baked?"
        case "Une part ou une boîte ?": "A slice or a box?"
        case "Une boîte de six ?": "A box of six?"
        case "Qu'est-ce que je vous sers ?": "What can I get you?"
        case "Sur place ou à emporter ?": "For here or to go?"
        case "Avec du lait ?": "With milk?"
        case "Vous désirez autre chose ?": "Would you like anything else?"
        case "Ça fera huit euros cinquante.": "That will be eight euros fifty."
        case "La carte, c'est à partir de dix euros.": "Cards are for purchases of ten euros and up."
        case "Vous voulez payer ?": "Do you want to pay?"
        case "Merci, bonne journée !": "Thank you, have a nice day!"
        case "Merci, bonne soirée à vous aussi.": "Thank you, have a good evening too."
        default: "What was said in French."
        }
    }
}
