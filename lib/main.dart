// ============================================================
// TASKLY - premier écran : liste de missions (fausses données)
// ============================================================

// On importe la bibliothèque de Flutter qui contient tous les widgets
// de base (boutons, textes, listes...) dans le style Material Design de Google.
import 'package:flutter/material.dart';

// main() est le point de départ de TOUTE application Dart/Flutter.
// runApp() prend un widget et en fait la racine de l'application.
// "=>" est un raccourci pour écrire une fonction d'une seule ligne.
void main() => runApp(const TasklyApp());

// ------------------------------------------------------------
// 1. L'APPLICATION (la racine)
// ------------------------------------------------------------

// StatelessWidget = un widget "sans état" : il ne change jamais
// une fois affiché. Ici, c'est le cadre général de l'application.
class TasklyApp extends StatelessWidget {
  // Le constructeur. "super.key" est un détail technique que Flutter
  // demande à chaque widget : tu peux l'écrire sans te poser de question.
  const TasklyApp({super.key});

  // build() décrit ce que le widget affiche. Flutter l'appelle tout seul.
  // "context" indique où se trouve le widget dans l'arbre des widgets.
  @override
  Widget build(BuildContext context) {
    // MaterialApp est le widget de base d'une application Material :
    // il gère le thème, la navigation entre les écrans, le titre...
    return MaterialApp(
      title: 'TASKLY', // nom de l'application
      debugShowCheckedModeBanner: false, // enlève le bandeau "DEBUG" rouge
      theme: ThemeData(
        // On génère toute une palette de couleurs à partir d'une seule
        // couleur de départ (ici un vert). 0xFF0B7A5A = code couleur hexadécimal.
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B7A5A)),
        useMaterial3: true, // le design Material moderne
      ),
      // home = le premier écran affiché au lancement.
      home: const HomeScreen(),
    );
  }
}

// ------------------------------------------------------------
// 2. LES DONNÉES (le modèle)
// ------------------------------------------------------------

// Un "enum" est une liste de valeurs fixes possibles.
// Une mission a toujours l'un de ces trois statuts, pas un autre.
enum MissionStatus { enAttente, enCours, terminee }

// Une "extension" permet d'ajouter des fonctions à un type existant.
// Ici, on ajoute au statut un texte lisible (label) et une couleur (color).
extension MissionStatusLabel on MissionStatus {
  // "get" = une propriété calculée : on l'utilise comme status.label
  String get label {
    // "switch" choisit un résultat selon la valeur du statut.
    switch (this) {
      case MissionStatus.enAttente:
        return 'En attente';
      case MissionStatus.enCours:
        return 'En cours';
      case MissionStatus.terminee:
        return 'Terminée';
    }
  }

  Color get color {
    switch (this) {
      case MissionStatus.enAttente:
        return Colors.orange;
      case MissionStatus.enCours:
        return Colors.blue;
      case MissionStatus.terminee:
        return Colors.green;
    }
  }
}

// Une "classe" est un plan de fabrication d'objets.
// Ici, une Mission regroupe toutes les informations d'une demande de service.
class Mission {
  // "final" = la valeur est donnée une fois et ne change plus.
  final String title; // titre de la demande
  final String description; // explication détaillée
  final String category; // Course, Ménage, Plomberie...
  final String place; // quartier ou lieu
  final int price; // prix en FCFA (nombre entier)

  // Le statut, lui, n'est PAS "final" car il évolue :
  // une mission passe de "en attente" à "en cours" quand elle est acceptée.
  MissionStatus status;

  // Le constructeur : il sert à créer une Mission.
  // Les accolades { } rendent les paramètres nommés (on écrit title: '...').
  // "required" = obligatoire. "this.status = ..." donne une valeur par défaut.
  Mission({
    required this.title,
    required this.description,
    required this.category,
    required this.place,
    required this.price,
    this.status = MissionStatus.enAttente,
  });
}

// ------------------------------------------------------------
// 3. L'ÉCRAN D'ACCUEIL (la liste des missions)
// ------------------------------------------------------------

// StatefulWidget = un widget AVEC état : son contenu peut changer
// (ici : quand on choisit un filtre ou qu'on accepte une mission).
// Il est toujours écrit en deux classes : le widget + sa classe "State".
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  // Relie le widget à sa classe d'état (écrite juste en dessous).
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Le "_" au début du nom signifie "privé" : utilisable seulement dans ce fichier.
class _HomeScreenState extends State<HomeScreen> {
  // Le filtre choisi. Le "?" veut dire "peut être vide (null)".
  // null = aucun filtre, donc on affiche toutes les missions.
  MissionStatus? _filter;

  // Notre liste de fausses missions. Plus tard, elles viendront d'une base
  // de données. Pour l'instant on les écrit à la main pour tester l'écran.
  final List<Mission> _missions = [
    Mission(
      title: 'Récupérer un document à la mairie',
      description: 'Retirer un extrait de naissance au guichet et le déposer à mon domicile.',
      category: 'Course',
      place: 'Thiès centre',
      price: 3000,
    ),
    Mission(
      title: 'Monter une armoire',
      description: 'Armoire 3 portes en kit, outils fournis.',
      category: 'Bricolage',
      place: 'Cité Lamy',
      price: 8000,
    ),
    Mission(
      title: 'Nettoyer un appartement',
      description: 'Deux chambres et un salon, produits fournis.',
      category: 'Ménage',
      place: 'Randoulène',
      price: 12000,
      status: MissionStatus.enCours, // celle-ci est déjà en cours
    ),
    Mission(
      title: 'Récupérer un colis à la gare routière',
      description: 'Colis moyen à apporter à mon domicile.',
      category: 'Colis',
      place: 'Gare routière',
      price: 2500,
      status: MissionStatus.terminee, // celle-ci est déjà terminée
    ),
    Mission(
      title: 'Réparer une fuite sous l\'évier', // le \' permet d'écrire une apostrophe
      description: 'Petite fuite au niveau du siphon.',
      category: 'Plomberie',
      place: 'Escale',
      price: 6000,
    ),
  ];

  // Calcule la liste à afficher selon le filtre choisi.
  List<Mission> get _visible => _filter == null
      ? _missions // pas de filtre : on renvoie tout
      : _missions.where((m) => m.status == _filter).toList(); // sinon on garde seulement les missions du bon statut

  // Ouvre l'écran de détail d'une mission.
  // "async/await" : on ATTEND que l'utilisateur revienne de l'écran de détail
  // pour savoir s'il a accepté la mission ou non.
  Future<void> _open(Mission mission) async {
    // Navigator.push = aller vers un nouvel écran (il s'empile par-dessus).
    // Quand l'écran se ferme avec Navigator.pop(context, true),
    // ce "true" revient dans la variable "accepted".
    final accepted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MissionDetailScreen(mission: mission)),
    );
    if (accepted == true) {
      // setState prévient Flutter : "les données ont changé, redessine l'écran".
      // Sans lui, le statut changerait en coulisse mais l'écran resterait pareil.
      setState(() => mission.status = MissionStatus.enCours);
      // Sécurité : on vérifie que l'écran existe toujours avant de l'utiliser.
      if (!mounted) return;
      // Affiche un petit message temporaire en bas de l'écran.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mission acceptée !')),
      );
    }
  }

  // Dessine l'écran. Flutter rappelle cette méthode à chaque setState.
  @override
  Widget build(BuildContext context) {
    final missions = _visible; // la liste filtrée
    // Scaffold = la structure d'un écran : barre du haut + contenu.
    return Scaffold(
      // AppBar = la barre de titre en haut.
      appBar: AppBar(
        title: const Text('TASKLY', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      // Column = empile ses enfants les uns sous les autres (verticalement).
      body: Column(
        children: [
          // SizedBox = une boîte de taille fixe. Elle contient la ligne de filtres.
          SizedBox(
            height: 56,
            // ListView horizontale = une ligne qu'on peut faire défiler de côté.
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _chip('Toutes', null), // null = pas de filtre
                _chip('En attente', MissionStatus.enAttente),
                _chip('En cours', MissionStatus.enCours),
                _chip('Terminées', MissionStatus.terminee),
              ],
            ),
          ),
          // Expanded = "prends tout l'espace restant". Ici, pour la liste.
          Expanded(
            // Si aucune mission ne correspond, on affiche un message,
            // sinon on affiche la liste. (condition ? si_vrai : si_faux)
            child: missions.isEmpty
                ? const Center(child: Text('Aucune mission ici pour le moment.'))
                // ListView.builder crée les cartes une par une, seulement quand
                // elles apparaissent à l'écran : efficace même avec 1000 missions.
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: missions.length, // combien d'éléments
                    // itemBuilder est appelé pour chaque élément. "i" = sa position.
                    itemBuilder: (context, i) => _MissionCard(
                      mission: missions[i],
                      onTap: () => _open(missions[i]), // clic = ouvrir le détail
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // Construit un bouton de filtre. Je l'ai mis dans une fonction pour ne pas
  // répéter 4 fois le même code.
  Widget _chip(String label, MissionStatus? value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8), // marge à droite
      // ChoiceChip = une pastille cliquable qui peut être "sélectionnée".
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value, // sélectionnée si c'est le filtre actif
        // Au clic : on change le filtre et on redessine l'écran.
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }
}

// ------------------------------------------------------------
// 4. LA CARTE D'UNE MISSION (un petit morceau d'interface réutilisable)
// ------------------------------------------------------------

// Ce widget ne change jamais : il affiche simplement ce qu'on lui donne.
class _MissionCard extends StatelessWidget {
  final Mission mission; // la mission à afficher
  final VoidCallback onTap; // ce qu'il faut faire quand on clique dessus

  const _MissionCard({required this.mission, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Card = un rectangle avec ombre et coins arrondis.
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      // InkWell = rend la zone cliquable avec un effet d'éclaboussure.
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14), // marge intérieure
          child: Column(
            // Aligne le contenu à gauche.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row = met ses enfants côte à côte (horizontalement).
              Row(
                children: [
                  Chip(
                    label: Text(mission.category),
                    visualDensity: VisualDensity.compact,
                  ),
                  // Spacer = pousse l'élément suivant tout à droite.
                  const Spacer(),
                  _StatusBadge(status: mission.status),
                ],
              ),
              // SizedBox sert aussi à créer un petit espace vide.
              const SizedBox(height: 6),
              Text(
                mission.title,
                // On reprend le style de titre défini par le thème.
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.place_outlined, size: 18), // icône de lieu
                  const SizedBox(width: 4),
                  Text(mission.place),
                  const Spacer(),
                  // "${...}" insère une valeur à l'intérieur d'un texte.
                  Text(
                    '${mission.price} FCFA',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// 5. LE BADGE DE STATUT (la petite pastille colorée)
// ------------------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final MissionStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    // Container = une boîte qu'on peut colorer, arrondir, espacer.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        // Fond = la couleur du statut, rendue très transparente (15 %).
        color: status.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20), // bords très arrondis
      ),
      child: Text(
        status.label, // le texte vient de l'extension écrite plus haut
        style: TextStyle(
          color: status.color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// 6. L'ÉCRAN DE DÉTAIL D'UNE MISSION
// ------------------------------------------------------------

class MissionDetailScreen extends StatelessWidget {
  final Mission mission;

  const MissionDetailScreen({super.key, required this.mission});

  @override
  Widget build(BuildContext context) {
    // On ne peut accepter que les missions qui sont encore "en attente".
    final canAccept = mission.status == MissionStatus.enAttente;
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la mission')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusBadge(status: mission.status),
            const SizedBox(height: 12),
            Text(
              mission.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(mission.description),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.category_outlined, size: 18),
                const SizedBox(width: 6),
                Text(mission.category),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 18),
                const SizedBox(width: 6),
                Text(mission.place),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.payments_outlined, size: 18),
                const SizedBox(width: 6),
                Text(
                  '${mission.price} FCFA',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            // Spacer pousse le bouton tout en bas de l'écran.
            const Spacer(),
            // SizedBox avec width infinie = le bouton prend toute la largeur.
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                // Si on peut accepter : au clic, on ferme l'écran et on renvoie
                // "true" à l'écran d'accueil (c'est ce "true" qu'il attend).
                // Si on ne peut pas : null désactive le bouton (il devient grisé).
                onPressed: canAccept ? () => Navigator.pop(context, true) : null,
                child: Text(canAccept ? 'Accepter la mission' : 'Mission non disponible'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}