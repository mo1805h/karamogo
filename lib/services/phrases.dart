// Every fixed sentence the teacher says.
// tools/generate_voice.py reads the double-quoted strings in this file and
// records each one with a natural voice, so: keep every sentence in double
// quotes, on one line, and use the same words everywhere in the app.

class Phrases {
  static const welcome = "Bonjour ! Je suis Karamogo, ton professeur. Choisis ta langue.";
  static const french = "Français";
  static const moore = "Mooré";
  static const yourCodeIs = "Ton code est :";
  static const keepCode = "Retiens-le bien, ou demande à un adulte de l'écrire.";
  static const typeCode = "Tape ton code à quatre chiffres.";
  static const unknownCode = "Ce code n'existe pas. Réessaie.";
  static const welcomeBack = "Bon retour !";
  static const praise = ["Bravo !", "Très bien !", "Super !", "Excellent !", "Bien joué !"];
  static const digits = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf"];
  static const done3 = "Magnifique ! Trois étoiles ! Tu es un champion.";
  static const done2 = "Très bien ! Deux étoiles. Continue comme ça !";
  static const done1 = "Bien ! Une étoile. Tu peux recommencer pour en gagner plus.";
  static const done0 = "Ce n'est pas grave, on apprend en essayant. Recommence la leçon !";
  static const lookAnswer = "Ce n'est pas ça. Regarde, voici la bonne réponse.";

  // Built from lesson data; tools/generate_voice.py builds the same text.
  static String wrongAnswer(String answer) => RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(answer)
      ? "Ce n'est pas ça. La bonne réponse est : $answer."
      : lookAnswer;
  static String lessonIntro(String title, String intro) => "$title. $intro";

  static List<String> spokenCode(String code) =>
      code.split('').map((d) => digits[int.parse(d)]).toList();
}
