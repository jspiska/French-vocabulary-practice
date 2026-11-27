import Foundation

struct VocabWord: Identifiable {
    let category: String
    let type: String
    let french: String
    let english: String
    let pronunciation: String
    let gender: String?
    let note: String?

    var id: String { french }
}

enum VocabularyData {
    static let all: [VocabWord] = """
v|v|accepter|accept|ak-sep-TAY||
v|v|adorer|adore|ah-doh-RAY||
v|v|aider|help|eh-DAY||
v|v|aimer|love; like|eh-MAY||
v|v|apporter|bring|ah-por-TAY||
v|v|apprécier|appreciate|ah-pray-SYAY||
v|v|arrêter|stop|ah-reh-TAY||
v|v|arriver|arrive|ah-ree-VAY||
v|v|chanter|sing|shahn-TAY||
v|v|chercher|look for; search|shehr-SHAY||
v|v|commander|order|koh-mahn-DAY||
v|v|commencer|start; begin|koh-mahn-SAY||
v|v|compter|count; rely on|kohn-TAY||
v|v|continuer|continue|kohn-tee-new-AY||
v|v|danser|dance|dahn-SAY||
v|v|décider|decide|day-see-DAY||
v|v|déjeuner|have lunch|day-zhuh-NAY||
v|v|demander|ask|duh-mahn-DAY||
v|v|dépenser|spend (money)|day-pahn-SAY||
v|v|détester|hate|day-tess-TAY||
v|v|donner|give|doh-NAY||
v|v|écouter|listen to|ay-koo-TAY||
v|v|entrer|enter; come in; go in|ahn-TRAY||
v|v|étudier|study|ay-tew-DYAY||
v|v|expliquer|explain|ex-plee-KAY||
v|v|fermer|close|fehr-MAY||
v|v|gagner|win; earn|gah-NYAY||
v|v|garder|keep|gar-DAY||
v|v|habiter|live (reside)|ah-bee-TAY||
v|v|inviter|invite|an-vee-TAY||
v|v|jouer|play|zhoo-AY||
v|v|laisser|leave (something)|leh-SAY||
v|v|louer|rent|loo-AY||
v|v|manger|eat|mahn-ZHAY||
v|v|marcher|walk; work (device, plan)|mar-SHAY||
v|v|montrer|show|mohn-TRAY||
v|v|oser|dare|oh-ZAY||
v|v|oublier|forget|oo-blee-AY||
v|v|parler|speak; talk|par-LAY||
v|v|partager|share|par-tah-ZHAY||
v|v|passer|spend (time)|pah-SAY||
v|v|penser|think|pahn-SAY||
v|v|porter|carry; wear|por-TAY||
v|v|présenter|introduce; present|pray-zahn-TAY||
v|v|refuser|refuse|ruh-few-ZAY||
v|v|regarder|watch; look at|ruh-gar-DAY||
v|v|rendre|give back; return (something)|rahn-DR||
v|v|remercier|thank|ruh-mehr-SYAY||
v|v|rencontrer|meet (first time, by chance)|rahn-kohn-TRAY||
v|v|rentrer|go back home; come back home|rahn-TRAY||
v|v|rester|stay|ress-TAY||
v|v|retourner|return|ruh-toor-NAY||
v|v|retrouver|meet up (planned)|ruh-troo-VAY||
v|v|rêver|dream|reh-VAY||
v|v|souhaiter|wish|sweh-TAY||
v|v|terminer|finish|tehr-mee-NAY||
v|v|tomber|fall|tohn-BAY||
v|v|travailler|work|trah-vah-YAY||
v|v|traverser|cross|trah-vehr-SAY||
v|v|trouver|find|troo-VAY||
v|v|utiliser|use|ew-tee-lee-ZAY||
v|v|visiter|visit (places)|vee-zee-TAY||
v|v|vivre|live; be alive|VIVR||
n|n|l'après-midi|afternoon|la-pre-mi-DI|m|
n|n|l'arbre|tree|LARBR|m|
n|n|l'argent|money|lar-ŽÃ|m|
n|n|l'avance|advance|la-VÃS|f|en avance = early
n|n|le besoin|need|lə bə-ZUẼ|m|avoir besoin de = to need
n|n|la bouteille|bottle|la bú-TEJ|f|
n|n|le bureau|office; desk|lə bü-RÓ|m|
n|n|le café|coffee|lə ka-FÉ|m|
n|n|la chaise|chair|la ŠEZ|f|
n|n|la chambre|room; bedroom|la ŠÃBR|f|
n|n|la chance|luck|la ŠÃS|f|avoir de la chance = to be lucky
n|n|le chat|cat|lə ŠA|m|
n|n|la chaussure|shoe|la šo-SÜR|f|
n|n|le chien|dog|lə ŠJẼ|m|
n|n|la chose|thing|la ŠÓZ|f|
n|n|la clé|key|la KLÉ|f|
n|n|la cuisine|kitchen|la küi-ZIN|f|
n|n|le départ|departure; check-out|lə de-PAR|m|
n|n|l'eau|water|LÓ|f|
n|n|l'écran|screen|le-KRÃ|m|
n|n|l'enfant|child|lã-FÃ|m/f|
n|n|la femme|woman; wife|la FAM|f|
n|n|la fenêtre|window|la fə-NETR|f|
n|n|la fille|girl; daughter|la FIJ|f|
n|n|le fils|son|lə FIS|m|
n|n|la fin|end|la FẼ|f|fin de semaine = weekend
n|n|le fromage|cheese|lə fro-MAŽ|m|
n|n|la gare|station|la GAR|f|
n|n|la hâte|haste|la AT|f|avoir hâte de = to look forward to
n|n|l'heure|hour; o'clock|LÖR|f|
n|n|l'homme|man|LOM|m|
n|n|l'image|image; picture|li-MAŽ|f|
n|n|l'intérieur|inside; interior|lẽ-te-RJÖR|m|
n|n|le jardin|garden|lə žar-DẼ|m|
n|n|la leçon|lesson|la lə-SÕ|f|
n|n|le livre|book|lə LIVR|m|
n|n|le magasin|store; shop|lə ma-ga-ZẼ|m|
n|n|la maison|house|la me-ZÕ|f|
n|n|le matin|morning|lə ma-TẼ|m|
n|n|le mois|month|lə MUA|m|
n|n|la musique|music|la mü-ZIK|f|
n|n|le nom|name|lə NÕ|m|
n|n|la nuit|night|la NÜI|f|
n|n|le numéro|number|lə nü-me-RÓ|m|
n|n|l'oiseau|bird|lua-ZÓ|m|
n|n|l'ordinateur|computer|lor-di-na-TÖR|m|
n|n|le pain|bread|lə PẼ|m|
n|n|le passeport|passport|lə pas-POR|m|
n|n|le patron|boss|lə pa-TRÕ|m|
n|n|le petit-déjeuner|breakfast|lə pə-ti de-žö-NÉ|m|
n|n|le problème|problem|lə pro-BLEM|m|
n|n|la question|question|la kes-TJÕ|f|
n|n|la raison|reason|la re-ZÕ|f|avoir raison = to be right
n|n|la réservation|reservation|la re-zer-va-SJÕ|f|
n|n|le restaurant|restaurant|lə res-to-RÃ|m|
n|n|le retard|delay|lə rə-TAR|m|en retard = late
n|n|le retour|return (coming back)|lə rə-TÚR|m|de retour = back
n|n|la rue|street|la RÜ|f|
n|n|le sac|bag|lə SAK|m|
n|n|la semaine|week|la sə-MEN|f|
n|n|la soif|thirst|la SUAF|f|avoir soif = to be thirsty
n|n|le soir|evening|lə SUAR|m|
n|n|le stylo|pen|lə sti-LÓ|m|
n|n|la table|table|la TABL|f|
n|n|le tort|wrong (being in the wrong)|lə TOR|m|avoir tort = to be wrong
n|n|le verre|glass|lə VER|m|
n|n|la viande|meat|la VJÃD|f|
n|n|le vin|wine|lə VẼ|m|
n|n|la voiture|car|la vua-TÜR|f|
n|n|l'anniversaire|birthday|la-ni-ver-SER|m|
n|n|l'aéroport|airport|la-e-ro-POR|m|
n|n|l'assiette|plate|la-SJET|f|
n|n|l'addition|check; bill|la-di-SJÕ|f|
n|n|le bébé|baby|lə be-BÉ|m|
n|n|le gâteau|cake|lə GA-TÓ|m|
n|n|le chapeau|hat|lə ŠA-PÓ|m|
n|n|le collègue|colleague|lə koLEG|m|
n|n|la collègue|colleague|la koLEG|f|
n|n|l'exercice|exercise|leg-zer-SIS|m|
n|n|le film|movie; film|lə FILM|m|
n|n|le football|soccer|lə fut-BOL|m|
n|n|la lettre|letter|la LETR|f|
n|n|le lait|milk|lə LE|m|
n|n|le légume|vegetable|lə le-GÜM|m|
n|n|les légumes|vegetables|le le-GÜM|m pl|
n|n|le manteau|coat|lə mã-TÓ|m|
n|n|le match|match; game|lə MATŠ|m|
n|n|le métro|subway|lə me-TRO|m|
n|n|le parapluie|umbrella|lə pa-ra-PLÜI|m|
n|n|le morceau|piece|lə mor-SÓ|m|
n|n|le poisson|fish|lə pwa-SÕ|m|
n|n|le professeur|teacher; professor|lə pro-fe-SÖR|m|
n|n|le projet|project|lə pro-ZHÉ|m|
n|n|la place|square; public space|la PLAS|f|
n|n|le serveur|waiter|lə ser-VÖR|m|
n|n|la télévision|television|la te-le-viz-JÕ|f|
n|n|le travail|work; job|lə tra-VAI|m|
n|n|le vélo|bicycle|lə ve-LÓ|m|
n|n|les jouets|toys|le ŽUE|m pl|
n|n|le début|beginning; start|lə de-BÜ|m|
n|n|les vacances|vacation; holidays|le va-KÃS|f pl|Always plural in French
n|n|les voisins|neighbors; neighbours|le vua-ZẼ|m pl|
n|n|la famille|family|la fa-MIJ|f|
n|n|le père|father|lə PER|m|
n|n|la mère|mother|la MER|f|
n|n|la sœur|sister|la SÖR|f|
n|n|les parents|parents|le pa-RÃ|m pl|
n|n|les amis|friends|le-za-MI|m pl|liaison: les amis = le-ZA-mi
n|n|la dinde|turkey (the bird or meat)|la DẼD|f|
n|n|le pluriel|plural|lə plü-RJEL|m|
n|n|le singulier|singular|lə sẽ-gü-LJÉ|m|
t|n|la matinée|morning (the whole morning)|la ma-ti-NÉ|f|Il passe la matinée avec des amis.
t|n|la soirée|evening (the whole evening)|la sua-RÉ|f|Elle passe la soirée chez ses parents.
t|n|la journée|day (the whole day)|la žúr-NÉ|f|pendant la journée = during the day
t|n|le jour|day|lə ŽÚR|m|il y a deux jours = two days ago
t|n|l'année|year|la-NÉ|f|
t|n|le nouvel an|New Year's Day|lə nú-ve-LÃ|m|
t|w|lundi|Monday|lẽ-DI||
t|w|mardi|Tuesday|mar-DI||
t|w|mercredi|Wednesday|mer-krə-DI||
t|w|jeudi|Thursday|žö-DI||
t|w|vendredi|Friday|vã-drə-DI||
t|w|samedi|Saturday|sam-DI||
t|w|dimanche|Sunday|di-MÃŠ||Days and months are written in lowercase.
t|w|janvier|January|žã-VJÉ||
t|w|février|February|fe-vri-JÉ||
t|w|mars|March|MARS||
t|w|avril|April|a-VRIL||
t|w|mai|May|ME||
t|w|juin|June|ŽÜẼ||
t|w|juillet|July|žüi-JE||
t|w|août|August|ÚT||en août = in August
t|w|septembre|September|sep-TÃBR||
t|w|octobre|October|ok-TOBR||
t|w|novembre|November|no-VÃBR||
t|w|décembre|December|de-SÃBR||
t|n|le printemps|spring|lə prẽ-TÃ|m|au printemps = in spring
t|n|l'été|summer|le-TÉ|m|en été = in summer
t|n|l'automne|autumn; fall|lo-TON|m|en automne = in autumn
t|n|l'hiver|winter|li-VER|m|en hiver = in winter
t|w|aujourd'hui|today|o-žúr-DÜI||Aujourd'hui, c'est mercredi.
t|w|hier|yesterday|JER||Hier, c'était mardi.
t|w|demain|tomorrow|də-MẼ||Demain, ce sera jeudi.
t|w|maintenant|now|mẽt-NÃ||
t|w|prochain|next|pro-ŠẼ||lundi prochain = next Monday
t|w|dernier|last|der-NJÉ||mardi dernier = last Tuesday
t|w|il y a|ago|il-JA||il y a deux jours = two days ago
t|w|souvent|often|sú-VÃ||
t|w|toujours|always|too-ZHUR||
t|w|jamais|never|žha-ME||
t|w|quelquefois|sometimes|kel-kə-FWA||
t|w|déjà|already|de-ZHA||
t|w|bientôt|soon|bjẽ-TO||
t|w|vraiment|really|vre-MÃ||
t|w|bien|well|BJẼ||
t|w|mal|badly|MAL||
t|w|là-bas|over there|la BA||
t|w|combien|how much; how many|kõ-BJẼ||
t|w|beaucoup|a lot; many|bo-KU||
t|w|peu|little; few|PÖ||
t|w|trop|too much; too many|TRO||
t|w|plus|more|PLÜ||
t|w|moins|less|MWẼ||
t|w|assez|enough|a-SE||
t|w|autant|as much; as many|o-TÃ||
t|w|plusieurs|several|plu-ZJÖR||
t|w|tout|all|TU||
t|w|tous|all (masculine plural)|TU||
t|w|personne|no one|per-SON||
t|w|aucun|none; no|o-KŨ||
t|w|c'est|it is|SE||present: Aujourd'hui, c'est mercredi.
t|w|c'était|it was|se-TE||past: Hier, c'était mardi.
t|w|ce sera|it will be|sə sə-RA||future: Demain, ce sera jeudi.
t|w|bonne année|happy New Year|bo-na-NÉ||
t|p|pendant|during; for (a period of time)|pã-DÃ||Je travaille pendant la semaine.
t|p|avec|with|a-VEK||Je travaille avec des amis.
t|p|à|at; in; to|A||Je marche à la boulangerie.
t|p|de|of; from; about|də||la voiture de mon avocat
t|p|chez|at the home or place of|ŠÉ||Il habite chez Marie.
t|p|sur|on; on top of|SÜR||Les bouteilles sont sur la table.
t|p|dans|in; inside; within|DÃ||Il y a des tomates dans la salade.
t|p|pour|for|PUR||J'ai un cadeau pour elle.
""".split(whereSeparator: \.isNewline).map { line in
        let fields = line.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        precondition(fields.count == 7, "Invalid vocabulary row")
        return VocabWord(
            category: fields[0], type: fields[1], french: fields[2], english: fields[3],
            pronunciation: fields[4], gender: fields[5].isEmpty ? nil : fields[5],
            note: fields[6].isEmpty ? nil : fields[6]
        )
    }
}
