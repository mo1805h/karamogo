"""Karamogo curriculum (V2). Run: python tools/curriculum.py
Writes supabase/migrations/20261130000006_curriculum_v3.sql.

Each exercise: (kind, prompt, options, answer, display). The answer must be
one of the options. Content is written for children in Burkina Faso: local
foods, animals, market life, CFA francs, and UNICEF-style health messages.
"""
import json
import os

L = []  # (subject, level, title, intro, emoji, [exercises])


def ex(kind, prompt, options, answer, display=None):
    options = [str(o) for o in options]
    answer = str(answer)
    if kind in ('build_word', 'build_sentence'):
        # The child assembles the answer from tiles (letters or words).
        pieces = list(answer) if kind == 'build_word' else answer.split(' ')
        pool = list(options)
        for p in pieces:
            assert p in pool, (prompt, options, answer, p)
            pool.remove(p)
    else:
        assert answer in options, (prompt, options, answer)
        assert len(set(options)) == len(options), (prompt, options)
    return dict(kind=kind, prompt=prompt, options=options, answer=answer, display=display)


def lesson(subject, level, title, intro, emoji, exercises):
    L.append((subject, level, title, intro, emoji, exercises))


# ------------------------------------------------------------------ LIRE
lesson('lecture', 1, 'Les voyelles A, E, I',
       "Les voyelles sont les lettres qui chantent. A comme ananas, E comme école, I comme igname. Écoute, puis touche la bonne lettre.", '🅰️', [
    ex('choose_letter', 'Touche la lettre A.', ['A', 'E', 'I', 'O'], 'A'),
    ex('choose_letter', 'Touche la lettre I.', ['E', 'I', 'U', 'A'], 'I'),
    ex('choose_letter', 'Touche la lettre E.', ['O', 'A', 'E', 'I'], 'E'),
    ex('choose_letter', 'Par quelle lettre commence « ananas » ?', ['I', 'O', 'E', 'A'], 'A', '🍍'),
    ex('choose_letter', 'Par quelle lettre commence « igname » ?', ['A', 'I', 'E', 'U'], 'I', '🍠'),
    ex('choose_letter', 'Par quelle lettre commence « école » ?', ['E', 'A', 'O', 'I'], 'E', '🏫'),
])
lesson('lecture', 1, 'Les voyelles O et U',
       "Encore deux voyelles : O comme orange, et U comme usine. Arrondis bien la bouche pour dire O, et avance les lèvres pour dire U.", '⭕', [
    ex('choose_letter', 'Touche la lettre O.', ['U', 'O', 'A', 'E'], 'O'),
    ex('choose_letter', 'Touche la lettre U.', ['U', 'I', 'O', 'A'], 'U'),
    ex('choose_letter', 'Par quelle lettre commence « orange » ?', ['A', 'U', 'O', 'E'], 'O', '🍊'),
    ex('choose_letter', 'Par quelle lettre commence « usine » ?', ['O', 'I', 'E', 'U'], 'U', '🏭'),
    ex('choose_letter', 'Par quelle lettre commence « oiseau » ?', ['O', 'A', 'U', 'I'], 'O', '🐦'),
    ex('choose_letter', 'Laquelle est une voyelle ?', ['M', 'B', 'A', 'T'], 'A'),
])
lesson('lecture', 2, 'Les lettres M et N',
       "M se dit en fermant la bouche : mmm, comme maman et mangue. N se dit avec la langue en haut : nnn, comme nuit et nid.", '🔤', [
    ex('choose_letter', 'Touche la lettre M.', ['N', 'M', 'W', 'U'], 'M'),
    ex('choose_letter', 'Touche la lettre N.', ['M', 'H', 'N', 'U'], 'N'),
    ex('choose_letter', 'Par quelle lettre commence « mangue » ?', ['N', 'M', 'B', 'A'], 'M', '🥭'),
    ex('choose_letter', 'Par quelle lettre commence « nuit » ?', ['M', 'U', 'N', 'I'], 'N', '🌙'),
    ex('choose_letter', 'Par quelle lettre commence « marché » ?', ['M', 'N', 'P', 'R'], 'M', '🛒'),
    ex('choose_letter', 'Par quelle lettre commence « nid » ?', ['D', 'M', 'I', 'N'], 'N', '🐦'),
])
lesson('lecture', 2, 'Les lettres B et P',
       "B et P se ressemblent. Pour B, la gorge vibre : b, b, comme banane. Pour P, on souffle : p, p, comme papaye.", '🔤', [
    ex('choose_letter', 'Touche la lettre B.', ['D', 'P', 'B', 'R'], 'B'),
    ex('choose_letter', 'Touche la lettre P.', ['P', 'B', 'Q', 'R'], 'P'),
    ex('choose_letter', 'Par quelle lettre commence « banane » ?', ['P', 'B', 'D', 'N'], 'B', '🍌'),
    ex('choose_letter', 'Par quelle lettre commence « papaye » ?', ['B', 'Q', 'P', 'A'], 'P'),
    ex('choose_letter', 'Par quelle lettre commence « ballon » ?', ['B', 'P', 'L', 'D'], 'B', '⚽'),
    ex('choose_letter', 'Par quelle lettre commence « poisson » ?', ['B', 'O', 'S', 'P'], 'P', '🐟'),
])
lesson('lecture', 3, 'Les lettres L, T et S',
       "L comme lune : la langue touche le haut de la bouche. T comme tomate : t, t. S comme soleil : le serpent fait sss.", '🔤', [
    ex('choose_letter', 'Touche la lettre L.', ['I', 'T', 'L', 'J'], 'L'),
    ex('choose_letter', 'Touche la lettre S.', ['Z', 'S', 'C', 'T'], 'S'),
    ex('choose_letter', 'Par quelle lettre commence « lune » ?', ['L', 'T', 'N', 'U'], 'L', '🌙'),
    ex('choose_letter', 'Par quelle lettre commence « tomate » ?', ['D', 'T', 'L', 'M'], 'T', '🍅'),
    ex('choose_letter', 'Par quelle lettre commence « soleil » ?', ['C', 'Z', 'S', 'L'], 'S', '☀️'),
    ex('choose_letter', 'Par quelle lettre commence « serpent » ?', ['S', 'P', 'T', 'R'], 'S', '🐍'),
])
lesson('lecture', 3, 'Les syllabes avec M et B',
       "Quand une consonne et une voyelle se donnent la main, elles font une syllabe. M et A font MA. B et O font BO. Écoute bien.", '🤝', [
    ex('choose_syllable', 'Touche la syllabe MA.', ['MA', 'MI', 'BA', 'NA'], 'MA'),
    ex('choose_syllable', 'Touche la syllabe MI.', ['ME', 'MO', 'MI', 'NI'], 'MI'),
    ex('choose_syllable', 'Touche la syllabe BO.', ['BA', 'PO', 'MO', 'BO'], 'BO'),
    ex('choose_syllable', 'Touche la syllabe BU.', ['BU', 'BI', 'PU', 'MU'], 'BU'),
    ex('choose_syllable', 'Par quelle syllabe commence « moto » ?', ['MA', 'MO', 'MU', 'BO'], 'MO', '🏍️'),
    ex('choose_syllable', 'Par quelle syllabe commence « banane » ?', ['PA', 'NA', 'BA', 'BE'], 'BA', '🍌'),
])
lesson('lecture', 4, 'Les syllabes avec L, T, S, P',
       "On continue : L et A font LA. T et O font TO. S et I font SI. P et A font PA. Tu deviens un vrai lecteur !", '🤝', [
    ex('choose_syllable', 'Touche la syllabe LA.', ['LA', 'LI', 'TA', 'NA'], 'LA'),
    ex('choose_syllable', 'Touche la syllabe TO.', ['DO', 'TA', 'TO', 'LO'], 'TO'),
    ex('choose_syllable', 'Touche la syllabe SI.', ['SO', 'SI', 'CI', 'LI'], 'SI'),
    ex('choose_syllable', 'Par quelle syllabe commence « tomate » ?', ['TA', 'MO', 'DO', 'TO'], 'TO', '🍅'),
    ex('choose_syllable', 'Par quelle syllabe commence « papaye » ?', ['PA', 'BA', 'PI', 'YE'], 'PA'),
    ex('choose_syllable', 'Par quelle syllabe commence « salade » ?', ['LA', 'SA', 'SE', 'TA'], 'SA', '🥗'),
])
lesson('lecture', 4, 'Je lis mes premiers mots',
       "Avec les syllabes, on lit des mots. MO et TO font MOTO. TO, MA et TE font TOMATE. Regarde l'image, puis trouve le bon mot.", '📖', [
    ex('picture_word', 'Quel mot va avec l\'image ?', ['moto', 'mama', 'tomate', 'lune'], 'moto', '🏍️'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['salade', 'tomate', 'banane', 'moto'], 'tomate', '🍅'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['lune', 'lame', 'lime', 'line'], 'lune', '🌙'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['papa', 'bébé', 'bobo', 'balle'], 'bébé', '👶'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['banane', 'salade', 'patate', 'tomate'], 'banane', '🍌'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['tapis', 'salade', 'sable', 'malade'], 'salade', '🥗'),
])
lesson('lecture', 5, 'Les mots du marché',
       "Au marché, on trouve plein de bonnes choses. Regarde chaque image et lis les mots avec attention.", '🧺', [
    ex('picture_word', 'Quel mot va avec l\'image ?', ['mangue', 'manger', 'orange', 'banane'], 'mangue', '🥭'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['riz', 'sel', 'lait', 'mil'], 'riz', '🍚'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['oignon', 'poisson', 'piment', 'pain'], 'poisson', '🐟'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['piment', 'pomme', 'patate', 'tomate'], 'piment', '🌶️'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['pain', 'lait', 'riz', 'œuf'], 'œuf', '🥚'),
    ex('picture_word', 'Quel mot va avec l\'image ?', ['arachide', 'avocat', 'ananas', 'ail'], 'arachide', '🥜'),
])
lesson('lecture', 5, 'Les animaux de la cour',
       "Dans la cour et autour du village vivent beaucoup d'animaux. Lis leurs noms et trouve le bon.", '🐐', [
    ex('picture_word', 'Quel animal est-ce ?', ['chèvre', 'vache', 'chat', 'poule'], 'chèvre', '🐐'),
    ex('picture_word', 'Quel animal est-ce ?', ['mouton', 'poule', 'pintade', 'canard'], 'poule', '🐔'),
    ex('picture_word', 'Quel animal est-ce ?', ['cheval', 'chèvre', 'vache', 'chien'], 'vache', '🐄'),
    ex('picture_word', 'Quel animal est-ce ?', ['chat', 'chien', 'rat', 'lapin'], 'chien', '🐕'),
    ex('picture_word', 'Quel animal est-ce ?', ['cheval', 'chameau', 'mouton', 'âne'], 'cheval', '🐎'),
    ex('picture_word', 'Quel animal est-ce ?', ['mouton', 'chèvre', 'vache', 'lion'], 'mouton', '🐑'),
])
lesson('lecture', 6, 'Je lis une phrase',
       "Maintenant, tu lis une petite phrase. Lis-la doucement, dans ta tête ou à voix haute, puis réponds à la question.", '📝', [
    ex('read_sentence', 'Qui mange une mangue ?', ['Awa', 'Ali', 'Le chat', 'Papa'], 'Awa', 'Awa mange une mangue.'),
    ex('read_sentence', 'Qui dort ?', ['La chèvre', 'Le bébé', 'Maman', 'Le chien'], 'Le bébé', 'Le bébé dort sur la natte.'),
    ex('read_sentence', 'Comment papa va-t-il au marché ?', ['À pied', 'À vélo', 'À moto', 'En bus'], 'À moto', 'Papa va au marché à moto.'),
    ex('read_sentence', 'Que boit la chèvre ?', ['Du lait', 'De l\'eau', 'Du thé', 'Du jus'], 'De l\'eau', 'La chèvre boit de l\'eau.'),
    ex('read_sentence', 'Combien de balles a Ali ?', ['Deux', 'Trois', 'Quatre', 'Cinq'], 'Trois', 'Ali a trois balles.'),
    ex('read_sentence', 'Pourquoi Fati prend son parapluie ?', ['Il fait nuit', 'Il pleut', 'Il fait froid', 'Elle a faim'], 'Il pleut', 'Il pleut, alors Fati prend son parapluie.'),
])
lesson('lecture', 6, 'Une petite histoire',
       "Voici l'histoire de Salif. Lis chaque phrase, puis réponds. Prends ton temps : un bon lecteur relit si besoin.", '📚', [
    ex('read_sentence', 'Où va Salif ?', ['Au marché', 'À l\'école', 'Au champ', 'Au puits'], 'À l\'école', 'Le matin, Salif va à l\'école.'),
    ex('read_sentence', 'Qu\'est-ce que Salif prend avec lui ?', ['Son ballon', 'Son cahier', 'Son vélo', 'Son chapeau'], 'Son cahier', 'Il prend son cahier et son crayon.'),
    ex('read_sentence', 'Qui Salif salue-t-il ?', ['Son ami', 'Le maître', 'Sa sœur', 'Le boutiquier'], 'Le maître', 'En classe, Salif salue le maître.'),
    ex('read_sentence', 'Que fait Salif à la récréation ?', ['Il dort', 'Il mange', 'Il joue au ballon', 'Il lit'], 'Il joue au ballon', 'À la récréation, il joue au ballon.'),
    ex('read_sentence', 'Que mange Salif à midi ?', ['Du riz', 'Du tô', 'Du pain', 'Des haricots'], 'Du tô', 'À midi, Salif mange du tô avec sa famille.'),
    ex('read_sentence', 'Comment se sent Salif le soir ?', ['Triste', 'Content', 'Malade', 'En colère'], 'Content', 'Le soir, Salif est content de sa journée.'),
])

# ------------------------------------------------------------------ COMPTER
lesson('calcul', 1, 'Compter jusqu\'à 5',
       "On compte ensemble, en touchant chaque objet du doigt : un, deux, trois, quatre, cinq.", '🥭', [
    ex('count_objects', 'Combien de mangues vois-tu ?', [1, 2, 3, 4], 2, '🥭🥭'),
    ex('count_objects', 'Combien de poules vois-tu ?', [2, 3, 4, 5], 3, '🐔🐔🐔'),
    ex('count_objects', 'Combien de ballons vois-tu ?', [3, 4, 5, 2], 5, '⚽⚽⚽⚽⚽'),
    ex('count_objects', 'Combien d\'étoiles vois-tu ?', [1, 2, 3, 4], 1, '⭐'),
    ex('count_objects', 'Combien de poissons vois-tu ?', [5, 4, 3, 2], 4, '🐟🐟🐟🐟'),
    ex('choose_number', 'Touche le nombre cinq.', [3, 5, 2, 4], 5),
])
lesson('calcul', 1, 'Compter jusqu\'à 10',
       "Après cinq viennent six, sept, huit, neuf et dix. Dix, c'est le nombre de doigts sur tes deux mains !", '🖐️', [
    ex('count_objects', 'Combien de mangues vois-tu ?', [5, 6, 7, 8], 6, '🥭🥭🥭🥭🥭🥭'),
    ex('count_objects', 'Combien de poules vois-tu ?', [6, 7, 8, 9], 8, '🐔🐔🐔🐔🐔🐔🐔🐔'),
    ex('count_objects', 'Combien d\'étoiles vois-tu ?', [7, 8, 9, 10], 10, '⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐'),
    ex('count_objects', 'Combien de bananes vois-tu ?', [5, 7, 9, 6], 7, '🍌🍌🍌🍌🍌🍌🍌'),
    ex('choose_number', 'Touche le nombre neuf.', [6, 9, 0, 4], 9),
    ex('choose_number', 'Quel nombre vient après sept ?', [6, 8, 9, 5], 8, '7 → ?'),
])
lesson('calcul', 2, 'Plus grand, plus petit',
       "Quand on compare deux nombres, le plus grand est celui qui a le plus d'objets. Huit mangues, c'est plus que trois mangues.", '⚖️', [
    ex('compare_numbers', 'Quel nombre est le plus grand ?', [7, 4], 7, '7   ou   4'),
    ex('compare_numbers', 'Quel nombre est le plus petit ?', [9, 2], 2, '9   ou   2'),
    ex('compare_numbers', 'Quel nombre est le plus grand ?', [5, 6], 6, '5   ou   6'),
    ex('compare_numbers', 'Qui a le plus de mangues ?', ['Awa', 'Ali'], 'Ali', 'Awa 🥭🥭🥭\nAli 🥭🥭🥭🥭🥭'),
    ex('compare_numbers', 'Quel nombre est le plus petit ?', [10, 8], 8, '10   ou   8'),
    ex('choose_number', 'Quel nombre vient avant cinq ?', [3, 4, 6, 2], 4, '? → 5'),
])
lesson('calcul', 2, 'Additionner avec des objets',
       "Additionner, c'est réunir. Si tu as deux mangues et qu'on t'en donne trois, tu en as cinq en tout.", '➕', [
    ex('choose_number', 'Combien de mangues en tout ?', [4, 5, 6, 3], 5, '🥭🥭  +  🥭🥭🥭'),
    ex('choose_number', 'Combien de poules en tout ?', [3, 4, 2, 5], 4, '🐔  +  🐔🐔🐔'),
    ex('choose_number', 'Combien de ballons en tout ?', [6, 5, 7, 4], 6, '⚽⚽⚽  +  ⚽⚽⚽'),
    ex('choose_number', 'Combien de poissons en tout ?', [7, 6, 8, 5], 7, '🐟🐟🐟🐟  +  🐟🐟🐟'),
    ex('choose_number', 'Combien de bananes en tout ?', [2, 3, 4, 1], 3, '🍌🍌  +  🍌'),
    ex('choose_number', 'Combien d\'étoiles en tout ?', [9, 8, 10, 7], 8, '⭐⭐⭐⭐⭐  +  ⭐⭐⭐'),
])
lesson('calcul', 3, 'Additions jusqu\'à 10',
       "Maintenant, on additionne avec les chiffres. Tu peux compter sur tes doigts : c'est permis !", '➕', [
    ex('choose_number', 'Combien font 2 + 3 ?', [4, 5, 6, 3], 5, '2 + 3 = ?'),
    ex('choose_number', 'Combien font 4 + 4 ?', [8, 6, 7, 9], 8, '4 + 4 = ?'),
    ex('choose_number', 'Combien font 6 + 1 ?', [5, 8, 7, 6], 7, '6 + 1 = ?'),
    ex('choose_number', 'Combien font 5 + 5 ?', [9, 10, 11, 8], 10, '5 + 5 = ?'),
    ex('choose_number', 'Combien font 3 + 6 ?', [9, 8, 7, 10], 9, '3 + 6 = ?'),
    ex('choose_number', 'Combien font 0 + 4 ?', [0, 5, 4, 3], 4, '0 + 4 = ?'),
])
lesson('calcul', 3, 'Enlever et soustraire',
       "Soustraire, c'est enlever. Si tu as cinq mangues et que tu en manges deux, il en reste trois.", '➖', [
    ex('word_problem', 'Tu as 5 mangues. Tu en manges 2. Combien en reste-t-il ?', [2, 3, 4, 7], 3, '🥭🥭🥭🥭🥭'),
    ex('choose_number', 'Combien font 4 - 1 ?', [2, 3, 4, 5], 3, '4 - 1 = ?'),
    ex('choose_number', 'Combien font 7 - 3 ?', [3, 5, 4, 10], 4, '7 - 3 = ?'),
    ex('word_problem', 'Il y a 6 poules. 2 partent. Combien en reste-t-il ?', [4, 3, 8, 5], 4, '🐔🐔🐔🐔🐔🐔'),
    ex('choose_number', 'Combien font 9 - 4 ?', [5, 6, 4, 3], 5, '9 - 4 = ?'),
    ex('choose_number', 'Combien font 10 - 10 ?', [10, 1, 0, 20], 0, '10 - 10 = ?'),
])
lesson('calcul', 4, 'Les nombres jusqu\'à 20',
       "Après dix, on continue : onze, douze, treize... jusqu'à vingt. Dix et trois, ça fait treize.", '🔢', [
    ex('choose_number', 'Dix et trois, ça fait combien ?', [12, 13, 14, 30], 13, '10 + 3'),
    ex('choose_number', 'Touche le nombre quinze.', [15, 50, 14, 16], 15),
    ex('choose_number', 'Quel nombre vient après dix-neuf ?', [18, 20, 21, 10], 20, '19 → ?'),
    ex('choose_number', 'Dix et sept, ça fait combien ?', [17, 70, 16, 18], 17, '10 + 7'),
    ex('compare_numbers', 'Quel nombre est le plus grand ?', [12, 18], 18, '12   ou   18'),
    ex('choose_number', 'Touche le nombre onze.', [10, 11, 12, 1], 11),
])
lesson('calcul', 4, 'Additions jusqu\'à 20',
       "Pour additionner de grands nombres, on peut d'abord faire dix. Huit plus cinq : huit plus deux font dix, plus trois font treize.", '🧮', [
    ex('choose_number', 'Combien font 8 + 5 ?', [12, 13, 14, 3], 13, '8 + 5 = ?'),
    ex('choose_number', 'Combien font 9 + 9 ?', [18, 19, 17, 16], 18, '9 + 9 = ?'),
    ex('choose_number', 'Combien font 10 + 6 ?', [15, 16, 17, 106], 16, '10 + 6 = ?'),
    ex('choose_number', 'Combien font 7 + 7 ?', [13, 15, 14, 12], 14, '7 + 7 = ?'),
    ex('choose_number', 'Combien font 12 + 5 ?', [17, 16, 18, 7], 17, '12 + 5 = ?'),
    ex('choose_number', 'Combien font 15 - 5 ?', [5, 10, 20, 11], 10, '15 - 5 = ?'),
])
lesson('calcul', 5, 'L\'argent : les pièces de FCFA',
       "Au Burkina, on paie en francs CFA. Il y a des pièces de 25, 50, 100, 200 et 500 francs. Savoir compter l'argent, c'est très utile !", '🪙', [
    ex('money', 'Une pièce de 100 et une pièce de 50. Combien ça fait ?', ['150 FCFA', '100 FCFA', '50 FCFA', '200 FCFA'], '150 FCFA', '🪙 100   +   🪙 50'),
    ex('money', 'Deux pièces de 100. Combien ça fait ?', ['100 FCFA', '200 FCFA', '300 FCFA', '1000 FCFA'], '200 FCFA', '🪙 100   +   🪙 100'),
    ex('money', 'Quelle pièce vaut le plus ?', ['25 FCFA', '50 FCFA', '500 FCFA', '100 FCFA'], '500 FCFA'),
    ex('money', 'Deux pièces de 25. Combien ça fait ?', ['50 FCFA', '25 FCFA', '75 FCFA', '100 FCFA'], '50 FCFA', '🪙 25   +   🪙 25'),
    ex('money', 'Une pièce de 200 et une pièce de 100. Combien ça fait ?', ['200 FCFA', '400 FCFA', '300 FCFA', '210 FCFA'], '300 FCFA', '🪙 200   +   🪙 100'),
    ex('money', 'Combien de pièces de 50 font 100 FCFA ?', ['1', '2', '3', '5'], '2'),
])
lesson('calcul', 5, 'Au marché avec maman',
       "Maman fait le marché, et elle a besoin de toi pour calculer. Lis bien chaque problème.", '🛒', [
    ex('word_problem', 'Maman achète 3 tomates et 4 oignons. Combien de légumes en tout ?', [6, 7, 8, 12], 7, '🍅🍅🍅  🧅🧅🧅🧅'),
    ex('word_problem', 'Une mangue coûte 100 FCFA. Combien coûtent 2 mangues ?', ['100 FCFA', '200 FCFA', '102 FCFA', '300 FCFA'], '200 FCFA', '🥭 100 FCFA'),
    ex('word_problem', 'Tu as 200 FCFA. Le pain coûte 150 FCFA. Combien te reste-t-il ?', ['50 FCFA', '100 FCFA', '150 FCFA', '350 FCFA'], '50 FCFA', '🥖'),
    ex('word_problem', 'Il y a 10 œufs. On en casse 3 pour l\'omelette. Combien en reste-t-il ?', [6, 7, 13, 8], 7, '🥚🥚🥚🥚🥚🥚🥚🥚🥚🥚'),
    ex('word_problem', 'Awa a 5 bananes, Ali en a 5 aussi. Combien en ont-ils ensemble ?', [5, 10, 15, 0], 10, '🍌'),
    ex('word_problem', 'Un sachet d\'eau coûte 25 FCFA. Combien coûtent 4 sachets ?', ['75 FCFA', '100 FCFA', '125 FCFA', '29 FCFA'], '100 FCFA', '💧'),
])
lesson('calcul', 6, 'Les formes',
       "Autour de nous, il y a des formes : le cercle est rond comme la lune, le carré a quatre côtés égaux, le triangle a trois côtés.", '🔺', [
    ex('shape', 'Touche le cercle.', ['🔵', '🟦', '🔺', '⭐'], '🔵'),
    ex('shape', 'Touche le carré.', ['🔺', '🟥', '🔴', '💎'], '🟥'),
    ex('shape', 'Touche le triangle.', ['🟩', '🟢', '🔺', '⭐'], '🔺'),
    ex('shape', 'Combien de côtés a un triangle ?', [2, 3, 4, 5], 3, '🔺'),
    ex('shape', 'Combien de côtés a un carré ?', [3, 4, 5, 6], 4, '🟥'),
    ex('shape', 'Quelle forme est ronde comme la lune ?', ['Le cercle', 'Le carré', 'Le triangle', 'Le rectangle'], 'Le cercle', '🌕'),
])

# ------------------------------------------------------------------ DÉCOUVRIR
lesson('decouverte', 1, 'Je me lave les mains',
       "Les microbes sont si petits qu'on ne les voit pas, mais ils peuvent rendre malade. Se laver les mains avec de l'eau et du savon les fait partir.", '🧼', [
    ex('question', 'Avec quoi faut-il se laver les mains ?', ['De l\'eau et du savon', 'Du sable', 'De l\'eau seulement', 'Rien'], 'De l\'eau et du savon', '🧼💧'),
    ex('question', 'Quand faut-il se laver les mains ?', ['Avant de manger', 'Avant de dormir seulement', 'Jamais', 'Une fois par semaine'], 'Avant de manger', '🍽️'),
    ex('question', 'Et après être allé aux toilettes ?', ['Je me lave les mains', 'Je retourne jouer', 'Je mange tout de suite', 'Je m\'essuie sur mes habits'], 'Je me lave les mains', '🚽'),
    ex('question', 'Combien de temps faut-il frotter ses mains ?', ['Le temps de compter jusqu\'à 20', '1 seconde', 'Pas besoin de frotter', 'Une heure'], 'Le temps de compter jusqu\'à 20', '⏱️'),
    ex('question', 'Que faut-il frotter ?', ['Les paumes, les doigts et les ongles', 'Seulement le bout des doigts', 'Seulement les coudes', 'Rien du tout'], 'Les paumes, les doigts et les ongles', '👐'),
    ex('question', 'Pourquoi se laver les mains ?', ['Pour chasser les microbes', 'Pour avoir froid', 'Pour perdre du temps', 'Pour salir l\'eau'], 'Pour chasser les microbes', '🦠'),
])
lesson('decouverte', 1, 'L\'eau propre',
       "L'eau est précieuse. Pour rester en bonne santé, on boit de l'eau propre, et on garde l'eau à boire bien couverte.", '💧', [
    ex('question', 'Quelle eau peut-on boire ?', ['L\'eau propre du forage', 'L\'eau de la mare', 'L\'eau de la flaque', 'L\'eau de lessive'], 'L\'eau propre du forage', '🚰'),
    ex('question', 'Comment garder l\'eau du canari propre ?', ['Le couvrir', 'Le laisser ouvert', 'Y mettre les mains', 'Le poser par terre sans couvercle'], 'Le couvrir', '🏺'),
    ex('question', 'Pour prendre l\'eau du canari, j\'utilise...', ['Un gobelet propre', 'Mes mains sales', 'Une vieille boîte sale', 'Mes pieds'], 'Un gobelet propre', '🥛'),
    ex('question', 'Il fait très chaud. Que dois-je faire ?', ['Boire souvent de l\'eau', 'Ne rien boire', 'Courir au soleil', 'Boire seulement du soda'], 'Boire souvent de l\'eau', '☀️'),
    ex('question', 'L\'eau de la mare peut contenir...', ['Des microbes', 'Du sucre', 'Du lait', 'Des vitamines'], 'Des microbes', '🦠'),
    ex('question', 'Que faire pour ne pas gaspiller l\'eau ?', ['Fermer le robinet', 'Laisser couler l\'eau', 'Jouer avec l\'eau à boire', 'Jeter l\'eau propre'], 'Fermer le robinet', '🚿'),
])
lesson('decouverte', 2, 'Bien manger pour grandir',
       "Pour grandir et être fort, il faut manger varié : des céréales comme le mil et le riz, des légumes, des fruits, et des haricots, des œufs ou du poisson.", '🥗', [
    ex('question', 'Lequel est un fruit ?', ['La mangue', 'Le riz', 'Le sel', 'L\'huile'], 'La mangue', '🥭'),
    ex('question', 'Lequel est un légume ?', ['La tomate', 'Le sucre', 'Le pain', 'Le bonbon'], 'La tomate', '🍅'),
    ex('question', 'Qu\'est-ce qui aide à grandir et à avoir des muscles ?', ['Les haricots et les œufs', 'Les bonbons', 'Le soda', 'Les chips'], 'Les haricots et les œufs', '🥚'),
    ex('question', 'Quel repas est le plus équilibré ?', ['Tô, sauce feuilles et poisson', 'Seulement des bonbons', 'Seulement du sucre', 'Un soda'], 'Tô, sauce feuilles et poisson', '🍲'),
    ex('question', 'Que boire pour être en forme ?', ['De l\'eau', 'Du soda tous les jours', 'Du café', 'Rien'], 'De l\'eau', '💧'),
    ex('question', 'Avant de manger un fruit, je dois...', ['Le laver', 'Le jeter par terre', 'Le laisser au soleil', 'Le cacher'], 'Le laver', '🍎'),
])
lesson('decouverte', 2, 'Mon corps',
       "Notre corps est une machine extraordinaire. Les yeux pour voir, les oreilles pour entendre, le nez pour sentir, la bouche pour goûter, et les mains pour toucher.", '🧍', [
    ex('question', 'Avec quoi est-ce qu\'on voit ?', ['Les yeux', 'Les oreilles', 'Le nez', 'Les pieds'], 'Les yeux', '👀'),
    ex('question', 'Avec quoi est-ce qu\'on entend ?', ['Les mains', 'Les oreilles', 'Les yeux', 'Les genoux'], 'Les oreilles', '👂'),
    ex('question', 'Avec quoi est-ce qu\'on sent les odeurs ?', ['La bouche', 'Le nez', 'Les cheveux', 'Le dos'], 'Le nez', '👃'),
    ex('question', 'Combien de doigts as-tu sur une main ?', ['3', '4', '5', '10'], '5', '✋'),
    ex('question', 'Pour avoir des dents solides, je dois...', ['Me brosser les dents', 'Manger beaucoup de bonbons', 'Ne jamais boire', 'Dormir moins'], 'Me brosser les dents', '😁'),
    ex('question', 'Quand dois-je dormir ?', ['La nuit, assez longtemps', 'Jamais', 'Seulement à l\'école', 'Toute la journée'], 'La nuit, assez longtemps', '😴'),
])
lesson('decouverte', 3, 'Les animaux et leurs petits',
       "Chaque animal a ses petits. La poule a des poussins, la chèvre a des chevreaux, la vache a des veaux.", '🐣', [
    ex('question', 'Comment s\'appelle le petit de la poule ?', ['Le poussin', 'Le veau', 'Le chiot', 'Le chaton'], 'Le poussin', '🐔'),
    ex('question', 'Comment s\'appelle le petit de la vache ?', ['Le poulain', 'Le veau', 'L\'agneau', 'Le poussin'], 'Le veau', '🐄'),
    ex('question', 'Comment s\'appelle le petit du chien ?', ['Le chaton', 'Le chiot', 'Le veau', 'Le chevreau'], 'Le chiot', '🐕'),
    ex('question', 'Comment s\'appelle le petit du mouton ?', ['L\'agneau', 'Le poulain', 'Le poussin', 'Le chiot'], 'L\'agneau', '🐑'),
    ex('question', 'Où vit le poisson ?', ['Dans l\'eau', 'Dans un arbre', 'Dans le sable', 'Dans le ciel'], 'Dans l\'eau', '🐟'),
    ex('question', 'Quel animal donne du lait ?', ['La vache', 'Le poisson', 'La poule', 'Le serpent'], 'La vache', '🥛'),
])
lesson('decouverte', 3, 'Je protège la nature',
       "La nature nous donne l'ombre, les fruits et l'air pur. Pour la protéger, on plante des arbres et on ne jette pas les sachets plastiques par terre.", '🌳', [
    ex('question', 'Où jeter un sachet plastique ?', ['Dans la poubelle', 'Dans la rue', 'Dans la rivière', 'Dans le champ'], 'Dans la poubelle', '🗑️'),
    ex('question', 'Que nous donnent les arbres ?', ['De l\'ombre et des fruits', 'Du plastique', 'De la fumée', 'Du bruit'], 'De l\'ombre et des fruits', '🌳'),
    ex('question', 'Que faire pour aider la nature ?', ['Planter un arbre', 'Couper tous les arbres', 'Brûler les champs', 'Jeter des déchets'], 'Planter un arbre', '🌱'),
    ex('question', 'Les sachets plastiques mangés par les animaux...', ['Les rendent malades', 'Les rendent forts', 'Les font grandir', 'Ne font rien'], 'Les rendent malades', '🐐'),
    ex('question', 'Quel arbre donne des fruits pour faire du beurre de karité ?', ['Le karité', 'Le palmier', 'Le cocotier', 'Le sapin'], 'Le karité', '🌰'),
    ex('question', 'Après avoir joué, je laisse ma cour...', ['Propre', 'Pleine de déchets', 'Avec des sachets partout', 'En désordre'], 'Propre', '🧹'),
])
lesson('decouverte', 4, 'Le temps et les saisons',
       "Une semaine a sept jours : lundi, mardi, mercredi, jeudi, vendredi, samedi, dimanche. Au Burkina, il y a la saison des pluies et la saison sèche.", '📅', [
    ex('question', 'Quel jour vient après lundi ?', ['Mardi', 'Dimanche', 'Jeudi', 'Samedi'], 'Mardi', 'lundi → ?'),
    ex('question', 'Combien de jours y a-t-il dans une semaine ?', ['5', '6', '7', '10'], '7', '📅'),
    ex('question', 'Quel jour vient avant samedi ?', ['Vendredi', 'Dimanche', 'Lundi', 'Mercredi'], 'Vendredi', '? → samedi'),
    ex('question', 'Quand est-ce qu\'on sème le mil ?', ['À la saison des pluies', 'À la saison sèche', 'Jamais', 'La nuit seulement'], 'À la saison des pluies', '🌧️'),
    ex('question', 'Quand fait-il le plus chaud ?', ['En avril et mai', 'En août', 'La nuit', 'Quand il pleut'], 'En avril et mai', '🔥'),
    ex('question', 'Le soleil se lève...', ['Le matin', 'Le soir', 'À minuit', 'Jamais'], 'Le matin', '🌅'),
])
lesson('decouverte', 4, 'La sécurité',
       "Pour rester en sécurité : on regarde à gauche et à droite avant de traverser, on ne touche pas aux médicaments sans un adulte, et on s'éloigne du feu.", '🛡️', [
    ex('question', 'Avant de traverser la route, je...', ['Regarde à gauche et à droite', 'Cours sans regarder', 'Ferme les yeux', 'Joue au ballon'], 'Regarde à gauche et à droite', '🚦'),
    ex('question', 'Je trouve des médicaments. Que faire ?', ['Les donner à un adulte', 'Les goûter', 'Les manger comme des bonbons', 'Les cacher'], 'Les donner à un adulte', '💊'),
    ex('question', 'Près du feu de la cuisine, je...', ['Reste à distance', 'Joue avec les flammes', 'Touche la marmite', 'Cours autour'], 'Reste à distance', '🔥'),
    ex('question', 'Un inconnu m\'offre des bonbons pour le suivre. Je...', ['Refuse et préviens un adulte', 'Le suis', 'Prends les bonbons', 'Ne dis rien à personne'], 'Refuse et préviens un adulte', '🍬'),
    ex('question', 'À moto, il faut porter...', ['Un casque', 'Un chapeau de paille', 'Rien', 'Des lunettes de soleil seulement'], 'Un casque', '🏍️'),
    ex('question', 'Je me suis blessé. Qui dois-je prévenir ?', ['Un adulte de confiance', 'Personne', 'Mon chien', 'Je cache la blessure'], 'Un adulte de confiance', '🩹'),
])

# ------------------------------------------------------------------ LIRE ET ÉCRIRE (V3)
lesson('lecture', 3, 'Les lettres D et R',
       "D comme dé et dodo : la langue tape derrière les dents. R comme riz : la gorge ronronne, rrr.", '🎲', [
    ex('choose_letter', 'Touche la lettre D.', ['D', 'B', 'P', 'R'], 'D'),
    ex('choose_letter', 'Touche la lettre R.', ['R', 'P', 'B', 'K'], 'R'),
    ex('choose_letter', 'Par quelle lettre commence « dé » ?', ['D', 'B', 'T', 'R'], 'D', '🎲'),
    ex('choose_letter', 'Par quelle lettre commence « riz » ?', ['L', 'R', 'S', 'D'], 'R', '🍚'),
    ex('choose_letter', 'Par quelle lettre commence « radio » ?', ['R', 'D', 'A', 'P'], 'R', '📻'),
    ex('choose_letter', 'Par quelle lettre commence « dent » ?', ['T', 'D', 'B', 'N'], 'D', '🦷'),
])
lesson('lecture', 3, 'Les lettres F et V',
       "F comme feu : on souffle doucement, fff. V comme vélo : les lèvres vibrent, vvv.", '🚲', [
    ex('choose_letter', 'Touche la lettre F.', ['F', 'E', 'T', 'V'], 'F'),
    ex('choose_letter', 'Touche la lettre V.', ['W', 'V', 'U', 'Y'], 'V'),
    ex('choose_letter', 'Par quelle lettre commence « feu » ?', ['F', 'V', 'P', 'S'], 'F', '🔥'),
    ex('choose_letter', 'Par quelle lettre commence « vélo » ?', ['B', 'F', 'V', 'L'], 'V', '🚲'),
    ex('choose_letter', 'Par quelle lettre commence « fleur » ?', ['F', 'L', 'V', 'P'], 'F', '🌸'),
    ex('choose_letter', 'Par quelle lettre commence « vache » ?', ['V', 'F', 'W', 'C'], 'V', '🐄'),
])
lesson('lecture', 3, 'Les lettres C et G',
       "C se dit k, comme cadeau et cochon. G se dit g, comme gâteau et guitare.", '🎁', [
    ex('choose_letter', 'Touche la lettre C.', ['C', 'O', 'G', 'E'], 'C'),
    ex('choose_letter', 'Touche la lettre G.', ['Q', 'C', 'G', 'J'], 'G'),
    ex('choose_letter', 'Par quelle lettre commence « cadeau » ?', ['C', 'G', 'T', 'D'], 'C', '🎁'),
    ex('choose_letter', 'Par quelle lettre commence « gâteau » ?', ['G', 'J', 'C', 'Q'], 'G', '🎂'),
    ex('choose_letter', 'Par quelle lettre commence « cochon » ?', ['C', 'G', 'S', 'O'], 'C', '🐷'),
    ex('choose_letter', 'Par quelle lettre commence « guitare » ?', ['G', 'T', 'C', 'J'], 'G', '🎸'),
])
lesson('lecture', 3, 'Les lettres J, Z et le son CH',
       "J comme jus, Z comme zèbre. Et quand C et H se donnent la main, ils font CH, comme chat et cheval.", '🦓', [
    ex('choose_letter', 'Touche la lettre J.', ['J', 'I', 'G', 'Z'], 'J'),
    ex('choose_letter', 'Touche la lettre Z.', ['S', 'Z', 'N', 'X'], 'Z'),
    ex('choose_letter', 'Par quelle lettre commence « jus » ?', ['G', 'J', 'Z', 'S'], 'J', '🧃'),
    ex('choose_letter', 'Par quelle lettre commence « zèbre » ?', ['S', 'Z', 'J', 'X'], 'Z', '🦓'),
    ex('choose_syllable', 'Par quel son commence « chat » ?', ['CH', 'S', 'J', 'C'], 'CH', '🐈'),
    ex('choose_syllable', 'Par quel son commence « cheval » ?', ['CH', 'J', 'S', 'K'], 'CH', '🐎'),
])
lesson('lecture', 4, 'Les syllabes avec D, R, F, V',
       "D et A font DA. R et I font RI. F et O font FO. V et É font VÉ. Lis-les à voix haute avec moi.", '🤝', [
    ex('choose_syllable', 'Touche la syllabe DA.', ['DA', 'BA', 'TA', 'DO'], 'DA'),
    ex('choose_syllable', 'Touche la syllabe RI.', ['RI', 'LI', 'RA', 'RU'], 'RI'),
    ex('choose_syllable', 'Touche la syllabe FO.', ['VO', 'FO', 'FA', 'PO'], 'FO'),
    ex('choose_syllable', 'Par quelle syllabe commence « radio » ?', ['RA', 'DA', 'LA', 'RI'], 'RA', '📻'),
    ex('choose_syllable', 'Par quelle syllabe commence « vélo » ?', ['VÉ', 'FÉ', 'VO', 'BÉ'], 'VÉ', '🚲'),
    ex('choose_syllable', 'Par quelle syllabe commence « dodo » ?', ['DO', 'TO', 'DA', 'BO'], 'DO', '😴'),
])
lesson('lecture', 4, 'Les sons OU, ON et AN',
       "Certaines lettres font équipe. O et U font OU, comme poule. O et N font ON, comme ballon. A et N font AN, comme maman.", '🐔', [
    ex('choose_syllable', 'Touche le son OU.', ['OU', 'ON', 'AN', 'UO'], 'OU'),
    ex('choose_syllable', 'Touche le son ON.', ['AN', 'ON', 'NO', 'OU'], 'ON'),
    ex('choose_syllable', 'Touche le son AN.', ['AN', 'NA', 'ON', 'OU'], 'AN'),
    ex('choose_syllable', 'Quel son entends-tu dans « poule » ?', ['OU', 'ON', 'AN', 'O'], 'OU', '🐔'),
    ex('choose_syllable', 'Quel son entends-tu à la fin de « ballon » ?', ['ON', 'AN', 'OU', 'O'], 'ON', '⚽'),
    ex('choose_syllable', 'Quel son entends-tu à la fin de « maman » ?', ['AN', 'ON', 'OU', 'A'], 'AN', '👩🏾'),
])
lesson('lecture', 4, 'Les sons OI, É et È',
       "O et I font OI, comme oiseau et étoile. É avec un accent qui monte se dit é, comme bébé. È avec un accent qui descend se dit è, comme chèvre.", '⭐', [
    ex('choose_syllable', 'Touche le son OI.', ['OI', 'IO', 'OU', 'ON'], 'OI'),
    ex('choose_letter', 'Touche la lettre É, avec l\'accent qui monte.', ['É', 'È', 'E', 'A'], 'É'),
    ex('choose_letter', 'Touche la lettre È, avec l\'accent qui descend.', ['É', 'È', 'E', 'A'], 'È'),
    ex('choose_syllable', 'Quel son entends-tu dans « oiseau » ?', ['OI', 'OU', 'ON', 'O'], 'OI', '🐦'),
    ex('choose_syllable', 'Quel son entends-tu dans « étoile » ?', ['OI', 'OU', 'AN', 'ON'], 'OI', '⭐'),
    ex('choose_letter', 'Quelle lettre entends-tu à la fin de « bébé » ?', ['É', 'A', 'I', 'O'], 'É', '👶'),
])
lesson('lecture', 5, 'J\'écris des syllabes',
       "Maintenant, c'est toi qui écris ! Touche les lettres dans le bon ordre pour écrire la syllabe. Si tu te trompes, touche une lettre pour l'enlever.", '✏️', [
    ex('build_word', 'Écris la syllabe MA.', ['A', 'M', 'O', 'B'], 'MA'),
    ex('build_word', 'Écris la syllabe BO.', ['O', 'B', 'P', 'A'], 'BO'),
    ex('build_word', 'Écris la syllabe LI.', ['I', 'L', 'T', 'E'], 'LI'),
    ex('build_word', 'Écris la syllabe TO.', ['T', 'O', 'D', 'A'], 'TO'),
    ex('build_word', 'Écris la syllabe RA.', ['A', 'R', 'L', 'I'], 'RA'),
    ex('build_word', 'Écris la syllabe PU.', ['U', 'P', 'B', 'O'], 'PU'),
])
lesson('lecture', 5, 'J\'écris mes premiers mots',
       "Écoute le mot, regarde l'image, puis écris-le lettre par lettre. Dis chaque son tout bas en l'écrivant.", '✍️', [
    ex('build_word', 'Écris le mot « moto ».', ['o', 't', 'm', 'o', 'a', 'l'], 'moto', '🏍️'),
    ex('build_word', 'Écris le mot « lune ».', ['n', 'l', 'e', 'u', 'a', 'i'], 'lune', '🌙'),
    ex('build_word', 'Écris le mot « ami ».', ['i', 'm', 'a', 'o', 'u'], 'ami', '🤝'),
    ex('build_word', 'Écris le mot « papa ».', ['a', 'p', 'm', 'p', 'a', 'o'], 'papa', '👨🏾'),
    ex('build_word', 'Écris le mot « vélo ».', ['l', 'v', 'o', 'é', 'a', 'e'], 'vélo', '🚲'),
    ex('build_word', 'Écris le mot « radio ».', ['d', 'r', 'o', 'a', 'i', 'e'], 'radio', '📻'),
])
lesson('lecture', 6, 'J\'écris les mots du marché',
       "Au marché, il faut savoir écrire sa liste de courses. Écris chaque mot en touchant les lettres dans l'ordre.", '📝', [
    ex('build_word', 'Écris le mot « riz ».', ['z', 'r', 'i', 's', 'a'], 'riz', '🍚'),
    ex('build_word', 'Écris le mot « sel ».', ['e', 'l', 's', 'c', 'a'], 'sel', '🧂'),
    ex('build_word', 'Écris le mot « lait ».', ['i', 'a', 'l', 't', 'e', 's'], 'lait', '🥛'),
    ex('build_word', 'Écris le mot « pain ».', ['n', 'p', 'i', 'a', 'e', 'm'], 'pain', '🍞'),
    ex('build_word', 'Écris le mot « mangue ».', ['g', 'a', 'm', 'e', 'n', 'u', 'o'], 'mangue', '🥭'),
    ex('build_word', 'Écris le mot « tomate ».', ['m', 't', 'o', 'e', 'a', 't', 'u'], 'tomate', '🍅'),
])
lesson('lecture', 6, 'Les petits mots',
       "Certains petits mots reviennent tout le temps dans les livres : le, la, les, un, une, et. Si tu les reconnais tout de suite, tu liras plus vite.", '🔍', [
    ex('choose_word', 'Touche le mot « le ».', ['le', 'la', 'les', 'lu'], 'le'),
    ex('choose_word', 'Touche le mot « une ».', ['un', 'une', 'uni', 'nue'], 'une'),
    ex('choose_word', 'Touche le mot « les ».', ['le', 'les', 'la', 'leur'], 'les'),
    ex('choose_word', 'Touche le mot « la ».', ['al', 'la', 'le', 'lu'], 'la'),
    ex('choose_word', 'Quel mot complète la phrase ?', ['Le', 'La', 'Les', 'Une'], 'Le', '___ chat dort.'),
    ex('choose_word', 'Quel mot complète la phrase ?', ['un', 'une', 'les', 'le'], 'une', 'Awa mange ___ mangue.'),
])
lesson('lecture', 7, 'Je remets la phrase en ordre',
       "Une phrase commence par une majuscule et finit par un point. Remets les mots dans le bon ordre pour écrire la phrase.", '🧩', [
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['mange', 'Awa', 'mangue.', 'une'], 'Awa mange une mangue.', '🥭'),
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['dort.', 'bébé', 'Le'], 'Le bébé dort.', '😴'),
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['à', 'Papa', 'moto.', 'va'], 'Papa va à moto.', '🏍️'),
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['pleut.', 'Il'], 'Il pleut.', '🌧️'),
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['joue', 'Ali', 'ballon.', 'au'], 'Ali joue au ballon.', '⚽'),
    ex('build_sentence', 'Remets les mots dans l\'ordre.', ['boit', 'La', 'chèvre', 'de', 'l\'eau.'], 'La chèvre boit de l\'eau.', '🐐'),
])
lesson('lecture', 7, 'J\'écris une phrase',
       "Tu sais maintenant écrire des phrases entières ! Regarde l'image et construis la phrase, mot après mot.", '🖊️', [
    ex('build_sentence', 'Écris la phrase : Salif va à l\'école.', ['va', 'Salif', 'l\'école.', 'à'], 'Salif va à l\'école.', '🏫'),
    ex('build_sentence', 'Écris la phrase : Je lave mes mains.', ['mains.', 'lave', 'Je', 'mes'], 'Je lave mes mains.', '🧼'),
    ex('build_sentence', 'Écris la phrase : Maman prépare le tô.', ['prépare', 'tô.', 'Maman', 'le'], 'Maman prépare le tô.', '🍲'),
    ex('build_sentence', 'Écris la phrase : Nous plantons un arbre.', ['plantons', 'arbre.', 'Nous', 'un'], 'Nous plantons un arbre.', '🌳'),
    ex('build_sentence', 'Écris la phrase : Je bois de l\'eau propre.', ['bois', 'propre.', 'Je', 'l\'eau', 'de'], 'Je bois de l\'eau propre.', '💧'),
    ex('build_sentence', 'Écris la phrase : La poule a cinq poussins.', ['a', 'poussins.', 'La', 'cinq', 'poule'], 'La poule a cinq poussins.', '🐔'),
])
lesson('lecture', 7, 'Awa au marché',
       "Voici une deuxième histoire, celle d'Awa. Lis chaque phrase attentivement, puis réponds à la question.", '🧺', [
    ex('read_sentence', 'Avec qui Awa va-t-elle au marché ?', ['Avec sa maman', 'Avec son papa', 'Avec Ali', 'Toute seule'], 'Avec sa maman', 'Awa va au marché avec sa maman.'),
    ex('read_sentence', 'Qu\'achètent-elles ?', ['Des tomates et des oignons', 'Du pain', 'Des bonbons', 'Une chèvre'], 'Des tomates et des oignons', 'Elles achètent des tomates et des oignons.'),
    ex('read_sentence', 'Combien coûtent les tomates ?', ['200 francs', '100 francs', '500 francs', '25 francs'], '200 francs', 'Les tomates coûtent deux cents francs.'),
    ex('read_sentence', 'Où Awa porte-t-elle le panier ?', ['Sur sa tête', 'Dans ses mains', 'Sur son dos', 'Sur le vélo'], 'Sur sa tête', 'Awa porte le panier sur sa tête.'),
    ex('read_sentence', 'Que se passe-t-il sur le chemin ?', ['Il pleut', 'Il fait nuit', 'Il fait froid', 'Rien'], 'Il pleut', 'Sur le chemin, il commence à pleuvoir.'),
    ex('read_sentence', 'Où rentrent-elles ?', ['À la maison', 'Au marché', 'À l\'école', 'Au champ'], 'À la maison', 'Awa et sa maman rentrent vite à la maison.'),
])
lesson('calcul', 4, 'Compter de 10 en 10',
       "Dix, vingt, trente, quarante, cinquante... Compter de dix en dix, c'est comme compter des paquets de dix mangues.", '📦', [
    ex('choose_number', 'Quel nombre vient ensuite ?', [31, 40, 35, 50], 40, '10, 20, 30, ?'),
    ex('choose_number', 'Quel nombre vient ensuite ?', [40, 31, 50, 25], 40, '20, 30, ?'),
    ex('choose_number', 'Combien de paquets de dix dans trente ?', [3, 30, 1, 10], 3, '📦📦📦'),
    ex('choose_number', 'Touche le nombre cinquante.', [15, 50, 5, 55], 50),
    ex('choose_number', 'Combien font 40 + 10 ?', [50, 41, 14, 60], 50, '40 + 10 = ?'),
    ex('choose_number', 'Combien font 100 - 10 ?', [90, 99, 80, 10], 90, '100 - 10 = ?'),
])
lesson('calcul', 4, 'Les doubles et les moitiés',
       "Le double, c'est deux fois le même nombre : le double de trois, c'est six. La moitié, c'est partager en deux parts égales : la moitié de six, c'est trois.", '✌️', [
    ex('choose_number', 'Quel est le double de 2 ?', [3, 4, 22, 6], 4, '2 + 2 = ?'),
    ex('choose_number', 'Quel est le double de 5 ?', [10, 7, 55, 15], 10, '5 + 5 = ?'),
    ex('choose_number', 'Quel est le double de 4 ?', [6, 8, 44, 9], 8, '🥭🥭🥭🥭  +  🥭🥭🥭🥭'),
    ex('word_problem', 'Awa partage 6 mangues avec Ali, en parts égales. Combien chacun en a-t-il ?', [2, 3, 4, 6], 3, '🥭🥭🥭🥭🥭🥭'),
    ex('choose_number', 'Quelle est la moitié de 10 ?', [2, 5, 20, 10], 5),
    ex('choose_number', 'Quelle est la moitié de 8 ?', [4, 16, 2, 6], 4),
])

ORDER = {
    'lecture': [
        'Les voyelles A, E, I', 'Les voyelles O et U', 'Les lettres M et N', 'Les lettres B et P',
        'Les lettres L, T et S', 'Les lettres D et R', 'Les lettres F et V', 'Les lettres C et G',
        'Les lettres J, Z et le son CH', 'Les syllabes avec M et B', 'Les syllabes avec L, T, S, P',
        'Les syllabes avec D, R, F, V', 'Les sons OU, ON et AN', 'Les sons OI, É et È',
        'J\'écris des syllabes', 'Je lis mes premiers mots', 'J\'écris mes premiers mots',
        'Les mots du marché', 'Les animaux de la cour', 'J\'écris les mots du marché', 'Les petits mots',
        'Je lis une phrase', 'Je remets la phrase en ordre', 'Une petite histoire', 'J\'écris une phrase',
        'Awa au marché',
    ],
    'calcul': [
        'Compter jusqu\'à 5', 'Compter jusqu\'à 10', 'Plus grand, plus petit', 'Additionner avec des objets',
        'Additions jusqu\'à 10', 'Enlever et soustraire', 'Les nombres jusqu\'à 20', 'Additions jusqu\'à 20',
        'Compter de 10 en 10', 'Les doubles et les moitiés', 'L\'argent : les pièces de FCFA',
        'Au marché avec maman', 'Les formes',
    ],
}


def _sort_key(item):
    subj, title = item[0], item[2]
    order = ORDER.get(subj)
    if order is None:
        return (subj, 0)
    assert title in order, title
    return (subj, order.index(title))


L.sort(key=_sort_key)
# Levels follow the new order: 2 lessons per level for lecture/calcul.
for idx, subj in enumerate(['lecture', 'calcul']):
    items = [i for i, x in enumerate(L) if x[0] == subj]
    for n, i in enumerate(items):
        s_, _lvl, t_, in_, em_, ex_ = L[i]
        L[i] = (s_, n // 3 + 1, t_, in_, em_, ex_)
assert all(sum(1 for x in L if x[0] == k) == len(v) for k, v in ORDER.items())


def q(s):
    return 'null' if s is None else "'" + s.replace("'", "''") + "'"


order = {}
out = ["-- Karamogo curriculum V3: reading and writing path, 3 subjects, generated by tools/curriculum.py",
       "alter table public.lessons drop constraint if exists lessons_subject_check;",
       "alter table public.lessons add constraint lessons_subject_check check (subject in ('lecture','calcul','decouverte'));",
       "alter table public.exercises drop constraint if exists exercises_kind_check;",
       "alter table public.exercises add constraint exercises_kind_check check (kind in ('choose_letter','choose_syllable','choose_number','count_objects','choose_word','picture_word','compare_numbers','read_sentence','word_problem','money','shape','question','build_word','build_sentence'));",
       "delete from public.lessons;", ""]
count = 0
for subj, lvl, title, intro, emoji, exs in L:
    order[subj] = order.get(subj, 0) + 1
    rows = []
    for i, e in enumerate(exs, 1):
        count += 1
        rows.append(f"((select id from l), {i}, {q(e['kind'])}, {q(e['prompt'])}, {q(e['display'])}, "
                    f"{q(json.dumps(e['options'], ensure_ascii=False))}::jsonb, {q(e['answer'])})")
    out.append(f"with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) "
               f"values ({q(subj)}, {lvl}, {order[subj]}, {q(title)}, {q(intro)}, {q(emoji)}) returning id)\n"
               f"insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values\n"
               + ",\n".join(rows) + ";\n")

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
path = os.path.join(root, 'supabase', 'migrations', '20261130000006_curriculum_v3.sql')
open(path, 'w', encoding='utf-8').write("\n".join(out))
print(len(L), 'lessons,', count, 'exercises ->', path, {k: v for k, v in order.items()})
