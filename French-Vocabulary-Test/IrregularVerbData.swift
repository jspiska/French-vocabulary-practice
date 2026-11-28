import Foundation

struct IrregularVerbConjugation: Identifiable {
    let pronoun: String
    let form: String
    var id: String { pronoun }
}

struct IrregularVerbExample: Identifiable {
    let french: String
    let english: String
    var id: String { french }
}

struct IrregularVerbExercise: Identifiable {
    let prompt: String
    let prefix: String
    let answer: String
    let suffix: String
    let alternatives: [String]
    var id: String { "\(prompt)-\(answer)" }
    var french: String { [prefix, answer, suffix].filter { !$0.isEmpty }.joined(separator: " ") }
}

struct IrregularVerbLesson: Identifiable {
    let id: String
    let infinitive: String
    let english: String
    let icon: String
    let explanation: String
    let conjugations: [IrregularVerbConjugation]
    let examples: [IrregularVerbExample]
    let exercises: [IrregularVerbExercise]
}

enum IrregularVerbData {
    static let all: [IrregularVerbLesson] = [
        lesson("aller", "aller", "to go", "location.fill",
               "ALLER is irregular. Use its present-tense forms for where someone is going. For a near-future action, pair aller with an infinitive: aller + infinitive means 'to be going to ...'.",
               [("je","vais"),("tu","vas"),("il / elle / on","va"),("nous","allons"),("vous","allez"),("ils / elles","vont")],
               [("Je vais à la gare.","I am going to the station."),("Nous allons déjeuner ensemble.","We are going to have lunch together."),("Elle va à l'hôpital demain.","She is going to the hospital tomorrow.")],
               [("I am going to the station.","Je","vais","à la gare."),("They are going to Paris.","Ils","vont","à Paris."),("She is going better.","Elle","va","mieux."),("We are going to sing a song.","Nous","allons","chanter une chanson."),("Are you going to explain it?","Tu","vas","expliquer les règles.")]),
        lesson("faire", "faire", "to do / to make", "hammer.fill",
               "FAIRE is irregular and is used for making or doing something. It also appears in common expressions such as faire une promenade, faire du sport, and faire attention.",
               [("je","fais"),("tu","fais"),("il / elle / on","fait"),("nous","faisons"),("vous","faites"),("ils / elles","font")],
               [("Nous faisons les devoirs.","We are doing the homework."),("Elle fait une promenade.","She is taking a walk."),("Je fais attention en classe.","I pay attention in class.")],
               [("We are doing the homework tomorrow.","Nous","faisons","les devoirs demain."),("What are you doing today?","Que","faites","-vous aujourd'hui."),("She is making a request.","Elle","fait","une demande."),("I am making an effort.","Je","fais","un effort."),("They are going to play sports.","Ils","font","du sport.")]),
        lesson("venir", "venir", "to come", "arrow.down.left.circle.fill",
               "VENIR is irregular. It means to come or arrive. Venir de + infinitive expresses a recent action: just having done something.",
               [("je","viens"),("tu","viens"),("il / elle / on","vient"),("nous","venons"),("vous","venez"),("ils / elles","viennent")],
               [("Vous venez à la plage ?","Are you coming to the beach?"),("Nous venons du dîner.","We are coming from dinner."),("Je viens de fermer la porte.","I just closed the door.")],
               [("Are you coming to our place tomorrow?","Vous","venez","chez nous demain."),("They are coming from Paris.","Ils","viennent","de Paris."),("I just arrived.","Je","viens","d'arriver."),("The guests are coming in a minute.","Les invités","viennent","dans une minute."),("We are coming with you.","Nous","venons","avec toi.")]),
        lesson("prendre", "prendre", "to take", "hand.raised.fill",
               "PRENDRE is irregular. It means to take or to have food and drink.",
               [("je","prends"),("tu","prends"),("il / elle / on","prend"),("nous","prenons"),("vous","prenez"),("ils / elles","prennent")],
               [("Ils prennent le train.","They are taking the train."),("Je prends des photos.","I am taking pictures."),("Tu prends un café avec moi ?","Are you having a coffee with me?")],
               [("They are taking the train.","Ils","prennent","le train."),("I am taking the luggage.","Je","prends","les bagages."),("Are you taking the notebook?","Tu","prends","le cahier."),("We are having a cup of tea.","Nous","prenons","une tasse de thé."),("You all take pictures.","Vous","prenez","des photos.")]),
        lesson("avoir", "avoir", "to have", "handbag.fill",
               "AVOIR is highly irregular and is used for possession and many states. It is also the main helping verb for the past tense.",
               [("j'","ai"),("tu","as"),("il / elle / on","a"),("nous","avons"),("vous","avez"),("ils / elles","ont")],
               [("J'ai faim.","I am hungry."),("Nous avons raison.","We are right."),("Elle a un rendez-vous.","She has an appointment.")],
               [("I am hungry.","J'","ai","faim."),("We are right.","Nous","avons","raison."),("They have a problem.","Ils","ont","un problème."),("Do you have a friend in Paris?","Tu","as","un ami à Paris."),("The boy is cold.","Le garçon","a","froid.")]),
        lesson("etre", "être", "to be", "person.fill",
               "ÊTRE is completely irregular and means 'to be'. It identifies people and things and describes states. It is also a helping verb for several past-tense verbs.",
               [("je","suis"),("tu","es"),("il / elle / on","est"),("nous","sommes"),("vous","êtes"),("ils / elles","sont")],
               [("Je suis en train d'étudier.","I am in the process of studying."),("Nous sommes contents.","We are happy."),("Elle est déjà de retour.","She is already back.")],
               [("I am busy.","Je","suis","occupé."),("We are happy.","Nous","sommes","heureux."),("They are late.","Ils","sont","en retard."),("Are you tired?","Tu","es","fatigué."),("She is back already.","Elle","est","déjà de retour.")])
    ]

    private static func lesson(_ id: String, _ infinitive: String, _ english: String, _ icon: String, _ explanation: String,
                               _ conjugations: [(String, String)], _ examples: [(String, String)], _ exercises: [(String, String, String, String)]) -> IrregularVerbLesson {
        IrregularVerbLesson(id: id, infinitive: infinitive, english: english, icon: icon, explanation: explanation,
                            conjugations: conjugations.map { IrregularVerbConjugation(pronoun: $0.0, form: $0.1) },
                            examples: examples.map { IrregularVerbExample(french: $0.0, english: $0.1) },
                            exercises: exercises.map { IrregularVerbExercise(prompt: $0.0, prefix: $0.1, answer: $0.2, suffix: $0.3, alternatives: []) })
    }
}
