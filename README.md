# Karamogo

**Un professeur qui parle la langue de l'enfant.**
Karamogo (« professeur » en dioula) aide les enfants privés d'école au Burkina Faso à apprendre à lire et à compter, en français et en mooré, sur un simple téléphone Android, même avec une connexion faible.

Projet open source sous licence [Apache 2.0](LICENSE).

## Ce que fait la V1 (version d'essai)

- L'enfant choisit sa langue (français ou mooré) et reçoit un **code à 4 chiffres**. Aucun nom n'est demandé.
- **47 leçons, 282 exercices**, sur trois matières (programme dans `tools/curriculum.py`) :
  - **Lire et écrire** : toutes les voyelles et consonnes, les sons OU/ON/AN/OI/É/È, syllabes, mots, petits mots, phrases, deux histoires, et des exercices d'**écriture** (l'enfant assemble les lettres d'un mot ou les mots d'une phrase)
  - **Compter** : jusqu'à 20, plus grand / plus petit, additions et soustractions, pièces en FCFA, problèmes du marché, formes
  - **Découvrir** : lavage des mains, eau propre, bien manger, le corps, les animaux, la nature, les saisons, la sécurité
- Le professeur **parle** : chaque phrase est enregistrée à l'avance avec une voix française naturelle (Kokoro, open source, `tools/generate_voice.py`), ou avec un enregistrement en mooré quand il existe.
- L'enfant répond en touchant de grands boutons. En cas d'erreur, la bonne réponse s'affiche et l'exercice revient une fois à la fin de la leçon.
- De 0 à 3 étoiles par leçon. Une leçon s'ouvre quand la précédente a au moins une étoile.
- **Hors ligne** : les leçons sont gardées sur le téléphone, et les résultats sont envoyés à Supabase dès que le réseau revient.

## Télécharger l'appli sans ordinateur

À chaque mise à jour du code, GitHub compile l'appli tout seul (fichier `.github/workflows/build-apk.yml`). Sur le téléphone : ouvre la page du dépôt → **Releases** → dernier « Karamogo (essai) » → télécharge `karamogo.apk` → ouvre-le et autorise l'installation.

## Installer et lancer (sur ordinateur)

Il faut Flutter (version 3.24 ou plus récente) et un téléphone Android.

1. Récupère le code :
   ```bash
   git clone https://github.com/mo1805h/karamogo.git
   cd karamogo
   ```
2. Génère les fichiers Android manquants (tes fichiers existants ne sont pas écrasés) :
   ```bash
   flutter create . --project-name karamogo --org com.karamogo --platforms android
   ```
3. Installe les dépendances et vérifie le code :
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```
4. Branche ton téléphone. Sur le téléphone : **Settings → About phone →** appuie 7 fois sur **Build number**, puis **Settings → System → Developer options → USB debugging** (activé). Ensuite :
   ```bash
   flutter run
   ```
5. Pour créer le fichier à envoyer par WhatsApp :
   ```bash
   flutter build apk --release
   ```
   Le fichier se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

## Le mooré

Quand l'enfant choisit le mooré, l'appli affiche et dit chaque phrase en mooré :
- les textes sont traduits automatiquement du français (modèle NLLB-200 de Meta) et lus par une voix mooré (modèle MMS-TTS de Meta), pendant la compilation (`tools/moore.py`) ;
- **la traduction automatique fait des erreurs** : à chaque compilation, le fichier `moore_review.csv` (dans Releases) liste toutes les phrases. Un locuteur mooré corrige, puis on met les corrections dans `content/moore.json` sous la forme `{"phrase en français": "phrase en mooré"}`. Les corrections humaines remplacent toujours la machine ;
- les modèles NLLB et MMS sont sous licence CC BY-NC 4.0 (usage non commercial).

## Ajouter des enregistrements humains en mooré

1. Enregistre la consigne avec ton téléphone (format `.m4a` ou `.mp3`).
2. Dans Supabase : **Storage → audio → Upload file**. Range les fichiers par leçon, par exemple `mos/calcul-01-intro.m4a`.
3. Clique sur le fichier → **Get URL** et copie le lien.
4. **Table Editor → lessons** (colonne `audio_intro_mos`) ou **exercises** (colonne `audio_prompt_mos`) : colle le lien sur la bonne ligne.

L'appli joue automatiquement l'enregistrement pour les enfants qui ont choisi le mooré. Tant qu'il n'y en a pas, elle utilise la voix française et affiche « Audio en mooré bientôt disponible ».

## Ajouter ou modifier des leçons

Tout se fait dans Supabase, sans republier l'appli :

- **lessons** : une ligne par leçon (`subject` = `lecture` ou `calcul`, `sort_order` = ordre d'affichage).
- **exercises** : une ligne par exercice. `kind` peut valoir `choose_letter`, `choose_syllable`, `choose_number`, `count_objects` ou `choose_word`. `options` contient la liste des 4 choix, par exemple `["1","2","3","4"]`, et `answer` la bonne réponse.

Les enfants reçoivent les nouvelles leçons au prochain démarrage de l'appli avec du réseau, ou en tirant l'écran vers le bas.

## Organisation du code

```
lib/
  main.dart               démarrage, Supabase, choix de l'écran
  config.dart             adresse et clé publique Supabase
  models.dart             Lesson, Exercise, ChildSession, LessonProgress
  services/repository.dart  données, cache hors ligne, file d'envoi
  services/voice.dart     voix du téléphone + enregistrements audio
  screens/                accueil, code, leçons, leçon
supabase/migrations/      tables, sécurité, fonctions, leçons de départ
```

## Données et vie privée

- Seules ces données sont enregistrées : un code à 4 chiffres, la langue, et les réponses aux exercices. Aucun nom, aucune photo, aucune voix d'enfant.
- Les tables des enfants ne sont pas lisibles directement. Tout passe par des fonctions qui vérifient le code secret du téléphone.
- La clé dans `config.dart` est la clé **publique** de Supabase : elle est faite pour être mise dans une appli.

## Prochaines étapes

- Enregistrer les voix en mooré pour les 11 leçons
- Tableau de bord pour les animateurs (enfants en retard, notions difficiles)
- Correction et adaptation par IA (modèle gratuit côté serveur)
- Réponses à voix haute (reconnaissance vocale)
- Ligne téléphonique pour les téléphones simples
