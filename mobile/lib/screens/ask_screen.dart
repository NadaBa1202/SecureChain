import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';
import '../services/api.dart';
import '../theme.dart';
import '../widgets/common.dart';

// Un message de la conversation.
class Message {
  final bool moi; // true = question de l'utilisateur, false = réponse de l'IA
  final String texte;
  Message(this.moi, this.texte);
}

class AskScreen extends StatefulWidget {
  final Produit produit;
  const AskScreen({super.key, required this.produit});

  @override
  State<AskScreen> createState() => _AskScreenState();
}

class _AskScreenState extends State<AskScreen> {
  final _champ = TextEditingController();
  final List<Message> _messages = [];
  bool _enCours = false;

  @override
  void dispose() {
    _champ.dispose();
    super.dispose();
  }

  Future<void> _envoyer(String question) async {
    if (question.trim().isEmpty || _enCours) return;
    final t = AppLocalizations.of(context)!;
    final langue = Localizations.localeOf(context).languageCode;
    setState(() {
      _messages.add(Message(true, question.trim()));
      _enCours = true;
    });
    _champ.clear();
    String reponse;
    try {
      reponse = await Api.poserQuestion(widget.produit.code, question, langue);
    } catch (e) {
      reponse = t.erreurServeur;
    }
    if (!mounted) return;
    setState(() {
      _messages.add(Message(false, reponse));
      _enCours = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final p = widget.produit;
    final suggestions = [t.q1, t.q2, t.q3];
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: HeaderPage(
              header: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeaderBar(
                    libelle: '${p.code} · ${libelleStatut(t, p.statut)}',
                  ),
                  const SizedBox(height: 14),
                  Text(t.iaTitre, style: titre(taille: 30)),
                  const SizedBox(height: 4),
                  Text(
                    t.iaAide,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
              children: [
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Label(t.questionsSuggerees),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: suggestions
                            .map(
                              (q) => ActionChip(
                                label: Text(
                                  q,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                backgroundColor: couleurBloc(context),
                                onPressed: () => _envoyer(q),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ..._messages.map((m) => _bulle(t, m)),
                      if (_enCours)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _champ,
                      decoration: InputDecoration(hintText: t.questionChamp),
                      onSubmitted: _envoyer,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.terracotta,
                      fixedSize: const Size(50, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => _envoyer(_champ.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Bulle bleu nuit à droite (toi), bulle crème à gauche (l'IA).
  Widget _bulle(AppLocalizations t, Message m) {
    return Align(
      alignment: m.moi ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: m.moi ? AppColors.navy : AppColors.cream,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!m.moi) ...[
              Label('● ${t.iaNom}', couleur: AppColors.terracotta),
              const SizedBox(height: 6),
            ],
            Text(
              m.texte,
              style: TextStyle(color: m.moi ? Colors.white : Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}